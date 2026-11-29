#!/bin/sh
# detect-profile.sh v2 (fleet wave 3, 2026-11-29). Prints one CI profile per line, sorted.
# ci-profile.txt must equal this output (checked by scripts/ci/integrity.sh).
# Optional ci-profile-exclude.txt: one path prefix per line, each with a "# reason".
set -eu
tmp=${RUNNER_TEMP:-/tmp}/detect-profile.$$
git ls-files > "$tmp.all"
if [ -f ci-profile-exclude.txt ]; then
  sed -e 's/[[:space:]]*#.*$//' -e '/^[[:space:]]*$/d' -e 's/^/^/' ci-profile-exclude.txt > "$tmp.ex"
  if [ -s "$tmp.ex" ]; then grep -v -f "$tmp.ex" "$tmp.all" > "$tmp.ls" || true; else cp "$tmp.all" "$tmp.ls"; fi
else cp "$tmp.all" "$tmp.ls"; fi
has(){ grep -qE "$1" "$tmp.ls"; }
p=""
has '(^|/)Cargo\.toml$' && p="$p rust"
has '(^|/)(pyproject\.toml|uv\.lock|setup\.py|requirements[^/]*\.txt)$|\.pyi?$' && p="$p python"
has '(^|/)package\.json$|\.(ts|tsx|mts|astro)$' && p="$p ts"
case " $p " in *" ts "*) ;; *) has '\.(js|mjs|cjs)$' && p="$p js" ;; esac
has '(^|/)go\.mod$' && p="$p go"
has '(^|/)Package\.swift$' && p="$p swift"
has '\.(sh|bash)$' && p="$p shell"
has '\.(ps1|psm1|psd1)$' && p="$p powershell"
has '\.(kt|kts|java|scala|groovy|c|h|cc|cpp|cxx|hpp|cs|fs|vb|rb|php|pl|pm|lua|r|dart|nix|tex|ex|exs|erl|hs|ml|clj|zig|m|mm)$' && p="$p generic"
[ -n "$p" ] || p="docs"
rm -f "$tmp.all" "$tmp.ls" "$tmp.ex"
# shellcheck disable=SC2086  # word-splitting $p into one profile per line is intended
printf '%s\n' $p | sort -u
