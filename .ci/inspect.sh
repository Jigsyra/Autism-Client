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
for n in SignTextSlot PositionAndRotation PositionPath PositionMoveRotation VecDelta SwingAnimation StagedVertexBuffer OutputTarget RenderType ModelFeatureRenderer BedRule; do grep -E "/$n\$" /tmp/mcall.txt | head -3; done
showi 'net.minecraft.network.protocol.ProtocolInfoBuilder$Context' 20
show GameProtocols '' 30
show ClientboundMoveEntityPacket '' 30
show ClientboundTeleportEntityPacket '' 20
show ClientboundMoveMinecartPacket '' 20
show ClientboundBlockDestructionPacket '' 15
show ClientboundSoundEntityPacket '' 15
show ClientboundBlockEventPacket '' 15
show ClientboundBlockUpdatePacket '' 15
show ClientboundLevelEventPacket '' 15
show ClientboundAddEntityPacket '' 25
show ClientboundMoveVehiclePacket '' 12
show ClientboundSwingAnimationPacket '' 12
show InterpolationHandler '' 25
show BedRule '' 20
show ServerboundMoveVehiclePacket '' 12
show ServerboundSignUpdatePacket '' 12
show ClientboundOpenSignEditorPacket '' 12
show ServerboundChatPacket '' 12
show RenderType '' 40
show RenderTypes '' 25
showi 'net.minecraft.client.renderer.rendertype.RenderSetup' 25
show PreparedRenderType '' 15
show ModelFeatureRenderer '' 25
show SubmitNodeCollector 'Model'
show Entity 'canSimulate'
show LivingEntity 'canSimulate|isEffectiveAi'
show MultiPlayerGameMode 'piercing|attack'
show VanillaPackResources '' 25
show ClientLanguage '' 15
show Window 'Icon|icon'
