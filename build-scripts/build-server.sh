#!/bin/sh

set -e

SCRIPTS=$(realpath $(dirname $0))
PACK_ROOT=$SCRIPTS/..
CACHE=$PACK_ROOT/cache
DIST=$PACK_ROOT/dist
TARGET=$DIST/target

. "$SCRIPTS/versions.sh" # PACK_VERSION, MC_VERSION, FORGE_VERSION, LWJGL3IFY_VERSION

ZIP_NAME="GT6-minimal-$PACK_VERSION.zip"

# Fill cache/: Forge, the Mojang server jar and libraries/, plus the lwjgl3ify forgePatches jar.
# Both scripts do nothing when cache/ is already up to date.
$SCRIPTS/fetch-forge.sh
$SCRIPTS/fetch-lwjgl3ify.sh

mkdir -p $TARGET

cp -r $CACHE/* $TARGET/
cp $SCRIPTS/java9args.txt $TARGET/

cd $TARGET

java -jar $SCRIPTS/packwiz-installer-bootstrap.jar -g --side server $PACK_ROOT/pack.toml

rm -f $DIST/$ZIP_NAME && zip -r $DIST/$ZIP_NAME .

cd -

# Versions for docker-compose.yml. Copy this file next to it, or pass it with:
#   docker compose --env-file dist/.env -f build-scripts/docker-compose.yml up
printf 'PACK_VERSION=%s\nLWJGL3IFY_VERSION=%s\n' "$PACK_VERSION" "$LWJGL3IFY_VERSION" > $DIST/.env

rm -r $TARGET

exit 0;
