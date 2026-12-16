#!/usr/bin/env bash
set -u
JARS=$(find ~/.gradle -name '*.jar' 2>/dev/null)
M=$(echo "$JARS" | grep 'minecraft-merged-deobf-26.3.jar' | head -1)
A=$(echo "$JARS" | grep '/authlib/' | head -1)
CP="$M:$A:$(echo "$JARS" | grep -E 'joml|fastutil|datafixerupper|brigadier|netty|guava|lwjgl/3|lwjgl-glfw|jopt|slf4j|log4j|gson|commons' | tr '\n' ':')"
unzip -l "$M" | awk '{print $4}' | grep '\.class$' | grep -v '\$' | sed 's/\.class$//' > /tmp/mc.txt
unzip -l "$A" | awk '{print $4}' | grep '\.class$' | grep -v '\$' | sed 's/\.class$//' >> /tmp/mc.txt
fq() { grep -E "/$1\$" /tmp/mc.txt | head -1 | tr '/' '.'; }
show() { c=$(fq "$1"); [ -z "$c" ] && { echo "-- $1: NOT FOUND"; return; }; echo "-- $c"; if [ -n "${2:-}" ]; then javap -cp "$CP" -public "$c" 2>&1 | grep -E "$2" | head -40; else javap -cp "$CP" -public "$c" 2>&1 | tail -n +2 | head -60; fi; }
echo "== Serverbound packet names"; grep -E 'network/protocol/game/Serverbound' /tmp/mc.txt | sed 's#.*/##' | tr '\n' ' '; echo
echo "== packets"
for c in ServerboundUseItemOnPacket ServerboundUseItemPacket ClientboundLevelChunkWithLightPacket ClientboundLevelChunkPacketData ClientboundRemoveEntitiesPacket ServerboundAcceptTeleportationPacket ServerboundMoveVehiclePacket ServerboundSignUpdatePacket ClientboundBlockUpdatePacket ClientboundSetEntityMotionPacket ClientboundMoveVehiclePacket ClientboundPlayerPositionPacket ServerboundPlayerActionPacket ServerboundInteractPacket ServerboundMovePlayerPacket; do show $c; done
echo "== misc"
show LivingEntity 'swing|drop|piercing|invulnerable|hurt\('
show MultiPlayerGameMode 'piercing|attack|useItem|startDestroy'
show Entity 'canSimulateMovement|invulnerableTime|isInvulnerable'
show InputConstants 'isKeyDown|getKey|KEY_UNKNOWN|LAST|fromKeyCode|getKeyName|Value|Key |Type '
show ClipboardManager
show Window 'getWindow|handle|setIcon|Icon|clipboard|Clipboard'
show Minecraft 'itemInHand|ItemInHand|keyboard|Keyboard|clipboard|getWindow|getUser|services|Service|getGameRenderer|renderBuffers|levelRenderer'
show User
show Services
show GameRenderer 'itemInHand|ItemInHand|Hand|bob|view'
show BonemealableBlock
show InterpolationHandler
show DataComponentPatch
show PoseStack 'mulPose|rotate'
show SignText
show PreparedRenderType
show OptionsScreen
show PackType
show TemplateFeature
show WorldCarver 'carve'
show Util 'getPlatform|openUri|OS|open'
show OptionsScreen
for c in RenderPipeline 'RenderPipeline$Builder'; do :; done
javap -cp "$CP" -public 'com.mojang.renderpearl.api.pipeline.RenderPipeline$Builder' 2>&1 | head -60
show DepthStencilState
show ColorTargetState
show BlendFunction
show VertexFormat 'static|public .*\('
show GpuFormat | head -5
