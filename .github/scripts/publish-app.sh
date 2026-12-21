#!/usr/bin/env bash
# Publishes one version of a marsderp app on the host repo's GitHub Releases
# (marsderp/packages) and points every channel at it. Run by action.yml (uses: marsderp/packages@main);
# see marsderp/nidi CLAUDE.md (private).
#
#   <app>-v<version>   release with the packages (permanent URLs)
#   <app>-latest       release with only latest.json (the in-app update feed)
#   bucket/<app>.json  Scoop manifest in the bucket repo (SCOOP_FILE set)
#   Casks/<app>.rb     Homebrew cask in the tap  (CASK_FILE set)
#   gh-pages <app>/    static files on the host's Pages (PAGES_DIR set)
#
# Order: packages, then manifests and Pages, then the feed last, so nothing
# ever points at a file that is not there yet.
#
# latest.json may give a platform "url" as a bare file name; it is rewritten
# to the package's release URL here.
#
# Needs: APP, VERSION, DIST (dir with the files), GH_TOKEN (Contents: read
# and write on the host, bucket and tap repos). Optional: HOST_REPO (default
# marsderp/packages), BUCKET_REPO (default marsderp/scoop-bucket), TAP_REPO
# (default marsderp/homebrew-tap), TAP_TOKEN (default GH_TOKEN), SCOOP_FILE,
# CASK_FILE, PAGES_DIR, NOTES, KEEP (newest <app>-v* releases to keep,
# default 10, 0 keeps all).
set -euo pipefail

host=${HOST_REPO:-marsderp/packages}
bucket=${BUCKET_REPO:-marsderp/scoop-bucket}
tap=${TAP_REPO:-marsderp/homebrew-tap}
version=${VERSION#v}
tag="$APP-v$version"
feed_tag="$APP-latest"
base="https://github.com/$host/releases/download/$tag"
feed_url="https://github.com/$host/releases/download/$feed_tag/latest.json"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
DIST=$(cd "$DIST" && pwd)
[ -z "${PAGES_DIR:-}" ] || PAGES_DIR=$(cd "$PAGES_DIR" && pwd)
bot=(-c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com")

# Pushes HEAD of the clone in $1 to branch $2, rebasing on a concurrent push.
push_retry() {
  local repo_dir=$1 branch=$2 i
  for i in 1 2 3 4; do
    git -C "$repo_dir" push -q origin "HEAD:$branch" && return 0
    sleep $((i * 3))
    git -C "$repo_dir" pull -q --rebase origin "$branch"
  done
  echo "::error::could not push to $branch"; return 1
}

mapfile -t files < <(cd "$DIST" && find . -maxdepth 1 -type f ! -name latest.json ! -name '*.sig' -printf '%f\n' | sort)
[ ${#files[@]} -gt 0 ] || { echo "::error::no files to publish in $DIST"; exit 1; }

# 1. Packages.
if ! gh release view "$tag" --repo "$host" >/dev/null 2>&1; then
  gh release create "$tag" --repo "$host" --title "$APP $version" --latest=false \
    --notes "${NOTES:-$APP $version}"
fi
(cd "$DIST" && gh release upload "$tag" "${files[@]}" --repo "$host" --clobber)
echo "Packages: https://github.com/$host/releases/tag/$tag"

# Templated file name for autoupdate/cask URLs: the version becomes a placeholder.
template() { sed "s/$(sed 's/[.]/\\./g' <<<"$version")/$1/g" <<<"$2"; }

# 2a. Scoop manifest.
if [ -n "${SCOOP_FILE:-}" ]; then
  sha=$(sha256sum "$DIST/$SCOOP_FILE" | cut -d' ' -f1)
  git clone -q --depth 1 "https://x-access-token:${GH_TOKEN}@github.com/${bucket}.git" "$work/bucket"
  manifest="$work/bucket/bucket/$APP.json"
  [ -f "$manifest" ] || { echo "::error::$bucket has no bucket/$APP.json; add it once by hand"; exit 1; }
  feed=""; [ -f "$DIST/latest.json" ] && feed=$feed_url
  python3 - "$manifest" "$version" "$base/$SCOOP_FILE" "$sha" "$feed" \
    "https://github.com/$host/releases/download/$APP-v\$version/$(template '$version' "$SCOOP_FILE")" <<'PY'
import json, sys
path, version, url, sha, feed, auto = sys.argv[1:]
with open(path, encoding="utf-8") as f:
    m = json.load(f)
def frag(old):
    # Keeps '#/dl.msi_' style suffixes, which stop Scoop extracting the file.
    return old[old.index("#"):] if "#" in old else ""
target = m["architecture"]["64bit"] if "architecture" in m else m
target["url"] = url + frag(target.get("url", ""))
target["hash"] = sha
m["version"] = version
if feed:
    m["checkver"] = {"url": feed, "jsonpath": "$.version"}
au = m.get("autoupdate")
if au is not None:
    t = au["architecture"]["64bit"] if "architecture" in au else au
    t["url"] = auto + frag(t.get("url", ""))
with open(path, "w", encoding="utf-8", newline="\n") as f:
    json.dump(m, f, indent=4, ensure_ascii=False)
    f.write("\n")
PY
  if git -C "$work/bucket" diff --quiet; then
    echo "Scoop manifest already at $version."
  else
    git -C "$work/bucket" "${bot[@]}" commit -q -am "$APP $version"
    push_retry "$work/bucket" "$(git -C "$work/bucket" rev-parse --abbrev-ref HEAD)"
    echo "Scoop manifest: $version"
  fi
fi

# 2b. Homebrew cask.
if [ -n "${CASK_FILE:-}" ]; then
  sha=$(sha256sum "$DIST/$CASK_FILE" | cut -d' ' -f1)
  git clone -q --depth 1 "https://x-access-token:${TAP_TOKEN:-$GH_TOKEN}@github.com/${tap}.git" "$work/tap"
  cask="$work/tap/Casks/$APP.rb"
  [ -f "$cask" ] || { echo "::error::$tap has no Casks/$APP.rb"; exit 1; }
  url="https://github.com/$host/releases/download/$APP-v#{version}/$(template '#{version}' "$CASK_FILE")"
  sed -i -E \
    -e "s/^(  version )\"[^\"]*\"/\1\"$version\"/" \
    -e "s/^(  sha256 )\"[^\"]*\"/\1\"$sha\"/" \
    -e "s|^(  url )\"[^\"]*\"|\1\"$url\"|" \
    "$cask"
  [ -f "$DIST/latest.json" ] && sed -i -E "s|^(    url )\"[^\"]*\"|\1\"$feed_url\"|" "$cask"
  grep -q "^  version \"$version\"" "$cask" && grep -q "^  sha256 \"$sha\"" "$cask" ||
    { echo "::error::could not set version and sha256 in Casks/$APP.rb"; exit 1; }
  if git -C "$work/tap" diff --quiet; then
    echo "Cask already at $version."
  else
    git -C "$work/tap" "${bot[@]}" commit -q -am "$APP $version"
    push_retry "$work/tap" "$(git -C "$work/tap" rev-parse --abbrev-ref HEAD)"
    echo "Cask: $version"
  fi
fi

# 2c. Pages: replaces <app>/ on gh-pages with PAGES_DIR and keeps the other
# apps' folders. One orphan commit each time, so old packages do not pile up
# in the history.
if [ -n "${PAGES_DIR:-}" ]; then
  site="$work/site"
  mkdir -p "$site"
  if git clone -q --depth 1 --branch gh-pages "https://x-access-token:${GH_TOKEN}@github.com/${host}.git" "$work/pages" 2>/dev/null; then
    (cd "$work/pages" && git ls-files -z | xargs -0 -r cp --parents -t "$site")
  fi
  rm -rf "${site:?}/$APP"
  mkdir -p "$site/$APP"
  cp -r "$PAGES_DIR"/. "$site/$APP/"
  touch "$site/.nojekyll"
  cd "$site"
  # The orphan commit must use the host repository's hash algorithm: a
  # SHA-256 host refuses a push from git init's default SHA-1 repository
  # ("the receiving end does not support this repository's hash algorithm").
  # A SHA-256 object id is 64 hex characters, a SHA-1 one 40.
  host_head=$(git ls-remote "https://x-access-token:${GH_TOKEN}@github.com/${host}.git" HEAD | cut -f1)
  format=sha1
  [ "${#host_head}" -ne 64 ] || format=sha256
  git init -q --object-format="$format" -b gh-pages
  git add -A
  git "${bot[@]}" commit -q -m "$APP $version"
  git push -q -f "https://x-access-token:${GH_TOKEN}@github.com/${host}.git" gh-pages
  cd - >/dev/null
  echo "Pages: https://${host%%/*}.github.io/${host#*/}/$APP/"
fi

# 3. Feed, last.
if [ -f "$DIST/latest.json" ]; then
  python3 - "$DIST/latest.json" "$work/latest.json" "$base" <<'PY'
import json, sys
src, dst, base = sys.argv[1:]
feed = json.load(open(src, encoding="utf-8"))
for entry in feed.get("platforms", {}).values():
    if not entry["url"].startswith("https://"):
        entry["url"] = f"{base}/{entry['url']}"
open(dst, "w", encoding="utf-8").write(json.dumps(feed, indent=2) + "\n")
PY
  if ! gh release view "$feed_tag" --repo "$host" >/dev/null 2>&1; then
    gh release create "$feed_tag" --repo "$host" --title "$APP update feed" --latest=false \
      --notes "In-app update feed for $APP. Every release replaces latest.json here. Do not delete: installed apps read $feed_url"
  fi
  gh release upload "$feed_tag" "$work/latest.json" --repo "$host" --clobber
  echo "Feed: $feed_url"
  cat "$work/latest.json"
fi

# 4. Prune: keep the newest KEEP versions of this app. The one just
# published is always among them, and it is what the feed, the Scoop
# manifest and the cask point at.
keep=${KEEP:-10}
if [ "$keep" -gt 0 ]; then
  gh release list --repo "$host" --limit 1000 --json tagName --jq '.[].tagName' |
    { grep -E "^$APP-v[0-9]" || true; } | sed "s/^$APP-v//" | sort -V | head -n -"$keep" |
    while read -r old; do
      [ "$old" = "$version" ] && continue
      echo "Pruning $APP-v$old"
      gh release delete "$APP-v$old" --repo "$host" --yes --cleanup-tag
    done
fi
