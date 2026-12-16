package autismclient.util.worldgen.mc26_2;

import net.minecraft.core.BlockPos;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.level.chunk.ChunkAccess;
import net.minecraft.world.level.chunk.LevelChunkSection;

import java.util.Map;
import java.util.function.BooleanSupplier;
import java.util.function.Predicate;

public final class AutismRegionGenerator {
    public static final int MARGIN = 2;

    private final AutismWorldgenContext context;

    public AutismRegionGenerator(AutismWorldgenContext context) {
        this.context = context;
    }

    public Map<Long, ChunkAccess> generate(int minChunkX, int minChunkZ, int size) {
        return generate(minChunkX, minChunkZ, size, () -> false);
    }

    // shortcut: offline chunk generation was not ported to Minecraft 26.3 (worldgen internals changed); ore sim stays disabled.
    public Map<Long, ChunkAccess> generate(int minChunkX, int minChunkZ, int size, BooleanSupplier cancelled) {
        throw new UnsupportedOperationException("Ore sim worldgen is not available on Minecraft 26.3");
    }

    private static void checkCancelled(BooleanSupplier cancelled) {
        if (cancelled.getAsBoolean()) throw new java.util.concurrent.CancellationException("Region generation cancelled");
    }

    public static void forEachBlock(ChunkAccess chunk, Predicate<BlockState> wanted, BlockSink sink) {
        forEachBlock(chunk, wanted, sink, () -> false);
    }

    public static void forEachBlock(ChunkAccess chunk, Predicate<BlockState> wanted, BlockSink sink,
                                    BooleanSupplier cancelled) {
        if (cancelled == null) throw new IllegalArgumentException("Cancellation supplier must not be null");
        LevelChunkSection[] sections = chunk.getSections();
        int minX = chunk.getPos().getMinBlockX();
        int minZ = chunk.getPos().getMinBlockZ();
        for (int index = 0; index < sections.length; index++) {
            checkCancelled(cancelled);
            LevelChunkSection section = sections[index];
            if (section == null || section.hasOnlyAir()) continue;
            if (!section.maybeHas(wanted)) continue;
            int baseY = chunk.getSectionYFromSectionIndex(index) << 4;
            for (int y = 0; y < 16; y++) {
                checkCancelled(cancelled);
                for (int x = 0; x < 16; x++) {
                    for (int z = 0; z < 16; z++) {
                        BlockState state = section.getBlockState(x, y, z);
                        if (wanted.test(state)) sink.accept(minX + x, baseY + y, minZ + z, state);
                    }
                }
            }
        }
    }

    @FunctionalInterface
    public interface BlockSink {
        void accept(int x, int y, int z, BlockState state);
    }

    public static long pack(int x, int y, int z) {
        return BlockPos.asLong(x, y, z);
    }
}
