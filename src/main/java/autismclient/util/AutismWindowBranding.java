package autismclient.util;

import net.minecraft.client.Minecraft;


public final class AutismWindowBranding {
    public static final String WINDOW_TITLE = "AUTISM Client";

    private static final int MAX_RETRY_TICKS = 60;
    private static boolean applied = false;

    private static int pendingTicks;

    private AutismWindowBranding() {
    }

    public static void apply(Minecraft client) {
        if (applied || client == null || client.getWindow() == null) return;
        applied = true;
        refresh(client);
    }

    public static void refresh(Minecraft client) {
        pendingTicks = MAX_RETRY_TICKS;
        applyPending(client);
    }

    public static void tick(Minecraft client) {
        if (pendingTicks <= 0) return;
        applyPending(client);
    }

    private static void applyPending(Minecraft client) {
        if (pendingTicks <= 0) return;
        pendingTicks--;
        if (client == null || client.getWindow() == null) return;

        boolean hidden = autismclient.modules.PackHideState.isActive() || AutismLiteVariant.enabled();
        boolean ok;
        if (hidden) {

            client.updateTitle();
            ok = applyVanillaIcon(client);
        } else {
            client.getWindow().setTitle(WINDOW_TITLE);
            ok = applyIcon(client.getWindow().handle());
        }
        if (ok) pendingTicks = 0;
    }

    // shortcut: window icon not ported to Minecraft 26.3 (GLFW removed); only the title is branded.
    private static boolean applyVanillaIcon(Minecraft client) {
        return true;
    }

    private static boolean applyIcon(long windowHandle) {
        return windowHandle != 0L;
    }
}
