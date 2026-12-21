import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/app_version.dart';
import '../../app/responsive.dart';
import '../../app/theme_mode.dart';
import '../../app/theme/app_theme.dart';
class Q {
 const Q(this.id,this.title,this.answer,this.categoryId,this.categoryTitle,this.related);
 final String id,title,answer,categoryId,categoryTitle; final List<String> related;
 factory Q.from(Map<String,dynamic> j,String id,String title)=>Q(j['id'],j['question'],j['answer'],id,title,List<String>.from(j['related']??const[]));
}
class Category {
 const Category(this.id,this.title,this.description,this.icon,this.color,this.questions);
 final String id,title,description,icon; final Color color; final List<Q> questions;
}
class EncyclopediaRepository {
 const EncyclopediaRepository();
 /// Parsed content, kept after the first load (and preloadable in tests).
 static List<Category>? cache;
 Future<List<Category>> load() async {
  return cache??=parse(await rootBundle.loadString('assets/content/encyclopedia_fa.json'));
 }
 static List<Category> parse(String raw){
  final data=jsonDecode(raw) as Map<String,dynamic>;
  return (data['categories'] as List).map((e){
   final j=e as Map<String,dynamic>; final id=j['id'] as String; final title=j['title'] as String;
   return Category(id,title,j['description'],j['icon'],Color(int.parse((j['color'] as String).replaceFirst('#','0xFF'))),
    (j['questions'] as List).map((q)=>Q.from(q as Map<String,dynamic>,id,title)).toList());
  }).toList();
 }
}
String normalizePersian(String s){
 const fa='۰۱۲۳۴۵۶۷۸۹',ar='٠١٢٣٤٥٦٧٨٩';
 return s.replaceAll('ي','ی').replaceAll('ى','ی').replaceAll('ك','ک')
 .replaceAllMapped(RegExp('[٠-٩]'),(m)=>fa[ar.indexOf(m[0]!)])
 .replaceAll(RegExp('[ًٌٍَُِّْٰ]'),'').replaceAll('\u200c',' ')
 .replaceAll(RegExp(r'\s+'),' ').trim().toLowerCase();
}
/// Encyclopedia ("learn mode") entry point opened from the game hub.
class LibraryScreen extends StatelessWidget {
 const LibraryScreen({super.key});
 @override Widget build(BuildContext context)=>ValueListenableBuilder<ThemeMode>(valueListenable:themeModeNotifier,builder:(context,mode,_){
  final brightness=switch(mode){ThemeMode.light=>Brightness.light,ThemeMode.dark=>Brightness.dark,_=>MediaQuery.platformBrightnessOf(context)};
  return Theme(data:brightness==Brightness.dark?AppTheme.dark():AppTheme.light(),child:EncyclopediaShell(themeMode:mode,onThemeChanged:setThemeMode));
 });
}
class EncyclopediaShell extends StatefulWidget {
 const EncyclopediaShell({super.key, required this.themeMode, required this.onThemeChanged});
 final ThemeMode themeMode;
 final ValueChanged<ThemeMode> onThemeChanged;
 @override State<EncyclopediaShell> createState()=>_ShellState();
}
class _ShellState extends State<EncyclopediaShell>{
 final future=EncyclopediaRepository.cache!=null?Future.value(EncyclopediaRepository.cache!):const EncyclopediaRepository().load(); List<Category> cats=[]; int tab=0; String query='';
 @override Widget build(BuildContext context)=>FutureBuilder<List<Category>>(future:future,builder:(context,s){
  if(s.hasError)return const Scaffold(body:Center(child:Text('بارگذاری محتوا انجام نشد.')));
  if(!s.hasData)return const Scaffold(body:Center(child:CircularProgressIndicator()));
  cats=s.data!; final all=cats.expand((c)=>c.questions).toList();
  return Directionality(textDirection:TextDirection.rtl,child:Scaffold(
   body:SafeArea(child:IndexedStack(index:tab,children:[
    _Home(cats,open,openCategory,widget.themeMode,widget.onThemeChanged),_Categories(cats,openCategory),_Search(all,query,(v)=>setState(()=>query=v),open),_Saved(all,open),
   ])),
   bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const[
    NavigationDestination(icon:Icon(Icons.home_outlined),label:'خانه'),NavigationDestination(icon:Icon(Icons.grid_view),label:'دسته‌ها'),
    NavigationDestination(icon:Icon(Icons.search),label:'جست‌وجو'),NavigationDestination(icon:Icon(Icons.bookmark_border),label:'ذخیره‌ها'),
   ]),
  ));
 });
 void open(Q q){ final recent=Hive.box<String>('recent'); recent.delete(q.id).then((_)=>recent.put(q.id,q.id)); Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>_Answer(q,cats.expand((c)=>c.questions).toList()))); }
 void openCategory(Category c)=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>_CategoryPage(c,open)));
}
class _Home extends StatelessWidget{
 const _Home(this.cats,this.open,this.openCategory,this.themeMode,this.onThemeChanged); final List<Category> cats; final ValueChanged<Q> open; final ValueChanged<Category> openCategory; final ThemeMode themeMode; final ValueChanged<ThemeMode> onThemeChanged;
 @override Widget build(BuildContext context){final q=cats.first.questions.first;return ListView(padding:_pad(context,20),children:[
  Row(children:[if(Navigator.of(context).canPop())IconButton(tooltip:'بازگشت به بازی',onPressed:()=>Navigator.of(context).pop(),icon:const Icon(Icons.arrow_back)),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('کتابخانهٔ دانش 📚',style:Theme.of(context).textTheme.headlineSmall),const Text('پاسخ کامل همهٔ پرسش‌های بازی اینجاست.')])),IconButton(tooltip:'تنظیمات',onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>_Settings(themeMode,onThemeChanged))),icon:const Icon(Icons.settings_outlined))]),
  const SizedBox(height:20),Text('پرسش امروز',style:Theme.of(context).textTheme.titleLarge),
  Card(color:Theme.of(context).colorScheme.primaryContainer,child:ListTile(title:Text(q.title),subtitle:const Text('برای خواندن پاسخ بزن'),onTap:()=>open(q))),
  const SizedBox(height:20),Text('دسته‌بندی‌ها',style:Theme.of(context).textTheme.titleLarge),
  GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:cats.length,gridDelegate:const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent:300,crossAxisSpacing:10,mainAxisSpacing:10,mainAxisExtent:152),
   itemBuilder:(_,i)=>_CategoryCard(cats[i],()=>openCategory(cats[i]))),
  const SizedBox(height:20),Text('اخیراً خوانده‌شده',style:Theme.of(context).textTheme.titleLarge),
  ValueListenableBuilder<Box<String>>(valueListenable:Hive.box<String>('recent').listenable(),builder:(_,box,__){
   final ids=box.values.toList().reversed.take(5);
   final recent=cats.expand((c)=>c.questions).where((q)=>ids.contains(q.id)).toList().reversed.toList();
   if(recent.isEmpty)return const Padding(padding:EdgeInsets.symmetric(vertical:12),child:Text('هنوز پرسشی نخوانده‌ای. از یکی از دسته‌ها شروع کن!'));
   return Column(children:recent.map((q)=>_QTile(q,()=>open(q))).toList());
  }),
  Center(child:Text('${_fa(cats.fold<int>(0,(s,c)=>s+c.questions.length))} پرسش در ${_fa(cats.length)} دسته')),
 ]);}
}
class _Categories extends StatelessWidget{
 const _Categories(this.items,this.open);final List<Category> items;final ValueChanged<Category> open;
 @override Widget build(BuildContext context)=>ListView(padding:_pad(context,18),children:[
  Text('همهٔ دسته‌ها',style:Theme.of(context).textTheme.headlineSmall),
  ...items.map((c)=>Card(child:ListTile(onTap:()=>open(c),leading:Icon(_icon(c.icon),color:c.color),title:Text(c.title),subtitle:Text(c.description),trailing:Text('${_fa(c.questions.length)} پرسش')))),
 ]);
}
class _CategoryPage extends StatelessWidget{
 const _CategoryPage(this.category,this.open);final Category category;final ValueChanged<Q> open;
 @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:Text(category.title)),body:ListView(padding:_pad(context,18),children:[
  Text(category.description),...category.questions.map((q)=>_QTile(q,()=>open(q))),
 ])));
}
class _Search extends StatelessWidget{
 const _Search(this.items,this.query,this.changed,this.open);final List<Q> items;final String query;final ValueChanged<String> changed;final ValueChanged<Q> open;
 @override Widget build(BuildContext context){final term=normalizePersian(query);final found=term.isEmpty?<Q>[]:items.where((q)=>normalizePersian('${q.title} ${q.answer} ${q.categoryTitle}').contains(term)).toList();
 return ListView(padding:_pad(context,18),children:[
  Text('جست‌وجو',style:Theme.of(context).textTheme.headlineSmall),TextField(onChanged:changed,decoration:const InputDecoration(hintText:'مثلاً هوش مصنوعی، خواب، فضا...',prefixIcon:Icon(Icons.search))),
  if(term.isEmpty)const Text('یک کلمه یا عبارت بنویس تا سؤال‌های مرتبط را پیدا کنیم.')
  else if(found.isEmpty)const Text('چیزی پیدا نشد؛ عبارت دیگری را امتحان کن.')
  else Text('${found.length} نتیجه'),
  ...found.map((q)=>_QTile(q,()=>open(q))),
 ]);}
}
class _Saved extends StatelessWidget{
 const _Saved(this.items,this.open);final List<Q> items;final ValueChanged<Q> open;
 @override Widget build(BuildContext context)=>ValueListenableBuilder<Box<String>>(valueListenable:Hive.box<String>('favorites').listenable(),builder:(_,box,__){
  final saved=items.where((q)=>box.containsKey(q.id)).toList();
  return ListView(padding:_pad(context,18),children:[Text('ذخیره‌شده‌ها',style:Theme.of(context).textTheme.headlineSmall),
   if(saved.isEmpty)const Text('هنوز پرسشی ذخیره نکرده‌ای. در صفحهٔ پاسخ، نشانک را بزن.'),...saved.map((q)=>_QTile(q,()=>open(q)))]);
 });
}
class _Answer extends StatefulWidget{
 const _Answer(this.q,this.all);final Q q;final List<Q> all;
 @override State<_Answer> createState()=>_AnswerState();
}
class _AnswerState extends State<_Answer>{
 double font=16;
 @override Widget build(BuildContext context){final q=widget.q;final box=Hive.box<String>('favorites');
 return Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:Text(q.categoryTitle),actions:[
  ValueListenableBuilder<Box<String>>(valueListenable:box.listenable(keys:[q.id]),builder:(_,b,__){final saved=b.containsKey(q.id);return IconButton(icon:Icon(saved?Icons.bookmark:Icons.bookmark_border),onPressed:()=>saved?box.delete(q.id):box.put(q.id,q.id));}),
  IconButton(tooltip:'اشتراک‌گذاری پاسخ',icon:const Icon(Icons.share_outlined),onPressed:()=>Share.share('${q.title}\n\n${q.answer}\n\nهمه‌چی‌دان | دایرةالمعارف نوجوان')),
  IconButton(icon:const Icon(Icons.text_fields),onPressed:()=>showModalBottomSheet<void>(context:context,builder:(_)=>StatefulBuilder(builder:(ctx,update)=>Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('اندازهٔ نوشته'),Slider(value:font,min:14,max:24,divisions:5,onChanged:(v){setState(()=>font=v);update((){});})]))))),
 ]),body:ListView(padding:_pad(context,22),children:[
  Chip(label:Text(q.categoryTitle)),Text(q.title,style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold,height:1.7)),
  ...q.answer.split('\n\n').map((p)=>Padding(padding:const EdgeInsets.only(top:12),child:Text(p,style:TextStyle(fontSize:font,height:1.9)))),
  if(q.related.isNotEmpty)Text('این‌ها را هم بخوان',style:Theme.of(context).textTheme.titleLarge),
  ...widget.all.where((x)=>q.related.contains(x.id)).map((x)=>_QTile(x,()=>Navigator.pushReplacement(context,MaterialPageRoute<void>(builder:(_)=>_Answer(x,widget.all))))),
 ])));}
}
class _CategoryCard extends StatelessWidget{
 const _CategoryCard(this.item,this.tap);final Category item;final VoidCallback tap;
 @override Widget build(BuildContext context)=>Card(child:InkWell(onTap:tap,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
  CircleAvatar(backgroundColor:item.color.withValues(alpha:.15),child:Icon(_icon(item.icon),color:item.color)),Text(item.title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.bold,height:1.5)),Text('${_fa(item.questions.length)} پرسش',maxLines:1),
 ]))));
}
class _QTile extends StatelessWidget{
 const _QTile(this.q,this.tap);final Q q;final VoidCallback tap;
 @override Widget build(BuildContext context)=>Card(margin:const EdgeInsets.only(bottom:8),child:ListTile(onTap:tap,title:Text(q.title),subtitle:Text(q.categoryTitle),trailing:const Icon(Icons.chevron_left)));
}
IconData _icon(String key)=>switch(key){
 'science'=>Icons.science,'body'=>Icons.favorite,'space'=>Icons.rocket_launch,'nature'=>Icons.eco,
 'history'=>Icons.account_balance,'technology'=>Icons.devices,'health'=>Icons.health_and_safety,_=>Icons.people,
};

class _Settings extends StatelessWidget {
 const _Settings(this.mode,this.changed); final ThemeMode mode; final ValueChanged<ThemeMode> changed;
 @override Widget build(BuildContext context)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(
  appBar:AppBar(title:const Text('تنظیمات')),
  body:ListView(padding:_pad(context,20),children:[
   Text('ظاهر کتابخانه',style:Theme.of(context).textTheme.titleLarge),
   const SizedBox(height:8),
   SegmentedButton<ThemeMode>(segments:const[
    ButtonSegment(value:ThemeMode.system,label:Text('خودکار'),icon:Icon(Icons.brightness_auto)),
    ButtonSegment(value:ThemeMode.light,label:Text('روشن'),icon:Icon(Icons.light_mode)),
    ButtonSegment(value:ThemeMode.dark,label:Text('تاریک'),icon:Icon(Icons.dark_mode)),
   ],selected:{mode},onSelectionChanged:(v){changed(v.first);Navigator.of(context).pop();}),
   const Divider(height:32),
   Text('دربارهٔ همه‌چی‌دان',style:Theme.of(context).textTheme.titleLarge),
   const SizedBox(height:8),const Text('همه‌چی‌دان؛ دایرةالمعارف نوجوان.\nنسخهٔ $appVersionFa\nمحتوا برای یادگیری و آشنایی عمومی تهیه شده است و جایگزین نظر متخصصان پزشکی یا علمی نیست.'),
  ]),
 ));
}

String _fa(int n){const d='۰۱۲۳۴۵۶۷۸۹';return n.toString().replaceAllMapped(RegExp(r'[0-9]'),(m)=>d[int.parse(m[0]!)]);}

/// List padding that centers content in a readable column on wide screens.
EdgeInsets _pad(BuildContext context,double base)=>EdgeInsets.symmetric(
 horizontal:Responsive.sidePadding(MediaQuery.sizeOf(context).width,min:base),vertical:base);
