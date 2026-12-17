#!/usr/bin/env bash
# Cut a prerelease of kvx and Kvx.Aspire.Hosting from the tip of origin/main.
#
#   tools/release.sh VERSION            dry run: test and pack, publish nothing
#   tools/release.sh VERSION COMMIT     also push both packages to nuget.org and tag vVERSION
#
# VERSION is a prerelease such as 1.0.0-alpha.2. Stable versions are refused: 1.0.0 ships only from the tag-triggered
# CI job (milestone v1-nuget). A version pushed to nuget.org can be unlisted but never deleted or replaced, so
# every version string is spent once.
#
# COMMIT reads the API key from NUGET_API_KEY and never prints it. The packages are built in a clean worktree of
# origin/main, so `kvx help` links point at a pushed commit. They are kept in artifacts/release/VERSION.
set -euo pipefail

usage() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
fail() { printf 'release: %s\n' "$*" >&2; exit 1; }

[[ $# -ge 1 && $# -le 2 ]] || usage
version=$1
mode=${2:-}
[[ -z $mode || $mode == COMMIT ]] || usage

[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+-[0-9A-Za-z.-]+$ ]] \
    || fail "VERSION must be a prerelease like 1.0.0-alpha.2, not '$version'; stable versions ship from CI"

repo=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
cd "$repo"
ids=(kvx Kvx.Aspire.Hosting)
projects=(src/Kvx.Server src/Kvx.Aspire.Hosting)
tag=v$version
out=$repo/artifacts/release/$version

# The SDK comes from this checkout's mise config, which a temporary worktree would not be trusted with.
DOTNET_ROOT=$(mise where dotnet 2>/dev/null) || fail "no dotnet from mise here (see mise.local.toml)"
export DOTNET_ROOT PATH=$DOTNET_ROOT:$PATH   # tests start `dotnet` themselves (Aspire)
dotnet=$DOTNET_ROOT/dotnet

if [[ $mode == COMMIT && -z ${NUGET_API_KEY:-} ]]; then
    fail "COMMIT needs the nuget.org API key in NUGET_API_KEY"
fi

echo "== fetching origin"
mise x -- git fetch --quiet --tags origin
sha=$(git rev-parse origin/main)
echo "   origin/main is $sha"

if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
    fail "tag $tag already exists"
fi
for id in "${ids[@]}"; do
    lower=${id,,}
    if curl -fsS "https://api.nuget.org/v3-flatcontainer/$lower/index.json" 2>/dev/null \
        | grep -q "\"${version,,}\""; then
        fail "$id $version is already on nuget.org"
    fi
done

work=$(mktemp -d "${TMPDIR:-/tmp}/kvx-release.XXXXXX")
cleanup() { git worktree remove --force "$work/src" >/dev/null 2>&1 || true; rm -rf "$work"; }
trap cleanup EXIT

echo "== clean checkout of $sha"
git worktree add --quiet --detach "$work/src" "$sha"
cd "$work/src"

echo "== testing"
"$dotnet" test Kvx.slnx

echo "== packing $version"
rm -rf "$out"
for project in "${projects[@]}"; do
    "$dotnet" pack "$project" -c Release -p:Version="$version" -o "$out"
done
ls -1 "$out"

if [[ $mode != COMMIT ]]; then
    echo "== dry run: nothing published. Packages are in $out"
    echo "   to publish: NUGET_API_KEY=… tools/release.sh $version COMMIT"
    exit 0
fi

echo "== pushing to nuget.org"
for id in "${ids[@]}"; do
    "$dotnet" nuget push "$out/$id.$version.nupkg" \
        --source https://api.nuget.org/v3/index.json --api-key "$NUGET_API_KEY"
done

echo "== tagging $tag at $sha"
cd "$repo"
git tag -a "$tag" -m "kvx $version" "$sha"
mise x -- git push --quiet origin "$tag"
echo "== published $version from $sha"
