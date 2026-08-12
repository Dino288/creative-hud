package dev.luke4.creativehud;

import net.neoforged.neoforge.common.ModConfigSpec;

public final class CreativeHudConfig {
    public static final ModConfigSpec.Builder BUILDER = new ModConfigSpec.Builder();

    public static final ModConfigSpec.IntValue XP_LEVEL = BUILDER
        .comment(
            "Level number shown above the experience bar in creative mode.",
            "Set to 0 to hide the number."
        )
        .defineInRange("xpLevel", 20, 0, 2000);

    public static final ModConfigSpec SPEC = BUILDER.build();

    private CreativeHudConfig() {
    }
}
