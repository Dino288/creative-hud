package dev.luke4.creativehud;

import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.Font;
import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.entity.player.Player;
import net.neoforged.bus.api.IEventBus;
import net.neoforged.fml.ModContainer;
import net.neoforged.fml.common.Mod;
import net.neoforged.fml.config.ModConfig;
import net.neoforged.neoforge.client.event.RegisterGuiLayersEvent;

@Mod("creativehud")
public class CreativeHud {
    public static final String MODID = "creativehud";

    private static final ResourceLocation HEART_CONTAINER = ResourceLocation.withDefaultNamespace("hud/heart/container");
    private static final ResourceLocation HEART_FULL = ResourceLocation.withDefaultNamespace("hud/heart/full");
    private static final ResourceLocation FOOD_EMPTY = ResourceLocation.withDefaultNamespace("hud/food_empty");
    private static final ResourceLocation FOOD_FULL = ResourceLocation.withDefaultNamespace("hud/food_full");
    private static final ResourceLocation EXPERIENCE_BAR_BACKGROUND = ResourceLocation.withDefaultNamespace("hud/experience_bar_background");
    private static final ResourceLocation EXPERIENCE_BAR_PROGRESS = ResourceLocation.withDefaultNamespace("hud/experience_bar_progress");

    public CreativeHud(IEventBus modBus, ModContainer modContainer) {
        modContainer.registerConfig(ModConfig.Type.CLIENT, CreativeHudConfig.SPEC);
        modBus.addListener(CreativeHud::onRegisterGuiLayers);
    }

    private static void onRegisterGuiLayers(RegisterGuiLayersEvent event) {
        event.registerAboveAll(
            ResourceLocation.fromNamespaceAndPath(MODID, "full_health_hunger"),
            (graphics, delta) -> renderFullBars(graphics)
        );
    }

    private static void renderFullBars(GuiGraphics graphics) {
        Minecraft mc = Minecraft.getInstance();
        Player player = mc.player;
        if (player == null) return;
        if (mc.screen != null) return;
        if (mc.options.hideGui) return;
        if (!player.getAbilities().instabuild) return;

        int width = graphics.guiWidth();
        int height = graphics.guiHeight();
        int y = height - 39;
        int heartLeft = width / 2 - 91;
        int foodRight = width / 2 + 91;

        for (int i = 0; i < 10; i++) {
            int hx = heartLeft + i * 8;
            graphics.blitSprite(HEART_CONTAINER, hx, y, 9, 9);
            graphics.blitSprite(HEART_FULL, hx, y, 9, 9);

            int fx = foodRight - i * 8 - 9;
            graphics.blitSprite(FOOD_EMPTY, fx, y, 9, 9);
            graphics.blitSprite(FOOD_FULL, fx, y, 9, 9);
        }

        int barX = width / 2 - 91;
        int barY = height - 29;
        graphics.blitSprite(EXPERIENCE_BAR_BACKGROUND, barX, barY, 182, 5);
        graphics.blitSprite(EXPERIENCE_BAR_PROGRESS, barX, barY, 182, 5);

        int level = CreativeHudConfig.XP_LEVEL.get();
        if (level > 0) {
            String text = Integer.toString(level);
            Font font = mc.font;
            int textX = (width - font.width(text)) / 2 + 1;
            int textY = height - 35;
            graphics.drawString(font, text, textX, textY, 0x80FF20, false);
        }
    }
}
