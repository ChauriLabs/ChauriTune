# Chauri Tune (English)

Free, open-source (GNU GPL v3) Windows optimizer and everyday toolkit, with no ads: optimize your PC to the max, make the taskbar yours, and keep a resource monitor, cleanup, a music player, audio and brightness controls at hand. Made by **Chauri**. Version {VERSION}.

Community, help and new versions: **[Chauri Tune on Discord](https://chaurilabs.github.io/ChauriTune/discord/)** (the community speaks Spanish).

Chauri Tune leaves Windows 10 and 11 optimized right after a fresh install, and keeps it fast day to day: privacy, performance, processor and power plans, graphics card (NVIDIA, AMD and Intel), services, startup programs, taskbar, games, health checks, a live resource monitor with RAMMap-style memory tools, backup and repairs. Each of its 203 tweaks explains what it changes, and almost everything can be undone with one click. Every PC only sees the ones that work on its Windows: 201 on Windows 11 24H2 or later and 181 on Windows 10.

## How to use it

1. Extract the whole .zip into a folder (do not run it from inside the .zip).
2. Double-click **Iniciar-ChauriTune.bat** ("Start Chauri Tune"). Windows asks for administrator permission, because it changes system settings.
3. Start with the **Home** tab: answer a few questions and optimize with one button, or choose a profile in **Tweaks** and review everything before applying.

It opens in **simulation mode** the first time: you can try everything without changing anything. Before the first real change it offers to create a restore point.

The other files in the folder:

- **Rescate-ChauriTune.bat** ("Rescue"): undoes every change Chauri Tune recorded, without opening the window.
- **Autoprueba-ChauriTune.bat** ("Self-test"): goes through the whole tool in simulation mode and leaves a report on the Desktop.

## Day-to-day features

- **Taskbar:** 15 options in one group: icons on the left, ungrouped buttons with labels, small icons, "End task" on right-click, seconds in the clock, each monitor with its own windows, no Widgets, no Chat, no counters and more. They are Windows' own settings, nothing keeps running, the ones that are a matter of taste are never checked automatically, and undoing them brings back exactly what you had.
- **Quick panel** (click the icon next to the clock, or Ctrl + Alt + C): free RAM, delete temporary files, keep awake, keep a window always on top (also Ctrl + Alt + T), Windows light or dark theme, brightness (if your screen allows it), refresh rate, power plan, audio output, microphone, volume per app and one-click fixes.
- **Power plans built for your hardware:** they are set up from what Chauri Tune detects (processor, drives, graphics card and whether it is a laptop), with separate values for plugged in and battery. On Intel without E-cores and regular Ryzen they start from "Ultimate Performance". On Intel with P and E-cores, Ryzen X3D and dual-CCD Ryzen 9 they start from "Balanced", which is what Windows and the AMD driver need to send each game to the right cores. The card says what was detected and "See what changes" shows every value. There is only one Chauri Tune plan, so they do not pile up, and undoing it brings yours back. On laptops no plan is created: the "Balanced" one you already use is adjusted.
- **Sound for gaming** (Health): shows the bits and Hz your audio output works at. 48000 Hz is the recommended value, because almost every game mixes at that rate; going down to 44100 Hz does not add FPS. If the device confirms it accepts 48000 Hz, you switch with one click and go back to the exact previous format with another.
- **Games:** on the card of each installed game, **High-perf GPU** (Windows always uses the most powerful graphics card) and **No FSO** (turns off fullscreen optimizations) with one click, showing whether they are already on. Automatic game mode, anti-cheat aware.
- **Which program is using a file?** (Tools): for when Windows does not let you delete or move a file. It asks Windows (Restart Manager) and does not close anything.
- **Forgotten files** (Tools): downloads and temporary files larger than 500 MB, error dumps, previous Windows installations and caches. It only shows them, and the search can be canceled.
- **Windows network and environment** (Health): finds a proxy that was left on, sites blocked or redirected in the hosts file and PATH folders that no longer exist. Checking only reads, and anything you fix can be undone.
- **Deep cleanup** (Tools): measures and deletes what Windows and drivers leave behind (crash reports, driver installer leftovers, old logs, old driver versions, old restore points, Windows.old). **Largest files** shows the 30 biggest files on the drive.
- **Automatic tasks:** weekly temp cleanup, monthly deep cleanup, weekly health check and restore point, monthly review, low disk space alert, automatic light/dark theme, and an alert if a Windows update undid your optimizations.
- **Repairs:** DISM/SFC, network reset, Windows Update reset, icon cache, Store cache, chkdsk scan, time sync, search index rebuild, print queue, Compact OS. The ones tagged **(try)** target one specific cause and say which: the same problem can also come from a driver, the hardware or your internet provider.

## Requirements

Windows 11, or Windows 10 version 1809 or later (build 17763 or higher, including LTSC 2019 and LTSC 2021), and Windows PowerShell 5.1 (included in Windows). On Windows 10 the tweaks for features that only exist in Windows 11 are hidden. Windows 7 and 8.1 are not supported.

## Safety

- It does not connect to the internet on its own. It only does when you click something that needs it (installing programs with winget, the network test, opening a website).
- It does not disable or modify Windows Defender (it does not add exclusions either), the firewall or Windows Update.
- Advanced tweaks are never checked automatically.
- Each change saves the previous value so it can be undone from the **History** tab.
- Removing preinstalled apps and deep cleanup cannot be undone from the tool; they are marked that way. Removed apps can be reinstalled for free from the Microsoft Store.

### If Windows or the antivirus stops it

- **SmartScreen ("Windows protected your PC"):** click "More info" > "Run anyway".
- **The files are blocked:** right-click the .zip > Properties > check "Unblock" before extracting.
- **The antivirus flags it:** this sometimes happens with scripts that change Windows settings and ask for administrator rights. Do not disable your antivirus: check the SHA-256 fingerprint below, or upload the .zip to [VirusTotal](https://www.virustotal.com). The code is a single text file you can read.

### Verify the file was not modified

SHA-256 fingerprint of `ChauriTune.ps1` (English version {VERSION}):

```
{HASH}
```

In PowerShell: `Get-FileHash .\ChauriTune.ps1 -Algorithm SHA256`. If it does not match the fingerprint published by the author, do not run it.

## About the English version

The English version is built automatically from the same code as the Spanish one, with the texts from `idiomas/en.json`, so both always have the same features and fixes. File names (`Iniciar-ChauriTune.bat`, etc.), command-line parameters (`-Perfil`, `-Aplicar`, `-Listar`) and the names of the power plans it creates in Windows ("Chauri Tune Máximo", etc.) stay in Spanish.

Command line (PowerShell as administrator, without opening the window):

```
.\ChauriTune.ps1 -Ayuda                        (help)
.\ChauriTune.ps1 -Listar                       (list tweaks and their status)
.\ChauriTune.ps1 -Perfil gaming                (simulates: shows what it would do)
.\ChauriTune.ps1 -Perfil gaming -Aplicar       (applies for real)
.\ChauriTune.ps1 -DeshacerUltima               (undo the last optimization)
```

Profiles: `recomendados`, `basico`, `gaming`, `produccion` (content creation), `trabajo` (work), `minimo`.

## License

GNU General Public License version 3 (see LICENSE.txt). It is free software: you can use, study, modify and share it. If you distribute a copy or a modified version, it must stay open source, under this same license and with credit to the author, and modified versions must use a different name: "Chauri Tune" is the name of the original project. Versions up to 7.6 were released under the MIT license and remain under it.
