# Batería de pruebas de Chauri Tune

Corre todo, en español e inglés (desde esta carpeta, en un PowerShell abierto como administrador):

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\Correr-Suite.ps1
```

- Devuelve 0 si todo da bien y 1 si algo falla. El resumen queda en `ultimo-resultado.txt`, al lado.
- Las 14 pruebas no dependen unas de otras: corren de a varias (hasta 4 a la vez, según el procesador) y todo tarda alrededor de dos minutos. En una PC modesta, `-Paralelo 1` las corre de a una.
- Con `-SoloEspanol`, las pruebas que se hacen por idioma corren solo en español.
- Si al lado de `ChauriTune.ps1` no está `ChauriTune-en.ps1` (como en el repositorio), lo arma en una carpeta temporal con `idiomas\textos.py`. Para eso hace falta Python; sin Python, se prueba solo el español y se avisa.
- `Test-Paridad` y `Test-SeguridadTarjetas` leen el estado real de Windows. Si fallan, se repiten una vez, porque algo pudo cambiar en la PC durante la corrida (una tarea de Windows, una actualización). Si la segunda vez dan bien, el resumen las marca con `*`.

Ninguna prueba cambia nada de la PC:

- Leen el script por AST, o abren una **copia** de Chauri Tune en modo simulación.
- La copia trabaja con una carpeta de datos temporal (copia de solo lectura de `C:\ProgramData\ChauriTune`) y con nombres propios de ventana única. Así no ve al Chauri Tune real ni a otra copia.
- La ventana de la copia va fuera de la pantalla, sin activarse ni botón en la barra de tareas, y se cierra al terminar.
- Los comandos que cambiarían algo (servicios, registro, tareas, red, Defender) están tapados dentro de la copia desde su primera línea (`modulos\barrera.ps1`). Son alias constantes, no funciones: cuando Windows carga el módulo de uno de esos comandos, reemplaza a cualquier función del mismo nombre, y al alias no puede. Si la copia intenta usarlos, la prueba falla; si la barrera no está puesta, la copia no abre. Los casos hostiles, que llaman a las funciones sueltas, no corren ninguna parte si falta la versión simulada de uno de esos comandos.
- Antes y después de la corrida se comparan las tareas de Windows que creó Chauri Tune en esta PC. Si alguna cambiara, la corrida termina en falla y deja su definición en esta carpeta para volver a crearla igual.

| Prueba | Qué revisa |
|---|---|
| `Verificar.ps1` (ES y EN) | Está en la carpeta `tests` del proyecto. La ventana carga con los dos juegos de estilos. Los 406 controles con nombre. El catálogo, los perfiles y el asistente. |
| `Test-CSharp5.ps1` | El C# de `ChauriTune.ps1`, de la versión en inglés y de los `.bat` compila en C# 5 con 0 advertencias (nivel 4). |
| `Test-Idiomas.ps1` | `en.json` completo, con los mismos marcadores `{0}` y sin repetidos. UTF-8 con BOM y CRLF. La ventana en inglés sin textos en español. Ningún `>` suelto en textos del XAML. La versión en inglés al día con lo que arma `textos.py`. La cantidad de ajustes que dicen LEEME, README y la web es la del catálogo. |
| `Test-HigieneHeuristica.ps1` | Que el código publicado se lea entero y no tenga nada que un antivirus confunda con código escondido. Abre los dos `.zip` y revisa los `.ps1` y los `.bat`: solo los archivos que tienen que estar; renglones de código de hasta 140 letras (más largo solo si lleva un texto entero para leer), sin bloques de letras pegadas, tablas densas de números ni entropía de texto cifrado; ninguna mención a depuradores, memoria cruda, Base64, código armado en el momento o descargas, y las pocas que se conservan porque se ven en la app (por ejemplo, VirtualBox en el catálogo de programas) en una lista cerrada y contada; ninguna orden de PowerShell que junte `Bypass` con una ventana escondida; ninguna pausa de 5 segundos o más. Al final escanea los `.zip` y sus carpetas descomprimidas con Microsoft Defender, sin borrar ni cambiar nada (`-SinDefender` lo saltea). Con `-Zip es.zip, en.zip` revisa los paquetes que se van a publicar. |
| `Test-ContrasteAA.ps1` (ES y EN) | WCAG AA en los 10 temas: textos y estados de botón (reposo, hover, presionado) de 4,5:1 o más, e íconos de 3:1 o más. Entran las pastillas de estado, la franja de simulación, las insignias del menú y lo que va sobre el color de acento. Los bordes de tarjetas se distinguen, el hover se distingue de la fila alterna y no falta ningún pincel que use la ventana. |
| `Test-Reversion.ps1` (ES y EN) | Aplicar y deshacer contra un registro simulado: todo el catálogo queda idéntico a como estaba, la barra de tareas en cada versión de Windows, la placa de video y las optimizaciones de pantalla completa de cada juego, y las correcciones de proxy, PATH y archivo `hosts` de Salud. También: tipos de valor, claves intermedias, `sc.exe` que falla, servicios que no se pudieron cambiar, «volver a fábrica», «Restablecer la red» con DNS fijos, IP fija y programas en Winsock, DNS guardados con nulos de relleno, y lo que no se marca solo (USB en notebooks, telemetría con Windows Insider, preferencias de la barra de tareas). |
| `Test-RedTeam.ps1` (ES y EN) | Casos hostiles contra las funciones reales: cortes de luz a mitad de un guardado, `respaldo.json` y `config.json` dañados, dos procesos a la vez; cambios que Windows rechaza; banderas de compatibilidad y de placa de video de otros programas; planes de energía que fallan; modo rescate en Modo seguro; PATH con `%variables%` y discos desconectados; carpetas con `[corchetes]`; programas de Windows siempre desde System32 (también en los tres `.bat`); la app entera en un Windows recortado, sin WMI; las lecturas rápidas del arranque contra los comandos de Windows; clics mientras una lista se está completando, servicios que tardan en detenerse, partidas cortadas y la frecuencia de la pantalla a batería; Restart Manager, brillo e íconos; objetos GDI y User tras varias vueltas de ventana, paneles, pestañas y temas, y que quieta no se siga dibujando sola; trampas de PowerShell 5.1 en todo el código; nombres internos iguales en los dos idiomas; la seguridad de la web; y el modo simulación: siguiendo las llamadas de toda la app, no se llega a ningún comando que cambie Windows. También la energía en cada tipo de equipo (Intel con y sin núcleos E, Ryzen común, X3D de uno y dos CCD, disco mecánico, notebook con espera moderna): qué se cambia enchufada y con batería, un solo plan, ida y vuelta con el Modo partida y deshacer exacto. El sonido, con dispositivos inventados: 48000, 44100 y 192000 Hz, formato fijo, sin salida y fallas a mitad de camino. La etiqueta (probar) de cada solución. Y los íconos: siete tamaños, contraste sobre una barra clara y una oscura en todos los temas, y nada sin soltar. |
| `Test-Paridad.ps1` (ES y EN) | El catálogo tiene 203 ajustes. El estado de cada uno leído en lote (`Nativo.Estado`) es igual a la evaluación de referencia, en la revisión completa y al abrir. |
| `Test-SeguridadTarjetas.ps1` (ES y EN) | Las 26 + 3 funciones que leen las tarjetas de Ajustes dan lo mismo con el relleno a mitad de camino que con todo completo. |

Cada prueba también se puede correr sola, por ejemplo:

```
powershell -NoProfile -ExecutionPolicy Bypass -File .\Test-Paridad.ps1 -Script "C:\ruta\ChauriTune.ps1"
```

`Test-RedTeam.ps1` acepta `-Solo 1,7` para correr algunas de sus partes; la lista está al principio del archivo. Al terminar compara unos 350 valores de Windows leídos antes y después de abrir cada copia: tienen que ser los mismos.

`Comun-Suite.ps1` tiene el arnés que abre las copias. La carpeta `modulos\` tiene lo que se carga dentro de ellas.
