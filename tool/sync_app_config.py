#!/usr/bin/env python3
"""Generate platform-facing identifiers from config/app_config.json."""
import base64
import json
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Decode bundled font assets so builds never depend on a font CDN.
font_dir = ROOT / "assets/fonts"
for font_name in ("Vazirmatn-Regular", "Vazirmatn-Bold"):
    encoded = font_dir / f"{font_name}.ttf.b64"
    target = font_dir / f"{font_name}.ttf"
    target.write_bytes(base64.b64decode(encoded.read_text(encoding="ascii")))
CONFIG = json.loads((ROOT / "config/app_config.json").read_text(encoding="utf-8"))

def dart_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)

dart = f"""// GENERATED FILE. Edit config/app_config.json instead.
abstract final class AppConfig {{
  static const appNameFa = {dart_string(CONFIG["appNameFa"])};
  static const appNameLatin = {dart_string(CONFIG["appNameLatin"])};
  static const tagline = {dart_string(CONFIG["tagline"])};
  static const androidApplicationId = {dart_string(CONFIG["androidApplicationId"])};
  static const webTitle = {dart_string(CONFIG["webTitle"])};
  static const locale = {dart_string(CONFIG["locale"])};
  static const targetAgeMin = {CONFIG["targetAgeMin"]};
  static const targetAgeMax = {CONFIG["targetAgeMax"]};
}}
"""
(ROOT / "lib/app/app_config.dart").parent.mkdir(parents=True, exist_ok=True)
(ROOT / "lib/app/app_config.dart").write_text(dart, encoding="utf-8")

manifest = {
    "name": CONFIG["appNameFa"], "short_name": CONFIG["appNameFa"],
    "description": CONFIG["tagline"], "lang": CONFIG["locale"], "dir": "rtl",
    "start_url": "./", "scope": "./", "display": "standalone",
    "background_color": "#150A33", "theme_color": "#3B1E7A",
    "icons": [
        {"src": "icons/Icon-192.png", "sizes": "192x192", "type": "image/png"},
        {"src": "icons/Icon-512.png", "sizes": "512x512", "type": "image/png"},
        {"src": "icons/Icon-maskable-192.png", "sizes": "192x192", "type": "image/png", "purpose": "maskable"},
        {"src": "icons/Icon-maskable-512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable"}
    ]
}
(ROOT / "web").mkdir(parents=True, exist_ok=True)
(ROOT / "web/manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
index = ROOT / "web/index.html"
if index.exists():
    html = index.read_text(encoding="utf-8")
    html = re.sub(r"<title>.*?</title>", f"<title>{CONFIG['webTitle']}</title>", html, flags=re.S)
    index.write_text(html, encoding="utf-8")
# Keep Android's build-time application ID sourced from the same JSON.
for gradle_path in (ROOT / "android/app/build.gradle.kts", ROOT / "android/app/build.gradle"):
    if gradle_path.exists():
        gradle = gradle_path.read_text(encoding="utf-8")
        pattern = r"(?m)^\s*applicationId\s*(?:=\s*)?['\"][^'\"]+['\"]"
        if gradle_path.suffix == ".kts":
            replacement = f'        applicationId = "{CONFIG["androidApplicationId"]}"'
        else:
            replacement = f'        applicationId "{CONFIG["androidApplicationId"]}"'
        gradle = re.sub(pattern, replacement, gradle)
        gradle_path.write_text(gradle, encoding="utf-8")
# Keep the launcher label sourced from the same central identity file.
manifest_path = ROOT / "android/app/src/main/AndroidManifest.xml"
if manifest_path.exists():
    manifest_xml = manifest_path.read_text(encoding="utf-8")
    manifest_xml = re.sub(
        r'android:label="[^"]*"',
        f'android:label="{CONFIG["appNameFa"]}"',
        manifest_xml,
        count=1,
    )
    manifest_path.write_text(manifest_xml, encoding="utf-8")
# Brand assets: launcher icons, native splash and web icons live in
# branding/ and are copied over the scaffolding created by `flutter create`.
android_res = ROOT / "android/app/src/main/res"
if android_res.exists():
    shutil.copytree(ROOT / "branding/android/res", android_res, dirs_exist_ok=True)
web_dir = ROOT / "web"
if (web_dir / "index.html").exists():
    (web_dir / "icons").mkdir(parents=True, exist_ok=True)
    for icon in (ROOT / "branding/web").glob("Icon-*.png"):
        shutil.copy2(icon, web_dir / "icons" / icon.name)
    shutil.copy2(ROOT / "branding/web/favicon.png", web_dir / "favicon.png")
print("App configuration synchronized.")
