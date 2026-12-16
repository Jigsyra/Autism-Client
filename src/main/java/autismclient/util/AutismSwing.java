package autismclient.util;

import net.minecraft.core.component.DataComponents;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.item.component.SwingAnimation;

/** 26.3 made {@code LivingEntity.swing} take the swing animation + a flag; this keeps the old call shape. */
public final class AutismSwing {
    private AutismSwing() {}

    public static void swing(LivingEntity entity, InteractionHand hand) {
        if (entity == null) return;
        SwingAnimation animation = entity.getItemInHand(hand).getOrDefault(DataComponents.ATTACK_ANIMATION, SwingAnimation.DEFAULT);
        entity.swing(hand, animation, true);
    }
}
