#!/usr/bin/env bash
set -u
JARS=$(find ~/.gradle -name '*.jar' 2>/dev/null)
M=$(echo "$JARS" | grep 'minecraft-merged-deobf-26.3.jar' | head -1)
A=$(echo "$JARS" | grep '/authlib/' | head -1)
CP="$M:$A:$(echo "$JARS" | grep -E 'joml|fastutil|datafixerupper|brigadier|netty|guava|lwjgl/3|lwjgl-sdl|jopt|slf4j|log4j|gson|commons' | tr '\n' ':')"
unzip -l "$M" | awk '{print $4}' | grep '\.class$' | sed 's/\.class$//' > /tmp/mcall.txt
grep -v '\$' /tmp/mcall.txt > /tmp/mc.txt
unzip -l "$A" | awk '{print $4}' | grep '\.class$' | sed 's/\.class$//' >> /tmp/mcall.txt
grep -v '\$' /tmp/mcall.txt | sort -u > /tmp/mc.txt
fq() { grep -E "/$1\$" /tmp/mcall.txt | head -1 | tr '/' '.'; }
show() { c=$(fq "$1"); [ -z "$c" ] && { echo "-- $1: NOT FOUND"; return; }; echo "-- $c"; if [ -n "${2:-}" ]; then javap -cp "$CP" -public "$c" 2>&1 | grep -E "$2" | head -50; else javap -cp "$CP" -public "$c" 2>&1 | tail -n +2 | head -${3:-45}; fi; }
showp() { c=$(fq "$1"); echo "-- (package) $c"; javap -cp "$CP" -package "$c" 2>&1 | tail -n +2 | head -${2:-40}; }

showi() { echo "-- $1"; javap -cp "$CP" -public "$1" 2>&1 | tail -n +2 | head -${2:-40}; }
show Minecraft 'Vanilla|PackResources|vanilla'
showi 'net.minecraft.client.renderer.ShaderDefines' 20
showi 'com.mojang.renderpearl.api.pipeline.ShaderType' 8
showi 'com.mojang.renderpearl.api.pipeline.BindGroupLayout' 10
showi 'com.mojang.renderpearl.api.pipeline.ColorTargetState' 10
javap -cp "$CP" -public net.minecraft.client.Minecraft 2>&1 | grep -iE 'RenderTarget|mainTarget|getMain'
javap -cp "$CP" -public net.minecraft.client.renderer.GameRenderer 2>&1 | grep -iE 'RenderTarget'
javap -cp "$CP" -public com.mojang.blaze3d.pipeline.MainTarget 2>&1 | head -5
javap -cp "$CP" -public net.minecraft.client.renderer.LevelRenderer 2>&1 | grep -iE 'target|RenderTarget' | head
