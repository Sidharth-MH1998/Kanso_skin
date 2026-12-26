# Kansō

Kansō (簡素) is a Japanese-inspired Rainmeter skin suite for Windows. Five matching widgets form a vertical column designed for the left side of a 1440p display.

**[Download the Rainmeter installer](https://github.com/Sidharth-MH1998/Kanso_skin/releases/download/v1.0.0/Kanso_1.0.0.rmskin)** · [All releases](https://github.com/Sidharth-MH1998/Kanso_skin/releases)

## Widget previews

These renders use sample data to show the layout and finishes.

**Starter layout in Glass with Vermilion accents**

![Kansō’s five glass widgets stacked vertically, with two clocks, system usage, media controls, app shortcuts and power controls](docs/screenshots/starter-layout.png)

**Media, Launcher and Power in Paper**

![The Paper finish with a 24-band audio spectrum, six app shortcuts, battery status and four power buttons](docs/screenshots/media-and-controls.png)

## Install

1. Install [Rainmeter](https://www.rainmeter.net/) 4.5.28 or newer.
2. Open the downloaded .rmskin file and select **Install**.
3. Right-click the Greeting widget and select **Load all Kanso widgets**. You can also load each one individually under **Manage Rainmeter → Skins → Kanso**.

To install from source, clone this repository or extract its source ZIP. Copy the inner Kanso folder into your Rainmeter Skins directory, usually Documents\Rainmeter\Skins. Choose **Refresh all** in Rainmeter and load Greeting.

## Widgets

| Widget | Details |
| --- | --- |
| Greeting | Local time, New Delhi time, a personalized greeting and current weather |
| System | CPU, NVIDIA GPU, RAM and C: drive utilization |
| Media | Track title, artist, album, artwork, source app, playback and volume controls, and a 24-band audio spectrum |
| Launcher | Chrome, ChatGPT, Windows Terminal, VS Code, WhatsApp and Telegram |
| Power | Battery and charging status, with confirmation before Sleep, Lock, Restart or Shut down |

## Customize

- Use the two switches on Greeting to cycle **Paper, Glass, Clear and Frost** or pick a color palette. Frost uses translucent gradients and highlights.
- Edit UserName and WeatherCity in Kanso/Greeting/Greeting.ini. With WeatherCity blank, wttr.in estimates your location from your IP address.
- Edit the hardware labels in Kanso/System/System.ini to match your device. Live GPU utilization uses NVIDIA’s nvidia-smi utility and may be unavailable on other hardware.
- Launcher targets use Windows Start app IDs. Update the targets in Kanso/Launcher/Launcher.ini if an app was installed differently.
- Track information depends on the active Windows media session. Browser playback may show the browser’s name when Windows does not identify the website. The spectrum reacts to the default Windows audio output.

## Build the installer

From PowerShell in the repository folder, run:

    .\Build-Package.ps1

The package is written to dist/Kanso_1.0.0.rmskin.

