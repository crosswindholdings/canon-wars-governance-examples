#!/usr/bin/env bash
# integrity.sh (fleet wave 3, 2026-11-29). Fails the PR when CI stops matching the code.
# Run with bash. ubuntu-24.04 `sh` is dash and rejects `set -o pipefail`.
#  1. ci-profile.txt equals scripts/ci/detect-profile.sh output
#  2. README.md carries a "Languages: " line
#  3. every remote `uses:` in workflows is pinned to a 40-hex commit SHA
#  4. every ci-profile-exclude.txt line carries a "# reason"
# Factory checks kept with those four (do not weaken):
#  5. every detected python/ts profile has its Dependabot ecosystem
#  6. skip-marker ban per detected profile, outside the gate files
#  7. PR size note (reported, not failed)
set -euo pipefail
fail=0
want=$(sh scripts/ci/detect-profile.sh)
have=$(sed -e 's/[[:space:]]*#.*$//' -e '/^[[:space:]]*$/d' ci-profile.txt | sort -u)
flat(){ printf '%s' "$1" | tr '\n' ' '; }
if [ "$want" = "$have" ]; then echo "PASS ci-profile.txt = detect-profile: $(flat "$have")"
else echo "FAIL ci-profile.txt has [$(flat "$have")] but detect-profile.sh says [$(flat "$want")]"; fail=1; fi
if grep -qE '^Languages: ' README.md 2>/dev/null; then echo "PASS README.md Languages line"
else echo "FAIL README.md has no line starting 'Languages: '"; fail=1; fi
DIRS=${INTEGRITY_WORKFLOW_DIRS:-.github/workflows}
# shellcheck disable=SC2086
unpinned=$(grep -rnE '^[[:space:]]*-?[[:space:]]*uses:[[:space:]]*[^[:space:]]+@' $DIRS 2>/dev/null \
  | grep -vE 'uses:[[:space:]]*["'"'"']?(\./|docker://)' \
  | while IFS= read -r line; do
      # A 40-hex SHA that appears only in a trailing comment does not pin the action.
      code=${line%%#*}
      printf '%s\n' "$code" | grep -qE '@[0-9a-f]{40}(["'"'"'[:space:]]|$)' || printf '%s\n' "$line"
    done || true)
if [ -z "$unpinned" ]; then echo "PASS every action is SHA-pinned"
else printf 'FAIL unpinned action refs:\n%s\n' "$unpinned"; fail=1; fi
if [ -f ci-profile-exclude.txt ]; then
  bad=$(grep -vE '^[[:space:]]*(#|$)' ci-profile-exclude.txt | grep -vE '#[[:space:]]*[^[:space:]]' || true)
  if [ -z "$bad" ]; then echo "PASS ci-profile-exclude.txt lines all carry a reason"
  else printf 'FAIL ci-profile-exclude.txt lines without a # reason:\n%s\n' "$bad"; fail=1; fi
fi
prof=$want
has(){ printf '%s\n' "$prof" | grep -qx "$1"; }
eco(){ grep -Eq "package-ecosystem:[[:space:]]*\"?($1)\"?[[:space:]]*$" .github/dependabot.yml; }
if has python && ! eco 'pip|uv'; then echo "FAIL python profile but no pip/uv entry in .github/dependabot.yml"; fail=1; fi
if { has ts || has js; } && ! eco 'npm'; then echo "FAIL ts/js profile but no npm entry in .github/dependabot.yml"; fail=1; fi
ban(){ # ban NAME REGEX
  if git grep -n -E "$2" -- . ':!scripts/ci/' ':!.github/' ':!governance/' ':!*.md'; then
    echo "FAIL $1 skip marker or blanket ignore found (lines above)"; fail=1
  fi
}
if has python; then ban python '@pytest\.mark\.skip|pytest\.skip\(|@unittest\.skip|# type: ignore|# noqa$'; fi
if has ts; then ban ts '\.only\(|\.skip\(|@ts-ignore|@ts-nocheck|eslint-disable'; fi
if [ -n "${BASE_SHA:-}" ] && git cat-file -e "${BASE_SHA}^{commit}" 2>/dev/null; then
  lines=$(git diff --numstat "$BASE_SHA"...HEAD -- . ':!*.lock' ':!package-lock.json' | awk '{a+=$1; d+=$2} END {print a+d+0}')
  if [ "$lines" -gt 800 ]; then
    echo "::warning title=PR size::$lines changed lines (outside lockfiles) is over the 800-line review note; not a failure"
  else
    echo "::notice title=PR size::$lines changed lines (outside lockfiles)"
  fi
else
  echo "PR size: no base commit for this event; not measured"
fi
[ "$fail" = 0 ] && echo "integrity: PASS"
exit "$fail"
