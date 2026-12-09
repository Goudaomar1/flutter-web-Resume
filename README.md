# Flutter CV · Omar Gouda

> **Interactive CV of Omar Gouda, Flutter Developer — Made with AI - built with Flutter for the web: Material 3, dark mode, ⌘K palette, deep links, PDF résumé export**

A polished, responsive portfolio résumé for recruiters and hiring teams. It combines a sharp Flutter web presentation with real case studies, production experience, skills, education and a generated two-page PDF résumé — all from one maintainable source of truth.

**Choose a version**

- **[Flutter web CV](https://goudaomar1.github.io/flutter-web-Resume/)** — interactive app: responsive layouts, themes, command palette, deep links and PDF export
- **[Mobile-style HTML CV](https://goudaomar1.github.io/HTML-mobile-style-Resume/)** — streamlined mobile-friendly résumé

**Repository:** `https://github.com/Goudaomar1/flutter-web-Resume`

| | |
|---|---|
| <img src="docs/screenshot-mobile.png" alt="Home tab on a phone" width="220"> | <img src="docs/screenshot-work.png" alt="Work tab" width="220"> |
| <img src="docs/screenshot-desktop.png" alt="Desktop layout with navigation rail" width="460"> | <img src="docs/screenshot-palette.png" alt="Ctrl/⌘+K command palette" width="220"> |

## Why it stands out

- **Recruiter-ready content:** profile, production experience, shipped apps, skills, education, certifications and direct project evidence.
- **Real case studies:** Elme, Aura, Salaty and Omar Market — problem, approach, ownership, stack, headline metrics and **Google Play / GitHub** links.
- **Material 3 experience:** responsive phone navigation, wide-screen navigation rail, polished transitions, *Hire me* action and scroll-aware controls.
- **Dark mode and personalization:** light / dark / follow system; eight theme colours; preferences saved locally.
- **Fast command access:** **Ctrl/⌘ + K palette** for sections, projects, PDF export, contact links and theme actions.
- **Shareable deep links:** `#work`, `#skills`, `#about`, `#experience`, `#elme`, `#salaty`…; browser back/forward and shared URLs work.
- **PDF résumé:** generated on demand in the browser as a clean **two-page A4** document; no static file to break, no backend.
- **Made with AI, engineered for quality:** automated coverage, static analysis, release builds and GitHub Pages deployment.

## What is included

- **Home · Work · Skills · Contact** tabs
- **About · Experience · Education** pages
- **Save as PDF** from several pages and from the command palette
- **Saved preferences** via `localStorage`; external links open in new tabs
- **Sandboxed-preview fallbacks** for blocked popups, downloads, `mailto:` and `tel:`
- **Reusable Flutter architecture** with a separated platform layer and a single content source

## Run it locally

```bash
git clone https://github.com/Goudaomar1/flutter-web-Resume.git
cd flutter-web-Resume
flutter pub get
flutter run -d chrome
```

**Faster web startup:**

```bash
flutter run -d chrome --release
```

Open the printed URL. Deep links work locally, for example `http://localhost:<port>/#salaty`.

### Requirements

- Flutter **3.50** (≥ 3.47; project uses `package:material_ui`)
- GitHub Action and local verification target **Flutter 3.50.2**
- Chrome for web development

### Checks

```bash
flutter analyze
flutter test
flutter build web --release
```

The test suite renders routes, verifies navigation/interactions, checks command palette/theme/PDF behavior and generates `build/cv_export_test.pdf`. Additional tests cover layout, rendering components, routing, state and platform behavior.

## Publish to GitHub Pages

The included workflow **Build & deploy to GitHub Pages** runs analysis, tests, web build and deployment on every push to `main`, plus manual dispatches.

1. Create a GitHub repository named **`flutter-web-Resume`**.
2. Push this repository's `main` branch.
3. In GitHub: **Settings → Pages → Build and deployment → Source = GitHub Actions**.
4. After deployment, open **https://goudaomar1.github.io/flutter-web-Resume/**.

```bash
flutter build web --release --base-href /flutter-web-Resume/
```

`--base-href` must match the GitHub repository name (`/<repo-name>/`); GitHub Actions supplies it for deployment. Output is written to `build/web/`. **Do not commit `build/`.**

**Suggested GitHub repository description:**

```text
Interactive CV of Omar Gouda, Flutter Developer — Made with AI - built with Flutter for the web: Material 3, dark mode, ⌘K palette, deep links, PDF résumé export
```

**Suggested topics:** `flutter`, `flutter-web`, `material3`, `portfolio`, `cv`, `resume`, `pdf`, `dart`, `github-pages`, `ai`

## Edit the content

Everything shown in the app — profile, skills, experience, projects, education, links, metrics and PDF content — lives in **`lib/cv_data.dart`**. Edit that one file, commit, push; no separate CMS or backend is required.

| File | Purpose |
|---|---|
| `lib/cv_data.dart` | All content: name, profile, skills, experience, projects, education, links |
| `lib/pdf/cv_pdf.dart` | Builds the two-page A4 PDF (`pdf` package, Roboto embedded) |
| `lib/state/app_state.dart` | Routing, theme mode, seed colour, palette trigger |
| `lib/ui/shell.dart` | Scaffold: bottom bar / navigation rail, FAB, pushed-page app bar |
| `lib/ui/*_page.dart` | Home, Work, Skills, Contact, About, Experience, Education, case studies |
| `lib/ui/command_palette.dart` | Ctrl/⌘+K palette |
| `lib/platform/` | Browser access: links, downloads, clipboard, storage, palette shortcut |
| `web/index.html` | Title/meta tags, loading indicator, `<base href>` placeholder |
| `web/flutter_bootstrap.js` | Flutter web startup; local CanvasKit configuration |
| `test/` | Unit, widget, navigation, rendering, interaction and PDF tests |

## Notes

- Browser restrictions in sandboxed previews are detected; copyable-link fallbacks are shown where needed.
- **Roboto** is bundled under the Apache 2.0 licence (`assets/fonts/LICENSE-Roboto.txt`) and registered for both Flutter web rendering and PDF output.
- **Material icons** are included; Flutter CanvasKit renderer assets are served from the app’s own `canvaskit/` output.
- Content claims are sourced from `lib/cv_data.dart`; verify external project and store links before publishing.
