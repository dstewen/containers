#!/usr/bin/env bash
# Get the latest released version of tool-eval-bench from GitHub
channel="${1:-stable}"
version=$(curl -sX GET "https://api.github.com/repos/SeraphimSerapis/tool-eval-bench/releases/latest" | python3 -c "import sys,json; print(json.load(sys.stdin).get('tag_name','').lstrip('v'))")
printf "%s" "${version}"
