#!/bin/sh
# Downloads the lwjgl3ify "forgePatches" server jar that matches the lwjgl3ify
# version pinned in mods/lwjgl3ify.pw.toml into cache/ and verifies its sha256.
# The expected checksum per version lives in lwjgl3ify-forgePatches.sha256.

set -e

SCRIPTS=$(realpath "$(dirname "$0")")
PACK_ROOT=$SCRIPTS/..
CACHE=$PACK_ROOT/cache
HASHES=$SCRIPTS/lwjgl3ify-forgePatches.sha256

VERSION=$(sed -n 's/^filename = "lwjgl3ify-\(.*\)\.jar"$/\1/p' "$PACK_ROOT/mods/lwjgl3ify.pw.toml")
if [ -z "$VERSION" ]; then
  echo "Could not read the lwjgl3ify version from mods/lwjgl3ify.pw.toml" >&2
  exit 1
fi

JAR="lwjgl3ify-$VERSION-forgePatches.jar"
URL="https://github.com/GTNewHorizons/lwjgl3ify/releases/download/$VERSION/$JAR"

mkdir -p "$CACHE"

# Remove forgePatches jars of other versions so they never end up in the server zip
for old in "$CACHE"/lwjgl3ify-*-forgePatches.jar; do
  [ -e "$old" ] || continue
  [ "$(basename "$old")" = "$JAR" ] || rm -f "$old"
done

if [ ! -f "$CACHE/$JAR" ]; then
  echo "Downloading $URL"
  curl -fsSL -o "$CACHE/$JAR.part" "$URL"
  mv "$CACHE/$JAR.part" "$CACHE/$JAR"
fi

EXPECTED=$(awk -v f="$JAR" '$2 == f { print $1 }' "$HASHES")
ACTUAL=$(sha256sum "$CACHE/$JAR" | awk '{ print $1 }')

if [ -z "$EXPECTED" ]; then
  echo "No checksum recorded for $JAR. If you trust this download, add this line to $HASHES:" >&2
  echo "$ACTUAL  $JAR" >&2
  exit 1
fi

if [ "$EXPECTED" != "$ACTUAL" ]; then
  echo "Checksum mismatch for $JAR: expected $EXPECTED, got $ACTUAL" >&2
  rm -f "$CACHE/$JAR"
  exit 1
fi

echo "OK: $JAR"
