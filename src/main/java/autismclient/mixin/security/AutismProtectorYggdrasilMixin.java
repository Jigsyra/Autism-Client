package autismclient.mixin.security;

import autismclient.security.AutismProtector;
import com.mojang.authlib.minecraft.TelemetrySession;
import com.mojang.authlib.services.MinecraftServicesUserApiService;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

import java.util.concurrent.Executor;

@Mixin(value = MinecraftServicesUserApiService.class, remap = false)
public class AutismProtectorYggdrasilMixin {

    @Inject(method = "newTelemetrySession", at = @At("HEAD"), cancellable = true)
    private void autism$disableTelemetrySession(Executor executor, CallbackInfoReturnable<TelemetrySession> info) {
        if (AutismProtector.shouldDisableTelemetry()) {
            info.setReturnValue(TelemetrySession.DISABLED);
        }
    }
}
