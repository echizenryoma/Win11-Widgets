# Win11 Widgets

[简体中文](README.zh-CN.md) · [Changelog](CHANGELOG.md)

Windows 11 style desktop widgets for **Rainmeter 5.0 or later**.

**Version:** 1.1.6  
**Author:** ketamine, based on Win10 Widgets by TJ Markham.

![Win11 Widgets preview](Windows-11-Widgets.jpg)

## Widgets

Date and time, weather, battery, wireless-device batteries, volume,
WiFi, disk space, CPU, memory, disk activity, network activity, GPU usage,
combined performance monitors, layout switching and dragging controls.

## Requirements

- Windows 11 and 64-bit Rainmeter 5.0 or later.
- Windows PowerShell for the bundled helper launchers.
- Internet access for weather and automatic location lookup.
- Supported hardware for wireless-device battery readings.

## Install

If you're upgrading, back up your installed `Win11 Widgets` folder first.
Reinstalling can reset settings saved in the skin files, including the weather
location, layout and background style.

Double-click the `.rmskin` file and follow Rainmeter's installer. If you have
the source files, [build the installer](#build-an-installer) first.

For manual installation, copy this repository's widget folders and `@Resources`
into `Documents\Rainmeter\Skins\Win11 Widgets`. In Rainmeter, choose Refresh all,
then load the widgets you want. The skin folder should be named `Win11 Widgets`.

## Personalize your widgets

| Setting | Where to change it | What follows Windows |
| --- | --- | --- |
| Language | Settings → Time & language → Language & region → Regional format | Widget menus, labels, weather conditions and help use Simplified Chinese for `zh-CN`, `zh-SG` and `zh-Hans` locales. Other locales use English. |
| Date | Control Panel → Region → Formats → Long date | All four DateTime sizes use the Windows long date. Include the weekday in that format to show it. |
| Light or Dark | Settings → Personalization → Colors → Choose your mode | In Custom mode, cards follow the default **app** mode. The wind direction arrow matches the text color. |
| Accent | Settings → Personalization → Colors → Accent color | Card borders, highlighted text, progress bars and selected icons use the Windows palette. Performance graphs keep their distinct resource colors. |

Allow about five seconds for a theme change. If a regional format change is not
visible, refresh the skin in Rainmeter.

Right-click a widget to choose **Normal**, **Opaque**, **Clear**, **Blur** or
**Acrylic** for the whole suite. This choice survives theme changes. DateTime's
12/24-hour preference applies to all four sizes. Lock and Layout Switcher have
their own icon color options.

## Build an installer

From the repository root, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-Package.ps1
```

Output: `dist\Win11 Widgets 1.1.6.rmskin`.

`RMSKIN.ini` supplies the package version, author and minimum Rainmeter version.
The build script includes the complete runtime assets and required RMSKIN footer.
It excludes tests, build output and repository metadata from the installer.

## Verify changes

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\Test-Rainmeter5.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\@Resources\Scripts\Test-BackdropScaling.ps1
```

The first script loads all 52 variants in an isolated Rainmeter instance. It
checks theme colors, translations, the date format, extra drive labels, the
wind arrow, Unicode data, volume sound paths and network text
clipping. The second script checks backdrop scaling.

Use `-RainmeterExe` if Rainmeter is installed outside `C:\Program Files\Rainmeter`.
To exercise specific settings in the temporary copy, run these commands in PowerShell.

```powershell
.\Tests\Test-Rainmeter5.ps1 -Theme Light -WidgetLocale zh-CN
.\Tests\Test-Rainmeter5.ps1 -Theme Dark -WidgetLocale en-US
```

The test overrides leave Windows settings unchanged. The suite's external
helpers and web requests are stubbed. Check live weather, hardware, visual
alignment and audio feedback on the desktop.

## Source layout

| Path | Contents |
| --- | --- |
| `@Resources/` | Shared styles, variables, templates, backdrop helper and tools |
| `@Resources/English.inc`, `@Resources/Chinese.inc` | Matching keys for widget text |
| `@Resources/Scripts/theme.lua` | Applies the Windows palette and selects the language. Regenerates `@Resources/theme.inc` when settings change. |
| Widget folders | Rainmeter INI variants and widget-specific Lua/C#/PowerShell |
| `Tests/` | Isolated Rainmeter 5 verification |
| `Build-Package.ps1` | Installer build script |
| `RMSKIN.ini` | Package metadata |
| `CHANGELOG.md` | Release history |
| `Rainmeter 5 migration.md` | Migration details and compatibility notes |
| `Display scaling.md` | DPI setup and troubleshooting |

## License and credits

The widget metadata declares Creative Commons BY-NC-SA 4.0. See [LICENSE.md](LICENSE.md).
Third-party tools retain their own licenses and attribution files.
