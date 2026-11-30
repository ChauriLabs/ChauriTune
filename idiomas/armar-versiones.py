#!/usr/bin/env python3
"""Arma los .zip de cada idioma desde el único código (ChauriTune.ps1) y los textos de idiomas/<idioma>.json.

Uso:  python3 idiomas/armar-versiones.py <carpeta de salida> [idioma ...]
      (sin idiomas: español + todos los <idioma>.json que haya)
"""
import hashlib, json, os, re, subprocess, sys, tempfile, zipfile

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
LANZADORES = ['Iniciar-ChauriTune.bat', 'Rescate-ChauriTune.bat', 'Autoprueba-ChauriTune.bat']
NOMBRE = {'en': 'English', 'pt': 'Portugues', 'ru': 'Russian', 'uk': 'Ukrainian', 'zh': 'Chinese', 'ja': 'Japanese'}


def version():
    with open(os.path.join(RAIZ, 'ChauriTune.ps1'), encoding='utf-8-sig') as f:
        m = re.search(r"VersionScript\s*=\s*'([^']+)'", f.read())
    return m.group(1)


def sha(ruta):
    with open(ruta, 'rb') as f:
        return hashlib.sha256(f.read()).hexdigest()


def traducir_bat(texto, tabla):
    lineas = texto.replace('\r\n', '\n').split('\n')
    return '\r\n'.join(tabla.get(l, l) for l in lineas)


def zip_idioma(idioma, salida, ver):
    nombre = 'ChauriTune-%s.zip' % ver if idioma == 'es' else 'ChauriTune-%s-%s.zip' % (ver, NOMBRE.get(idioma, idioma))
    with tempfile.TemporaryDirectory() as d:
        ps1 = os.path.join(d, 'ChauriTune.ps1')
        if idioma == 'es':
            with open(os.path.join(RAIZ, 'ChauriTune.ps1'), 'rb') as f, open(ps1, 'wb') as g:
                g.write(f.read())
        else:
            subprocess.run([sys.executable, os.path.join(AQUI, 'textos.py'), 'armar', idioma, ps1], check=True)
        tabla = {}
        r = os.path.join(AQUI, idioma + '-lanzadores.json')
        if idioma != 'es' and os.path.exists(r):
            with open(r, encoding='utf-8') as f:
                tabla = json.load(f)
        z = os.path.join(salida, nombre)
        with zipfile.ZipFile(z, 'w', zipfile.ZIP_DEFLATED) as zf:
            zf.write(ps1, 'ChauriTune.ps1')
            for b in LANZADORES:
                with open(os.path.join(RAIZ, b), encoding='ascii') as f:
                    zf.writestr(b, traducir_bat(f.read(), tabla).encode('ascii'))
            zf.write(os.path.join(RAIZ, 'LICENSE.txt'), 'LICENSE.txt')
            if idioma == 'es':
                zf.write(os.path.join(RAIZ, 'LEEME.md'), 'LEEME.md')
                zf.write(os.path.join(RAIZ, 'CAMBIOS.md'), 'CAMBIOS.md')
            else:
                with open(os.path.join(AQUI, 'README.%s.md' % idioma), encoding='utf-8-sig') as f:
                    rd = f.read().replace('{VERSION}', ver).replace('{HASH}', sha(ps1))
                zf.writestr('README.md', ('﻿' + rd).replace('\r\n', '\n').replace('\n', '\r\n').encode('utf-8'))
        print('%-36s SHA-256 del script: %s' % (nombre, sha(ps1)))
        return z


if __name__ == '__main__':
    if len(sys.argv) < 2:
        print(__doc__); sys.exit(2)
    salida = sys.argv[1]
    os.makedirs(salida, exist_ok=True)
    idiomas = sys.argv[2:] or ['es'] + sorted(f[:-5] for f in os.listdir(AQUI) if re.fullmatch(r'[a-z]{2}\.json', f))
    ver = version()
    for i in idiomas:
        zip_idioma(i, salida, ver)
