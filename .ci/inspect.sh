#!/usr/bin/env bash
# Temporary porting aid: prints info about the Minecraft/library jars Loom resolved.
# Edit the sections below, push, run the "Inspect" workflow, read the log.
set -u
JARS=$(find ~/.gradle -name '*.jar' 2>/dev/null)
MC=""
for j in $JARS; do
  if unzip -l "$j" 2>/dev/null | grep -q 'net/minecraft/client/Minecraft.class'; then MC="$j"; break; fi
done
echo "MC jar: $MC"
echo "== other candidate jars"; echo "$JARS" | grep -iE 'lwjgl|authlib|blaze3d|sdl|minecraft' | head -60
list() { unzip -l "$1" | awk '{print $4}' | grep '\.class$' | sed 's/\.class$//' ; }
echo "== classes matching blaze3d (mc jar)"; list "$MC" | grep -E '^com/mojang/blaze3d' | head -400
echo "== authlib/yggdrasil in any jar"
for j in $JARS; do unzip -l "$j" 2>/dev/null | grep -E 'authlib/yggdrasil/[A-Za-z]*\.class' | sed "s#^#$(basename $j): #" | head -20; done
echo "== lwjgl jars"; echo "$JARS" | grep -i lwjgl | head -40
