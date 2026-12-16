# AgroLedger app assets

This directory is the canonical home for application branding, typography, and visual assets.

## Structure
- `branding/agroledger_logo.svg` — horizontal logo for splash, about and web surfaces.
- `branding/agroledger_icon.svg` — square app mark; export platform-specific PNG/adaptive icon sizes from this source.
- `images/illustrations/` — reusable product illustrations.
- `fonts/` — approved typography families and font integration notes.

## Design tokens
- Primary green: `#2E9B55`
- Deep green: `#174D35`
- Leaf green: `#72BD55`
- Warm accent: `#D4A64A`
- Soft background: `#F0F8F1`

## UI direction
AgroLedger uses a **modern iOS-inspired glassmorphism + nature-inspired green design** across Android and iOS. Use translucent/frosted glass selectively for overview cards, floating navigation, sheets, and overlays. Keep forms, dense data, tables, financial values, and critical statuses on readable opaque or nearly opaque surfaces. Provide light/dark themes and solid-surface fallbacks. Avoid excessive blur and preserve performance on low- and mid-range devices.

See [docs/UI_DESIGN_SYSTEM.md](../docs/UI_DESIGN_SYSTEM.md) and [docs/BRANDING.md](../docs/BRANDING.md).

## Usage notes
- Keep source SVGs in version control; generate optimized PNG/WebP derivatives only when a platform or component requires them.
- Do not stretch the square app icon into a horizontal logo.
- Keep illustrations decorative; essential data must remain accessible as text.
- App implementation should register local font files in `pubspec.yaml` so all screens work offline.
- Bundle all required fonts and visual assets locally; do not make core UI depend on remote assets.

## Current status
SVG logo, app mark and connected-farm illustration are included. Font families are selected, but font binary files and Flutter asset registration await the application source being added to this repository.
