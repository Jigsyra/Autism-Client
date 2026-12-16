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
show VanillaPackResources '' 30
echo "-- impls of PackMetadataResources:"; for c in $(grep -E 'server/packs/' /tmp/mc.txt | tr '/' '.'); do javap -cp "$CP" -public "$c" 2>/dev/null | head -2 | grep -q 'PackMetadataResources' && echo "$c"; done
showi 'net.minecraft.world.InteractionResult$Success'
show SignTextSlot
showi 'net.minecraft.core.component.DataComponentPatch$SplitResult'
show OnlineOptionsScreen
show VecDelta
showi 'net.minecraft.tags.TagNetworkSerialization$NetworkPayload'
show GameProtocols 'TEMPLATE'
showi 'net.minecraft.network.ProtocolInfo$Unbound'
showi 'net.minecraft.network.ProtocolInfo$DetailsProvider'
showi 'net.minecraft.network.protocol.ProtocolInfoBuilder$Context' 20
echo "-- BlockStateBase"; javap -cp "$CP" -public 'net.minecraft.world.level.block.state.BlockBehaviour$BlockStateBase' 2>&1 | grep -iE 'motion|solid|blocks|isCollision|canOcclude' | head
showi 'net.minecraft.client.resources.model.geometry.BakedQuad$MaterialInfo' 25
echo "-- FirstPersonHandsAndItemsRenderer private"; javap -cp "$CP" -private net.minecraft.client.renderer.FirstPersonHandsAndItemsRenderer 2>&1 | tail -n +2 | head -60
show LocalPlayer 'drop|swing|Drop'
show Player 'drop|Drop'
show ItemStack 'isTool|getTool|isAxe|isHoe|isShovel|canPerformAction|toolAction|ToolAction'
echo "-- items with 'Hoe|Axe|Shovel' anywhere"; grep -iE 'Hoe|Shovel|AxeItem|/Axe|Strip|Tillable|Flatten|BlockTransformer' /tmp/mc.txt | head -30
echo "-- DataComponents tool-ish"; javap -cp "$CP" -public net.minecraft.core.component.DataComponents 2>&1 | grep -iE ' TOOL|TRANSFORM|STRIP|TILL|FLATTEN|MAP_COLOR|MAP_' | head
showi 'com.mojang.blaze3d.platform.InputConstants$Key' 25
showi com.mojang.blaze3d.platform.Monitor 25
echo "-- AutismBotPilotMixin context"; sed -n 15,45p src/main/java/autismclient/mixin/AutismBotPilotMixin.java 2>/dev/null
echo "-- Feature classes"; show Feature '' 25
show FossilFeature '' 20
show EndSpikeFeature '' 25
showi 'net.minecraft.world.level.levelgen.carver.WorldCarver' 20
showi net.minecraft.world.level.levelgen.carver.CarvingContext 5
grep -E 'CarvingContext|FeaturePlaceContext|ConfiguredWorldCarver' /tmp/mc.txt | head
