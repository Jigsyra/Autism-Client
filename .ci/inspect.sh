#!/usr/bin/env bash
set -u
JARS=$(find ~/.gradle -name '*.jar' 2>/dev/null)
M=$(echo "$JARS" | grep 'minecraft-merged-deobf-26.3.jar' | head -1)
echo "merged: $M"
ALL=/tmp/allclasses.txt; : > $ALL
for j in $JARS; do unzip -l "$j" 2>/dev/null | awk '{print $4}' | grep '\.class$' | sed "s#^#$(basename $j) #" >> $ALL; done
echo "== simple-name search"
for n in RenderPipeline GpuBuffer GpuBufferSlice GpuDevice GpuTexture GpuFormat FilterMode AddressMode PolygonMode VertexFormat DepthStencilState ColorTargetState BlendFunction PrimitiveTopology CompareOp BindGroupLayout OutputTarget FeaturePlaceContext ServerboundSwingPacket ServerboundSwingPacket ItemInHandRenderer MultiplayerOptionsScreen HoeItem AxeItem ShovelItem RedStoneWireBlock TemplateFeatureConfiguration FossilFeatureConfiguration EndSpikeConfiguration ConfiguredWorldCarver CarvingContext YggdrasilAuthenticationService MinecraftSessionService CompositePackResources TinyFileDialogs GLFWImage; do
  echo "-- $n"; grep -E "/$n(\\\$[A-Za-z]+)?\.class$" $ALL | grep -v '^gradle' | head -4
done
echo "== SDL lwjgl classes"; grep '^lwjgl-sdl' $ALL | grep -E 'SDLKeycode|SDLScancode|SDLClipboard|SDLMouse|SDLVideo|SDLKeyboard' | head
echo "== javap key classes"
for c in net.minecraft.client.KeyMapping net.minecraft.client.input.KeyEvent net.minecraft.client.input.MouseButtonEvent net.minecraft.network.protocol.game.ServerboundSwingPacket net.minecraft.client.renderer.entity.ItemInHandRenderer; do echo "-- $c"; javap -cp "$M" -public $c 2>&1 | head -50; done
