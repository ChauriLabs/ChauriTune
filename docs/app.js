/* Chauri Tune 8.0 · sitio web: temas en vivo, ES | EN, galería con capturas en Oscuro y Claro, verificador SHA-256,
   preguntas frecuentes, consultas a GitHub y botones de copiar.
   Sin dependencias. El español sale del propio HTML; acá están los textos en inglés. */
(function () {
  'use strict';

  var REPO = 'https://github.com/ChauriLabs/ChauriTune';
  // Con la versión en la dirección: «latest» deja de funcionar apenas se publica una versión con otro nombre de archivo
  var DESCARGA = REPO + '/releases/download/v8.0/';
  var VT = {
    es: 'https://www.virustotal.com/gui/file/efdaa26d5e013edbe117dcdf523f3412b35c81e635ff5600696825765b35069d',
    en: 'https://www.virustotal.com/gui/file/4bb065e390ef44f7f725393d6b81f27e8d8cb8e2b81c20282feaf9b159aa743d'
  };
  // Enlaces que cambian con el idioma elegido (data-enlace)
  var ENLACES = {
    es: { zip: DESCARGA + 'ChauriTune-8.0.zip', vt: VT.es, repo: REPO },
    en: { zip: DESCARGA + 'ChauriTune-8.0-English.zip', vt: VT.en, repo: REPO }
  };
  // Las huellas SHA-256 oficiales de la versión 8.0: los .zip y, de cada uno, los archivos que se ejecutan
  var HUELLAS = {
    'efdaa26d5e013edbe117dcdf523f3412b35c81e635ff5600696825765b35069d': { archivo: 'ChauriTune-8.0.zip', idioma: 'es' },
    '4bb065e390ef44f7f725393d6b81f27e8d8cb8e2b81c20282feaf9b159aa743d': { archivo: 'ChauriTune-8.0-English.zip', idioma: 'en' },
    'ea04de06aa102e79a3837d9716a6c980f4e760a6e9abd7842ac3b205b83ce14c': { archivo: 'ChauriTune.ps1', idioma: 'es' },
    'efd56e43763e0c2c72d87c9976dbfce9829e74ad69fd295a09ce95dedb5606a4': { archivo: 'ChauriTune.ps1', idioma: 'en' },
    '6a1fba396efe4acb287221eeb1aac4fecf20c93eb4582faab31ed13701b3c044': { archivo: 'Iniciar-ChauriTune.bat', idioma: 'es' },
    '20b5d070bd5f8c126f4f89114df91d6cef904cb935b68f304c61f50478b132f1': { archivo: 'Rescate-ChauriTune.bat', idioma: 'es' },
    'c3657fb726da3bfee6188b3e53f86f74346b8ab4ae5a0cbd0f5093450053d7aa': { archivo: 'Autoprueba-ChauriTune.bat', idioma: 'es' },
    '07523bbc1aacc5432e0198aa6e102a3c7a28e2d7577b587ed2589e7eb051a690': { archivo: 'Iniciar-ChauriTune.bat', idioma: 'en' },
    'c1a634d53ef104f1cfd0122b611680c1ad79f0294800335388621806556bd9cf': { archivo: 'Rescate-ChauriTune.bat', idioma: 'en' },
    '0ba8b0dbd26fc760cd26c22594dde48a438e4087fd665e225ad8cc42ee8a4165': { archivo: 'Autoprueba-ChauriTune.bat', idioma: 'en' }
  };
  var TEMAS = ['oscuro', 'medianoche', 'claro', 'cereza', 'esmeralda'];
  var NOMBRES_TEMA = {
    es: { oscuro: 'Oscuro', medianoche: 'Medianoche', claro: 'Claro', cereza: 'Cereza', esmeralda: 'Esmeralda' },
    en: { oscuro: 'Dark', medianoche: 'Midnight', claro: 'Light', cereza: 'Cherry', esmeralda: 'Emerald' }
  };
  var SUFIJO_ICONO = { cereza: '-cereza', esmeralda: '-esmeralda' };
  var LIMITE = 100 * 1024 * 1024; // los archivos oficiales pesan menos de 3 MB
  var MAX_RESULTADOS = 8;

  var EN = {
    _titulo: 'Chauri Tune 8.0 · Free, open-source optimizer for Windows 10 and 11',
    _descripcion: 'Optimize Windows 10 and 11 without breaking anything: a single .ps1 file you can read, no installer, no telemetry of its own and changes you can undo. Free and open source (GPLv3).',
    saltar: 'Skip to content',
    marcaAria: 'Chauri Tune, back to top',
    navAria: 'Sections',
    navFunciones: 'Features',
    navCapturas: 'Screenshots',
    navTransparencia: 'Transparency',
    navVerificar: 'Verify',
    navDescargar: 'Download',
    temaPrefijo: 'Theme:',
    temaLeyenda: 'Page theme, with the same colors as the app',
    temaOscuro: 'Dark',
    temaMedianoche: 'Midnight',
    temaClaro: 'Light',
    temaCereza: 'Cherry',
    temaEsmeralda: 'Emerald',
    heroEtiqueta: 'Version 8.0 · Free and open source (GPLv3)',
    heroTitulo: 'Optimize Windows 10 and 11 without breaking anything',
    heroLead: 'A complete optimizer that fits in <strong>a single <code>.ps1</code> file you can read</strong>: no installer, no telemetry of its own, and changes you can undo.',
    heroDescargar: 'Download Chauri Tune 8.0',
    heroPeso: 'ChauriTune-8.0-English.zip · 633 KB',
    heroCodigo: 'View the source code',
    heroNota: 'For Windows 11 and Windows 10 (1809 or later), with the PowerShell that comes with Windows. Before opening it, <a href="#verificar">check the SHA-256 fingerprint</a> or look at its <a data-enlace="vt" href="https://www.virustotal.com/gui/file/4bb065e390ef44f7f725393d6b81f27e8d8cb8e2b81c20282feaf9b159aa743d">VirusTotal scan</a>.',
    altHero: 'Chauri Tune in advanced mode: the Home tab with the status ring, the last optimization and the PC’s hardware',
    altHeroPanel: 'The quick panel next to the clock, with its tiles',
    funcionesAnte: 'Main features',
    funcionesTitulo: 'Simple to start, complete when you need it',
    funcionesIntro: 'Optimize in two minutes by answering a few questions, or review tweak by tweak. Switch between the two modes whenever you want (Ctrl + M).',
    f1Titulo: 'Simple mode',
    f1Dato: 'Up to 6 questions · 1 button',
    f1Texto: 'A jargon-free assistant decides what suits you: what you use the PC for and whether you use Bluetooth, a printer, Xbox, Copilot or a VPN. Questions your hardware already answers are skipped.',
    f1a: '“Optimize now” creates a restore point and applies everything.',
    f1b: 'A “Before and after” card (startup, processes, services, memory and disk space) ready to export as an image and share.',
    f1c: '“Undo the last optimization” in one click.',
    verCaptura: 'See screenshot',
    f2Titulo: 'Advanced mode',
    f2Dato: '203 explained tweaks',
    f2Texto: 'Privacy, performance, processor, graphics card, network and maintenance. Each tweak says whether it suits your PC and whether it is safe, and “See what changes ›” shows the exact change. You only see the ones that apply to your Windows and your hardware.',
    f2a: 'Basic, Gaming, Content creation, Work and Minimal profiles, plus your own (exportable to another PC).',
    f2b: 'Program installer with winget, and an uninstaller that checks that programs are really gone.',
    f2c: 'Startup and Services: what starts with Windows, with essential services protected and a way back.',
    f2d: 'Starts in simulation mode: you see what it would do without changing anything.',
    f3Titulo: 'Quick panel next to the clock',
    f3Dato: '≈ 14–35 MB in the tray · 0% processor',
    f3Texto: 'When you close the window, Chauri Tune can stay next to the clock using very little memory. One click on its icon opens a Windows 11-style panel in your theme’s colors.',
    f3a: 'Tiles you rearrange by dragging one onto another; the gear lets you pick which ones to show.',
    f3b: 'Audio, microphone, brightness and display refresh rate (Hz) one click away.',
    f3c: 'Keep the PC awake, Windows light or dark theme and a window always on top (Ctrl + Alt + T).',
    f3d: 'Mini monitor, music player and Free RAM at hand. Ctrl + Alt + C opens it from any program.',
    f4Titulo: 'Games and Match mode',
    f4Dato: '1 click to play · everything goes back afterwards',
    f4Texto: 'Match mode gets the PC ready to play: high-performance power plan, maximum refresh rate, no notifications and, if needed, the standby memory cleared. When you finish, everything goes back to how it was.',
    f4a: 'On each installed game: “High-perf GPU” (always the most powerful card) and “No FSO” (no fullscreen optimizations).',
    f4b: 'Match mode closes only what you choose and restores everything, even after a power outage.',
    f4c: 'Presentation mode: a desktop without icons or notifications to share your screen or stream.',
    f4d: 'Never touches the priority of games with anti-cheat.',
    capturasAnte: 'Screenshots',
    capturasTitulo: 'This is Chauri Tune 8.0',
    capturasIntro: 'Pick a screen and see it in Dark or Light. They are real screenshots of the app, with sample data where needed.',
    galeriaAria: 'Chauri Tune screens',
    gModoSimple: 'Simple mode',
    gInicio: 'Home',
    gAjustes: 'Tweaks',
    gInstalar: 'Install',
    gDesinstalar: 'Uninstall',
    gPanel: 'Quick panel',
    gMonitor: 'Mini monitor',
    altModoSimple: 'Simple mode: the PC already optimized, with the status ring, the button to answer again and the before and after',
    altInicio: 'Home in advanced mode: status ring, last optimization and the PC’s hardware',
    altAjustes: 'Tweaks: the Taskbar group, with what each option does, whether it is safe and “See what changes ›”',
    altInstalar: 'Install: utilities with checkboxes, including PowerToys and Sysinternals Suite, packs and search',
    altDesinstalar: 'Uninstall: list of programs, games and Store apps with size and date',
    altPanel: 'Quick panel: Free RAM, Match mode, Keep awake, Always on top, Display, Brightness, Windows theme, sound, monitor and more tiles',
    altMonitor: 'Mini monitor: processor, memory, graphics card and temperatures, with buttons to free RAM and delete temp files',
    cModoSimple: 'Simple mode: your PC’s status, the assistant and the before and after, without jargon.',
    cInicio: 'Home: at a glance, how many improvements are active, the last optimization and your PC’s hardware.',
    cAjustes: 'Tweaks, showing the Taskbar group: each one says whether it suits you, whether it is safe, whether it can be undone from the app and exactly what it changes.',
    cInstalar: 'Install: programs by category and packs with winget, Windows’ official installer.',
    cDesinstalar: 'Uninstall: programs, games and Store apps with search, filters and their real size.',
    cPanel: 'Quick panel next to the clock: tiles in the theme’s colors that you rearrange by dragging. “Brightness” only shows up if your screen allows it.',
    cMonitor: 'Mini monitor: a small window with processor, memory, graphics card and temperatures. Closed, it uses nothing.',
    transAnte: 'Transparency',
    transTitulo: 'Everything is visible, almost everything can be undone',
    transIntro: 'Chauri Tune is a single text file, <code>ChauriTune.ps1</code>, neither obfuscated nor encrypted: you can read it in Notepad before running it. To open faster, it compiles a small part of that same file (written in C#) on your PC and saves it as <code>nativo-….dll</code> in a folder only administrators can modify.',
    t1Titulo: 'Restore point',
    t1Texto: 'Before the first real change it creates a Windows restore point: the last resort if something goes wrong (<code>rstrui.exe</code>).',
    t2Texto: 'It saves the exact original value of every tweak in <code>C:\\ProgramData\\ChauriTune\\respaldo.json</code>, with a copy in case of a power cut. From <strong>History</strong> you undo each tweak or all of them at once.',
    t3Texto: 'If the window doesn’t open, double-click <code>Rescate-ChauriTune.bat</code> (“Rescue”) to undo every recorded change without opening the interface.',
    t4Titulo: 'Helper scripts in plain text',
    t4Texto: '<code>Iniciar-ChauriTune.bat</code>, <code>Rescate-ChauriTune.bat</code> and <code>Autoprueba-ChauriTune.bat</code> are plain text, just like the <code>.ps1</code>: open them and read what they do before using them.',
    noHaceTitulo: 'What Chauri Tune does not do',
    nh1: 'It doesn’t connect to the internet on its own and has no telemetry: it only goes online when you ask (winget, Windows Update or the network test).',
    nh2: 'It doesn’t touch Windows Defender, the firewall or Windows Update: it neither disables them nor adds exclusions.',
    nh3: 'It doesn’t interfere with games or with processes protected by anti-cheat.',
    nh4: 'Advanced tweaks are never checked automatically and ask for confirmation.',
    nh5: 'The few things that can’t be undone (removing preinstalled apps, OneDrive and cleanups) are marked before you apply them.',
    vtTitulo: 'VirusTotal scans',
    vtTexto: 'Each version 8.0 package has its own report on VirusTotal. The address is the file’s SHA-256 fingerprint: the same one the verifier below recognizes.',
    vtEs: 'VirusTotal · ChauriTune-8.0.zip (Spanish)',
    vtEn: 'VirusTotal · ChauriTune-8.0-English.zip (English)',
    vtNota: 'Some antivirus programs distrust scripts that ask for administrator rights and change Windows settings: it’s a common false alarm with optimizers. Don’t disable your antivirus: compare the fingerprint and, if you want, read the code.',
    verifAnte: 'SHA-256 verifier',
    verifTitulo: 'Check that your download is the official one',
    verifIntro: 'Drag the <code>.zip</code> (or the files inside it) into the box. The fingerprint is calculated in your browser with the Web Crypto API: <strong>the file is not uploaded anywhere</strong>.',
    zonaTitulo: 'Drop the file here',
    zonaSub: 'or',
    zonaBoton: 'Choose a file',
    zonaAyuda: 'It recognizes the official version 8.0 files in both languages: the .zip, ChauriTune.ps1 and the three .bat files.',
    huellasNota: 'The fingerprints and the downloads come from the same GitHub account: they reveal a copy that is damaged, modified or downloaded from another site. For a second opinion, check the VirusTotal report.',
    huellasTitulo: 'Official fingerprints (version 8.0)',
    hEs: 'Spanish',
    hEn: 'English',
    copiar: 'Copy',
    copiarZipEs: 'Copy the fingerprint of ChauriTune-8.0.zip',
    copiarZipEn: 'Copy the fingerprint of ChauriTune-8.0-English.zip',
    copiarPs1Es: 'Copy the fingerprint of the Spanish ChauriTune.ps1',
    copiarPs1En: 'Copy the fingerprint of the English ChauriTune.ps1',
    psTitulo: 'Or with PowerShell',
    psTexto: 'Open PowerShell in the folder where you downloaded it and compare the result with the official fingerprints:',
    cmdZip: 'Get-FileHash .\\ChauriTune-8.0-English.zip -Algorithm SHA256',
    copiarCmdZip: 'Copy the command for the .zip',
    copiarCmdPs1: 'Copy the command for ChauriTune.ps1',
    psNota: 'If the fingerprint doesn’t match one of the official ones, don’t run it: download it again from this page or from GitHub.',
    descAnte: 'Download',
    descTitulo: 'Download Chauri Tune 8.0',
    descIntro: 'Free, with no accounts or installers. Pick the app’s language: both packages have the same features.',
    tuIdioma: 'Your language',
    paqEs: 'Spanish',
    paqEn: 'English',
    pesoEs: '672 KB · 688,075 bytes',
    pesoEn: '633 KB · 648,021 bytes',
    descargarEs: 'Download in Spanish',
    descargarEn: 'Download in English',
    todasVersiones: 'All versions (Releases)',
    codigoGitHub: 'Source code on GitHub',
    cambios: 'Changelog (in Spanish)',
    pasosTitulo: 'How to start',
    paso1: 'Before extracting: right-click the <code>.zip</code> › <strong>Properties</strong> › check <strong>Unblock</strong> › <strong>OK</strong>. That way Windows won’t stop you with warnings.',
    paso2: 'Extract the whole .zip into a folder: <code>ChauriTune.ps1</code> and <code>Iniciar-ChauriTune.bat</code> must stay together.',
    paso3: 'Double-click <code>Iniciar-ChauriTune.bat</code> (“Start Chauri Tune”) and accept the administrator prompt. File names stay in Spanish.',
    paso4: 'Choose <strong>Simple</strong> or <strong>Advanced</strong>. Advanced mode starts in <strong>simulation mode</strong>: it changes nothing until you turn it off.',
    reqTitulo: 'Requirements',
    req1: 'Windows 11, or Windows 10 version 1809 or later (build 17763), Home or Pro.',
    req2: 'The Windows PowerShell 5.1 that comes with Windows: nothing to install.',
    req3: 'It doesn’t work on Windows 7 or 8.1.',
    smartscreen: 'If <strong>“Windows protected your PC”</strong> appears: <strong>More info</strong> › <strong>Run anyway</strong>. If you unblocked the <code>.zip</code> before extracting it, it won’t appear.',
    pieAria: 'Project links',
    pieLicencia: 'Made by Chauri. Free software under the GNU GPL v3 license.',
    pieAfiliacion: 'Independent project: not affiliated with or endorsed by Microsoft. Program names and trademarks belong to their owners.',
    piePrivacidad: 'This page uses no cookies or analytics: it only stores the theme and language you pick in your browser.',
    pieReleases: 'Releases',
    pieDiscord: 'Community on Discord (in Spanish)',
    pieCafecito: 'Buy me a coffee (Cafecito, Argentina)',
    pieKofi: 'Support on Ko-fi',
    navPreguntas: 'FAQ',
    fbTitulo: 'The taskbar your way',
    fbDato: '15 options · nothing left running',
    fbTexto: 'Everything about the taskbar in one group, with options Windows 10 and 11 already include. What you had is saved and, if you undo it, it comes back exactly the same.',
    fba: 'Icons and Start button on the left, ungrouped buttons with labels, and small icons.',
    fbb: '“End task” on right-click, seconds in the clock, and each monitor with its own windows.',
    fbc: 'No Widgets, Chat, counters or flashing, if you don’t want them.',
    fbd: 'The ones that are a matter of taste are never checked automatically.',
    fuTitulo: 'Everyday utilities',
    fuDato: 'Only when you ask for them',
    fuTexto: 'What you usually look for in separate programs, built on Windows’ own features and with nothing to install.',
    fua: 'Which program is using a file?: for when Windows won’t let you delete or move it.',
    fub: 'Forgotten files: downloads over 500 MB, dumps, Windows.old and caches. It finds and shows them, it doesn’t delete.',
    fuc: 'Windows network and environment: a proxy left on, the hosts file and PATH folders that no longer exist.',
    fud: 'In Install, Microsoft’s suites: PowerToys and Sysinternals.',
    gJuegos: 'Games',
    altJuegos: 'Games: each installed game with its platform and its “High-perf GPU” and “No FSO” buttons',
    cJuegos: 'Games: for each installed game, always use the most powerful graphics card or turn off fullscreen optimizations, in one click and with a way back.',
    pregAnte: 'FAQ',
    pregTitulo: 'What to know before you use it',
    pregIntro: 'Short answers, based on what the code does and on what we measured.',
    consTitulo: 'Do you have a question or suggestion?',
    consTexto: 'Write it here and GitHub opens with everything filled in: all that’s left is to review and confirm.',
    cons1: 'Fill in the title and, if you want, the details.',
    cons2: 'GitHub opens in another tab with your message already written and labeled.',
    cons3: 'Review it and confirm. The answer reaches you there.',
    consCategoria: 'Category',
    catPregunta: 'Question',
    catSugerencia: 'Suggestion',
    catProblema: 'Something isn’t working',
    consWindows: 'Your Windows',
    consTituloCampo: 'Short title',
    consObligatorio: '(required)',
    consTituloEj: 'E.g. How do I group the taskbar buttons again?',
    consDetalle: 'Details',
    consOpcional: '(optional)',
    consDetalleEj: 'Tell us what you want to do or what happened, with the name of the tweak if you have it.',
    consEnviar: 'Open on GitHub',
    consDiscord: 'Ask on Discord',
    consSinCuenta: 'No GitHub account? You don’t need one on Discord (the community speaks Spanish).',
    consPrivacidad: 'This page doesn’t send or store what you write: it only builds the link. On GitHub your message is public: don’t include personal data.',
    piePreguntas: 'FAQ and questions',
    q_ps1: 'Why a single .ps1 file instead of an .exe program?',
    a_ps1: '<p>Because you can read it before giving it permissions. <code>ChauriTune.ps1</code> is a single plain-text file, neither obfuscated nor encrypted: open it in Notepad and see what it changes and how it undoes it. With a closed <code>.exe</code>, all you can do is trust whoever made it.</p><p>It is also easier to check: the published SHA-256 fingerprint is that same file’s. The only compiled part is a small piece of C#, so it opens faster, and it is built on your PC from the same <code>.ps1</code>.</p>',
    q_smartscreen: 'How do I open it if Windows stops me, and how do I know it is the original?',
    a_smartscreen: '<ol><li>Check the <code>.zip</code>’s SHA-256 fingerprint with <a href="#verificar">the verifier on this page</a> or with <code>Get-FileHash</code>, and look at its <a data-enlace="vt" href="https://www.virustotal.com/gui/file/4bb065e390ef44f7f725393d6b81f27e8d8cb8e2b81c20282feaf9b159aa743d">VirusTotal report</a>.</li><li>Right-click the <code>.zip</code> › <strong>Properties</strong> › check <strong>Unblock</strong> › <strong>OK</strong>, and extract all of it into a folder.</li><li>Double-click <code>Iniciar-ChauriTune.bat</code>. If <strong>“Windows protected your PC”</strong> appears, click <strong>More info</strong> › <strong>Run anyway</strong>.</li></ol><p>SmartScreen shows that warning because the program is free and has no commercial signature, which is paid for every year. Don’t disable your antivirus to use it and, if the fingerprint doesn’t match, don’t run it.</p>',
    q_anticheat: 'Can I get banned? Does it work with anti-cheat, Xbox and Game Pass?',
    a_anticheat: '<p>Chauri Tune changes normal Windows settings: it doesn’t get into games, it doesn’t touch their files or memory, and it uses no drivers of its own or global keyboard or mouse hooks. It never changes the priority of games with anti-cheat (Vanguard, FACEIT, EAC, BattlEye, EA Javelin and others).</p><p>Some anti-cheats require Secure Boot or virtualization-based security (VBS). The tweak that turns it off is an advanced one, it is never checked automatically, and the app warns you if it finds a game that needs Secure Boot. If you use Xbox or Game Pass, say so in the assistant: it leaves their services as they are.</p>',
    q_deshacer: 'How do I undo what I changed?',
    a_deshacer: '<p>Before every change, the exact original value is saved in <code>C:\\ProgramData\\ChauriTune\\respaldo.json</code>. With it you can:</p><ul><li>Undo one tweak, or all of them, from <strong>History</strong>.</li><li>Click <strong>Undo the last optimization</strong> on Home.</li><li>If the window doesn’t open, double-click <code>Rescate-ChauriTune.bat</code> (“Rescue”): it undoes everything recorded without opening the interface.</li></ul><p>It also offers to create a Windows restore point before the first change. The few things that can’t be undone (removing preinstalled apps, OneDrive and cleanups) are marked before you apply them.</p>',
    q_compatible: 'Does it work on laptops, on Windows 10 and on the latest versions of Windows 11?',
    a_compatible: '<p>Yes. It works on Windows 11 (including 24H2, 25H2 and Insider builds) and on Windows 10 version 1809 or later, Home or Pro. Out of 203 tweaks, each PC sees the ones that work on its Windows: 201 on Windows 11 24H2 or later and 181 on Windows 10.</p><p>On laptops it doesn’t recommend anything that uses battery for no good reason and, if your device uses Modern Standby, it suggests the Windows Power mode instead of its own plan. On Windows Insider it doesn’t check the telemetry tweak automatically, because Insider needs it.</p>',
    q_consumo: 'How much does it use next to the clock? Can I use it without keeping it open?',
    a_consumo: '<p>Measured on our test PC: about 14 MB of RAM right after it hides, 35 MB after two minutes and 0% processor when idle. Memory can go up for a while (we have seen 140 MB) and it is compacted again every time you close the panel or the window.</p><p>You don’t have to keep it either: when you close the window, choose <strong>Exit</strong> and the tweaks stay applied with nothing running. Something only stays in the background if you turn on an automatic feature, and you can see and turn off all of them in <strong>Tools › Automatic tasks</strong>.</p>',
    q_barra: 'How does the taskbar customization work? Does it slow the PC down?',
    a_barra: '<p>It uses Windows’ own options: align to the left, ungroup buttons, small icons, “End task” on right-click, seconds in the clock, each monitor with its own windows, no Widgets or Chat, and more. It doesn’t replace the taskbar or leave any program running, so performance doesn’t change. The only one that makes the clock work a little more is showing the seconds, and its description says so.</p><p>Each PC sees the ones that exist in its version of Windows, the ones that are a matter of taste are never checked automatically and, when you undo them, you get back what you had.</p>',
    ficha1: '1 .ps1 file',
    ficha1b: 'Plain text, no installer',
    ficha2: '203 tweaks',
    ficha2b: 'Explained one by one',
    ficha3: 'Reversible',
    ficha3b: 'Saves the original value',
    ficha4: '0 connections of its own',
    ficha4b: 'No telemetry',
    ficha5: '14–35 MB in the tray',
    ficha5b: '0% usage when idle',
    altRecEstado: 'The PC’s status: a ring with the percentage, the active improvements and the main button',
    altPlaca: 'The “Before and after” image the app builds for sharing',
    altRecAjuste: 'A tweak with what it does, whether it is safe and “See what changes”',
    altRecBarra: 'The “Taskbar aligned to the left” tweak',
    altRecPanel: 'The quick panel open next to the clock',
    altRecJuegos: 'Six detected games, with their platform and the “High-perf GPU” and “No FSO” buttons',
    altRecArchivo: 'The tool that tells you which program is using a file',
    capturasTema: 'Screenshot theme',
    gRecursos: 'Monitor',
    gSalud: 'Health',
    gAntes: 'Before and after',
    altRecursos: 'Resource monitor: processor, memory, graphics card, disk and network with their history, and the temperatures',
    cRecursos: 'Resource monitor: what your PC is using, with a minute of history and the temperatures. It only measures while you are looking (sample values).',
    altSalud: 'Health: the result of the check with a ring and one card per topic, what is fine and what needs a look',
    cSalud: 'Health: disks, devices, memory and errors from the last 30 days, with what to do in each case (sample data).',
    altAntes: 'The “Before and after” image: startup, processes, services, memory and disk space, with how much each one improved',
    cAntes: 'Before and after: the image the app builds from your own measurements, ready to share (sample values here).',
    cmpAnte: 'Why a single .ps1',
    cmpTitulo: 'A file you can read, compared with a closed .exe',
    cmpIntro: 'The difference isn’t the promise, it’s being able to check it. This is what each one looks like if you open it in a text editor before giving it permissions.',
    cmpCodigoAria: 'A Chauri Tune tweak, exactly as it is written in the file',
    cmpCodigo: '<span class="l">@{ <span class="c-k">Id</span> = <span class="c-s">\'ui-izquierda\'</span>; <span class="c-k">Grupo</span> = <span class="c-s">\'Taskbar\'</span>; <span class="c-k">Explorer</span> = <span class="c-v">$true</span></span><span class="l">   <span class="c-k">Nombre</span> = <span class="c-s">\'Taskbar aligned to the left\'</span></span><span class="l">   <span class="c-k">Desc</span> = <span class="c-s">\'Moves the Start button and icons to the left, like in Windows 10.\'</span></span><span class="l">   <span class="c-k">Acciones</span> = @( (AccReg <span class="c-v">$adv</span> <span class="c-s">\'TaskbarAl\'</span> <span class="c-m">0</span> <span class="c-s">\'DWord\'</span> <span class="c-m">22000</span>) ) }</span>',
    cmpSi: '<strong>You understand it before running it.</strong> This tweak writes a single registry value: <code>TaskbarAl</code>.',
    cmpExe: 'optimizer.exe',
    cmpNo: '<strong>It is compiled.</strong> To know what it touches, you have to take it apart or trust whoever made it.',
    cmpCol0: 'What to look at',
    cmpCol1: 'Chauri Tune, one .ps1',
    cmpCol2: 'A closed .exe optimizer',
    cmp1: 'Before you run it',
    cmp1a: 'You open it in Notepad and read every change.',
    cmp1b: 'It is compiled: all you can do is trust whoever made it.',
    cmp2: 'What it changes in Windows',
    cmp2a: '“See what changes ›” shows the exact key, service or task behind each tweak.',
    cmp2b: 'Depends on the program: many only show a button and a result.',
    cmp3: 'How it is undone',
    cmp3a: 'It saves the original value of each tweak and, if the window doesn’t open, there is <code>Rescate-ChauriTune.bat</code>.',
    cmp3b: 'Depends on the program: some only offer a restore point.',
    cmp4: 'Internet connection',
    cmp4a: 'None on its own: winget, Windows Update or the network test, only when you ask.',
    cmp4b: 'You can’t tell from the outside: you have to watch the connection to know.',
    cmp5: 'What stays on the PC',
    cmp5a: 'The <code>.ps1</code>, a folder in ProgramData and whatever you turn on. There is no installer.',
    cmp5b: 'It usually gets installed, and sometimes adds services or programs that start with Windows.',
    cmp6: 'How you check it',
    cmp6a: 'The SHA-256 fingerprint is that of the very file you read, with its VirusTotal report.',
    cmp6b: 'The digital signature says who made it, not what it does.',
    cmpNota: 'Not every .exe is the same: some are serious and open source. Here you don’t have to take anyone’s word for it, because the file you run is the one you can read.'
  };

  // Mensajes que arma el verificador y los botones de copiar
  var MSG = {
    es: {
      calculando: 'Calculando la huella…',
      ok: 'Coincide con la huella oficial de {archivo} ({idioma}).',
      okSolo: 'Esto comprueba solo este archivo: para todo el paquete, soltá el .zip.',
      no: 'No coincide con ninguna huella oficial de Chauri Tune 8.0. No lo ejecutes: bajalo de nuevo desde esta página o desde GitHub.',
      otro: 'Este archivo no está en la lista: acá se comprueban el .zip, ChauriTune.ps1 y los .bat. No quiere decir que tenga algo malo.',
      muchos: 'Se comprobaron solo los primeros {n} archivos.',
      grande: 'Es demasiado grande para ser Chauri Tune: los archivos oficiales pesan menos de 3 MB.',
      error: 'No se pudo leer el archivo.',
      sinCripto: 'Este navegador no permite calcular la huella acá. Usá el comando Get-FileHash de esta sección.',
      copiado: 'Copiado',
      copiadoAviso: 'Copiado al portapapeles.',
      noCopiado: 'No se pudo copiar: seleccioná el texto y copialo a mano.',
      consFalta: 'Escribí un título breve para poder abrir la consulta.',
      consAbierta: 'Se abrió GitHub en otra pestaña con tu consulta. Si no la ves,',
      consEnlace: 'abrila desde acá',
      consCortada: 'El detalle era muy largo para un enlace: quedó copiado entero para que lo pegues en GitHub.',
      consCortadaMucho: 'El detalle era muy largo hasta para GitHub: quedaron copiados los primeros 60.000 caracteres. Para mandarlo entero, guardalo en un .txt y arrastralo a la consulta.',
      consNoCopiada: 'El detalle era muy largo para un enlace y el navegador no dejó copiarlo: copialo a mano desde este formulario y pegalo en GitHub.',
      consPegar: 'El texto completo quedó copiado: pegalo acá.',
      consPegarFalta: 'Falta el resto del texto: copialo desde el formulario de la web y pegalo acá.',
      consPie: 'Enviado desde la web de Chauri Tune 8.0',
      idiomas: { es: 'español', en: 'inglés' }
    },
    en: {
      calculando: 'Calculating the fingerprint…',
      ok: 'Matches the official fingerprint of {archivo} ({idioma}).',
      okSolo: 'This checks only this file: for the whole package, drop the .zip.',
      no: 'It doesn’t match any official Chauri Tune 8.0 fingerprint. Don’t run it: download it again from this page or from GitHub.',
      otro: 'This file is not on the list: the .zip, ChauriTune.ps1 and the .bat files are checked here. It doesn’t mean there is anything wrong with it.',
      muchos: 'Only the first {n} files were checked.',
      grande: 'Too large to be Chauri Tune: the official files are under 3 MB.',
      error: 'The file could not be read.',
      sinCripto: 'This browser can’t calculate the fingerprint here. Use the Get-FileHash command in this section.',
      copiado: 'Copied',
      copiadoAviso: 'Copied to the clipboard.',
      noCopiado: 'Couldn’t copy: select the text and copy it manually.',
      consFalta: 'Write a short title so your message can be opened.',
      consAbierta: 'GitHub opened in another tab with your message. If you don’t see it,',
      consEnlace: 'open it from here',
      consCortada: 'The details were too long for a link: the full text was copied so you can paste it on GitHub.',
      consCortadaMucho: 'The details were too long even for GitHub: the first 60,000 characters were copied. To send it all, save it as a .txt file and drag it into the issue.',
      consNoCopiada: 'The details were too long for a link and the browser didn’t allow copying them: copy them by hand from this form and paste them on GitHub.',
      consPegar: 'The full text was copied: paste it here.',
      consPegarFalta: 'The rest of the text is missing: copy it from the form on the website and paste it here.',
      consPie: 'Sent from the Chauri Tune 8.0 website',
      idiomas: { es: 'Spanish', en: 'English' }
    }
  };

  var raiz = document.documentElement;
  var idioma = raiz.getAttribute('lang') === 'en' ? 'en' : 'es';
  var tema = raiz.getAttribute('data-tema') || 'oscuro';
  var resultados = [];
  var sobraron = false;
  var originales = new Map();
  var tituloOriginal = document.title;
  var metaDesc = document.querySelector('meta[name="description"]');
  var descOriginal = metaDesc ? metaDesc.getAttribute('content') : '';

  function $(sel, base) { return (base || document).querySelector(sel); }
  function $$(sel, base) { return Array.prototype.slice.call((base || document).querySelectorAll(sel)); }

  // ---- Idioma ----
  function guardarOriginales() {
    $$('[data-t]').forEach(function (el) { originales.set(el, { t: el.textContent }); });
    $$('[data-t-html]').forEach(function (el) { originales.set(el, { h: el.innerHTML }); });
    $$('[data-t-attr]').forEach(function (el) {
      var o = originales.get(el) || {};
      o.a = {};
      el.getAttribute('data-t-attr').split(';').forEach(function (par) {
        var nombre = par.split(':')[0];
        o.a[nombre] = el.getAttribute(nombre);
      });
      originales.set(el, o);
    });
  }
  function textoDe(el) {
    var k = el.getAttribute('data-t');
    return idioma === 'en' && EN[k] != null ? EN[k] : originales.get(el).t;
  }
  function traducir() {
    var en = idioma === 'en';
    $$('[data-t]').forEach(function (el) { el.textContent = textoDe(el); });
    $$('[data-t-html]').forEach(function (el) {
      var k = el.getAttribute('data-t-html');
      el.innerHTML = en && EN[k] != null ? EN[k] : originales.get(el).h; // textos fijos de este archivo, nunca datos del usuario
    });
    $$('[data-t-attr]').forEach(function (el) {
      var o = originales.get(el);
      el.getAttribute('data-t-attr').split(';').forEach(function (par) {
        var p = par.split(':');
        var v = en && EN[p[1]] != null ? EN[p[1]] : o.a[p[0]];
        if (v == null) el.removeAttribute(p[0]); else el.setAttribute(p[0], v);
      });
    });
  }
  function aplicarIdioma(nuevo, guardar) {
    idioma = nuevo === 'en' ? 'en' : 'es';
    raiz.setAttribute('lang', idioma);
    traducir();
    document.title = idioma === 'en' ? EN._titulo : tituloOriginal;
    if (metaDesc) metaDesc.setAttribute('content', idioma === 'en' ? EN._descripcion : descOriginal);
    $$('[data-enlace]').forEach(function (a) {
      var u = ENLACES[idioma][a.getAttribute('data-enlace')];
      if (u) a.setAttribute('href', u);
    });
    $$('[data-idioma]').forEach(function (b) { b.setAttribute('aria-pressed', String(b.getAttribute('data-idioma') === idioma)); });
    $$('[data-solo]').forEach(function (el) { el.hidden = el.getAttribute('data-solo') !== idioma; });
    $$('[data-vt]').forEach(function (a) { a.classList.toggle('btn-principal', a.getAttribute('data-vt') === idioma); });
    $$('[data-paquete]').forEach(function (c) { c.classList.toggle('actual', c.getAttribute('data-paquete') === idioma); });
    ponerNombreTema();
    pintarResultados();
    ponerCapturas();
    escribirDatosPreguntas();
    pintarErrorConsulta();
    pintarEstadoConsulta();
    raiz.classList.remove('idioma-pendiente');
    if (guardar) { try { localStorage.setItem('ct-idioma', idioma); } catch (e) { /* sin almacenamiento */ } }
  }

  // ---- Tema ----
  function ponerNombreTema() {
    var n = $('#temaNombre');
    if (n) n.textContent = NOMBRES_TEMA[idioma][tema];
  }
  // La portada, las tarjetas y el panel van en los cinco temas (con CSS o data-temas); la galería, en Oscuro o en Claro
  var capturas = null; // lo elegido solo para la galería; null = como la página
  function ponerCaptura(img, t) {
    var base = 'assets/' + img.getAttribute('data-cap') + '-' + t + (idioma === 'en' ? '-en' : '');
    var anchos = img.getAttribute('data-anchos');
    anchos = anchos ? anchos.split(',') : null;
    var src = base + (anchos ? '-' + anchos[0] : '') + '.webp';
    if (img.getAttribute('src') === src) return;
    if (img.closest('[hidden]')) img.loading = 'lazy'; // las que no se ven se bajan después, de a una
    if (anchos) img.setAttribute('srcset', anchos.map(function (a) { return base + '-' + a + '.webp ' + a + 'w'; }).join(', '));
    img.setAttribute('src', src);
  }
  function ponerCapturas() {
    var g = $('#galeria'), t = capturas || (tema === 'claro' ? 'claro' : 'oscuro');
    if (g) g.setAttribute('data-capturas', t);
    $$('.segmentos button').forEach(function (b) { b.setAttribute('aria-pressed', String(b.getAttribute('data-capturas') === t)); });
    $$('img[data-cap]').forEach(function (img) { ponerCaptura(img, img.hasAttribute('data-temas') ? tema : t); });
    adelantarCapturas();
  }
  // Con la galería cerca, el resto de las pantallas se baja de a una: pasar de una a otra es inmediato
  var galeriaCerca = false, turno = 0;
  function adelantarCapturas() {
    if (!galeriaCerca || (navigator.connection && navigator.connection.saveData)) return;
    var yo = ++turno, cola = $$('#galeria img[data-cap]');
    (function otra() {
      var img = cola.shift();
      if (!img || yo !== turno) return;
      img.loading = 'eager';
      img.decode().then(otra, otra);
    })();
  }
  // Cambio con un fundido corto, si el navegador puede y Windows no pide menos movimiento
  function conFundido(f) {
    if (!document.startViewTransition || document.hidden || window.matchMedia('(prefers-reduced-motion: reduce)').matches) { f(); return; }
    var v = document.startViewTransition(f), nada = function () {};
    v.ready.catch(nada);
    v.finished.catch(nada);
  }
  function aplicarTema(nuevo, guardar) {
    tema = TEMAS.indexOf(nuevo) >= 0 ? nuevo : 'oscuro';
    raiz.setAttribute('data-tema', tema);
    var r = $('input[name="tema"][value="' + tema + '"]');
    if (r) r.checked = true;
    ponerNombreTema();
    document.querySelectorAll('link[rel="icon"]').forEach(function (i) {
      i.setAttribute('href', 'assets/favicon' + (SUFIJO_ICONO[tema] || '') + (i.type ? '.svg' : '.ico'));
    });
    var meta = $('meta[name="theme-color"]');
    if (meta) meta.setAttribute('content', getComputedStyle(raiz).getPropertyValue('--header').trim());
    capturas = null;
    ponerCapturas();
    if (guardar) { try { localStorage.setItem('ct-tema', tema); } catch (e) { /* sin almacenamiento */ } }
  }
  function iniciarMenuTema() {
    var btn = $('#btnTema'), menu = $('#menuTema'), caja = $('#tema');
    if (!btn || !menu || !caja) return;
    function abrir(si) {
      menu.hidden = !si;
      btn.setAttribute('aria-expanded', String(si));
      if (si) {
        var r = $('input:checked', menu) || $('input', menu);
        if (r) r.focus();
      }
    }
    function cerrarYVolver() { abrir(false); btn.focus(); }
    btn.addEventListener('click', function () { abrir(menu.hidden); });
    // Con el teclado (flechas) el tema cambia en vivo; con el mouse, además se cierra el menú
    menu.addEventListener('change', function (e) {
      if (e.target && e.target.name === 'tema') conFundido(function () { aplicarTema(e.target.value, true); });
    });
    menu.addEventListener('click', function (e) {
      if (e.detail > 0 && e.target.closest('label')) setTimeout(cerrarYVolver, 0);
    });
    menu.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); cerrarYVolver(); }
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && !menu.hidden) cerrarYVolver();
    });
    document.addEventListener('click', function (e) {
      if (!menu.hidden && !caja.contains(e.target)) abrir(false);
    });
    caja.addEventListener('focusout', function (e) {
      if (!menu.hidden && e.relatedTarget && !caja.contains(e.relatedTarget)) abrir(false);
    });
  }

  // ---- Galería ----
  function iniciarGaleria() {
    var g = $('#galeria'), lista = $('#galeria [role="tablist"]');
    if (!lista) return;
    var tabs = $$('[role="tab"]', lista);
    function panel(t) { return document.getElementById(t.getAttribute('aria-controls')); }
    function activar(tab, enfocar) {
      g.classList.add('usada');
      tabs.forEach(function (t) {
        var si = t === tab;
        t.setAttribute('aria-selected', String(si));
        t.tabIndex = si ? 0 : -1;
        panel(t).hidden = !si;
      });
      if (enfocar) tab.focus();
      if (lista.scrollWidth > lista.clientWidth) {
        lista.scrollLeft = tab.offsetLeft - (lista.clientWidth - tab.offsetWidth) / 2;
      }
    }
    tabs.forEach(function (t) {
      t.addEventListener('click', function () { activar(t, false); });
      t.addEventListener('pointerenter', function () { $('img', panel(t)).loading = 'eager'; });
    });
    lista.addEventListener('keydown', function (e) {
      var i = tabs.indexOf(document.activeElement);
      if (i < 0) return;
      var n = null;
      if (e.key === 'ArrowRight' || e.key === 'ArrowDown') n = (i + 1) % tabs.length;
      else if (e.key === 'ArrowLeft' || e.key === 'ArrowUp') n = (i - 1 + tabs.length) % tabs.length;
      else if (e.key === 'Home') n = 0;
      else if (e.key === 'End') n = tabs.length - 1;
      if (n !== null) { e.preventDefault(); activar(tabs[n], true); }
    });
    // Al costado, la lista es vertical; en pantallas angostas pasa arriba
    var angosta = window.matchMedia('(max-width: 960px)');
    function orientar() { lista.setAttribute('aria-orientation', angosta.matches ? 'horizontal' : 'vertical'); }
    angosta.addEventListener('change', orientar);
    orientar();
    // Oscuro | Claro: cambia solo las capturas. La que se ve se prepara antes, así no aparece a medio cargar
    var pedido = 0;
    $$('.segmentos button', g).forEach(function (b) {
      b.addEventListener('click', function () {
        var nuevo = b.getAttribute('data-capturas'), yo = ++pedido;
        if (nuevo === g.getAttribute('data-capturas')) return;
        var copia = $('.pantalla:not([hidden]) img[data-cap]', g).cloneNode();
        copia.loading = 'eager';
        ponerCaptura(copia, nuevo);
        Promise.race([copia.decode().catch(function () {}), new Promise(function (ok) { setTimeout(ok, 700); })]).then(function () {
          if (yo === pedido) conFundido(function () { capturas = nuevo; ponerCapturas(); });
        });
      });
    });
    if ('IntersectionObserver' in window) {
      var o = new IntersectionObserver(function (es) {
        if (!es.some(function (e) { return e.isIntersecting; })) return;
        o.disconnect();
        galeriaCerca = true;
        adelantarCapturas();
      }, { rootMargin: '300px 0px' });
      o.observe(g);
    }
    $$('[data-ir]').forEach(function (a) {
      a.addEventListener('click', function () {
        var t = document.getElementById('tab-' + a.getAttribute('data-ir'));
        if (t) activar(t, false);
      });
    });
  }

  // ---- Menú: marca la sección que se está viendo ----
  function iniciarMenuActivo() {
    if (!('IntersectionObserver' in window)) return;
    var enlaces = $$('.nav a');
    var o = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (!e.isIntersecting) return;
        var id = '#' + (e.target.getAttribute('data-nav') || e.target.id);
        enlaces.forEach(function (a) {
          if (a.getAttribute('href') === id) a.setAttribute('aria-current', 'true'); else a.removeAttribute('aria-current');
        });
      });
    }, { rootMargin: '-40% 0px -59% 0px' });
    $$('main > section[id]').forEach(function (s) { o.observe(s); });
  }

  // ---- Verificador SHA-256 (todo en el navegador: el archivo no sale de tu PC) ----
  function hex(buf) {
    var b = new Uint8Array(buf), s = '';
    for (var i = 0; i < b.length; i++) s += (b[i] < 16 ? '0' : '') + b[i].toString(16);
    return s;
  }
  function leer(f) {
    if (f.arrayBuffer) return f.arrayBuffer();
    return new Promise(function (ok, mal) {
      var fr = new FileReader();
      fr.onload = function () { ok(fr.result); };
      fr.onerror = function () { mal(fr.error); };
      fr.readAsArrayBuffer(f);
    });
  }
  function calcular(f, r) {
    if (!(window.crypto && window.crypto.subtle && window.crypto.subtle.digest)) {
      r.estado = 'sinCripto'; pintarResultados(); return Promise.resolve();
    }
    if (f.size > LIMITE) { r.estado = 'grande'; pintarResultados(); return Promise.resolve(); }
    return leer(f)
      .then(function (buf) { return window.crypto.subtle.digest('SHA-256', buf); })
      .then(function (d) {
        r.hash = hex(d);
        r.oficial = Object.prototype.hasOwnProperty.call(HUELLAS, r.hash) ? HUELLAS[r.hash] : null;
        // Un LEEME, una licencia o cualquier otra cosa no es "peligroso": simplemente no se comprueba acá. Nunca da verde.
        r.estado = r.oficial ? 'ok' : (/\.(zip|ps1|bat|cmd|exe|msi|vbs|js|scr|com)$/i.test(r.nombre) ? 'no' : 'otro');
      })
      .catch(function () { r.estado = 'error'; })
      .then(pintarResultados);
  }
  function verificar(lista) {
    var todos = Array.prototype.slice.call(lista || []);
    var archivos = todos.slice(0, MAX_RESULTADOS);
    var cadena = Promise.resolve();
    sobraron = todos.length > archivos.length;
    archivos.forEach(function (f) {
      var r = { nombre: f.name, tam: f.size, estado: 'calculando' };
      resultados.unshift(r);
      cadena = cadena.then(function () { return calcular(f, r); });
    });
    if (resultados.length > MAX_RESULTADOS) resultados.length = MAX_RESULTADOS;
    pintarResultados();
    return cadena;
  }
  function tamano(n) {
    var loc = idioma === 'en' ? 'en-US' : 'es-AR';
    if (n < 1024) return new Intl.NumberFormat(loc).format(n) + ' bytes';
    if (n < 1024 * 1024) return new Intl.NumberFormat(loc).format(Math.round(n / 1024)) + ' KB';
    return new Intl.NumberFormat(loc, { maximumFractionDigits: 1 }).format(n / 1048576) + ' MB';
  }
  function icono(id) {
    var ns = 'http://www.w3.org/2000/svg';
    var svg = document.createElementNS(ns, 'svg');
    svg.setAttribute('class', 'ic');
    svg.setAttribute('aria-hidden', 'true');
    var use = document.createElementNS(ns, 'use');
    use.setAttribute('href', '#' + id);
    svg.appendChild(use);
    return svg;
  }
  function pintarResultados() {
    var ul = $('#resultados');
    if (!ul) return;
    var m = MSG[idioma];
    ul.textContent = '';
    resultados.forEach(function (r) {
      var li = document.createElement('li');
      li.className = 'resultado ' + (r.estado === 'ok' || r.estado === 'calculando' || r.estado === 'otro' ? r.estado : 'no');
      li.setAttribute('data-estado', r.estado);
      var cab = document.createElement('p');
      cab.className = 'resultado-archivo';
      var nombre = document.createElement('strong');
      nombre.textContent = r.nombre; // el nombre lo eligió el usuario: siempre como texto
      var peso = document.createElement('span');
      peso.textContent = ' · ' + tamano(r.tam);
      cab.appendChild(nombre);
      cab.appendChild(peso);
      var est = document.createElement('p');
      est.className = 'estado';
      var txt;
      if (r.estado === 'ok') {
        txt = m.ok.replace('{archivo}', r.oficial.archivo).replace('{idioma}', m.idiomas[r.oficial.idioma]) + (/\.zip$/.test(r.oficial.archivo) ? '' : ' ' + m.okSolo);
        est.appendChild(icono('i-check'));
      } else if (r.estado === 'calculando') {
        txt = m.calculando;
      } else if (r.estado === 'otro') {
        txt = m.otro;
        est.appendChild(icono('i-info'));
      } else {
        txt = m[r.estado] || m.error;
        est.appendChild(icono('i-cruz'));
      }
      var t = document.createElement('span');
      t.textContent = txt;
      est.appendChild(t);
      li.appendChild(cab);
      li.appendChild(est);
      if (r.hash) {
        // Corte posible a la mitad: en pantallas angostas la huella queda en dos partes iguales (y se copia entera)
        var c = document.createElement('code');
        c.className = 'hash';
        c.appendChild(document.createTextNode(r.hash.slice(0, 32)));
        c.appendChild(document.createElement('wbr'));
        c.appendChild(document.createTextNode(r.hash.slice(32)));
        li.appendChild(c);
      }
      ul.appendChild(li);
    });
    if (sobraron) {
      var aviso = document.createElement('li');
      aviso.className = 'nota-chica';
      aviso.textContent = m.muchos.replace('{n}', MAX_RESULTADOS);
      ul.appendChild(aviso);
    }
  }
  function iniciarVerificador() {
    var zona = $('#zona'), input = $('#archivo');
    if (!zona || !input) return;
    ['dragenter', 'dragover'].forEach(function (tipo) {
      zona.addEventListener(tipo, function (e) {
        e.preventDefault();
        if (e.dataTransfer) e.dataTransfer.dropEffect = 'copy';
        zona.classList.add('encima');
      });
    });
    zona.addEventListener('dragleave', function (e) {
      if (!e.relatedTarget || !zona.contains(e.relatedTarget)) zona.classList.remove('encima');
    });
    zona.addEventListener('drop', function (e) {
      e.preventDefault();
      zona.classList.remove('encima');
      if (e.dataTransfer && e.dataTransfer.files && e.dataTransfer.files.length) verificar(e.dataTransfer.files);
    });
    input.addEventListener('change', function () {
      if (input.files && input.files.length) verificar(input.files);
      input.value = '';
    });
    // Un archivo soltado fuera del recuadro no reemplaza la página (arrastrar texto a un campo sigue funcionando)
    function sinReemplazar(e) {
      var t = e.dataTransfer && e.dataTransfer.types;
      if (t && Array.prototype.indexOf.call(t, 'Files') >= 0) e.preventDefault();
    }
    window.addEventListener('dragover', sinReemplazar);
    window.addEventListener('drop', sinReemplazar);
  }

  // ---- Copiar ----
  function copiarViejo(texto) {
    var ta = document.createElement('textarea');
    ta.value = texto;
    ta.setAttribute('readonly', '');
    ta.style.position = 'fixed';
    ta.style.top = '-1000px';
    document.body.appendChild(ta);
    ta.select();
    var ok = false;
    try { ok = document.execCommand('copy'); } catch (e) { ok = false; }
    document.body.removeChild(ta);
    return ok;
  }
  function copiarTexto(texto) {
    if (navigator.clipboard && window.isSecureContext) {
      return navigator.clipboard.writeText(texto).then(function () { return true; }, function () { return copiarViejo(texto); });
    }
    return Promise.resolve(copiarViejo(texto));
  }
  function anunciar(texto) {
    var a = $('#anuncio');
    if (!a) return;
    a.textContent = '';
    setTimeout(function () { a.textContent = texto; }, 30);
  }
  function iniciarCopiar() {
    document.addEventListener('click', function (e) {
      var b = e.target.closest('[data-copiar], [data-copiar-texto]');
      if (!b) return;
      var texto = b.getAttribute('data-copiar-texto');
      if (texto == null) {
        var el = $(b.getAttribute('data-copiar'));
        texto = el ? el.textContent.trim() : '';
      }
      copiarTexto(texto).then(function (ok) {
        var s = $('[data-t]', b);
        b.setAttribute('data-copiado', ok ? 'si' : 'no');
        if (s && ok) {
          s.textContent = MSG[idioma].copiado;
          clearTimeout(b._vuelta);
          b._vuelta = setTimeout(function () { s.textContent = textoDe(s); b.removeAttribute('data-copiado'); }, 2000);
        }
        anunciar(ok ? MSG[idioma].copiadoAviso : MSG[idioma].noCopiado);
      });
    });
  }

  // ---- Preguntas frecuentes ----
  function abrirPregunta(item, si) {
    item.classList.toggle('abierta', si);
    $('.pregunta-boton', item).setAttribute('aria-expanded', String(si));
  }
  function iniciarPreguntas() {
    var lista = $('#listaPreguntas');
    if (!lista) return;
    var items = $$('.pregunta', lista);
    var botones = $$('.pregunta-boton', lista);
    items.forEach(function (it, i) { abrirPregunta(it, i === 0); });
    lista.addEventListener('click', function (e) {
      var b = e.target.closest('.pregunta-boton');
      if (!b) return;
      var it = b.closest('.pregunta');
      abrirPregunta(it, !it.classList.contains('abierta'));
    });
    // Con el teclado, las flechas pasan de una pregunta a otra
    lista.addEventListener('keydown', function (e) {
      var i = botones.indexOf(document.activeElement);
      if (i < 0) return;
      var n = null;
      if (e.key === 'ArrowDown') n = (i + 1) % botones.length;
      else if (e.key === 'ArrowUp') n = (i - 1 + botones.length) % botones.length;
      else if (e.key === 'Home') n = 0;
      else if (e.key === 'End') n = botones.length - 1;
      if (n !== null) { e.preventDefault(); botones[n].focus(); }
    });
    // Un enlace directo a una pregunta (#faq-…) la abre
    function desdeDireccion() {
      var it = document.getElementById(location.hash.slice(1));
      if (it && it.classList.contains('pregunta')) abrirPregunta(it, true);
    }
    window.addEventListener('hashchange', desdeDireccion);
    desdeDireccion();
  }
  // Datos estructurados (FAQPage) con el mismo texto y el mismo idioma que se ven en la página
  function textoPlano(el) {
    var c = el.cloneNode(true);
    $$('p, li', c).forEach(function (n) { n.appendChild(document.createTextNode(' ')); });
    return c.textContent.replace(/\s+/g, ' ').trim();
  }
  function escribirDatosPreguntas() {
    var s = $('#faqDatos');
    if (!s) return;
    var datos = { '@context': 'https://schema.org', '@type': 'FAQPage', inLanguage: idioma, mainEntity: [] };
    $$('.pregunta').forEach(function (p) {
      datos.mainEntity.push({
        '@type': 'Question',
        name: textoPlano($('.pregunta-boton', p)),
        acceptedAnswer: { '@type': 'Answer', text: textoPlano($('.respuesta-texto', p)) }
      });
    });
    s.textContent = JSON.stringify(datos, null, 1).replace(/</g, '\\u003c');
  }

  // ---- Consultas: arma el enlace a GitHub con el formulario completo. Esta página no envía ni guarda nada ----
  // La etiqueta la pone la plantilla de cada categoría (.github/ISSUE_TEMPLATE): así funciona para cualquier cuenta.
  var PLANTILLAS = { pregunta: 'pregunta.yml', sugerencia: 'sugerencia.yml', problema: 'problema.yml' };
  var LARGO_MAXIMO = 7500; // GitHub rechaza las direcciones más largas; se cuenta como queda si antes hay que iniciar sesión
  var LARGO_DETALLE = 60000; // GitHub acepta 65536 caracteres por consulta; el resto es el pie y el aviso
  var consulta = { falta: false, url: '', cortada: false, copiada: false, mucho: false };

  // Fuera los caracteres de control y los que cambian el sentido de la escritura; un espacio invisible después de @ y de #número
  // evita que un registro pegado mencione a desconocidos o enlace a otras consultas. Los correos y los colores (#fff) no cambian.
  function limpiar(t) {
    return t.replace(/\r\n?/g, '\n')
      .replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F\u202A-\u202E\u2066-\u2069]/g, '')
      .replace(/(^|[^\w`])@(?=[A-Za-z0-9])/g, '$1@\u200B')
      .replace(/#(?=\d)/g, '#\u200B');
  }
  function codificar(t) {
    var c;
    try { c = encodeURIComponent(t); } catch (e) { c = encodeURIComponent(t.replace(/[\uD800-\uDFFF]/g, '')); }
    return c.replace(/%20/g, '+');
  }
  function enlaceConsulta(d, detalle) {
    var q = [['template', PLANTILLAS[d.categoria] || PLANTILLAS.pregunta], ['title', d.titulo], ['windows', d.windows]];
    if (detalle) q.push(['detalle', detalle]);
    return REPO + '/issues/new?' + q.map(function (p) { return p[0] + '=' + codificar(p[1]); }).join('&');
  }
  function entra(url) { return encodeURIComponent(url).length <= LARGO_MAXIMO; }
  function armarConsulta(d, copiada) {
    var pie = '\n\n---\n_' + MSG[idioma].consPie + '_';
    var url = enlaceConsulta(d, d.detalle ? d.detalle + pie : '');
    if (entra(url)) return { url: url, cortada: false };
    var n = d.detalle.length;
    do {
      n = Math.floor(n * 0.9);
      url = enlaceConsulta(d, d.detalle.slice(0, n).replace(/[\uD800-\uDBFF]$/, '') + '…\n\n**' + (copiada ? MSG[idioma].consPegar : MSG[idioma].consPegarFalta) + '**' + pie);
    } while (!entra(url) && n > 0);
    return { url: url, cortada: true };
  }
  function abrirAparte(url) {
    var a = document.createElement('a');
    a.href = url;
    a.target = '_blank';
    a.rel = 'noopener noreferrer';
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
  }
  function pintarErrorConsulta() {
    var p = $('#cError'), t = $('#cTitulo');
    if (!p || !t) return;
    p.hidden = !consulta.falta;
    p.textContent = consulta.falta ? MSG[idioma].consFalta : '';
    if (consulta.falta) t.setAttribute('aria-invalid', 'true'); else t.removeAttribute('aria-invalid');
  }
  function pintarEstadoConsulta() {
    var caja = $('#cEstado');
    if (!caja) return;
    caja.textContent = '';
    if (!consulta.url) return;
    var m = MSG[idioma];
    var p = document.createElement('p');
    p.appendChild(icono('i-check'));
    var t = document.createElement('span');
    var a = document.createElement('a');
    a.href = consulta.url;
    a.target = '_blank';
    a.rel = 'noopener noreferrer';
    a.textContent = m.consEnlace;
    t.appendChild(document.createTextNode(m.consAbierta + ' '));
    t.appendChild(a);
    var extra = !consulta.cortada ? '' : (!consulta.copiada ? m.consNoCopiada : (consulta.mucho ? m.consCortadaMucho : m.consCortada));
    t.appendChild(document.createTextNode('.' + (extra ? ' ' + extra : '')));
    p.appendChild(t);
    caja.appendChild(p);
  }
  function iniciarConsulta() {
    var f = $('#formConsulta'), titulo = $('#cTitulo');
    if (!f || !titulo) return;
    f.addEventListener('submit', function (e) {
      e.preventDefault();
      var d = {
        categoria: $('#cCategoria').value,
        windows: $('#cWindows').value,
        titulo: limpiar(titulo.value).replace(/\s+/g, ' ').trim().slice(0, 120),
        detalle: limpiar($('#cDetalle').value).trim()
      };
      var mucho = d.detalle.length > LARGO_DETALLE;
      if (mucho) d.detalle = d.detalle.slice(0, LARGO_DETALLE).replace(/[\uD800-\uDBFF]$/, '');
      consulta = { falta: !d.titulo, url: '', cortada: false, copiada: false, mucho: mucho };
      if (d.titulo) {
        var r = armarConsulta(d, true);
        // Si no entra entero, primero se copia (la página todavía tiene el foco) y después se abre. Se avisa lo que pasó de verdad.
        if (r.cortada) {
          copiarTexto(d.detalle).then(function (ok) {
            if (!ok) r = armarConsulta(d, false);
            consulta.url = r.url;
            consulta.cortada = true;
            consulta.copiada = ok === true;
            pintarEstadoConsulta();
            abrirAparte(r.url);
          });
        } else {
          consulta.url = r.url;
          abrirAparte(r.url);
        }
      } else titulo.focus();
      pintarErrorConsulta();
      pintarEstadoConsulta();
    });
    titulo.addEventListener('input', function () {
      if (consulta.falta && titulo.value.trim()) { consulta.falta = false; pintarErrorConsulta(); }
    });
  }

  function iniciar() {
    raiz.classList.add('js'); // por si tema.js no cargó
    guardarOriginales();
    iniciarMenuTema();
    iniciarGaleria();
    iniciarMenuActivo();
    iniciarVerificador();
    iniciarCopiar();
    iniciarPreguntas();
    iniciarConsulta();
    $$('[data-idioma]').forEach(function (b) {
      b.addEventListener('click', function () { aplicarIdioma(b.getAttribute('data-idioma'), true); });
    });
    aplicarTema(tema, false);
    aplicarIdioma(idioma, false);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', iniciar);
  else iniciar();
})();
