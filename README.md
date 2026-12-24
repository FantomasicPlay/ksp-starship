# KSP Starship

Starship and Super Heavy flight for Kerbal Space Program: launch, booster catch, ship entry, tower catch, and a broadcast-style overlay.

```
Ships/Script/           kOS flight scripts
GameData/               ModuleManager patch
overlay/                desktop overlay, C# and HTML
plugins/OverlayLink/    KSP plugin: live vehicle model and attitude for the overlay
LICENSES/               licence texts
```

## Requirements

| Mod | Version tested |
| --- | --- |
| KSP | 1.12.5 |
| kOS | 1.6.0.1 |
| Starship Expansion Project | 3.3.0 |
| Starship Launch Expansion | 0.6.0 |
| Trajectories | 2.4.5.4 |
| MechJeb 2 | 2.14.3 |
| ModuleManager | 4.2.3 |

Works with Starship Block 3 and Sol at Quarter scale.

## Install

1. Copy `Ships` and `GameData` into the KSP folder.
2. Install the OverlayLink plugin from a release, or build it as described below.
3. Start `KspOverlay.exe`. On the first run it opens the Windows folder picker: choose the folder that contains `KSP_x64.exe`. The choice is remembered.
4. Run the game in borderless mode, so the overlay can stay on top.

## Overlay keys

| Keys | Action |
| --- | --- |
| Ctrl+Alt+O | show or hide |
| Ctrl+Alt+F | change the KSP folder |
| Ctrl+Alt+Q | quit |

## Build

Overlay, with the .NET 8 SDK or newer:

```
dotnet publish overlay/KspOverlay.csproj -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -o build/overlay
```

Plugin, from Git Bash with the .NET SDK installed:

```
KSP="/c/path/to/Kerbal Space Program" bash plugins/OverlayLink/build.sh
```

## Credits and licence

The flight scripts are based on [KSP_Starship-kOS-Interface](https://github.com/Nubro24/KSP_Starship-kOS-Interface) by Janus92 and Nubro24, under GPL-3.0. Original files in this repository are under CC BY-NC-ND 4.0. `LICENSE.md` lists which files fall under which licence.
