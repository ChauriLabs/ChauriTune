# Chauri Tune

Optimizá Windows 10 y 11 al máximo, fácil y sin romper nada, y tené a mano las herramientas de todos los días: barra de tareas a tu gusto, monitor de recursos, limpieza, reproductor de música, audio, brillo y más. Sin vender humo.

**Gratis, de código abierto (GPLv3) y sin conexiones a internet por su cuenta.** Cada ajuste explica en criollo qué cambia y qué dicen las pruebas reales, y casi todo se deshace con un clic. Privacidad, rendimiento, procesador, placa de video (NVIDIA, AMD e Intel), tipo de disco (HDD, SSD, NVMe), programas, inicio de Windows, juegos y reparaciones, en una sola herramienta en español.

Autor: **Chauri**. Versión 8.0. Antes se llamaba "Optimizador by Chauri".

Página del proyecto y descargas: **[github.com/ChauriLabs/ChauriTune](https://github.com/ChauriLabs/ChauriTune)**. Comunidad y ayuda: **[Discord de Chauri Tune](https://chaurilabs.github.io/ChauriTune/discord/)**.

English version: `ChauriTune-8.0-English.zip` in the [latest release](https://github.com/ChauriLabs/ChauriTune/releases/latest).

## Antes de abrirlo: qué NO hace

Si desconfiás de ejecutar algo como administrador, hacés bien. Esto es lo más importante:

- **No se conecta a internet por su cuenta.** No tiene telemetría, no baja nada escondido y no manda datos a ningún lado. Solo usa internet cuando vos lo pedís: instalar programas con winget, Windows Update o la prueba de ping y velocidad.
- **No toca Windows Defender, el Firewall ni Windows Update.** No los desactiva ni le agrega exclusiones al antivirus.
- **No promete "+50 FPS mágicos".** Bien configurado, Windows queda más ordenado, con menos procesos de fondo y menos tirones, pero los FPS dependen sobre todo de tu placa de video y tu procesador. Cada ajuste dice qué impacto real tiene.
- **No cambia nada sin poder volver atrás** (salvo lo que está marcado como irreversible, ver abajo). Antes del primer cambio crea un punto de restauración y guarda tus valores originales exactos en `C:\ProgramData\ChauriTune`.
- **No esconde código.** Es un solo archivo de texto (`ChauriTune.ps1`), sin ofuscar. Para abrir más rápido, compila en tu PC una pequeña parte de ese mismo archivo (escrita en C#) y la guarda como `nativo-....dll` en `C:\ProgramData\ChauriTune`, una carpeta que solo pueden modificar los administradores.

## Cómo usarla

1. Descargá el `.zip` solo de la [página oficial del proyecto](https://github.com/ChauriLabs/ChauriTune/releases) o del Discord. Antes de descomprimirlo: clic derecho > **Propiedades** > tildá **Desbloquear** > **Aceptar** (así Windows no te frena con avisos de "descargado de internet").
2. Descomprimilo: `ChauriTune.ps1` e `Iniciar-ChauriTune.bat` tienen que quedar en la misma carpeta.
3. Doble clic en `Iniciar-ChauriTune.bat` y aceptá el aviso de permisos de administrador.
4. Elegí cómo usarla (se cambia cuando quieras con el botón de arriba a la derecha o con Ctrl + M):
   - **Simple:** guiado y sin palabras técnicas.
   - **Avanzado:** todas las pestañas y los 203 ajustes del catálogo, con sus cambios exactos. Cada PC ve los que le sirven a su Windows: 201 en Windows 11 24H2 o posterior y 181 en Windows 10.

Funciona en Windows 11 y en Windows 10 desde la versión 1809, con el PowerShell que ya trae Windows: no hay que instalar nada. No funciona en Windows 7 ni 8.1.

**Si no sabés de PC (modo simple):**

1. En **Inicio**, tocá **Empezar** y respondé 6 preguntas: para qué usás la PC, si usás Bluetooth, impresora, Xbox, Copilot o una VPN.
2. Tocá **Optimizar ahora**: crea un punto de restauración y aplica todo (si hay algo para revisar, te lo muestra antes). Al terminar te ofrece reiniciar.
3. Después de reiniciar, abrí Chauri Tune: te muestra el **antes y después** (arranque, procesos, servicios, programas al inicio y memoria).
4. Si algo deja de andar, en **Inicio** tocá **Deshacer la última optimización**. También te avisa si después de optimizar se cerró algún juego o Windows registró errores.

**Si sabés lo que hacés (modo avanzado):**

1. Usá el asistente (20 preguntas), un perfil (Gaming, Producción, Trabajo o Básico) o marcá a mano en **Ajustes**. Cada ajuste dice si es *Recomendado*, *Recomendado si...*, *Opcional*, *Solo si te pasa* o *No recomendado* para tu equipo, si es seguro y qué cambia exactamente. Al pasar el mouse por la descripción se explican las palabras técnicas.
2. El modo avanzado arranca en **modo simulación**: muestra en el registro qué haría, sin cambiar nada. Cuando estés conforme, desactivala y tocá **Aplicar** (o Ctrl + Enter).
3. **Historial** tiene todo lo aplicado, con fecha, para deshacer cada ajuste por separado. F1 muestra los atajos de teclado.

### Si Windows o el antivirus te frenan

El programa es gratis y no tiene una firma comercial (cuesta cientos de dólares por año), así que Windows puede desconfiar:

- **"Windows protegió tu PC"** (pantalla azul de SmartScreen): tocá **Más información** > **Ejecutar de todas formas**. Si desbloqueaste el .zip antes de descomprimir, no aparece.
- **"¿Querés abrir este archivo?"**: tocá **Abrir** o **Ejecutar**.
- **El antivirus lo frena:** pasa a veces con scripts que cambian ajustes de Windows y piden administrador. **No desactives el antivirus:** compará la huella SHA-256 (más abajo) con la publicada por el autor, subí el .zip a [VirusTotal](https://www.virustotal.com) o leé el código, que es un solo archivo de texto.

### Si algo falla o querés volver todo atrás

- Desde la ventana: en **Inicio**, **Deshacer la última optimización**; en **Historial**, cada ajuste por separado o todo junto.
- Si la ventana no abre: doble clic en `Rescate-ChauriTune.bat`. Deshace todos los cambios registrados sin abrir la ventana.
- Último recurso: el punto de restauración que crea antes del primer cambio (`rstrui.exe`).

## Preguntas frecuentes

**¿Me pueden banear en un juego por usarlo?**
Chauri Tune cambia configuraciones normales de Windows (registro, servicios, energía); no se mete en los juegos ni toca sus archivos. Lo único a tener en cuenta: algunos anti-cheat exigen Secure Boot o la seguridad basada en virtualización (VBS). El ajuste avanzado que desactiva VBS nunca se marca solo, y la herramienta avisa si detecta un juego cuyo anti-cheat pide Secure Boot.

**¿Cuántos FPS voy a ganar?**
Depende del equipo, y en una PC sana suele ser poco. Donde más se nota es en menos tirones, menos programas de fondo y un Windows más ordenado. Cada ajuste dice su impacto esperado y la pestaña **Medir FPS** compara antes contra después con PresentMon, para que lo veas con tus propios números.

**¿Cambiar la barra de tareas hace más lenta la PC?**
No. Son opciones del propio Windows (alinear a la izquierda, no agrupar botones, íconos pequeños, sin Widgets y demás): se guardan en el registro y no queda nada corriendo. La única que hace trabajar un poco más al reloj es mostrar los segundos, y su descripción lo aclara. Ninguna de las de gusto se marca sola, y al deshacerlas vuelve lo que tenías.

**¿Sirve en notebooks?**
Sí. Detecta si es una notebook, no recomienda lo que gasta batería sin necesidad y no crea ningún plan de energía: ajusta el "Equilibrado" que ya usás, con respuesta más ágil enchufada y cuidando la autonomía con batería. Si tu equipo usa espera moderna (Modern Standby), sugiere el Modo de energía de Windows.

**¿Bajar el sonido a 44100 Hz da más FPS?**
No. Casi todos los juegos mezclan a 48000 Hz: con otra frecuencia, Windows tiene que convertir el sonido todo el tiempo. Lo recomendado para jugar es 48000 Hz. En **Salud > Sonido para jugar** ves a cuánto trabaja tu salida y, si el dispositivo lo acepta, la pasás con un clic.

**¿Qué quiere decir "(probar)" en una solución?**
Que ataca una causa concreta, y el mismo problema puede venir de otra: un driver, el hardware o tu proveedor de internet. La explicación dice cuál es. Si no era eso, los ajustes y las correcciones se deshacen con un clic. Las reparaciones que solo reinician servicios o borran cachés no dejan nada para deshacer.

**¿Sirve en Windows Home o necesito Pro?**
Sirve en los dos. Algunos ajustes usan políticas que Windows Home ignora, y su descripción lo aclara.

**¿Qué pasa cuando llega una actualización grande de Windows?**
Tu PC sigue funcionando normal. A veces Windows vuelve a activar algún ajuste; Chauri Tune lo detecta al abrir y lo volvés a aplicar con un clic.

**¿Deja algo corriendo en segundo plano?**
Solo si activás alguna función automática (limpieza mensual, avisos, modo juego automático, abrir sin pedir permiso, etc.). Todas se ven y se apagan en **Herramientas > Tareas automáticas**. Si lo dejás junto al reloj, en reposo usa casi nada de procesador; si no lo querés residente, elegí **Salir** al cerrar la ventana y los ajustes siguen aplicados igual.

**¿Cómo actualizo a una versión nueva?**
Descomprimí la versión nueva encima de la vieja y abrila. El historial y los respaldos viven en `C:\ProgramData\ChauriTune`, así que no se pierden.

**¿Cómo lo saco de la PC?**
Si querés, primero deshacé los cambios (Historial > deshacer todo) y apagá las tareas automáticas que hayas activado. Después borrá la carpeta donde lo descomprimiste y `C:\ProgramData\ChauriTune`.

**¿Qué no se puede deshacer?**
Quitar apps preinstaladas, quitar OneDrive y las limpiezas de archivos. Están marcados antes de aplicar; las apps y OneDrive se reinstalan desde la Microsoft Store o la pestaña **Instalar**.

## Qué incluye

- **Detección de hardware:** procesador (Intel, AMD, X3D, híbridos), placa de video y memoria, RAM, tipo de disco de Windows (NVMe, SSD SATA o HDD), BIOS, Secure Boot, TPM, activación y más.
- **Asistente de preguntas:** 6 preguntas en modo simple y 20 en avanzado, que deciden los ajustes "Recomendado si..." por vos. Las que se deducen del equipo (por ejemplo, si no hay Bluetooth) se saltan. Nunca marca avanzados ni nada que choque con tu hardware.
- **Antes y después:** mide arranque, procesos, servicios, programas al inicio, memoria, espacio libre y FPS antes de optimizar y después, y arma una imagen para compartir (se copia al portapapeles).
- **Perfiles** Gaming, Producción, Trabajo y Básico, que se adaptan al hardware y al tipo de disco, y **tus propios perfiles**: guardá lo que marcaste, exportalo a un archivo e importalo en otra PC.
- **Planes de energía según tu hardware:** se arman con lo que detectan (procesador, discos, placa de video y si es una notebook) y ajustan por separado la PC enchufada y la batería. En Intel sin núcleos E y en Ryzen comunes parten de "Máximo rendimiento". En Intel con núcleos P y E, Ryzen X3D y Ryzen 9 de dos CCD parten de "Equilibrado", que es lo que necesitan Windows y el driver de AMD para mandar cada juego a los núcleos correctos. Hay versiones *Máximo*, suaves y una para trabajo. La tarjeta dice qué detectó y "Ver qué cambia" muestra cada valor. Chauri Tune usa un solo plan propio, así no se acumulan, y al deshacerlo vuelve el tuyo. En notebooks no crea ninguno.
- **Ajustes** de privacidad, rendimiento, procesador, gráficos, red, desarrollo, barra de tareas, interfaz y mantenimiento.
- **Barra de tareas:** 15 opciones en un solo grupo: íconos a la izquierda, botones sin agrupar y con su nombre, íconos pequeños, "Finalizar tarea" con el clic derecho, segundos en el reloj, cada monitor con sus ventanas, sin Widgets, sin Chat, sin contadores y más. Cada Windows ve las suyas y todas vuelven a como estaban.
- **Tus juegos:** detecta los juegos instalados (Steam, Epic, Riot), da consejos para 23 juegos populares y simuladores (Le Mans Ultimate, F1, Assetto Corsa, iRacing, Euro / American Truck Simulator), avisa si un anti-cheat exige Secure Boot y marca los ajustes de Windows que más les sirven.
- **Pestaña Juegos:** en la tarjeta de cada juego instalado, **GPU alta** (Windows usa siempre la placa de video más potente) y **Sin FSO** (apaga las optimizaciones de pantalla completa) con un clic, mostrando si ya están puestas. También prioridad Alta fija para un juego en particular.
- **Apariencia y rendimiento de Windows:** efectos visuales en tres niveles (mejor apariencia, equilibrado y máximo rendimiento), más opciones de sistema: notificaciones, historial del portapapeles, Bloq Num, pantalla de bloqueo, Sensor de almacenamiento y otras.
- **Estado real:** al abrir, revisa Windows y muestra qué optimizaciones están en efecto; las que están "en parte" explican qué les falta y se completan con un clic (F5 para volver a revisar, Ctrl + F para buscar).
- **Pestaña Desinstalar:** todos los programas, juegos y apps de la Tienda en una lista con buscador y filtros, para desinstalar uno o varios con su desinstalador oficial, verificando que de verdad se hayan ido; con alternativa por winget y eliminación forzada (con copia para deshacer) para programas rotos. Sugiere bloatware de fábrica, antivirus de prueba y "optimizadores" para quitar, y muestra los programas que no usás.
- **Arranques ocultos:** servicios y tareas que instalan los programas (actualizadores de Adobe, Google, etc.) para frenarlos, con vuelta atrás. Dice cuáles corren al iniciar sesión y cuáles a ciertas horas.
- **Pestaña Historial:** todos los cambios aplicados, con fecha y un botón para deshacer cada ajuste por separado (o todo junto).
- **Pestaña Herramientas:** pausa de Windows Update de 1 a 5 semanas, limpieza de archivos temporales (%TEMP% y C:\Windows\Temp, con opción de borrar también los recientes), limpieza profunda (informes de cuelgues, restos de instaladores de drivers, registros viejos, versiones viejas de drivers, puntos de restauración viejos y Windows.old), analizador de espacio en disco con gráfico, lista de los archivos más grandes y **archivos olvidados** (descargas de más de 500 MB, volcados, Windows.old y cachés; busca y muestra, no borra), **¿qué programa usa un archivo?** (para cuando Windows no te deja borrarlo o moverlo), ping / jitter / pérdida y velocidad de red, y tareas automáticas (limpieza semanal y limpieza profunda mensual, salud, actualizaciones, punto de restauración semanal, revisión mensual, aviso de disco casi lleno, tema claro de día y oscuro de noche, y aviso si Windows deshizo optimizaciones).
- **Restos:** busca carpetas que dejan los programas desinstalados (las manda a la papelera).
- **Junto al reloj (panel rápido):** al cerrar la ventana puede quedar en la bandeja del sistema. Un clic en su ícono abre un panel al estilo de Windows 11, con los colores del tema: buscador de todo Chauri Tune, todo en mosaicos con ícono que se pintan cuando están activos y despliegan sus opciones (liberar RAM y borrar temporales diciendo cuánto se liberó, modo partida, mantener la PC despierta, dejar una ventana siempre visible (también con Ctrl + Alt + T), tema claro u oscuro de Windows, monitor de recursos (también con Ctrl + Alt + M), reproductor, volumen por programa), **modo presentación** (escritorio sin íconos y sin notificaciones para compartir pantalla o transmitir), **frecuencia de la pantalla** (60 Hz o el máximo; en notebooks puede bajar sola a 60 Hz sin cargador), **salida de audio y micrófono**, plan de energía, brillo (si tu pantalla lo permite), apagado programado y **arreglos de un clic** para los problemas más comunes: barra de tareas o Inicio trabados, búsqueda que no anda, internet que no carga páginas, sin sonido, impresora trabada y miniaturas que no aparecen. Los mosaicos se ordenan arrastrando uno sobre otro (intercambian su lugar), y con el engranaje elegís cuáles ver. El clic derecho abre un menú corto. **Ctrl + Alt + C** lo abre desde cualquier programa, y en Configuración podés hacer que Chauri Tune se abra solo junto al reloj al iniciar Windows. Desde ahí también avisa en el momento si un programa se agrega al arranque, al empezar y terminar de jugar, y si el driver de video está viejo (sin conectarse a internet); Inicio muestra todo lo que liberó y resolvió desde que lo usás, con un resumen semanal.
- **Cuidado automático:** un botón en Inicio activa avisos que no cambian nada solos (si Windows deshizo optimizaciones, revisión mensual y disco casi lleno), y si una actualización deshace algo, se restaura con un clic.
- **Pestaña Respaldo:** antes de formatear guarda tus archivos, la lista de programas (reinstalables con un clic), los drivers y tu perfil de Chauri Tune, también para dejar otras PC iguales.
- **Pestaña Salud:** chequeo de discos (SMART, desgaste, horas de uso), batería y errores de hardware, más un monitor de temperaturas en vivo con avisos. **Red y entorno de Windows** busca un proxy que quedó activo, sitios bloqueados o desviados en el archivo hosts y carpetas de PATH que ya no existen: revisar solo lee, y lo que corrijas se deshace. **Sonido para jugar** dice a cuántos bits y Hz trabaja tu salida de audio, la pasa a 48000 Hz solo si el dispositivo confirma que lo acepta (y vuelve al formato exacto de antes) y explica cómo descartar cortes por "mejoras de audio".
- **Pestaña Monitor:** procesador, memoria, placa de video, disco y red en vivo con gráficos de los últimos 60 segundos, los programas que más consumen y la red por programa. Incluye las funciones de RAMMap (vaciar memoria en espera, en espera de prioridad baja, conjuntos de trabajo y memoria modificada), un acceso directo "Liberar memoria" para el Escritorio y una limpieza automática como ISLC (mientras jugás o, si lo elegís, siempre).
- **Modo partida, batería Bluetooth y brillo:** con un clic prepara la PC para jugar (cierra lo que elijas, plan de alto rendimiento, Hz al máximo, sin notificaciones y, si hace falta, memoria en espera vaciada) y al terminar vuelve todo a como estaba, incluso después de un corte de luz; muestra la batería de tus dispositivos Bluetooth con aviso de batería baja; cambia el brillo de cada monitor.
- **Actualizar todo:** Windows Update (con drivers) y programas desde un botón.
- **Modo juego automático:** al abrir un juego prepara la PC como el modo partida (sin cerrar programas ni cambiar los Hz) y al cerrarlo vuelve todo al estado anterior. Nunca toca la prioridad de juegos con anti-cheat.
- **Pestaña Servicios:** todos los servicios de Windows con buscador; manual, desactivado o automático, con los esenciales protegidos y vuelta atrás. Además, la pestaña Ajustes trae 12 grupos de servicios explicados (Bluetooth, impresión, Escritorio remoto, red local, sensores y más).
- **Pestaña Medir FPS:** mide FPS promedio, 1 % low, 0,1 % low y tirones con PresentMon (Intel, código abierto) y compara antes contra después. Si hubo tirones, dice si coincidieron con el disco al máximo o con poca memoria disponible.
- **Basada en pruebas:** cada ajuste indica su impacto esperado en FPS y qué midieron los sitios especializados; las guías separan lo que sirve de los mitos de internet.
- **Instalar** programas con winget (packs básico, gaming, producción y trabajo), **Arranque** (programas que inician con Windows), **Guías y drivers**, reparaciones (con la etiqueta *(probar)* y qué causa ataca cada una), respaldo de drivers e informe de cambios.
- **Ayuda y diagnóstico** (Configuración): informe para soporte en un .zip y autoprueba.
- Registro de actividad con colores (errores en rojo, avisos en amarillo) y filtro *Solo problemas*.
- **Íconos en toda la interfaz**, sin internet: los reales de tus juegos, programas de inicio y arranques ocultos (leídos de sus .exe) y dibujos vectoriales, nítidos a cualquier escala, en botones, títulos, ajustes, guías, servicios e historial.
- **10 temas:** Claro, Oscuro, Medianoche, Neón, Rosa, Negro, Esmeralda, Turquesa, Cereza y Atardecer. El menú lateral se agranda o achica arrastrando su borde (o con el botón de arriba), y se acuerda del tamaño.

## Seguridad y transparencia

- Es un único archivo de texto (`.ps1`) que podés leer completo. No está ofuscado ni cifrado. La única parte que se compila son dos bibliotecas chicas (`nativo-....dll`) que se arman en tu PC a partir de ese mismo archivo, para abrir más rápido.
- No tiene telemetría ni se conecta a ningún servidor por su cuenta. Solo usa internet cuando vos lo pedís: winget al instalar, Windows Update y la prueba de red (Cloudflare, Google y Amazon).
- Crea un punto de restauración antes del primer cambio real y guarda los valores originales en `C:\ProgramData\ChauriTune` (con una copia de seguridad, por si se corta la luz mientras guarda).
- No desactiva ni modifica Windows Defender (tampoco le agrega exclusiones), el firewall ni Windows Update.
- Los ajustes marcados como **AVANZADOS** nunca se seleccionan solos y piden confirmación.
- Las tareas automáticas ejecutan una copia del script guardada en `C:\ProgramData\ChauriTune`, una carpeta que solo pueden modificar los administradores. Así ningún programa común puede alterar lo que corre con permisos elevados.
- Antes de leer esa carpeta, aparta los archivos que no creó un administrador (o que otro usuario podía modificar) y no acepta que la carpeta sea un enlace a otro lugar. Las limpiezas tampoco siguen enlaces de carpeta: si alguno apunta a otro lugar, se quita solo el enlace.

### Verificar que el archivo no fue modificado

Huella SHA-256 de `ChauriTune.ps1` (versión 8.0):

```
62a6b59aca8192834fa665b1cf0a492e90e925cb740578bc7eeacae7c713f630
```

Y la de la versión en inglés (el `ChauriTune.ps1` de `ChauriTune-8.0-English.zip`):

```
85050850ba4e415c744b90cbd7b79a99dfece45330dddf8d720a66b69b29daaf
```

En la herramienta: pestaña **Configuración > Verificar la integridad de este script (SHA-256)**. O en PowerShell: `Get-FileHash .\ChauriTune.ps1 -Algorithm SHA256`. Si no coincide con la huella publicada por el autor, no lo ejecutes.

### Antivirus

Algunos antivirus pueden advertir sobre scripts que modifican el sistema, piden administrador y ocultan la consola. Es una falsa alarma frecuente en herramientas de optimización. Ante la duda, leé el código o probalo en una máquina virtual.

## Para técnicos

### Línea de comandos (sin abrir la ventana)

Desde PowerShell como administrador, en la carpeta de la herramienta:

```
powershell -ExecutionPolicy Bypass -File .\ChauriTune.ps1 -Ayuda
powershell -ExecutionPolicy Bypass -File .\ChauriTune.ps1 -Listar
powershell -ExecutionPolicy Bypass -File .\ChauriTune.ps1 -Perfil gaming
powershell -ExecutionPolicy Bypass -File .\ChauriTune.ps1 -Perfil recomendados -Excluir red-dns-cloudflare -Aplicar
powershell -ExecutionPolicy Bypass -File .\ChauriTune.ps1 -Ids priv-telemetria,svc-xbox -Aplicar -SinPunto
powershell -ExecutionPolicy Bypass -File .\ChauriTune.ps1 -DeshacerUltima
```

Sin `-Aplicar` solo simula. Los perfiles son `recomendados`, `basico`, `gaming`, `produccion`, `trabajo` y `minimo`. Sirve para técnicos que dejan varias PC iguales. Códigos de salida: 0 = bien, 1 = hubo errores, 2 = parámetros incorrectos.

### Pendrive de técnico

Exportá tu perfil desde la pestaña Ajustes, renombralo `autoperfil.json` y dejalo junto a `Iniciar-ChauriTune.bat` en el pendrive. Al abrir Chauri Tune en cualquier PC, Inicio ofrece marcarlo con un clic. Solo lo marca: vos revisás y decidís si aplicar. Los ajustes **AVANZADOS** que traiga el perfil se nombran, pero no se marcan solos.

### Autoprueba

Doble clic en `Autoprueba-ChauriTune.bat`: recorre toda la herramienta en modo simulación, sin cambiar nada, y deja un informe en el Escritorio. Sirve para probar una versión nueva, por ejemplo en una máquina virtual.

## Historial de cambios

Lo nuevo de cada versión está en [`CAMBIOS.md`](CAMBIOS.md).

## Créditos y licencia

Proyecto independiente, con código propio. No está afiliado ni respaldado por Microsoft, Chris Titus Tech ni por ningún fabricante. Los nombres de programas y marcas pertenecen a sus dueños y se usan solo para identificarlos.

Licencia GNU GPL versión 3 (ver `LICENSE.txt`). Es software libre: podés usarlo, estudiarlo, modificarlo y compartirlo. Si distribuís una copia o una versión modificada, tiene que seguir siendo abierta, con esta misma licencia y el crédito al autor, y las versiones modificadas tienen que usar otro nombre: "Chauri Tune" es el nombre del proyecto original. El software se entrega "tal cual", sin garantías.

Las versiones hasta la 7.6 se publicaron con licencia MIT y siguen con esa licencia.
