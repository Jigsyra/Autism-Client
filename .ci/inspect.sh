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
for c in ServerboundPunchPacket ServerboundAttackPacket ClientboundAnimatePacket ClientboundSwingAnimationPacket ClientboundMoveEntityPacket ClientboundEntityPositionSyncPacket ClientboundUpdateTagsPacket ClientboundOpenSignEditorPacket ClientboundOpenBookPacket ClientboundPlayerChatPacket ServerboundChatPacket ClientboundLevelParticlesPacket ClientboundExplodePacket PositionAndRotation PositionMoveRotation PositionPath SwingAnimation PiercingWeapon InteractionResult; do show $c; done
show FirstPersonHandsAndItemsRenderer '' 60
show 'Util\$OS' ''
javap -cp "$CP" -public 'net.minecraft.util.Util$OS' 2>&1 | head -20
show MacosUtil
show IconSet
show PackMetadataResources
show MinecraftServicesDiscoveryService
showp HttpDiscoveryService 25
show UserApiService
show ProfileKeyPairManager
show EntityRenderDispatcher 'getPlayerRenderer|getRenderer|render'
show SubmitNodeCollector 'submitModel'
show DataComponents 'SWING|MAP|PIERCING|KINETIC|ATTACK'
show BlockStateBase 'blocksMotion|isSolid|blocks'
show Entity 'invulnerableTime|InvulnerableTime|getInvulnerableTime|isInvulnerableTo'
show BedRule
show KeyboardHandler 'keyPress|charTyped|clipboard|Clipboard|set'
show AbstractClientPlayer
show LivingEntity 'getAttackAnim|attackAnim|getSwing|swingTime'
show BakedQuad '' 30
show MaterialInfo
show OptionsScreen
echo "== constants"
javap -cp "$CP" -public -constants com.mojang.blaze3d.platform.InputConstants 2>&1 | grep -E ' (KEY_A|KEYCODE_A|KEY_ESCAPE|KEYCODE_ESCAPE|KEY_RETURN|KEYCODE_RETURN|KEY_SPACE|KEY_LSHIFT|MOUSE_BUTTON_LEFT|MOUSE_BUTTON_8|MOD_SHIFT|MOD_CONTROL|PRESS|RELEASE|REPEAT|KEY_DELETE|KEY_NUMPADENTER) '
javap -cp "$CP" -public 'com.mojang.blaze3d.platform.InputConstants$Type' 2>&1 | head -20
javap -cp "$CP" -public 'com.mojang.blaze3d.platform.InputConstants' 2>&1 | grep -E 'static .*\(' | head -30
show MouseButtonInfo
show InputWithModifiers
echo "== SDL scancode vs keycode"
javap -cp "$CP" -constants org.lwjgl.sdl.SDLScancode 2>&1 | grep -E ' SDL_SCANCODE_(A|ESCAPE|RETURN|SPACE) '
javap -cp "$CP" -constants org.lwjgl.sdl.SDLKeycode 2>&1 | grep -E ' SDLK_(A|ESCAPE|RETURN|SPACE) '
