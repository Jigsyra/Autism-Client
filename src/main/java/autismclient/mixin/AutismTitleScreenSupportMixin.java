package autismclient.mixin;

import autismclient.gui.screen.AutismModuleScreen;
import autismclient.gui.screen.AutismOverlayHostScreen;
import autismclient.modules.AutismModule;
import autismclient.modules.PackHideState;
import autismclient.util.AutismMatchmakingOverlay;
import autismclient.util.AutismOverlayManager;
import autismclient.util.AutismProfilesOverlay;
import autismclient.util.IAutismOverlay;
import net.minecraft.client.gui.components.Button;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.client.gui.screens.TitleScreen;
import net.minecraft.network.chat.Component;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Unique;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(TitleScreen.class)
public abstract class AutismTitleScreenSupportMixin extends Screen {
    protected AutismTitleScreenSupportMixin() {
        super(null);
    }

    @Inject(method = "init", at = @At("TAIL"))
    private void autism$addSupportButtons(CallbackInfo ci) {
        if (PackHideState.isActive()) return;

        int y0 = autism$centerBottom() + 4;
        autism$centerButton(Component.literal("Modules & Macros"), y0, b -> {
            if (!PackHideState.isHardLocked()) {
                this.minecraft.gui.setScreen(new AutismModuleScreen(this, AutismModuleScreen.Mode.TITLE_SETUP));
            }
        });
        autism$centerButton(Component.literal("Matchmaking"), y0 + 24, b -> autism$openMenuOverlay(true));
        autism$centerButton(Component.literal("Profiles"), y0 + 48, b -> autism$openMenuOverlay(false));

    }

    @Unique
    private int autism$centerBottom() {
        int bottom = this.height / 4 + 48;
        for (var child : this.children()) {
            if (child instanceof net.minecraft.client.gui.components.AbstractWidget w
                && w.getX() <= this.width / 2 && w.getX() + w.getWidth() >= this.width / 2) {
                bottom = Math.max(bottom, w.getY() + w.getHeight());
            }
        }
        return bottom;
    }

    @Unique
    private void autism$centerButton(Component label, int y, Button.OnPress onPress) {
        this.addRenderableWidget(Button.builder(label, onPress).bounds(this.width / 2 - 100, y, 200, 20).build());
    }

    @Unique
    private int autism$buttonWidth(Component label) {
        return Math.max(96, Math.min(this.width - 8, this.font.width(label) + 20));
    }

    @Unique
    private void autism$openMenuOverlay(boolean matchmaking) {
        if (PackHideState.isHardLocked()) return;
        AutismModule mod = AutismModule.get();
        if (mod == null) return;
        IAutismOverlay overlay = matchmaking ? mod.getMatchmakingOverlay() : mod.getProfilesOverlay();
        if (overlay == null) return;
        AutismOverlayManager.get().register(overlay);
        if (overlay instanceof AutismMatchmakingOverlay mm) mm.setMainMenuMode(true);
        else if (overlay instanceof AutismProfilesOverlay pf) pf.setMainMenuMode(true);
        overlay.setVisible(true);
        this.minecraft.gui.setScreen(new AutismOverlayHostScreen(overlay, this, true));
    }
}
