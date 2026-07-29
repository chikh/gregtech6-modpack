#!/bin/sh

java -Xmx4G -Xms4G @java9args.txt -cp . -jar lwjgl3ify-3.0.16-forgePatches.jar nogui
