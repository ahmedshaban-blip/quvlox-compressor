# Home Screen Design Spec (`lib/app/shell/home_body.dart`)

> Edit path (Gate 0: screen already exists inside `AppShellScreen`).
> Mode: `medium` (user-selected). Responsive: `LayoutBuilder` + `MediaQuery.textScaler` (project rule). Tokens: `lib/core/theme/` + new `MotionSpec` `ThemeExtension`.

## 1. Design Lead
- **Concept (one line):** A calm, offline compression workbench that invites the user to pick an image, a video, or a batch in one tap — without a wall of prose or marketing filler.
- **Signature element:** Tactile **Compression Tool Cards** with clear media iconography, a crisp format/capability subtitle (`JPEG · PNG · WebP`, `MP4 · H.264`), and a quiet **On-device offline badge** anchored to the Quvlox teal/coral identity.
- **Anti-AI-slop check:** Zero purple gradients, zero hero-above-three-identical-cards, zero ALL-CAPS eyebrow labels, zero emoji as icons, zero decorative glassmorphism. Two distinct primary tool tiles (Image & Video) + one secondary compact batch action + one quiet privacy promise.

## 2. UX / IA
- **Single job:** Route the user into the right compression flow (single image, single video, or image batch) with zero friction.
- **Hierarchy:**
  1. **Header block:** Short, decisive headline + one-line offline/on-device trust pill (replacing the verbose paragraph).
  2. **Primary actions (above the fold):** Two clear, generous, tappable action cards — **Compress image** (primary-tinted surface with teal anchor) and **Compress video** (neutral elevated surface with coral/accent hint or strong border hierarchy).
  3. **Secondary action:** Compact **Compress a batch** row/tile below the primary pair (clearly subordinate so Image/Video dominate).
  4. **Feedback state:** Clean inline error banner when image/video picking fails, with semantic error color and clear next-step copy.
- **What is NOT on this screen:** No fake stats, no empty history feed cluttering the entry point (History already sits in the AppBar), no settings sliders, no promotional copy.
- **Copy improvements (AR & EN):**
  - Tighter, sharper copy in `app_ar.arb` and `app_en.arb` — user-facing Egyptian/plain Arabic consistent with existing ARB tone, plus crisp English.

## 3. UI
- **Palette (from `AppColors` only — zero raw colors):**
  - Background: `context.colors.background`
  - Primary tool card (Image): `context.colors.primary` with `context.colors.onPrimary` icon badge / text, OR `context.colors.surface` with `context.colors.borderSubtle` and `context.colors.primary` icon container (better contrast & calmer in both light/dark!).
  - Wait — making **Image** card high-contrast `surface` / `borderSubtle` with `primary` icon chip & trailing chevron, and **Video** card `surfaceSubtle` / `borderSubtle` with `accent` icon chip keeps Quvlox's teal (`primary`) + coral (`accent`) identity purposeful and balanced without screaming! Or Image uses solid `primary` fill (`onPrimary` text) as the #1 primary action, Video uses `surfaceElevated` with `borderSubtle` and `accent` icon chip, Batch uses compact `surfaceSubtle` row or outlined button. Let's judge on the baseline screenshot and hillclimb rounds!
- **Spacing:** Strictly `AppSpacing.*` (`xxs=4, xs=8, sm=12, md=16, lg=24, xl=32`).
- **Radii:** Strictly `AppRadii.*` (`small=6, medium=10, large=14`).
- **Typography:** Strictly `AppTypography.*` (`display`, `title`, `body`, `label`, `numeric`).
- **Responsive (mobile & desktop):**
  - `SingleChildScrollView` so small screens (`320dp` width) and `1.3x`–`2.0x` font scales never overflow.
  - `LayoutBuilder`: when width `>= 600dp` (tablet/desktop), place Image & Video cards side-by-side (`Row` with `IntrinsicHeight` or balanced flex); on narrow phones, stack vertically.
  - Keep `ConstrainedBox(maxWidth: AppLayout.contentMax)`.

## 4. Motion (`flutter-motion-design` — mode `medium`)
- Spec: [docs/motion/home.json](file:///d:/Flutter/Quvlox-Compressor/quvlox-compressor/docs/motion/home.json)
- Interactive preview page: [docs/motion/home.html](file:///d:/Flutter/Quvlox-Compressor/quvlox-compressor/docs/motion/home.html)
- Proposals (cost profile `AAAAA`, zero external packages):
  1. `list.stagger` — 450 ms, `Curves.easeOutCubic`, y: `16 -> 0`, opacity: `0 -> 1`, stagger `35 ms` (max 5). Reduced motion: `fade` (100 ms).
  2. `button.press` — 120 ms, `Curves.easeOutCubic`, scale `1 -> 0.97` on pointer down. Reduced motion: `none`.
  3. `state.error` — 180 ms, `Curves.easeInOutCubic`, `4 px` horizontal shake for inline pick error. Reduced motion: `instant`.
  4. `nav.push` — 600 ms, `Curves.easeOutCubic`, y: `16 -> 0`, opacity: `0 -> 1`. Reduced motion: `instant`.
- Token: Add `MotionSpec` as a `ThemeExtension` in `lib/core/theme/motion_spec.dart` and register it in `AppTheme`.
- **Gate:** No motion Dart is written until the user picks cards from `docs/motion/home.html`!

## 5. Accessibility
- All tap targets `>= 48 x 48 dp`.
- RTL-safe everywhere: `EdgeInsetsDirectional`, `AlignmentDirectional`, `Icons.chevron_right` auto-mirrors or use `Directionality`-aware icon.
- `Semantics(button: true)` on custom interactive cards with clear merged labels.
- High contrast (`>= 4.5:1`) for primary/secondary text in both Light and Dark themes.
- Full `MediaQuery.disableAnimations` gate via `MotionSpec`.
- Large system font scale (`1.3x+`) handled cleanly by `SingleChildScrollView` + flexible text wrapping (no fixed card heights).

## 6. Flutter Lead
- One public widget per file, `<= 150` lines per widget file, `<= 60` lines per `build()`.
- Keep `HomeBody` as pure layout composition (with `MediaPick` buttons/cards wired cleanly without calling repositories inside `HomeBody`).
- Extract small widgets under `lib/app/shell/widgets/` (or `lib/app/shell/`):
  - `home_header.dart` — headline + offline privacy badge
  - `home_action_card.dart` — reusable tactile card for Image / Video actions (takes icon, title, subtitle, tint, onPressed, semantics)
  - `home_batch_tile.dart` — compact secondary batch entry tile
  - `home_privacy_chip.dart` — quiet on-device offline indicator
- Add `lib/core/theme/motion_spec.dart` and wire into `lib/core/theme/app_theme.dart` & `theme_context.dart`.
- Update `lib/l10n/app_ar.arb` and `lib/l10n/app_en.arb`, then run `flutter gen-l10n`.
- Verify with `dart format`, `flutter analyze`, raw-color grep, `flutter test`, and hillclimb rounds.

## 7. Capture & Council
- Pending baseline capture (`task-47` running on `emulator-5554`, `light` + `dark`, `motion: gif`).
- Pending user motion preview selection (`docs/motion/home.html`).
