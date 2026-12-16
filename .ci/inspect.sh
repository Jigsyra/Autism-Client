#!/usr/bin/env bash
set -u
JARS=$(find ~/.gradle -name '*.jar' 2>/dev/null)
M=$(echo "$JARS" | grep 'minecraft-merged-deobf-26.3.jar' | head -1)
unzip -l "$M" | awk '{print $4}' | grep '\.class$' | grep -v '\$' | sed 's/\.class$//' > /tmp/mc.txt
echo "== renderpearl classes"; grep '^com/mojang/renderpearl' /tmp/mc.txt
echo "== fuzzy"
for p in Swing 'FeaturePlace|FeatureContext' 'ItemInHand|HandRenderer' 'Hoe|AxeItem|Shovel|DiggerItem|ToolItem' 'RedStoneWire|RedstoneWire' 'TemplateFeature|Fossil|EndSpike' 'WorldCarver|CarvingContext|CarverConfig' 'MultiplayerOptions|OptionsScreen' 'CompositePack|PackResources' 'SessionService|Yggdrasil|AuthenticationService' 'UserApiService' 'ServerboundMoveVehicle|SignUpdate|ChatSession|MessageSignature'; do
  echo "-- $p"; grep -E "$p" /tmp/mc.txt | head -12
done
echo "== authlib services classes with 'Session|Api'"; for j in $(echo "$JARS" | grep '/authlib/'); do unzip -l "$j" | awk '{print $4}' | grep -E 'Session|UserApi|Authentication' ; done
echo "== javap"
for c in net.minecraft.client.multiplayer.ClientPacketListener; do javap -cp "$M" -public $c 2>&1 | grep -i 'swing\|signed\|sign' | head; done
javap -cp "$M" -public com.mojang.authlib.services.MinecraftServicesSessionService 2>&1 | head -30
javap -cp "$(echo "$JARS" | grep '/authlib/' | head -1)" -public com.mojang.authlib.services.FriendsService com.mojang.authlib.Environment com.mojang.authlib.services.MinecraftServicesEnvironment 2>&1 | head -60
