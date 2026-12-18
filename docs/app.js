/* Chauri Tune 8.0 · sitio web: temas en vivo, ES | EN, galería, verificador SHA-256 y botones de copiar.
   Sin dependencias. El español sale del propio HTML; acá están los textos en inglés. */
(function () {
  'use strict';

  var REPO = 'https://github.com/ChauriLabs/ChauriTune';
  var DESCARGA = REPO + '/releases/latest/download/';
  var VT = {
    es: 'https://www.virustotal.com/gui/file/c53b27c103d316f03a79fddc46bd3ac7d355b426420999cf0842c31706026102',
    en: 'https://www.virustotal.com/gui/file/a9dabb5a758f8e6eda94b451dde35a9abaf2f0cd1b1c470a49f21318dd70496f'
  };
  // Enlaces que cambian con el idioma elegido (data-enlace)
  var ENLACES = {
    es: { zip: DESCARGA + 'ChauriTune-8.0.zip', vt: VT.es, repo: REPO },
    en: { zip: DESCARGA + 'ChauriTune-8.0-English.zip', vt: VT.en, repo: REPO }
  };
  // Las 4 huellas SHA-256 oficiales de la versión 8.0
  var HUELLAS = {
    'c53b27c103d316f03a79fddc46bd3ac7d355b426420999cf0842c31706026102': { archivo: 'ChauriTune-8.0.zip', idioma: 'es' },
    'a9dabb5a758f8e6eda94b451dde35a9abaf2f0cd1b1c470a49f21318dd70496f': { archivo: 'ChauriTune-8.0-English.zip', idioma: 'en' },
    '3134ec442108a3d761f8690de40e6172284c6e1abf31919447cbd6eeed7c2bf0': { archivo: 'ChauriTune.ps1', idioma: 'es' },
    'a7b1a15b95517533d3bcf8590862b2340ec0a197ab54c9a01449492db8a49666': { archivo: 'ChauriTune.ps1', idioma: 'en' }
  };
  var TEMAS = ['oscuro', 'medianoche', 'claro', 'cereza', 'esmeralda'];
  var NOMBRES_TEMA = {
    es: { oscuro: 'Oscuro', medianoche: 'Medianoche', claro: 'Claro', cereza: 'Cereza', esmeralda: 'Esmeralda' },
    en: { oscuro: 'Dark', medianoche: 'Midnight', claro: 'Light', cereza: 'Cherry', esmeralda: 'Emerald' }
  };
  var SUFIJO_ICONO = { cereza: '-cereza', esmeralda: '-esmeralda' };
  var LIMITE = 100 * 1024 * 1024; // los archivos oficiales pesan menos de 2 MB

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
    heroLead: 'Chauri Tune is a <strong>free, open-source</strong> optimizer that fits in a single <code>.ps1</code> file you can read as plain text: <strong>no installer, no telemetry of its own</strong>, and changes you can undo.',
    chip1: 'A single .ps1 file',
    chip2: 'No installer',
    chip3: 'No telemetry',
    chip4: 'Reversible changes',
    heroDescargar: 'Download Chauri Tune 8.0',
    heroPeso: 'ChauriTune-8.0-English.zip · 592 KB',
    heroCodigo: 'View the source code',
    heroVT: 'VirusTotal scan',
    heroNota: 'For Windows 11 and Windows 10 (1809 or later), with the PowerShell that comes with Windows. <a href="#verificar">Check the SHA-256 fingerprint</a>.',
    altHero: 'Chauri Tune in advanced mode: the Home tab with the optimizations in effect and the before and after',
    altHeroPanel: 'The quick panel next to the clock, with transparent corners',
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
    f2Dato: '197 explained tweaks',
    f2Texto: 'Privacy, performance, processor, graphics card, network and maintenance. Each tweak says whether it suits your PC and whether it is safe, and “See what changes ›” shows the exact change. You only see the ones that apply to your Windows and your hardware.',
    f2a: 'Basic, Gaming, Content creation, Work and Minimal profiles, plus your own (exportable to another PC).',
    f2b: 'Program installer with winget, and an uninstaller that checks that programs are really gone.',
    f2c: 'Startup and Services: what starts with Windows, with essential services protected and a way back.',
    f2d: 'Starts in simulation mode: you see what it would do without changing anything.',
    f3Titulo: 'Quick panel next to the clock',
    f3Dato: '≈ 14–34 MB in the tray',
    f3Texto: 'When you close the window, Chauri Tune can stay next to the clock using very little memory. One click on its icon opens a Windows 11-style panel in your theme’s colors.',
    f3a: 'Tiles you rearrange by dragging one onto another; the gear lets you pick which ones to show.',
    f3b: 'Audio output, microphone and display refresh rate (Hz) in 1 click.',
    f3c: 'Mini monitor, music player and Free RAM always at hand.',
    f3d: 'Ctrl + Alt + C opens it from any program.',
    f4Titulo: 'Match mode and Presentation mode',
    f4Dato: '1 click to play · everything goes back afterwards',
    f4Texto: 'Match mode gets the PC ready to play: high-performance power plan, maximum refresh rate, no notifications and, if needed, the standby memory cleared. When you finish, everything goes back to how it was.',
    f4a: 'Closes only the programs you choose.',
    f4b: 'Restores everything even after a power outage.',
    f4c: 'Presentation mode: a desktop without icons or notifications to share your screen or stream.',
    f4d: 'Never touches the priority of games with anti-cheat.',
    capturasAnte: 'Screenshots',
    capturasTitulo: 'This is Chauri Tune 8.0',
    capturasIntro: 'Real screenshots of the app. They follow the theme you pick above: Light shows them in light mode, every other theme in dark mode. They show the Spanish version; the English one has the same screens in English.',
    galeriaAria: 'Chauri Tune screens',
    gModoSimple: 'Simple mode',
    gInicio: 'Home',
    gAjustes: 'Tweaks',
    gInstalar: 'Install',
    gDesinstalar: 'Uninstall',
    gPanel: 'Quick panel',
    gMonitor: 'Mini monitor',
    altModoSimple: 'Simple mode: the PC already optimized, with the button to answer again and the before-and-after table',
    altInicio: 'Home in advanced mode: optimizations in effect, active power plan and before and after',
    altAjustes: 'Tweaks: profiles, status filters and tweak cards with “See what changes ›”',
    altInstalar: 'Install: browsers with checkboxes, packs and search',
    altDesinstalar: 'Uninstall: list of programs, games and Store apps with size and date',
    altPanel: 'Quick panel: Free RAM, resource monitor, music player, microphone, sound, volume per app, temp files, fixes and Match mode',
    altMonitor: 'Mini monitor: processor, memory, graphics card and temperatures, with buttons to free RAM and delete temp files',
    cModoSimple: 'Simple mode: your PC’s status, the assistant and the before and after, without jargon.',
    cInicio: 'Home in advanced mode: which optimizations are in effect, the active power plan and simulation mode.',
    cAjustes: 'Tweaks: each one says whether it suits you, whether it is safe, whether it can be undone from the app and exactly what it changes.',
    cInstalar: 'Install: programs by category and packs with winget, Windows’ official installer.',
    cDesinstalar: 'Uninstall: programs, games and Store apps with search, filters and their real size.',
    cPanel: 'Quick panel next to the clock: tiles in the theme’s colors that you rearrange by dragging.',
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
    vtTexto: 'Both version 8.0 packages have been scanned on VirusTotal. Each report’s address is the file’s SHA-256 fingerprint: the same one the verifier below recognizes.',
    vtEs: 'VirusTotal · ChauriTune-8.0.zip (Spanish)',
    vtEn: 'VirusTotal · ChauriTune-8.0-English.zip (English)',
    vtNota: 'Some antivirus programs distrust scripts that ask for administrator rights and change Windows settings: it’s a common false alarm with optimizers. Don’t disable your antivirus: compare the fingerprint and, if you want, read the code.',
    verifAnte: 'SHA-256 verifier',
    verifTitulo: 'Check that your download is the official one',
    verifIntro: 'Drag the <code>.zip</code> or <code>ChauriTune.ps1</code> into the box. The fingerprint is calculated in your browser with the Web Crypto API: <strong>the file is not uploaded anywhere</strong>.',
    zonaTitulo: 'Drop the file here',
    zonaSub: 'or',
    zonaBoton: 'Choose a file',
    zonaAyuda: 'It recognizes the 4 official version 8.0 fingerprints: both .zip files and both ChauriTune.ps1 files.',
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
    pesoEs: '629 KB · 643,966 bytes',
    pesoEn: '592 KB · 606,093 bytes',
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
    pieKofi: 'Support on Ko-fi'
  };

  // Mensajes que arma el verificador y los botones de copiar
  var MSG = {
    es: {
      calculando: 'Calculando la huella…',
      ok: 'Coincide con la huella oficial de {archivo} ({idioma}).',
      no: 'No coincide con ninguna huella oficial de Chauri Tune 8.0. No lo ejecutes: bajalo de nuevo desde esta página o desde GitHub.',
      grande: 'Es demasiado grande para ser Chauri Tune: los archivos oficiales pesan menos de 2 MB.',
      error: 'No se pudo leer el archivo.',
      sinCripto: 'Este navegador no permite calcular la huella acá. Usá el comando Get-FileHash de esta sección.',
      copiado: 'Copiado',
      copiadoAviso: 'Copiado al portapapeles.',
      noCopiado: 'No se pudo copiar: seleccioná el texto y copialo a mano.',
      idiomas: { es: 'español', en: 'inglés' }
    },
    en: {
      calculando: 'Calculating the fingerprint…',
      ok: 'Matches the official fingerprint of {archivo} ({idioma}).',
      no: 'It doesn’t match any official Chauri Tune 8.0 fingerprint. Don’t run it: download it again from this page or from GitHub.',
      grande: 'Too large to be Chauri Tune: the official files are under 2 MB.',
      error: 'The file could not be read.',
      sinCripto: 'This browser can’t calculate the fingerprint here. Use the Get-FileHash command in this section.',
      copiado: 'Copied',
      copiadoAviso: 'Copied to the clipboard.',
      noCopiado: 'Couldn’t copy: select the text and copy it manually.',
      idiomas: { es: 'Spanish', en: 'English' }
    }
  };

  var raiz = document.documentElement;
  var idioma = raiz.getAttribute('lang') === 'en' ? 'en' : 'es';
  var tema = raiz.getAttribute('data-tema') || 'oscuro';
  var resultados = [];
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
    raiz.classList.remove('idioma-pendiente');
    if (guardar) { try { localStorage.setItem('ct-idioma', idioma); } catch (e) { /* sin almacenamiento */ } }
  }

  // ---- Tema ----
  function ponerNombreTema() {
    var n = $('#temaNombre');
    if (n) n.textContent = NOMBRES_TEMA[idioma][tema];
  }
  function ponerCapturas() {
    var v = tema === 'claro' ? 'claro' : 'oscuro';
    $$('img[data-cap]').forEach(function (img) {
      var base = 'assets/' + img.getAttribute('data-cap') + '-' + v;
      if (img.hasAttribute('data-grande')) {
        var juego = base + '-1264.webp 1264w, ' + base + '-2528.webp 2528w';
        if (img.getAttribute('srcset') !== juego) {
          img.setAttribute('srcset', juego);
          img.setAttribute('src', base + '-1264.webp');
        }
      } else if (img.getAttribute('src') !== base + '.webp') {
        img.setAttribute('src', base + '.webp');
      }
    });
  }
  function aplicarTema(nuevo, guardar) {
    tema = TEMAS.indexOf(nuevo) >= 0 ? nuevo : 'oscuro';
    raiz.setAttribute('data-tema', tema);
    var r = $('input[name="tema"][value="' + tema + '"]');
    if (r) r.checked = true;
    ponerNombreTema();
    var icono = $('link[rel="icon"]');
    if (icono) icono.setAttribute('href', 'assets/favicon' + (SUFIJO_ICONO[tema] || '') + '.ico');
    var meta = $('meta[name="theme-color"]');
    if (meta) meta.setAttribute('content', getComputedStyle(raiz).getPropertyValue('--header').trim());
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
      if (e.target && e.target.name === 'tema') aplicarTema(e.target.value, true);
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
    var lista = $('#galeria [role="tablist"]');
    if (!lista) return;
    var tabs = $$('[role="tab"]', lista);
    function activar(tab, enfocar) {
      tabs.forEach(function (t) {
        var si = t === tab;
        t.setAttribute('aria-selected', String(si));
        t.tabIndex = si ? 0 : -1;
        var p = document.getElementById(t.getAttribute('aria-controls'));
        if (p) p.hidden = !si;
      });
      if (enfocar) tab.focus();
      if (lista.scrollWidth > lista.clientWidth) {
        lista.scrollLeft = tab.offsetLeft - (lista.clientWidth - tab.offsetWidth) / 2;
      }
    }
    tabs.forEach(function (t) { t.addEventListener('click', function () { activar(t, false); }); });
    lista.addEventListener('keydown', function (e) {
      var i = tabs.indexOf(document.activeElement);
      if (i < 0) return;
      var n = null;
      if (e.key === 'ArrowRight') n = (i + 1) % tabs.length;
      else if (e.key === 'ArrowLeft') n = (i - 1 + tabs.length) % tabs.length;
      else if (e.key === 'Home') n = 0;
      else if (e.key === 'End') n = tabs.length - 1;
      if (n !== null) { e.preventDefault(); activar(tabs[n], true); }
    });
    $$('[data-ir]').forEach(function (a) {
      a.addEventListener('click', function () {
        var t = document.getElementById('tab-' + a.getAttribute('data-ir'));
        if (t) activar(t, false);
      });
    });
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
        r.estado = r.oficial ? 'ok' : 'no';
      })
      .catch(function () { r.estado = 'error'; })
      .then(pintarResultados);
  }
  function verificar(lista) {
    var archivos = Array.prototype.slice.call(lista || []);
    var cadena = Promise.resolve();
    archivos.forEach(function (f) {
      var r = { nombre: f.name, tam: f.size, estado: 'calculando' };
      resultados.unshift(r);
      cadena = cadena.then(function () { return calcular(f, r); });
    });
    if (resultados.length > 8) resultados.length = 8;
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
      li.className = 'resultado ' + (r.estado === 'ok' ? 'ok' : (r.estado === 'calculando' ? 'calculando' : 'no'));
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
        txt = m.ok.replace('{archivo}', r.oficial.archivo).replace('{idioma}', m.idiomas[r.oficial.idioma]);
        est.appendChild(icono('i-check'));
      } else if (r.estado === 'calculando') {
        txt = m.calculando;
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
    // Un archivo soltado fuera del recuadro no reemplaza la página
    window.addEventListener('dragover', function (e) { e.preventDefault(); });
    window.addEventListener('drop', function (e) { e.preventDefault(); });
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

  function iniciar() {
    guardarOriginales();
    iniciarMenuTema();
    iniciarGaleria();
    iniciarVerificador();
    iniciarCopiar();
    $$('[data-idioma]').forEach(function (b) {
      b.addEventListener('click', function () { aplicarIdioma(b.getAttribute('data-idioma'), true); });
    });
    aplicarTema(tema, false);
    aplicarIdioma(idioma, false);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', iniciar);
  else iniciar();
})();
