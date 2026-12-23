#!/usr/bin/env bash
# Usage: ./sync-release.sh v7.10.0
set -euo pipefail
tag="$1"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Unexpected tag: $tag"; exit 1; }
cfg=zwave-js-ui/config.yaml
own() { sed -n "s/^$1: //p" "$cfg"; }
name=$(own name); slug=$(own slug); title=$(own panel_title)
[[ -n "$name" && -n "$slug" && -n "$title" ]] || { echo "Missing identity in $cfg"; exit 1; }
git fetch --depth 1 https://github.com/hassio-addons/app-zwave-js-ui.git "refs/tags/$tag"
git rm -rq zwave-js-ui
git checkout FETCH_HEAD -- zwave-js-ui
sed -i.bak -e "s/^name: .*/name: $name/" -e "s/^slug: .*/slug: $slug/" \
  -e "s/^panel_title: .*/panel_title: $title/" -e "s/^version: .*/version: ${tag#v}/" "$cfg"
rm "$cfg.bak"
grep -qx "slug: $slug" "$cfg" && grep -qx "version: ${tag#v}" "$cfg"
