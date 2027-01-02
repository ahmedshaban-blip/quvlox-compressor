# Splash Screen Design Spec (`lib/features/splash/presentation/screens/splash_screen.dart`)

> Full pipeline (Gate 0: no Flutter `SplashScreen` exists yet; only static `flutter_native_splash.yaml`).
> Mode: `medium` / `bold` (user picks per card on the motion preview page; `bold` recommended by `policy.md` for splash).
> Responsive: `LayoutBuilder` + `MediaQuery.textScaler` (zero new dependencies).
> Tokens: `lib/core/theme/` (`AppColors`, `AppTypography`, `AppSpacing`, `AppRadii`, `MotionSpec`).
> Native handoff: `flutter_native_splash.yaml` aligned with Quvlox light (`#F8FAFC`) / dark (`#081217`) background and `assets/icon/splash_mark.png`.

## 1. Design Lead
- **Concept (one line):** A calm, precision-engineered studio opening where Quvlox's outer frame compresses around its core — visually stating "smaller file, intact quality" before the user reads a single word.
- **Signature element:** The **Concentric Compression Mark** derived directly from `assets/icon/splash_mark.png` (an outer rounded squircle framing a smaller inner rounded squircle), paired with the `Quvlox Compressor` wordmark and a quiet single-line on-device promise (`يعمل بالكامل على جهازك` / `Runs entirely on device`).
- **Anti-AI-slop check:**
  - Zero purple gradients, zero cream+terracotta, zero neon-on-black.
  - Zero decorative glassmorphism, zero spinner, zero pulsing ring clutter.
  - Zero generic logo-swap test failure: the outer-to-inner concentric squircle belongs specifically to a media **compressor** and matches the existing launcher icon.
  - Respects both Light (`#F8FAFC` / `#0F4C5C`) and Dark (`#081217` / `#16A37F`) Quvlox tokens seamlessly.

## 2. UX / IA
- **Single job:** Bridge cold start seamlessly from the OS native splash into `AppShellScreen` while confirming app identity and offline privacy — then get out of the user's way fast.
- **Steps:**
  1. Native OS splash shows centered mark on matching Quvlox background (light or dark).
  2. Flutter `SplashScreen` mounts in the exact same mark position (zero flash, zero jump).
  3. Signature mark + wordmark + quiet privacy line play the user-selected motion once.
  4. User may **tap anywhere after 400 ms** to skip straight to Home.
  5. Automatically transitions to `AppShellScreen` via `pushReplacementNamed` (so system back never returns to Splash).
- **Hierarchy (top → bottom, vertically centered):**
  1. **Signature Mark** (concentric outer squircle + inner core, `96–112 dp` responsive container).
  2. **Wordmark** (`Quvlox` in `SpaceGrotesk` SemiBold + `Compressor` in lighter/muted secondary role).
  3. **Quiet promise line** (localized `homePrivacyNote` / `splashTagline` in `AppTypography.label`).
- **What is NOT on this screen:**
  - No fake progress percentage bar or spinner (app initializes locally in milliseconds).
  - No marketing carousel, no "Get Started" button, no version clutter in the center, no network calls.

## 3. UI
- **Palette (from `AppColors` only — zero raw colors in `presentation/`):**
  - Scaffold background: `context.colors.background` (`#F8FAFC` light / `#081217` dark).
  - Outer squircle stroke & wordmark accent: `context.colors.primary` (`#0F4C5C` light / `#16A37F` dark).
  - Inner squircle core: `context.colors.primary` (subtle compression highlight with `context.colors.accent` only as a tiny optional focal dot if chosen, otherwise pure monochrome brand mark for restraint).
  - Wordmark primary: `context.colors.textPrimary`.
  - Tagline / footer note: `context.colors.textSecondary`.
- **Spacing (`AppSpacing.*`):**
  - Mark → Wordmark: `AppSpacing.lg` (24 dp).
  - Wordmark → Tagline: `AppSpacing.xs` (8 dp).
  - Outer horizontal safe padding: `AppSpacing.xl` (32 dp).
  - Footer privacy pill bottom inset: `AppSpacing.xxl` (48 dp) above safe area.
- **Radii (`AppRadii.*`):**
  - Container/mark geometry derived cleanly via `CustomPainter` with rounded squircle proportions matching `splash_mark.png`.
  - Subtle bottom status chip (if included): `AppRadii.large` (14 dp).
- **Typography (`AppTypography.*`):**
  - Wordmark: `AppTypography.display` (`SpaceGrotesk`, 32 px, w600, tracking -0.4, Arabic fallback `IBMPlexSansArabic`).
  - Tagline: `AppTypography.label` (`PlusJakartaSans` / `IBMPlexSansArabic`, 13 px, w500).
- **ASCII Wireframe (412 × 915, thumb-safe & balanced):**
  ```
  +--------------------------------------+
  |                                      |
  |                                      |
  |                                      |
  |              .--------.              |
  |             /  .----.  \             |
  |            |  |      |  |            |  <- Concentric Compression Mark
  |             \  '----'  /             |     (matches splash_mark.png)
  |              '--------'              |
  |                                      |
  |          Quvlox Compressor           |  <- AppTypography.display
  |     حجم أصغر. نفس الجودة.             |  <- AppTypography.label (muted)
  |                                      |
  |                                      |
  |                                      |
  |         [ يعمل بدون إنترنت ]         |  <- Quiet bottom trust pill
  |                                      |
  +--------------------------------------+
  ```

## 4. Motion (`flutter-motion-design` — preview generated BEFORE Dart)
- Inventory resolved via `scripts/pick.py` (`bold`, cost profile `AABBB`, 0 external packages).
- Spec: [docs/motion/splash.json](file:///d:/Flutter/Quvlox-Compressor/quvlox-compressor/docs/motion/splash.json)
- Interactive HTML preview: [docs/motion/splash.html](file:///d:/Flutter/Quvlox-Compressor/quvlox-compressor/docs/motion/splash.html)
- Proposals (each with its own `Calm | Medium | Bold` pace & Reduced Motion toggle on the HTML page):
  1. `logo.path-draw` — Draws the outer & inner squircle strokes smoothly via `PathMetric` (`600 / 800 / 1600 ms`, `linear`, `reduced: fade`).
  2. `logo.scale-settle` (alternative) — Soft scale-and-compress settle on the concentric mark (`reduced: fade`).
  3. `wordmark.glyph-stagger` — Wordmark rises softly as **whole words** in Arabic (`0 / 20 / 40 ms` stagger, `Curves.easeOutCubic`, `reduced: fade`). Never splits Arabic glyphs.
  4. `splash.min-display` — Holds cleanly with tap-to-skip after `400 ms` (`600 / 800 / 1600 ms`, `reduced: instant`).
  5. `splash.exit` — Smooth handoff exit (`0 / 380 / 760 ms`, `Curves.easeInOutCubic`, `reduced: fade`) into `AppShellScreen`.
- **Gate:** No motion Dart is written until the user watches `docs/motion/splash.html` and selects the preferred cards and pace.

## 5. Accessibility
- **Contrast:** Primary text `#0F172A` on `#F8FAFC` (17.4:1 light) and `#F1F5F9` on `#081217` (16.9:1 dark); Secondary `#475569` on `#F8FAFC` (7.5:1 light) and `#94A3B8` on `#081217` (6.3:1 dark) — all exceed WCAG AA (4.5:1).
- **Touch target:** Entire splash surface is tappable to skip after `400 ms` with `Semantics(label: appTitle, hint: skipHint)`.
- **Text scaling:** Uses `Flexible` / `SingleChildScrollView` + `MediaQuery.textScaler` so `200%` font scale never causes `RenderFlex` overflow.
- **RTL:** Arabic & English both first class; `EdgeInsetsDirectional` and whole-word wordmark animation only.
- **Reduced motion:** Every controller passes through `MotionSpec.gate(context, ...)` (`MediaQuery.maybeOf(context)?.disableAnimations`).

## 6. Flutter Lead
- **Feature layout (clean, minimal, 1 public widget per file, `<= 150` lines each):**
  - `lib/features/splash/presentation/screens/splash_screen.dart` — route composition, timer/controller lifecycle, `pushReplacementNamed(AppRoutes.home)`, tap-to-skip after `400 ms`.
  - `lib/features/splash/presentation/widgets/splash_body.dart` — pure layout composition (StatelessWidget).
  - `lib/features/splash/presentation/widgets/splash_mark.dart` — concentric compression squircle mark (matches `splash_mark.png`, driven by optional animation progress).
  - `lib/features/splash/presentation/widgets/splash_wordmark.dart` — brand title + quiet tagline.
  - `lib/features/splash/presentation/widgets/splash_trust_pill.dart` — bottom offline badge reusing `homeOfflineBadge` localization string.
- **Theme updates:**
  - Extend `MotionSpec` (in `lib/core/theme/motion_spec.dart`) with splash-specific duration/curve tokens selected by the user.
- **Routing updates:**
  - `lib/app/routes.dart`: add `AppRoutes.splash = '/splash'` (or set `initialRoute: AppRoutes.splash`, keep `AppRoutes.home = '/'` pointing to `AppShellScreen`).
- **Native splash sync:**
  - `flutter_native_splash.yaml`: update `color: "#F8FAFC"`, `color_dark: "#081217"`, and point to `assets/icon/splash_mark.png` (dark: `splash_mark_dark.png`).
- **Tests:**
  - `test/features/splash/splash_screen_test.dart`: verifies initial render (light/dark, AR/EN), tap-to-skip after 400 ms, auto-navigation to Home, reduced-motion instant path, and 200% text scale overflow safety.
