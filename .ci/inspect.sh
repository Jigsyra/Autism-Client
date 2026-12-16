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
showi 'com.mojang.renderpearl.api.commands.CommandEncoder' 40
showi 'com.mojang.renderpearl.api.commands.RenderPass' 40
showi 'com.mojang.renderpearl.api.device.GpuDevice' 40
showi 'com.mojang.blaze3d.pipeline.RenderTarget' 30
javap -cp "$CP" -public com.mojang.blaze3d.systems.RenderSystem 2>&1 | grep -iE 'getDevice|Encoder|RenderPass|getSequential|Dynamic|Projection|modelView|getModelView|TextureView|globals|samplers|Uniform|bindGroup|setShaderFog' | head -30
showi 'net.minecraft.client.renderer.rendertype.PreparedRenderType$Texture' 10
show Minecraft 'getMainRenderTarget|getMainRenderTarget'
showi 'net.minecraft.world.level.block.BonemealSource' 12
show ServerboundPlayerActionPacket '' 12
showi 'net.minecraft.network.protocol.game.ServerboundPlayerActionPacket$Action' 14
javap -cp "$CP" -public net.minecraft.client.player.LocalPlayer 2>&1 | grep -iE 'drop' 
javap -cp "$CP" -public net.minecraft.world.entity.player.Player 2>&1 | grep -iE 'drop' 
javap -cp "$CP" -public net.minecraft.world.entity.player.Inventory 2>&1 | grep -iE 'drop|removeFromSelected|removeItem' 
showi 'net.minecraft.util.Prediction' 12
showi 'com.mojang.authlib.services.MinecraftServicesUserApiService' 25
javap -cp "$CP" -public com.mojang.blaze3d.vertex.PoseStack 2>&1 | grep -iE 'rotate|mulPose|translate|scale'
echo "-- RenderPipeline Builder"; javap -cp "$CP" -public 'com.mojang.renderpearl.api.pipeline.RenderPipeline$Builder' 2>&1 | head -50
echo "-- AutismRenderPipelineInvoker"; cat src/main/java/autismclient/mixin/accessor/AutismRenderPipelineInvoker.java 2>/dev/null | head -40
echo "-- FemaleBody"; sed -n 135,190p src/main/java/autismclient/render/AutismFemaleBodyRenderer.java
echo "-- ModelBlockRendererMixin"; sed -n 70,105p src/main/java/autismclient/mixin/AutismModelBlockRendererMixin.java
echo "-- OreGhostModels"; sed -n 85,100p src/main/java/autismclient/util/oresim/AutismOreGhostModels.java
echo "-- Viewmodel"; sed -n 20,80p src/main/java/autismclient/mixin/AutismViewmodelMixin.java
echo "-- PilotHand"; sed -n 1,80p src/main/java/autismclient/mixin/AutismPilotHandItemMixin.java
echo "-- Pause"; sed -n 90,102p src/main/java/autismclient/gui/screen/AutismPauseScreen.java
echo "-- Vanillamenu glfw"; grep -n "GLFW" src/main/java/autismclient/gui/vanillaui/module/VanillaModuleMenuController.java
echo "-- GoldenLever layer"; javap -cp "$CP" -public 'net.minecraft.client.renderer.item.ItemStackRenderState$LayerRenderState' 2>&1 | head -30
