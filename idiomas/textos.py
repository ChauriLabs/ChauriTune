#!/usr/bin/env python3
"""Textos de Chauri Tune en otros idiomas.

Un solo código (ChauriTune.ps1, en español) y un archivo por idioma (idiomas/en.json, ...).

  python3 idiomas/textos.py extraer en     # agrega al en.json los textos nuevos o cambiados (sin traducir)
  python3 idiomas/textos.py faltan en      # cuántos faltan traducir
  python3 idiomas/textos.py armar en SALIDA.ps1   # arma el script en ese idioma (falla si falta algo o hay errores)

Qué se traduce: los textos que ve la persona (los del analizador de PowerShell con texto en español y los
textos de la interfaz XAML). Qué NO se toca: claves de tablas, casos de switch, patrones de -match/-like/
-replace/-split, parámetros de comandos, nombres internos, rutas y comentarios.
"""
import json, os, re, subprocess, sys, tempfile, unicodedata

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
SCRIPT = os.path.join(RAIZ, 'ChauriTune.ps1')

ACENTOS = re.compile(r'[áéíóúñ¿¡ÁÉÍÓÚÑü]')
PALABRAS = re.compile(r'\b(los|las|que|para|con|del|una|unos|tu|tus|el|la|de|se|es|en|y|un|al|lo|por|más|sin|ya|hay|está|están|podés|tenés|querés|si|cada|todo|todos|nada|ningún|ninguna|vez|veces|este|esta|esto|ese|esa|también|desde|hasta|sobre|entre|como|cuando|donde|qué|cómo|pero|muy|menos|así|ahora|antes|después|abrir|cerrar|marcar|aplicar|deshacer|buscar|ver|elegí|tocá|probá|mirá|usá|revisá|opcional|gusto|recomendado|solo)\b', re.I)
ATRIB_XAML = ('Text', 'Content', 'ToolTip', 'Header', 'Title')


def leer(ruta):
    with open(ruta, encoding='utf-8-sig', newline='') as f:
        return f.read()


def es_espanol(t):
    if not re.search(r'[A-Za-zÁÉÍÓÚáéíóúñÑ]', t):
        return False
    if ACENTOS.search(t):
        return True
    return ' ' in t.strip() and bool(PALABRAS.search(t))


def parece_codigo(t):
    s = t.strip()
    if not s:
        return True
    if s.startswith('-') and not ' ' in s[:3]:
        return True          # parámetros de un comando
    if re.fullmatch(r'[\w.\\/:%{}*?$-]+', s) and not ACENTOS.search(s):
        return True          # identificadores, rutas, nombres de archivo
    return False


def volcar(texto_script):
    with tempfile.TemporaryDirectory() as d:
        ps1 = os.path.join(d, 's.ps1')
        with open(ps1, 'w', encoding='utf-8-sig', newline='') as f:
            f.write(texto_script)
        sal = os.path.join(d, 't.json')
        subprocess.run(['pwsh', '-NoProfile', '-File', os.path.join(AQUI, 'volcar-textos.ps1'), '-Script', ps1, '-Salida', sal], check=True)
        with open(sal, encoding='utf-8-sig') as f:
            return json.load(f)


def cargar_palabras():
    """palabras.txt: palabras sueltas que son texto visible solo en las líneas que coinciden con su expresión."""
    r = {}
    ruta = os.path.join(AQUI, 'palabras.txt')
    if os.path.exists(ruta):
        with open(ruta, encoding='utf-8') as f:
            for ln in f:
                ln = ln.rstrip('\n')
                if not ln.strip() or ln.startswith('#'):
                    continue
                pal, expr = ln.split('\t', 1)
                r.setdefault(pal, []).append(re.compile(expr))
    return r


def linea_de(texto, i):
    a = texto.rfind('\n', 0, i) + 1
    b = texto.find('\n', i)
    return texto[a:b if b >= 0 else len(texto)].rstrip('\r')


def segmentos(texto):
    """Devuelve (inicio, fin, tipo, texto) de cada parte traducible. inicio/fin delimitan el contenido sin comillas."""
    segs = []
    palabras = cargar_palabras()
    xaml = None
    for t in volcar(texto):
        i, f, tipo = t['I'], t['F'], t['T']
        crudo = texto[i:f]
        if tipo == 'SingleQuoted':
            ini, fin = i + 1, f - 1
            valor = texto[ini:fin].replace("''", "'")
            clase = 's'
        elif tipo == 'DoubleQuoted':
            ini, fin = i + 1, f - 1
            valor = texto[ini:fin]
            clase = 'd'
        elif tipo == 'SingleQuotedHereString':
            ini = texto.index('\n', i) + 1
            fin = f - 2
            if texto[fin - 1] == '\n':
                fin -= 1
            if texto[fin - 1] == '\r':
                fin -= 1
            valor = texto[ini:fin]
            if texto[max(0, i - 12):i].replace(' ', '').endswith('$xaml='):
                xaml = (ini, fin)
                continue
            clase = 'h'
            # Here-strings que son código (scripts que se escriben a disco o se ejecutan aparte): no se tocan.
            if re.search(r'(^|\n)\s*(param\(|\$ErrorActionPreference|Add-Type|#)', valor) or re.search(r'\$\w+\s*=', valor):
                continue
        else:
            continue
        # Claves de tablas y casos de switch con texto en español (grupos, pestañas, glosario): se traducen igual
        # que en el resto, para que sigan coincidiendo. Los patrones solo si son comodines simples ('automático*').
        if t['P'] and not re.fullmatch(r"[A-Za-zÁÉÍÓÚáéíóúñÑ ()*]+", texto[i + 1:f - 1] if tipo == 'SingleQuoted' else ''):
            continue
        if parece_codigo(valor) or not es_espanol(valor):
            if not (tipo == 'SingleQuoted' and not t['P'] and valor in palabras
                    and any(e.search(linea_de(texto, i)) for e in palabras[valor])):
                continue
        segs.append((ini, fin, clase, valor))
    if xaml:
        ini, fin = xaml
        cuerpo = texto[ini:fin]
        for m in re.finditer(r'\b(%s)="([^"]*)"' % '|'.join(ATRIB_XAML), cuerpo):
            v = m.group(2)
            if re.search(r'[A-Za-zÁÉÍÓÚáéíóúñÑ]', v) and not v.startswith('{'):
                segs.append((ini + m.start(2), ini + m.end(2), 'x', v))
        for m in re.finditer(r'>([^<>]*[A-Za-zÁÉÍÓÚáéíóúñÑ][^<>]*)<', cuerpo):
            v = m.group(1)
            a, b = m.start(1), m.end(1)
            # sin los espacios de los costados
            ia = a + (len(v) - len(v.lstrip()))
            ib = b - (len(v) - len(v.rstrip()))
            if ia < ib:
                segs.append((ini + ia, ini + ib, 'x', cuerpo[ia:ib]))
    segs.sort()
    return segs


def ruta_idioma(idioma):
    return os.path.join(AQUI, idioma + '.json')


def cargar(idioma):
    r = ruta_idioma(idioma)
    if not os.path.exists(r):
        return []
    with open(r, encoding='utf-8') as f:
        return json.load(f)


def guardar(idioma, lista):
    with open(ruta_idioma(idioma), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(lista, f, ensure_ascii=False, indent=1)
        f.write('\n')


def clave(c, es):
    return c + '\u0001' + es


def extraer(idioma):
    texto = leer(SCRIPT)
    vistos = {}
    for (_, _, c, v) in segmentos(texto):
        vistos.setdefault(clave(c, v), (c, v))
    viejos = {clave(e['c'], e['es']): e for e in cargar(idioma)}
    nueva = []
    for k, (c, v) in vistos.items():
        e = viejos.get(k)
        nueva.append({'c': c, 'es': v, idioma: (e or {}).get(idioma, '')})
    guardar(idioma, nueva)
    falt = sum(1 for e in nueva if not e[idioma])
    print('%d textos (%d sin traducir) en %s' % (len(nueva), falt, ruta_idioma(idioma)))


PH = re.compile(r'\{\d+(?::[^}]*)?\}')
VARS = re.compile(r'\$(?:\{[^}]+\}|\(|[A-Za-z_][\w:]*)')
TICKS = re.compile(r'`.')


def problemas(c, es, tr):
    p = []
    if sorted(PH.findall(es)) != sorted(PH.findall(tr)):
        p.append('los marcadores {0}, {1}... no coinciden')
    if c in ('d',):
        if sorted(VARS.findall(es)) != sorted(VARS.findall(tr)):
            p.append('las variables $... no coinciden')
        if sorted(TICKS.findall(es)) != sorted(TICKS.findall(tr)):
            p.append('los caracteres con ` no coinciden')
        if re.search(r'(?<!`)"', tr.replace('""', '')):
            p.append('tiene comillas dobles sin escapar')
    m = re.match(r'^(si|no|opc|cond|sol)\|', es)
    if m and not tr.startswith(m.group(0)):
        p.append('tiene que empezar igual (%s)' % m.group(0))
    if c == 'h' and re.search(r"(^|\n)'@", tr):
        p.append("tiene '@ al principio de una línea")
    if c == 'x':
        if re.search(r'&(?!(amp|lt|gt|quot|apos|#x?[0-9A-Fa-f]+);)', tr) or '<' in tr or ('"' in tr and '"' not in es):
            p.append('XAML: usá &amp; &lt; &quot; en vez de & < "')
    return p


def armar(idioma, salida):
    texto = leer(SCRIPT)
    tabla = {clave(e['c'], e['es']): e.get(idioma, '') for e in cargar(idioma)}
    faltan, errores = [], []
    partes = []
    pos = 0
    for (ini, fin, c, v) in segmentos(texto):
        tr = tabla.get(clave(c, v), '')
        if not tr:
            faltan.append(v)
            continue
        for pr in problemas(c, v, tr):
            errores.append('%s  <<%s>>' % (pr, v[:80]))
        rep = tr.replace("'", "''") if c == 's' else tr
        rep = rep.replace('\r\n', '\n').replace('\n', '\r\n')   # el script va con CRLF
        partes.append(texto[pos:ini]); partes.append(rep); pos = fin
    partes.append(texto[pos:])
    # El mismo texto tiene que traducirse igual en el código y en la interfaz (son claves que se comparan).
    import html
    por_texto = {}
    for e in cargar(idioma):
        es_ = html.unescape(e['es']) if e['c'] == 'x' else e['es']
        tr_ = html.unescape(e.get(idioma, '')) if e['c'] == 'x' else e.get(idioma, '')
        if e['c'] in ('s', 'x') and tr_:
            if es_ in por_texto and por_texto[es_] != tr_:
                errores.append('"%s" está traducido de dos formas: "%s" y "%s"' % (es_[:50], por_texto[es_][:50], tr_[:50]))
            por_texto.setdefault(es_, tr_)
    if faltan:
        print('Faltan %d textos sin traducir (python3 idiomas/textos.py faltan %s).' % (len(faltan), idioma))
        for v in faltan[:10]:
            print('   ', v[:100])
    if errores:
        print('%d traducciones con problemas:' % len(errores))
        for e in errores[:40]:
            print('   ', e)
    if faltan or errores:
        sys.exit(1)
    salida_txt = ''.join(partes)
    with open(salida, 'w', encoding='utf-8-sig', newline='') as f:
        f.write(salida_txt)
    print('Listo: %s' % salida)


if __name__ == '__main__':
    if len(sys.argv) < 3:
        print(__doc__); sys.exit(2)
    cmd, idioma = sys.argv[1], sys.argv[2]
    if cmd == 'extraer':
        extraer(idioma)
    elif cmd == 'faltan':
        l = cargar(idioma); print(sum(1 for e in l if not e.get(idioma)), 'de', len(l))
    elif cmd == 'armar':
        armar(idioma, sys.argv[3])
    else:
        print(__doc__); sys.exit(2)
