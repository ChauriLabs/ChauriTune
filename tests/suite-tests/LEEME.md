# Batería de pruebas de Chauri Tune

Corre todo, en español e inglés (desde esta carpeta):

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\Correr-Suite.ps1
```

- Devuelve 0 si todo da bien y 1 si algo falla. El resumen queda en `ultimo-resultado.txt`, al lado.
- Las 12 pruebas no dependen unas de otras: corren de a varias (hasta 4 a la vez, según el procesador) y todo tarda alrededor de un minuto. En una PC modesta, `-Paralelo 1` las corre de a una.
- Con `-SoloEspanol`, las pruebas que se hacen por idioma corren solo en español.
- Si al lado de `ChauriTune.ps1` no está `ChauriTune-en.ps1` (como en el repositorio), lo arma en una carpeta temporal con `idiomas\textos.py`. Para eso hace falta Python; sin Python, se prueba solo el español y se avisa.
- `Test-Paridad` y `Test-SeguridadTarjetas` leen el estado real de Windows. Si fallan, se repiten una vez, porque algo pudo cambiar en la PC durante la corrida (una tarea de Windows, una actualización). Si la segunda vez dan bien, el resumen las marca con `*`.

Ninguna prueba cambia nada de la PC:

- Leen el script por AST, o abren una **copia** de Chauri Tune en modo simulación.
- La copia trabaja con una carpeta de datos temporal (copia de solo lectura de `C:\ProgramData\ChauriTune`) y con nombres propios de ventana única. Así no ve al Chauri Tune real ni a otra copia.
- La ventana de la copia va fuera de la pantalla, sin activarse ni botón en la barra de tareas, y se cierra al terminar.
- Las funciones que cambiarían algo (servicios, registro, tareas, red, Defender) están reemplazadas dentro de la copia. Si la copia intenta usarlas, la prueba falla.

| Prueba | Qué revisa |
|---|---|
| `Verificar.ps1` (ES y EN) | Está en la carpeta `tests` del proyecto. La ventana carga con los dos juegos de estilos. Los 385 controles con nombre. El catálogo, los perfiles y el asistente. |
| `Test-CSharp5.ps1` | El C# de `ChauriTune.ps1`, de la versión en inglés y de los `.bat` compila en C# 5 con 0 advertencias (nivel 4). |
| `Test-Idiomas.ps1` | `en.json` completo, con los mismos marcadores `{0}` y sin repetidos. UTF-8 con BOM y CRLF. La ventana en inglés sin textos en español. Ningún `>` suelto en textos del XAML. La versión en inglés al día con lo que arma `textos.py`. La cantidad de ajustes que dicen LEEME, README y la web es la del catálogo. |
| `Test-ContrasteAA.ps1` (ES y EN) | WCAG AA en los 10 temas: textos y estados de botón (reposo, hover, presionado) de 4,5:1 o más, e íconos de 3:1 o más. Los bordes de tarjetas se distinguen, el hover se distingue de la fila alterna y no falta ningún pincel que use la ventana. |
| `Test-Reversion.ps1` (ES y EN) | Aplicar y deshacer contra un registro simulado: todo el catálogo queda idéntico a como estaba, la barra de tareas en cada versión de Windows, la placa de video y las optimizaciones de pantalla completa de cada juego, y las correcciones de proxy, PATH y archivo `hosts` de Salud. También: tipos de valor, claves intermedias, `sc.exe` que falla, servicios que no se pudieron cambiar, «volver a fábrica», «Restablecer la red» con DNS fijos, IP fija y programas en Winsock, DNS guardados con nulos de relleno, y lo que no se marca solo (USB en notebooks, telemetría con Windows Insider, preferencias de la barra de tareas). |
| `Test-Paridad.ps1` (ES y EN) | El catálogo tiene 203 ajustes. El estado de cada uno leído en lote (`Nativo.Estado`) es igual a la evaluación de referencia, en la revisión completa y al abrir. |
| `Test-SeguridadTarjetas.ps1` (ES y EN) | Las 26 + 3 funciones que leen las tarjetas de Ajustes dan lo mismo con el relleno a mitad de camino que con todo completo. |

Cada prueba también se puede correr sola, por ejemplo:

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\Test-Paridad.ps1 -Script "C:\ruta\ChauriTune.ps1"
```

`Comun-Suite.ps1` tiene el arnés que abre las copias. La carpeta `modulos\` tiene lo que se carga dentro de ellas.
