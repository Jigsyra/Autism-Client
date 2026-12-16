package autismclient.util;

import com.mojang.renderpearl.api.pipeline.ShaderType;
import com.mojang.renderpearl.api.pipeline.DepthStencilState;
import com.mojang.renderpearl.api.pipeline.RenderPipeline;
import com.mojang.renderpearl.api.pipeline.CompareOp;
import net.minecraft.client.renderer.RenderPipelines;
import net.minecraft.resources.Identifier;

public final class AutismChamsPipelines {
    private static RenderPipeline visible;
    private static RenderPipeline occluded;
    private static boolean tried;

    private AutismChamsPipelines() {
    }

    public static RenderPipeline visible() {
        ensureBuilt();
        return visible != null ? visible : RenderPipelines.ENTITY_TRANSLUCENT_CULL;
    }

    public static RenderPipeline occluded() {
        ensureBuilt();
        return occluded != null ? occluded : RenderPipelines.ENTITY_TRANSLUCENT_CULL;
    }

    private static void ensureBuilt() {
        if (tried) return;
        tried = true;
        RenderPipeline base = RenderPipelines.ENTITY_TRANSLUCENT_CULL;
        try {
            DepthStencilState baseDepth = base.getDepthStencilState();
            CompareOp visibleOp = baseDepth == null ? CompareOp.GREATER_THAN_OR_EQUAL : baseDepth.depthTest();
            CompareOp occludedOp = invertDepth(visibleOp);
            visible = clone(base, "chams_visible", new DepthStencilState(visibleOp, true));
            occluded = clone(base, "chams_occluded", new DepthStencilState(occludedOp, false));
        } catch (Throwable t) {

            visible = base;
            occluded = base;
        }
    }

    private static final Identifier CHAMS_FRAGMENT = Identifier.fromNamespaceAndPath("autismclient", "core/chams");

    private static RenderPipeline clone(RenderPipeline base, String name, DepthStencilState depth) {
        RenderPipeline.Builder builder = RenderPipeline.builder()
            .withLocation(Identifier.fromNamespaceAndPath("autismclient", "pipeline/" + name))
            .withVertexShader(base.getShaders().get(ShaderType.VERTEX))
            .withFragmentShader(CHAMS_FRAGMENT)
            .withDepthStencilState(depth)
            .withPolygonMode(base.getPolygonMode())
            .withCull(true)
            .withPrimitiveTopology(base.getPrimitiveTopology());
        base.getShaderDefines().flags().forEach(builder::withShaderDefine);
        base.getShaderDefines().values().forEach((key, value) -> {
            try {
                builder.withShaderDefine(key, Integer.parseInt(value));
            } catch (NumberFormatException notInt) {
                builder.withShaderDefine(key, Float.parseFloat(value));
            }
        });
        base.getBindGroupLayouts().forEach(builder::withBindGroupLayout);
        for (int i = 0; i < base.getColorTargetStates().size(); i++) {
            builder.withColorTargetState(i, base.getColorTargetStates().get(i));
        }
        for (int i = 0; i < base.getVertexFormatBindings().size(); i++) {
            builder.withVertexBinding(i, base.getVertexFormatBindings().get(i));
        }
        return builder.build();
    }

    private static CompareOp invertDepth(CompareOp op) {
        return switch (op) {
            case GREATER_THAN_OR_EQUAL -> CompareOp.LESS_THAN;
            case GREATER_THAN -> CompareOp.LESS_THAN_OR_EQUAL;
            case LESS_THAN_OR_EQUAL -> CompareOp.GREATER_THAN;
            case LESS_THAN -> CompareOp.GREATER_THAN_OR_EQUAL;
            default -> CompareOp.LESS_THAN;
        };
    }
}
