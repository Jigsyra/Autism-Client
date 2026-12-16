package autismclient.audit;

import org.junit.jupiter.api.Test;
import org.spongepowered.asm.mixin.MixinEnvironment;

class MixinAuditTest {
    @Test
    void everyMixinApplies() {
        MixinEnvironment.getCurrentEnvironment().audit();
    }
}
