package autismclient.audit;

import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import org.junit.jupiter.api.Test;
import org.objectweb.asm.AnnotationVisitor;
import org.objectweb.asm.ClassReader;
import org.objectweb.asm.ClassVisitor;
import org.objectweb.asm.Opcodes;
import org.objectweb.asm.Type;

import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertTrue;

class MixinAuditTest {
    @Test
    void everyMixinApplies() throws Exception {
        java.lang.reflect.Method goto0 = org.spongepowered.asm.mixin.MixinEnvironment.class.getDeclaredMethod("gotoPhase", org.spongepowered.asm.mixin.MixinEnvironment.Phase.class);
        goto0.setAccessible(true);
        goto0.invoke(null, org.spongepowered.asm.mixin.MixinEnvironment.Phase.DEFAULT);
        System.out.println("AUDIT-PHASE " + org.spongepowered.asm.mixin.MixinEnvironment.getCurrentEnvironment().getPhase());
        ClassLoader loader = Thread.currentThread().getContextClassLoader();
        JsonObject config;
        try (InputStream in = loader.getResourceAsStream("autism.mixins.json")) {
            config = JsonParser.parseReader(new InputStreamReader(in)).getAsJsonObject();
        }
        String pkg = config.get("package").getAsString();
        Map<String, List<String>> targetToMixins = new LinkedHashMap<>();
        for (String section : new String[] {"mixins", "client"}) {
            if (!config.has(section)) continue;
            for (JsonElement e : config.getAsJsonArray(section)) {
                String mixin = pkg + "." + e.getAsString();
                for (String target : targetsOf(loader, mixin)) {
                    targetToMixins.computeIfAbsent(target, k -> new ArrayList<>()).add(mixin);
                }
            }
        }
        List<String> failures = new ArrayList<>();
        org.spongepowered.asm.mixin.transformer.IMixinTransformer transformer =
            (org.spongepowered.asm.mixin.transformer.IMixinTransformer) org.spongepowered.asm.mixin.MixinEnvironment.getCurrentEnvironment().getActiveTransformer();
        for (Map.Entry<String, List<String>> entry : targetToMixins.entrySet()) {
            byte[] bytes;
            try (InputStream in = loader.getResourceAsStream(entry.getKey().replace('.', '/') + ".class")) {
                if (in == null) {
                    failures.add("AUDIT-ABSENT target=" + entry.getKey());
                    continue;
                }
                bytes = in.readAllBytes();
            }
            try {
                byte[] out = transformer.transformClassBytes(entry.getKey(), entry.getKey(), bytes);
                if (out == bytes || java.util.Arrays.equals(out, bytes)) {
                    System.out.println("AUDIT-UNCHANGED target=" + entry.getKey());
                }
            } catch (Throwable t) {
                Throwable root = t;
                String detail = null;
                while (root != null) {
                    String m = String.valueOf(root.getMessage());
                    if (m.contains("autism")) detail = root.getClass().getSimpleName() + ": " + m;
                    root = root.getCause();
                }
                if (detail == null) detail = t.toString();
                failures.add("AUDIT-FAIL target=" + entry.getKey() + " :: " + detail.replace('\n', ' '));
            }
        }
        String[][] dump = {
            {"net.minecraft.client.renderer.GameRenderer","render|extract|update"},
            {"net.minecraft.client.renderer.LevelRenderer","render|extract"},
            {"net.minecraft.client.renderer.SubmitNodeCollection","submitModel"},
            {"net.minecraft.client.renderer.entity.EntityRenderer","shouldRender|getNameTag|affectedByCulling"},
            {"net.minecraft.client.gui.screens.inventory.AbstractContainerScreen","slotClicked"},
            {"net.minecraft.client.Camera","update|extract|alignWithEntity"},
            {"net.minecraft.client.renderer.Panorama","."},
            {"net.minecraft.client.player.LocalPlayer","tick|pick|getViewVector|Yaw|Rot"},
            {"net.minecraft.client.renderer.extract.LevelExtractor","extractVisible|isEntityVisible|shouldRender"},
            {"net.minecraft.world.level.block.BedBlock","fall|Fall"},
            {"net.minecraft.world.level.block.Block","fall|Fall"},
            {"net.fabricmc.fabric.impl.client.keymapping.KeyMappingRegistryImpl","."},
            {"net.minecraft.client.renderer.entity.state.EntityRenderState","."},
            {"net.minecraft.client.gui.components.PanoramaRenderer","."},
        };
        for (String[] d : dump) {
            try {
                Class<?> c = Class.forName(d[0], false, loader);
                for (java.lang.reflect.Method m : c.getDeclaredMethods()) {
                    if (m.getName().matches(".*(" + d[1] + ").*")) System.out.println("AUDIT-SIG " + d[0] + " " + m);
                }
            } catch (Throwable t) { System.out.println("AUDIT-SIG-ERR " + d[0] + " " + t); }
        }
        for (String cn : new String[]{"net.minecraft.client.renderer.state.level.CameraRenderState","net.minecraft.client.renderer.LevelRenderer"}) {
            try {
                for (java.lang.reflect.Field f : Class.forName(cn, false, loader).getDeclaredFields()) System.out.println("AUDIT-FLD " + cn + " " + f);
            } catch (Throwable t) { System.out.println("AUDIT-FLD-ERR " + t); }
        }
        for (String cn : new String[]{"net.minecraft.client.renderer.Panorama","net.minecraft.client.player.LocalPlayer","net.minecraft.client.player.AbstractClientPlayer","net.minecraft.client.player.ClientInput"}) {
            try (InputStream in = loader.getResourceAsStream(cn.replace('.', '/') + ".class")) {
                if (in == null) continue;
                org.objectweb.asm.tree.ClassNode node = new org.objectweb.asm.tree.ClassNode();
                new org.objectweb.asm.ClassReader(in).accept(node, 0);
                for (org.objectweb.asm.tree.MethodNode mn : node.methods) {
                    for (org.objectweb.asm.tree.AbstractInsnNode in2 : mn.instructions) {
                        if (in2 instanceof org.objectweb.asm.tree.MethodInsnNode mi
                            && (cn.endsWith("Panorama") ? mi.name.equals("blit") : (mi.name.equals("getYRot") || mi.name.equals("getXRot") || mi.name.equals("getViewVector")))) {
                            System.out.println("AUDIT-INV " + cn + "." + mn.name + mn.desc + " -> " + mi.owner + "." + mi.name + mi.desc);
                        }
                    }
                }
            } catch (Throwable t) { System.out.println("AUDIT-INV-ERR " + t); }
        }
        failures.forEach(System.out::println);
        System.out.println("AUDIT-SUMMARY targets=" + targetToMixins.size() + " failed=" + failures.size());
        assertTrue(failures.isEmpty(), failures.size() + " mixin targets failed");
    }

    private static Set<String> targetsOf(ClassLoader loader, String mixinClass) throws Exception {
        Set<String> out = new LinkedHashSet<>();
        try (InputStream in = loader.getResourceAsStream(mixinClass.replace('.', '/') + ".class")) {
            if (in == null) {
                System.out.println("AUDIT-MISSING mixin class " + mixinClass);
                return out;
            }
            new ClassReader(in).accept(new ClassVisitor(Opcodes.ASM9) {
                @Override
                public AnnotationVisitor visitAnnotation(String descriptor, boolean visible) {
                    if (!descriptor.equals("Lorg/spongepowered/asm/mixin/Mixin;")) return null;
                    return new AnnotationVisitor(Opcodes.ASM9) {
                        @Override
                        public AnnotationVisitor visitArray(String name) {
                            return new AnnotationVisitor(Opcodes.ASM9) {
                                @Override
                                public void visit(String n, Object value) {
                                    if (value instanceof Type type) out.add(type.getClassName());
                                    else if (value instanceof String s) out.add(s.replace('/', '.'));
                                }
                            };
                        }
                    };
                }
            }, ClassReader.SKIP_CODE);
        }
        return out;
    }
}
