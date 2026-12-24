/* Tema e idioma antes de pintar la página (app.js los guarda en localStorage al elegirlos). Se carga sin "defer" a propósito. */
(function () {
  var d = document.documentElement, t = null, l = null;
  try { t = localStorage.getItem('ct-tema'); l = localStorage.getItem('ct-idioma'); } catch (e) {}
  if (!/^(oscuro|medianoche|claro|cereza|esmeralda)$/.test(t || '')) {
    t = window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches ? 'claro' : 'oscuro';
  }
  if (l !== 'es' && l !== 'en') {
    var n = (navigator.languages && navigator.languages[0]) || navigator.language || 'es';
    l = /^es\b/i.test(n) ? 'es' : 'en';
  }
  d.className += ' js';
  d.setAttribute('data-tema', t);
  if (l === 'en') { d.setAttribute('lang', 'en'); d.className += ' idioma-pendiente'; }
  var s = { cereza: '-cereza', esmeralda: '-esmeralda' }[t];
  if (s) document.querySelectorAll('link[rel="icon"]').forEach(function (i) { i.setAttribute('href', 'assets/favicon' + s + (i.type ? '.svg' : '.ico')); });
})();
// Si app.js no llega a cargar, la página se muestra entera (sin las partes que necesitan que él las abra)
window.addEventListener('error', function (e) {
  if (e.target && e.target.tagName === 'SCRIPT') document.documentElement.classList.remove('js', 'idioma-pendiente');
}, true);
