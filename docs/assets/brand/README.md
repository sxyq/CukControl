# CukControl brand assets

These files are presentation assets only. The application icon, product resources and Swift code are not changed.

| Asset | Purpose |
| --- | --- |
| [hero-light.svg](hero-light.svg) | Light README banner, 1600 × 700 |
| [hero-dark.svg](hero-dark.svg) | Dark README banner, 1600 × 700 |
| [social-preview.svg](social-preview.svg) | Editable 1280 × 640 social-card source |

The two README files use a GitHub-supported `picture` element with a light fallback. The two hero banners are self-contained SVGs, including unaltered PNG copies of the existing device image and monitoring screenshot. The social card uses a simpler wordmark and four illustrative port symbols, without fake readings or UI. Brand text is English in the graphic so both language pages reuse the same asset; README prose is localized.

## Design system

- Wordmark: CukControl; shared English line: “Power, at your fingertips.”
- Light palette: #F8FAFC / #E5EDF5, ink #172333, blue #2169D4.
- Dark palette: #101721 / #242E3D, ink #F5F7FB, blue #86B9FF.
- Four decorative port markers: blue, teal, orange, purple; not sample data.
- Original product and interface imagery remain unaltered. The screenshot is from release v0.3.0; the mode screenshot in the README is explicitly described as partial.

## Image provenance

Baseline: [dcbbc733](https://github.com/sxyq/CukControl/commit/dcbbc733e00d756230423015da8cfafe90ba0c79).
- [Existing app icon](../../../src/macos/Resources/AppIcon.png) (used directly by the README, not copied).
- [Device image](../../../src/macos/Resources/UltraTree-device.png).
- [v0.3.0 monitoring screenshot](../screenshots/macos/CukControl-v0.3.0-monitor-3d.png).
- [v0.3.0 chart screenshot](../screenshots/macos/CukControl-v0.3.0-live-chart.png).
- [v0.3.0 partial mode screenshot](../screenshots/macos/CukControl-v0.3.0-mode.png).

README layout research: [MonitorControl](https://github.com/MonitorControl/MonitorControl), [Ice](https://github.com/jordanbaird/Ice), [Stats](https://github.com/exelban/stats), [IINA](https://github.com/iina/iina), [Maccy](https://github.com/p0deje/Maccy), and [Boring Notch](https://github.com/TheBoredTeam/boring.notch). These are layout references, not code or graphic sources.

## Maintenance

On a release with updated visuals, replace the versioned screenshots only with actual app captures, update both language pages and regenerate the self-contained banner SVGs from the same layout. Do not invent readings or claim unmeasured performance. The original app icon and device artwork stay in their existing locations.

GitHub social preview settings require a raster upload; the SVG is the editable source. Export it at 1280 × 640 (for example, with Inkscape: `inkscape social-preview.svg --export-type=png --export-filename=social-preview.png`) and upload through repository Settings. The social-preview setting is not changed by a Git commit.
