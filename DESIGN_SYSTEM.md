# Hamechidan Design System

## Product direction
A warm, confident, curious Persian-first encyclopedia for ages 12–17. Modern and welcoming—not childish, school-like, or overly gamified.

## Foundations
- Material 3, full RTL layout, Persian locale.
- Deep teal primary, warm cream canvas, amber accent, restrained coral.
- Dark theme uses deep charcoal-teal surfaces.
- Spacing scale: 4, 8, 12, 16, 24, 32, 48 dp.
- Card/page padding: 16 dp; section spacing: 24 dp.
- Corner radii: 12, 18, 24 dp.
- Motion: 140/220/320 ms; respect reduced-motion preferences.
- Interactive targets: minimum 48 × 48 dp.
- Persian body line-height: 1.7 or greater; support text scaling up to 200%.

## Typography
Vazirmatn is the required bundled typeface. Do not load fonts from a CDN. Font binaries and final weight mapping are a remaining setup task; the foundation currently uses system fallback fonts.

## Components and accessibility
Use shared tokens from lib/app/theme/app_theme.dart. Avoid one-off design values. Every data-driven screen must provide loading, empty, and error states. Maintain WCAG AA contrast, semantic labels, keyboard navigation on web, and visible focus.
