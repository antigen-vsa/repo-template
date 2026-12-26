# 🧩 Using this template

This repository is the starting point for **every new project**.

## Checklist after clicking "Use this template"

- [ ] Rename the repo to the product name.
- [ ] Replace `{{OWNER}}`, `{{REPO}}`, `{{APP_NAME}}` and every `{{...}}` placeholder:
  ```bash
  grep -rn "{{" . --exclude-dir=.git
  ```
- [ ] Rewrite `README.md` sections: About, What it does, Features, Permissions, Tech stack, Roadmap.
- [ ] Fill `docs/PERMISSIONS.md` with the real Android permissions.
- [ ] Fill `docs/PRIVACY.md`, `docs/ARCHITECTURE.md`, `docs/BUILD.md`.
- [ ] Set the repo description and topics on GitHub.
- [ ] Pick the right CI workflow: Flutter (`flutter-android`) or Kotlin WebView (`kotlin-webview`), and adjust the APK path.
- [ ] Remove the `docs/assets` placeholder screenshots (`docs/assets/.gitkeep`) once real screenshots exist.
- [ ] Update `LICENSE` year and holder if needed.
- [ ] Enable branch protection on `main` (require PR + status check `secret-scan` and `build`).
- [ ] Add topics: `android`, `kotlin`, `flutter`, plus product-specific tags.

## Placeholders used across the docs

| Placeholder | Meaning | Example |
| --- | --- | --- |
| `{{APP_NAME}}` | Product name | Estação Zero |
| `{{OWNER}}` | GitHub owner | `antigen-vsa` |
| `{{REPO}}` | Repository slug | `estacao-zero` |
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
│   └── assets/               # screenshots and diagrams
└── .github/
    ├── dependabot.yml        # weekly dependency updates
    ├── pull_request_template.md
    ├── ISSUE_TEMPLATE/
    │   ├── bug_report.yml
    │   ├── feature_request.yml
    │   └── config.yml
    └── workflows/
        └── ci.yml            # secret-scan + build/upload APK
```

## Golden rules

- **Never commit secrets, keystores, `.env` files or personal data.** Public repo = public forever.
- **No local heavy builds:** the phone edits text, Actions compiles.
- **Every permission must be justified** in `docs/PERMISSIONS.md`.
- **Emoji is allowed in docs, not in code.**
