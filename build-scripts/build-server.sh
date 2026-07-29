#!/bin/sh

VERSION="0.1.0" # TODO: get from pack.toml

ZIP_NAME="GT6-minimal-$VERSION.zip"
SCRIPTS=$(realpath $(dirname $0))
PACK_ROOT=$SCRIPTS/..
CACHE=$PACK_ROOT/cache
DIST=$PACK_ROOT/dist
TARGET=$DIST/target

mkdir -p $TARGET

cp -r $CACHE/* $TARGET/ # TODO: autoinstall lwjgli3fy
cp $SCRIPTS/run.sh $TARGET/
cp $SCRIPTS/java9args.txt $TARGET/

cd $TARGET

java -jar $SCRIPTS/packwiz-installer-bootstrap.jar -g --side server $PACK_ROOT/pack.toml

rm -f $DIST/$ZIP_NAME && zip -r $DIST/$ZIP_NAME .

cd -

rm -r $TARGET

exit 0;
