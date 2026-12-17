#!/usr/bin/env bash
# Stan programu (baza + zaszyfrowany token X) trzymany na osobnej galezi "promo-state".
# Uzycie: scripts/state.sh pull | push   (uruchamiane w GitHub Actions)
set -euo pipefail
BRANCH="${STATE_BRANCH:-promo-state}"
DIR="$(cd "$(dirname "$0")/.." && pwd)/data"

case "${1:-}" in
  pull)
    git worktree remove --force "$DIR" 2>/dev/null || rm -rf "$DIR"
    git worktree prune
    if git fetch --quiet --depth 1 origin "$BRANCH:refs/remotes/origin/$BRANCH" 2>/dev/null; then
      git worktree add --quiet -B "$BRANCH" "$DIR" "origin/$BRANCH"
    else
      echo "Brak galezi $BRANCH - tworze nowa."
      git worktree add --quiet --detach "$DIR" HEAD
      (cd "$DIR" && git checkout --quiet --orphan "$BRANCH" && git rm -rfq . && git clean -fdxq)
      printf '# Stan programu promo_x\nBaza i zaszyfrowany token. Nie edytuj recznie.\n' > "$DIR/README.md"
    fi
    ;;
  push)
    [ -d "$DIR" ] || { echo "Brak katalogu stanu"; exit 0; }
    cd "$DIR"
    git config user.name "promo-bot"
    git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
    git add -A
    if git diff --cached --quiet; then
      echo "Stan bez zmian."
    else
      git commit --quiet -m "stan: $(date -u +%Y-%m-%dT%H:%MZ)"
      git push --quiet origin "HEAD:$BRANCH"
      echo "Stan zapisany."
    fi
    ;;
  *) echo "uzycie: $0 pull|push"; exit 2 ;;
esac
