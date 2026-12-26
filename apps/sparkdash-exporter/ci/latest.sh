#!/usr/bin/env bash
# Returns the latest upstream version for sparkdash-exporter.
# This is a custom container.
set -euo pipefail
VERSION="${1:-stable}"

case "${VERSION}" in
  stable)
    # For custom containers, we return a version that is only updated 
    # when the user manually updates the tag file or the metadata.
    # To prevent Renovate from causing constant rebuilds, 
    # we avoid using a tag file that Renovate automatically updates.
    if [ -f "$(dirname "$0")/version" ]; then
      cat "$(dirname "$0")/version"
    else
      echo "1.0.0"
    fi
    ;;
  *)
    echo "1.0.0"
    ;;
esac
