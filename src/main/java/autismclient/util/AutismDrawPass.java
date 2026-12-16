package autismclient.util;

import com.mojang.blaze3d.pipeline.RenderTarget;
import com.mojang.blaze3d.systems.RenderSystem;
import com.mojang.renderpearl.api.commands.RenderPass;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.StagedVertexBuffer;
import net.minecraft.client.renderer.rendertype.PreparedRenderType;
import net.minecraft.client.renderer.rendertype.RenderType;

import java.util.Optional;
import java.util.OptionalDouble;

public final class AutismDrawPass {
    private AutismDrawPass() {
    }

    public static void draw(RenderType type, StagedVertexBuffer.ExecuteInfo info) {
        // prepare() captures the current model-view state, so callers set it up before calling this.
        PreparedRenderType prepared = type.prepare();
        RenderTarget target = Minecraft.getInstance().gameRenderer.mainRenderTarget();
        try (RenderPass pass = RenderSystem.getDevice().createCommandEncoder().createRenderPass(
            () -> "AUTISM draw", target.getColorTextureView(), Optional.empty(),
            target.getDepthTextureView(), OptionalDouble.empty())) {
            RenderSystem.bindDefaultUniforms(pass);
            prepared.drawFromBuffer(info, pass);
        }
    }
}
