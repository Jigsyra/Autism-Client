package autismclient.util.worldgen.mc26_2;

import net.minecraft.resources.ResourceKey;
import net.minecraft.world.level.Level;

// shortcut: the offline worldgen bootstrap was not ported to Minecraft 26.3 (worldgen internals changed); ore sim reports a bootstrap failure.
public final class AutismWorldgenContext {
    private final long seed;
    private final ResourceKey<Level> dimension;

    private AutismWorldgenContext(long seed, ResourceKey<Level> dimension) {
        this.seed = seed;
        this.dimension = dimension;
    }

    public static AutismWorldgenContext create(long seed, ResourceKey<Level> dimension) {
        throw new UnsupportedOperationException("Ore sim worldgen is not available on Minecraft 26.3");
    }

    public long seed() {
        return seed;
    }

    public ResourceKey<Level> dimension() {
        return dimension;
    }

    public boolean vanillaBlockTagsVerified() {
        return false;
    }
}
