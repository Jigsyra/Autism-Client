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
showi 'net.minecraft.core.PositionAndRotation' 20
showi 'net.minecraft.world.entity.PositionPath' 20
showi 'net.minecraft.world.entity.PositionMoveRotation' 20
showi 'net.minecraft.network.protocol.game.VecDelta' 15
showi 'net.minecraft.world.entity.InterpolationTracker' 15
showi 'net.minecraft.network.protocol.game.GameProtocols$Context' 10
show ClientboundEntityPositionSyncPacket '' 15
show Entity 'getInterpolation|interpolation'
show LivingEntity 'getInterpolation|interpolation'
show SignEditScreen '' 8
show HangingSignEditScreen '' 8
showi 'net.minecraft.client.renderer.SubmitNodeCollector' 40
showi 'net.minecraft.client.renderer.SubmitNodeStorage$ModelSubmit' 5
echo "-- SubmitNodeCollector grep"; javap -cp "$CP" -public net.minecraft.client.renderer.SubmitNodeCollector 2>&1 | grep -i 'model' | head
echo "-- ModelFeatureRenderer"; javap -cp "$CP" -package 'net.minecraft.client.renderer.feature.ModelFeatureRenderer$Submit' 2>&1 | head -20
echo "-- RenderType subclass builder"; javap -cp "$CP" -public 'net.minecraft.client.renderer.rendertype.RenderSetup$RenderSetupBuilder' 2>&1 | head -30
echo "-- GameRenderer fields"; javap -cp "$CP" -public net.minecraft.client.renderer.GameRenderer 2>&1 | grep -iE 'hand|Item'
echo "-- EntityRenderDispatcher"; javap -cp "$CP" -public net.minecraft.client.renderer.entity.EntityRenderDispatcher 2>&1 | grep -iE 'Player|Avatar|getRenderer'
show ItemInHandRenderer '' 5
echo "-- FirstPersonHandsAndItemsRenderer"; javap -cp "$CP" -public net.minecraft.client.renderer.FirstPersonHandsAndItemsRenderer 2>&1 | head -30
echo "-- RenderPipeline"; javap -cp "$CP" -public com.mojang.renderpearl.api.pipeline.RenderPipeline 2>&1 | head -40
echo "-- classes with Shader in renderpearl"; grep -i 'renderpearl.*[Ss]hader' /tmp/mc.txt | head
echo "-- BakedQuad"; javap -cp "$CP" -public 'net.minecraft.client.resources.model.geometry.BakedQuad$MaterialInfo' 2>&1 | head -20
echo "-- BlockStateModelPart / layer prepare"; grep -iE 'QuadCollection|QuadLayer|RenderLayer' /tmp/mc.txt | head
echo "-- AutismOre use"; grep -n "layer" src/main/java/autismclient/modules/GoldenLeverModule.java | head -5
showi 'net.minecraft.world.level.levelgen.feature.Feature' 20
echo "-- feature pkg"; grep -E 'levelgen/feature/[A-Za-z]*(Fossil|Template|EndSpike)' /tmp/mc.txt
echo "-- carvers"; grep -E 'levelgen/carver' /tmp/mc.txt
show WorldCarver '' 15
show RandomState '' 20
show NoiseBasedChunkGenerator 'buildSurface|fillFromNoise|applyCarvers'
show ChunkStatus '' 20
show MultiPackResourceManager '' 6
show RegistryDataLoader 'load|WORLDGEN'
show RegistryLayer '' 12
show ProtoChunk 'Carving|Noise|Status'
show ChunkAccess 'NoiseChunk|Carving'
echo "-- CarvingMask"; grep -iE 'CarvingMask|CarvingContext|WorldGenerationContext' /tmp/mc.txt
