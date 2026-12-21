# Hamechidan Design System

## Product direction
A vibrant, confident, curious Persian-first trivia game for ages 12–17, with the encyclopedia kept as a calm "library" mode. Playful and rewarding, but never childish.

## Foundations
- Material 3, full RTL layout, Persian locale, Persian digits in game UI (`faNum`).
- Game surfaces: night-violet gradient (`#3B1E7A → #150A33`) with a twinkling starfield; world screens tint the gradient with the world colour.
- Accents: gold `#FFC83D` (rewards, primary buttons), teal `#2EC4A6` (timer, secondary), magenta `#C2357F` (combo), correct green `#22C55E`, wrong coral `#FF4D6D`.
- Library surfaces: violet-seeded Material 3 light/dark themes.
- Spacing scale: 4, 8, 12, 16, 24, 32, 48 dp. Radii: 12, 18, 24, 32 dp.
- Motion: 140/220/320 ms for UI, elastic curves for rewards (stars, badges), shake for wrong answers; starfield and mascot bobbing stop when the OS asks to reduce motion.
- Interactive targets: minimum 48 × 48 dp; chunky 3D buttons (`GameButton`) shrink on press (`Pressable`).
- Persian body line-height: 1.7 or greater.

## Typography
Vazirmatn (Regular 400 / Bold 700) is bundled as base64 and decoded at build time by `tool/sync_app_config.py`. Do not load fonts from a CDN.

## Mascot
The owl "Hamechidan" appears in four moods: happy (home, map), thinking (question), encourage (wrong answer, lost level) and celebrate (correct answer, won level). Assets live in `assets/images/`.

## Components and accessibility
Shared tokens: `lib/app/theme/app_theme.dart` (`AppPalette`, `GamePalette`, `AppSpacing`, `AppRadii`, `AppMotion`). Shared game widgets: `lib/features/game/game_widgets.dart`. Every interactive game element has a semantic label; stars, hearts and the timer announce their values. Haptics and sounds can be turned off in settings.
