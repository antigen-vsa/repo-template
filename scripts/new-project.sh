#!/usr/bin/env bash
# Create a new project repo from antigen-vsa/repo-template, already filled with
# the project name, owner, tagline and description.
#
# Usage:
#   scripts/new-project.sh <repo-name> [--title "Display Name"] [--tagline "..."]
#                          [--desc "What it is"] [--type flutter|kotlin|godot]
#                          [--owner USER] [--dir PATH] [--no-harden]
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: new-project.sh <repo-name> [options]

  --title "Name"        Display name (default: Title Case of repo name)
  --tagline "..."       One-line pitch for the README
  --desc "..."          Repository description / About paragraph
  --type TYPE           flutter (default) | godot | kotlin (kotlin ONLY to wrap an existing web app)
  --owner USER          GitHub owner (default: current gh user)
  --dir PATH            Local clone directory (default: ./<repo-name>)
  --no-harden           Skip harden-repo.sh
EOF
}

TEMPLATE_REPO="repo-template"
OWNER=""
NAME=""
TITLE=""
TAGLINE=""
DESC=""
TYPE=""
DIR=""
HARDEN=1

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0;;
    --title) TITLE="${2:?missing value}"; shift 2;;
    --tagline) TAGLINE="${2:?missing value}"; shift 2;;
    --desc) DESC="${2:?missing value}"; shift 2;;
    --type) TYPE="${2:?missing value}"; shift 2;;
    --owner) OWNER="${2:?missing value}"; shift 2;;
    --dir) DIR="${2:?missing value}"; shift 2;;
    --no-harden) HARDEN=0; shift;;
    --*) echo "Unknown option: $1" >&2; usage; exit 1;;
    *) NAME="$1"; shift;;
  esac
done

[ -n "$NAME" ] || { usage; exit 1; }
printf '%s' "$NAME" | grep -Eq '^[a-z0-9][a-z0-9-]*$' || { echo "Invalid repo name (use lowercase letters, digits, dashes): $NAME" >&2; exit 1; }
case "$TYPE" in ""|flutter|kotlin|godot) ;; *) echo "--type must be flutter, godot or kotlin (kotlin only for wrapping an existing web app)" >&2; exit 1;; esac
[ -n "$TYPE" ] || TYPE="flutter"

command -v gh >/dev/null || { echo "gh CLI is required" >&2; exit 1; }
command -v git >/dev/null || { echo "git is required" >&2; exit 1; }
command -v python3 >/dev/null || { echo "python3 is required" >&2; exit 1; }

[ -n "$OWNER" ] || OWNER=$(gh api user --jq .login)
[ -n "$DIR" ] || DIR="./$NAME"
[ -e "$DIR" ] && { echo "Directory already exists: $DIR" >&2; exit 1; }
[ -n "$TITLE" ] || TITLE=$(printf '%s' "$NAME" | tr '-' ' ' | awk '{for (i=1; i<=NF; i++) $i=toupper(substr($i,1,1)) substr($i,2)} 1')
[ -n "$TAGLINE" ] || TAGLINE="TODO: one-line tagline"
[ -n "$DESC" ] || DESC="TODO: describe what $TITLE is and who it is for"
TODAY=$(date +%F)

echo "==> Creating $OWNER/$NAME from $OWNER/$TEMPLATE_REPO"
gh repo create "$OWNER/$NAME" --public --template "$OWNER/$TEMPLATE_REPO" >/dev/null
git clone -q "https://github.com/$OWNER/$NAME.git" "$DIR"
cd "$DIR"

# GitHub may take a few seconds to populate a new repo created from a template.
tries=0
while [ ! -f README.md ] && [ "$tries" -lt 60 ]; do
  tries=$((tries + 1))
  sleep 2
  git fetch -q origin 2>/dev/null || true
  git reset -q --hard origin/main 2>/dev/null || true
done
[ -f README.md ] || { echo "Template files never appeared in $OWNER/$NAME (empty repo)." >&2; exit 1; }

echo "==> Filling placeholders"
OWNER="$OWNER" REPO="$NAME" APP_NAME="$TITLE" TAGLINE="$TAGLINE" DESC="$DESC" TODAY="$TODAY" TYPE="$TYPE" python3 - <<'PY'
import os, pathlib

m = {
    "OWNER": os.environ["OWNER"],
    "REPO": os.environ["REPO"],
    "APP_NAME": os.environ["APP_NAME"],
    "ONE_LINE_TAGLINE": os.environ["TAGLINE"],
    "DESCRIPTION": os.environ["DESC"],
    "DATE": os.environ["TODAY"],
}
badge_drop = {
    "flutter": ("badge/Kotlin-",),
    "kotlin": ("badge/Flutter-",),
    "godot": ("badge/Kotlin-", "badge/Flutter-"),
}.get(os.environ["TYPE"], ())

changed = 0
for p in sorted(pathlib.Path(".").rglob("*")):
    if not p.is_file() or ".git" in p.parts:
        continue
    try:
        s = p.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        continue
    o = s
    for k, v in m.items():
        s = s.replace("{{" + k + "}}", v)
    if p.name == "README.md" and badge_drop:
        lines = [ln for ln in s.splitlines(keepends=True) if not any(b in ln for b in badge_drop)]
        s = "".join(lines)
        if os.environ["TYPE"] == "godot":
            s = s.replace(
                "![License]",
                "![Godot](https://img.shields.io/badge/Godot-478CBF?logo=godotengine&logoColor=white)\n![License]",
                1,
            )
    if s != o:
        p.write_text(s, encoding="utf-8")
        changed += 1
print(f"  updated {changed} files")
PY

rm -f docs/TEMPLATE-USAGE.md scripts/new-project.sh
rmdir scripts 2>/dev/null || true

git add -A
git commit -q -m "chore: scaffold project from $TEMPLATE_REPO"
git push -q

echo "==> Setting description and topics"
gh repo edit "$OWNER/$NAME" --description "$DESC" >/dev/null
TOPICS="android"
case "$TYPE" in
  flutter) TOPICS="$TOPICS,flutter";;
  kotlin) TOPICS="$TOPICS,kotlin";;
  godot) TOPICS="$TOPICS,godot,game";;
esac
gh repo edit "$OWNER/$NAME" --add-topic "$TOPICS" >/dev/null 2>&1 || true

HARDEN_SCRIPT="/root/.config/opencode/scripts/harden-repo.sh"
if [ "$HARDEN" = 1 ] && [ -x "$HARDEN_SCRIPT" ]; then
  echo "==> Hardening repository"
  "$HARDEN_SCRIPT" "$OWNER/$NAME" || echo "warn: harden-repo.sh failed, run it manually later" >&2
fi

LEFT=$(grep -rn "{{" --exclude-dir=.git . | grep -v '\${{' | wc -l | tr -d ' ')
echo
echo "Done: https://github.com/$OWNER/$NAME"
echo "Local clone: $(pwd)"
echo "Remaining placeholders: $LEFT"
if [ "$LEFT" != "0" ]; then
  echo "  Fill the remaining {{...}} (features, permissions, architecture) and push."
fi
