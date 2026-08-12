# Creative HUD

A small client-side [NeoForge](https://neoforged.net/) mod for Minecraft **1.21.1** that always shows a full hearts, hunger, and experience bar in creative mode — without ever updating from the player's real values.

## Features

- Always-full hearts (10 hearts) and hunger (10 drumsticks) in creative mode
- Full green experience bar with a configurable level number
- Static display: the bars never change based on actual health, hunger, or XP
- Ships as a single small jar; no dependencies besides NeoForge

## Requirements

- Minecraft 1.21.1
- NeoForge 21.1.248 (or a compatible 21.1.x build)

## Installation

1. Download `creativehud-1.0.0.jar` from the [Releases](https://github.com/Dino288/creative-hud/releases) page.
2. Place it in the `mods` folder of your NeoForge instance.
3. Launch the game and switch to creative mode.

## Configuration

On first launch the mod creates `config/creativehud-client.toml`:

| Setting    | Default | Description                                                     |
| ---------- | ------- | --------------------------------------------------------------- |
| `xpLevel`  | `20`    | Level number shown above the experience bar. Set to `0` to hide it. |

You can edit the file while the game is running, or change it in-game via **Mods → Creative HUD → Config**. Changes apply immediately, no restart needed.

## Building from source

Requires JDK 21 and the `libraries` folder of a NeoForge 1.21.1 installation.

```powershell
.\build.ps1 -Instance "C:\Users\you\curseforge\minecraft\Instances\Create But Mine"
```

The `-Libraries` parameter defaults to `C:\Users\you\curseforge\minecraft\Install\libraries`; point it elsewhere if your install differs.

Add `-Install` to also copy the built jar into that instance's `mods` folder:

```powershell
.\build.ps1 -Instance "C:\Users\you\curseforge\minecraft\Instances\Create But Mine" -Install
```

The build script locates `javac`/`jar` via `JAVA_HOME` (falls back to a bundled Adoptium JDK path), assembles the classpath from the instance's libraries, and outputs `dist\creativehud-1.0.0.jar`.

## How it works

The mod registers a GUI layer via `RegisterGuiLayersEvent` (drawn above all vanilla layers). When the player is in creative mode, it blits the vanilla heart, food, and experience-bar sprites at their exact vanilla positions, plus the configured level number. Since it only renders (and never reads health/hunger/XP state), the display stays permanently full.

## License

[MIT](LICENSE)
