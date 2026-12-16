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
echo "-- authlib classes"; grep -E 'authlib' /tmp/mcall.txt | grep -v '\$' | sed 's#/#.#g' | head -80
showi 'com.mojang.authlib.services.MinecraftServicesDiscoveryService' 30
show Services '' 30
show PlayerSocialManager '' 6
show RemoteFriendListUpdateHandler '' 6
show SkinManager '' 6
show ReportingContext '' 8
show SkinTextureDownloader '' 6
showi 'net.minecraft.client.Minecraft' 3
javap -cp "$CP" -private net.minecraft.client.Minecraft 2>&1 | grep -E ' (services|user|userApiService|profileKeyPairManager|reportingContext|skinManager|playerSocialManager|remoteFriendListUpdateHandler|profileFuture|profileResult|proxy)[;( ]' | head -20
showi 'com.mojang.authlib.services.FriendsService' 10
showi 'com.mojang.authlib.services.SessionService' 15
showi 'com.mojang.authlib.Environment' 10
showi 'net.minecraft.network.protocol.game.VecDeltaCodec' 15
javap -cp "$CP" -private net.minecraft.client.gui.screens.inventory.AbstractSignEditScreen 2>&1 | head -25
javap -cp "$CP" -private net.minecraft.network.protocol.game.ClientboundMoveEntityPacket 2>&1 | head -15
echo "-- minecraft client private fields for pack"; javap -cp "$CP" -private net.minecraft.client.Minecraft 2>&1 | grep -iE 'Pack|resourceManager|vanilla'
show PackMetadataResources '' 10
show PackResources '' 25
showi 'net.minecraft.server.packs.repository.Pack$ResourcesSupplier' 8
show DownloadedPackSource '' 15
javap -cp "$CP" -private net.minecraft.client.resources.server.DownloadedPackSource 2>&1 | head -30
echo "-- ClientLanguage/Language mixin target"; javap -cp "$CP" -private net.minecraft.client.resources.language.ClientLanguage 2>&1 | head -20
echo "-- CompositePack"; grep -iE 'Composite' /tmp/mc.txt
echo "-- tool items"; javap -cp "$CP" -public net.minecraft.world.item.component.Tool 2>&1 | head -12
javap -cp "$CP" -public net.minecraft.world.item.ItemStack 2>&1 | grep -iE 'tool|getOrDefault|has\(|isDamageable' | head
javap -cp "$CP" -public net.minecraft.world.item.Item 2>&1 | grep -iE 'useOn|tool' | head
echo "-- Tags items"; javap -cp "$CP" -public net.minecraft.tags.ItemTags 2>&1 | grep -iE 'HOES|AXES|SHOVELS|PICKAXES|SWORDS' | head
echo "-- BonemealableBlock"; javap -cp "$CP" -public net.minecraft.world.level.block.BonemealableBlock 2>&1 | head -12
echo "-- BonemealSource"; grep -i BonemealSource /tmp/mc.txt
echo "-- BlockBehaviour blocksMotion"; javap -cp "$CP" -public 'net.minecraft.world.level.block.state.BlockBehaviour$BlockStateBase' 2>&1 | grep -iE 'blocksMotion|isSolid|isCollision|canOcclude|blocksMovement|getCollisionShape'
echo "-- LivingEntity drop"; javap -cp "$CP" -public net.minecraft.world.entity.LivingEntity 2>&1 | grep -E ' drop\(| spawnAtLocation'
javap -cp "$CP" -public net.minecraft.client.player.LocalPlayer 2>&1 | grep -E ' drop\('
javap -cp "$CP" -public net.minecraft.world.entity.player.Player 2>&1 | grep -E ' drop\('
echo "-- Prediction"; grep -E 'drop|Prediction' /tmp/mcall.txt | grep -i 'entity\|Prediction' | head -5
echo "-- RecipeManager"; javap -cp "$CP" -public net.minecraft.world.item.crafting.RecipeManager 2>&1 | grep -iE 'getRecipes|byKey|recipes' | head
sed -n 210,225p src/main/java/autismclient/util/AutismLocalCraftingRegistry.java
echo "-- DataComponentPatch"; javap -cp "$CP" -public net.minecraft.core.component.DataComponentPatch 2>&1 | head -25
javap -cp "$CP" -public 'net.minecraft.core.component.DataComponentPatch$SplitResult' 2>&1 | head
echo "-- RedstoneWireBlock"; grep -iE 'Redstone[A-Za-z]*Wire|RedStone' /tmp/mc.txt | head -3
echo "-- RenderTypes OutputTarget"; grep -rn "OutputTarget" src/main/java --include=*.java | head -5
echo "-- Chams"; sed -n 35,70p src/main/java/autismclient/util/AutismChamsPipelines.java
echo "-- EspMesh"; sed -n 40,75p src/main/java/autismclient/util/AutismEspMeshBuffer.java
echo "-- BufferSource"; sed -n 60,95p src/main/java/autismclient/util/AutismBufferSource.java
javap -cp "$CP" -public 'net.minecraft.client.renderer.StagedVertexBuffer' 2>&1 | head -30
javap -cp "$CP" -public 'net.minecraft.client.renderer.StagedVertexBuffer$ExecuteInfo' 2>&1 | head -12
javap -cp "$CP" -public 'net.minecraft.client.renderer.StagedVertexBuffer$Builder' 2>&1 | head -12
javap -cp "$CP" -public 'com.mojang.blaze3d.vertex.MeshData' 2>&1 | head -20
echo "-- OrderedSubmitNodeCollector"; javap -cp "$CP" -public net.minecraft.client.renderer.OrderedSubmitNodeCollector 2>&1 | grep -i 'model' | head
echo "-- QuadCollection"; javap -cp "$CP" -public net.minecraft.client.resources.model.geometry.QuadCollection 2>&1 | head -15
echo "-- layer type in GoldenLever"; sed -n 150,180p src/main/java/autismclient/modules/GoldenLeverModule.java
