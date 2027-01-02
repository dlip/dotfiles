#!/usr/bin/env bash
set -euo pipefail
cd "${PRJ_ROOT:-$(git rev-parse --show-toplevel)}"
check=false
if [[ ${1:-} == --check ]]; then
  check=true
  shift
fi

# Only tracked regular files. Never pass a directory or a symlink to a formatter.
if (($# == 0)); then
  set -- flake.nix nix bin
fi
nixfiles=() shellfiles=() pythonfiles=()
while IFS= read -r -d '' file; do
  [[ -f $file && ! -L $file ]] || continue
  case "$file" in
  flake.nix | nix/*.nix) nixfiles+=("$file") ;;
  nix/*.py) pythonfiles+=("$file") ;;
  bin/* | nix/*.sh)
    IFS= read -r first <"$file" || true
    case "$first" in
    '#!/usr/bin/env bash' | '#!/usr/bin/env sh') shellfiles+=("$file") ;;
    '#!/usr/bin/env python'*) pythonfiles+=("$file") ;;
    esac
    ;;
  esac
done < <(git ls-files -z -- "$@")

status=0
if ((${#nixfiles[@]})); then
  if $check; then
    nixfmt --check "${nixfiles[@]}" || status=1
    deadnix --fail "${nixfiles[@]}" || status=1
    for file in "${nixfiles[@]}"; do
      statix check "$file" || status=1
    done
  else
    nixfmt "${nixfiles[@]}"
  fi
fi
if ((${#shellfiles[@]})); then
  if $check; then
    shfmt -i 2 -d "${shellfiles[@]}" || status=1
    shellcheck "${shellfiles[@]}" || status=1
  else
    shfmt -i 2 -w "${shellfiles[@]}"
  fi
fi
if ((${#pythonfiles[@]})); then
  if $check; then
    ruff format --no-cache --check "${pythonfiles[@]}" || status=1
    ruff check --no-cache "${pythonfiles[@]}" || status=1
  else
    ruff format --no-cache "${pythonfiles[@]}"
  fi
fi
exit "$status"
