#!/usr/bin/env bash
# Temporary porting aid: prints info about the Minecraft/library jars Loom resolved.
set -u
JARS=$(find ~/.gradle -name '*.jar' 2>/dev/null)
find_class() { # $1 = class path regex
  for j in $JARS; do
    unzip -l "$j" 2>/dev/null | awk '{print $4}' | grep -E "$1" | sed "s#^#$(basename $j): #" | head -${2:-15}
  done
}
echo "== where are these classes"
for c in 'blaze3d/pipeline/RenderPipeline\.class' 'blaze3d/PrimitiveTopology' 'blaze3d/textures/FilterMode' 'blaze3d/pipeline/BlendFunction' 'blaze3d/pipeline/BindGroupLayout' 'authlib/yggdrasil/' 'authlib/minecraft/client' 'tinyfd/TinyFileDialogs\.class' 'feature/configurations/TemplateFeatureConfiguration' 'TemplateFeatureConfiguration'; do
  echo "-- $c"; find_class "$c" 6
done
echo "== all com.mojang & blaze-ish jars"; echo "$JARS" | grep -iE 'mojang|blaze|gpu|render' | head -40
echo "== authlib classes"; for j in $(echo "$JARS" | grep '/authlib/'); do unzip -l "$j" | awk '{print $4}' | grep '\.class$' | grep -v '\$' | head -120; done
echo "== merged jar: blaze3d subpackages"
M=$(echo "$JARS" | grep 'minecraft-merged-deobf-26.3.jar' | head -1)
unzip -l "$M" | awk '{print $4}' | grep -E '^com/mojang/blaze3d/' | sed -E 's#/[^/]*$##' | sort | uniq -c
echo "== javap InputConstants"; javap -cp "$M" -public com.mojang.blaze3d.platform.InputConstants | head -150
