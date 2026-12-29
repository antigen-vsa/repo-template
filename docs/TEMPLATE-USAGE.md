# 🧩 Using this template

This repository is the starting point for **every new project**.

## Fast path (recommended)

From a clone of this template repo, run the helper script:

```bash
scripts/new-project.sh my-app \
  --title "My App" \
  --tagline "Offline-first thing that does X" \
  --desc "My App helps you do X without Y." \
  --type flutter   # flutter | kotlin | godot
```

It creates the public repo from the template, replaces the project-level placeholders, sets description/topics, commits, pushes and hardens the repository.

## Checklist after clicking "Use this template"

- [ ] Rename the repo to the product name.
- [ ] Replace `{{OWNER}}`, `{{REPO}}`, `{{APP_NAME}}` and every `{{...}}` placeholder:
  ```bash
  grep -rn "{{" . --exclude-dir=.git
  ```
- [ ] Rewrite `README.md` sections: About, What it does, Features, Permissions, Tech stack, Roadmap.
- [ ] Fill `docs/PERMISSIONS.md` with the real Android permissions.
- [ ] Fill `docs/PRIVACY.md`, `docs/ARCHITECTURE.md`, `docs/BUILD.md`, `docs/PERFORMANCE.md`.
- [ ] Pick the stack by workload (never by APK size): utility/app = Flutter; 2D game = Flutter+Flame; heavy 2D/3D = Godot 4; WebView only to wrap an existing site.
- [ ] Run the release APK on a real device, record fps/p95/slow frames in `docs/PERFORMANCE.md`, and confirm `emulator-smoke` is green before tagging a release.
- [ ] Set the repo description and topics on GitHub.
- [ ] CI auto-detects the project type (`pubspec.yaml` → Flutter, `project.godot` → Godot, `settings.gradle(.kts)` → Kotlin/WebView); adjust the APK path in `.github/workflows/ci.yml` if your module layout differs.
- [ ] Copy the minimal starter for your stack from `antigen-vsa/repo-template`: `templates/flutter-scaffold/app/` (Flutter + perf harness) or `templates/godot-scaffold/` (`project.godot`, `main.tscn`, `main.gd`, `export_presets.cfg` with an Android preset — rename `package/unique_name`).
- [ ] Remove the `docs/assets` placeholder screenshots (`docs/assets/.gitkeep`) once real screenshots exist.
- [ ] Update `LICENSE` year and holder if needed.
- [ ] Enable branch protection on `main` (require PR + status check `secret-scan` and `build`).
- [ ] Add topics: `android`, `kotlin`, `flutter`, plus product-specific tags.

## Placeholders used across the docs

| Placeholder | Meaning | Example |
| --- | --- | --- |
| `{{APP_NAME}}` | Product name | Example App |
| `{{OWNER}}` | GitHub owner | `antigen-vsa` |
| `{{REPO}}` | Repository slug | `example-app` |
| `{{ONE_LINE_TAGLINE}}` | Short pitch | Offline-first habit tracker |
| `{{DESCRIPTION}}` | Full paragraph | What the app is and who it is for |
| `{{DATE}}` | Current date | 2026-12-25 |

## Folder map

```text
.
├── README.md                 # product front page
├── CHANGELOG.md              # Keep a Changelog format
├── CONTRIBUTING.md           # how to help
├── CODE_OF_CONDUCT.md        # community rules
├── SECURITY.md               # vulnerability reporting
├── LICENSE                   # MIT
├── .gitignore                # strong ignore list
├── docs/
│   ├── PERMISSIONS.md        # permission table + justification
│   ├── PRIVACY.md            # privacy policy
│   ├── ARCHITECTURE.md       # modules and layers
│   ├── BUILD.md              # remote build and release flow
│   ├── PERFORMANCE.md        # stack matrix, fps budget, measurement protocol
│   └── assets/               # screenshots and diagrams
└── .github/
    ├── dependabot.yml        # weekly dependency updates
    ├── pull_request_template.md
    ├── ISSUE_TEMPLATE/
    │   ├── bug_report.yml
    │   ├── feature_request.yml
    │   └── config.yml
    └── workflows/
        └── ci.yml            # secret-scan + auto-detect + APK + web preview + optional signing + emulator-smoke
scripts/
└── new-project.sh            # helper to start a new repo from this template
```

## Golden rules

- **Never commit secrets, keystores, `.env` files or personal data.** Public repo = public forever.
- **No local heavy builds:** the phone edits text, Actions compiles.
- **Every permission must be justified** in `docs/PERMISSIONS.md`.
- **Emoji is allowed in docs, not in code.**
