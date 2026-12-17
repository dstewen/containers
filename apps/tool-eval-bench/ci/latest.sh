#!/usr/bin/env bash
# Get the latest released version of tool-eval-bench from GitHub
channel="${1:-stable}"
version=$(curl -sfL "https://api.github.com/repos/SeraphimSerapis/tool-eval-bench/releases/latest" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tag_name','').lstrip('v') if 'tag_name' in d else '')" 2>/dev/null)
if [[ -z "$version" ]]; then
    echo "error: could not determine latest version" >&2
    exit 1
fi
printf "%s" "${version}"
