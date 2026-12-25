# Chauri Tune: historial de cambios

## Cambios en la versión 8.0 (desde la 7.7)

La 8.0 tiene **203 ajustes**. Cada PC ve los que le sirven a su Windows: 201 en Windows 11 24H2 o posterior y 181 en Windows 10.

### Lo último que se sumó (24 de diciembre de 2026)

Si ya tenías la 8.0, descargala de nuevo y abrila igual: tus ajustes y tu respaldo quedan como estaban.

- **Energía según tu PC:** los planes de Chauri Tune se arman con lo que detectan (procesador, discos, placa de video y si es una notebook) y ajustan por separado la PC enchufada y la batería. La tarjeta dice qué detectó y "Ver qué cambia" muestra cada valor.
  - **Intel sin núcleos E y Ryzen comunes, de escritorio:** parten de "Máximo rendimiento", con los estados de reposo activos. Sin ellos, el procesador no llega a su frecuencia máxima.
  - **Intel con núcleos P y E, Ryzen X3D y Ryzen 9 de dos CCD:** parten de "Equilibrado" y no tocan el estacionamiento de núcleos. Windows y el driver de AMD lo usan para mandar el juego a los núcleos correctos.
  - **Discos y placa de video:** con un NVMe o una placa dedicada, y la PC enchufada, se apaga el ahorro de energía de PCI Express. Que los discos no se duerman se aplica solo si hay un disco mecánico.
  - **Notebooks:** no se crea ningún plan. Se ajusta el "Equilibrado" que ya usás y, con batería, se sigue cuidando la autonomía. Con espera moderna (Modern Standby) se recomienda el Modo de energía de Windows.
  - **Un solo plan propio:** al cambiar de uno a otro se reutiliza el mismo, así no se acumulan en el Panel de control. El que creó una versión anterior figura "en parte" hasta que lo vuelvas a aplicar. Al deshacer vuelve tu plan y el de Chauri Tune se borra.
- **Sonido para jugar** (Salud): dice a cuántos bits y Hz trabaja tu salida de audio y qué conviene. Lo recomendado es 48000 Hz, que es a lo que mezclan casi todos los juegos. Bajar a 44100 Hz no sube los FPS, y 96000 Hz o más puede provocar chasquidos. Si el dispositivo confirma que acepta 48000 Hz, lo pasás con un clic y con otro volvés al formato exacto que tenía. Los auriculares USB de formato fijo no se tocan. También explica cómo descartar las "mejoras de audio" (Nahimic, Sonic Studio, MaxxAudio) y dice si Windows te baja el volumen del juego cuando hablás.
- **Soluciones con la etiqueta (probar):** la llevan las reparaciones, los arreglos de un clic y los ajustes que resuelven un problema puntual, y cada uno dice qué causa ataca. El mismo problema puede venir de un driver, del hardware o de tu proveedor. Si no era eso, los ajustes y las correcciones se deshacen con un clic.
- **Íconos nuevos:** un velocímetro en forma de "C", del azul al cian, con fondo transparente y bordes lisos, sin puntitos claros en ningún tema. Hay un dibujo aparte para junto al reloj, nítido en barras claras y oscuras, y otro con un módulo de RAM para "Liberar memoria". Toman el color del tema, y los accesos directos que ya tenías se actualizan solos.
- **Aspecto renovado:** superficies lisas con bordes finos, interruptores y casillas al estilo de Windows 11 y más de cien íconos vectoriales. Inicio y Salud resumen el estado en un anillo, Monitor tiene un medidor por recurso y Medir FPS muestra los resultados en una tabla con barras. Se usa completa en ventanas chicas (desde 900 × 620) y con la escala de Windows al 150 %.
- **Abre antes y en reposo no gasta:** en la PC de pruebas, la ventana aparece a los 5,3 segundos (con la primera 8.0, a los 7,3) y entrar por primera vez a la sección más pesada la traba unas 130 milésimas (antes, 760). Quieta o junto al reloj ya no dibuja nada: usa entre 2 y 4 milésimas de segundo de procesador por minuto (antes, entre 760 y 2.400).
- **Deshacer, a prueba de cortes de luz:** primero se guardan todos los valores originales y recién después se cambia el primero. Si el respaldo queda dañado se usa su copia, y dos ventanas abiertas a la vez ya no se lo pisan.
- **Si algo falla, sigue y lo dice:** un ajuste con problemas ya no corta los demás. "Deshacer todo" y el rescate cuentan lo que quedó sin deshacer y lo guardan para reintentar. "Restaurarlas ahora", el botón de las optimizaciones que se perdieron, no aplicaba ninguna; ya funciona.
- **Los avanzados, solo si los elegís vos:** ya no se marcan al importar un perfil, al completar los que están en parte ni con el perfil del pendrive.
- **Más segura como administrador:** los `.bat` y la app llaman a los programas de Windows por su ruta completa, así un archivo con el mismo nombre en Descargas no se puede colar. Medir FPS ya no busca PresentMon en Descargas (lo elegís una vez), y Desinstalar muestra qué va a abrir cuando el programa se instaló solo para tu cuenta.
- **Código más fácil de leer:** hace lo mismo que antes, pero el archivo está escrito en renglones cortos, sin textos codificados ni bloques compactados, y la parte en C# nombra cada dato que le pide a Windows. Los tres `.bat` corren una sola orden de PowerShell, a la vista: el permiso de administrador lo pide la propia app. Si la abrís desde el PowerShell de 32 bits, ahora te avisa que uses el de 64 en vez de pasarse sola.
- **La simulación no toca nada:** en modo simulación, quitar la limpieza de memoria o el aviso de batería borraba su tarea de verdad, y el brillo de Herramientas y el reinicio en la BIOS también actuaban. Ya no.
- **Antes de formatear:** si algo no se copió (pendrive lleno, archivo en uso, carpeta enlazada a otro lugar), dice "NO formatees todavía" y nombra lo que falta. Antes podía decir que estaba todo listo.
- **Más arreglos:** el control de brillo de un monitor externo ya no lo deja casi negro; el ícono junto al reloj vuelve si se reinicia el Explorador; la pantalla recupera sus Hz al enchufar la notebook aunque la hayas apagado con batería; un disco de juegos desconectado ya no esconde los demás juegos, y Monitor ya no muestra como temperatura del procesador un valor fijo de la placa madre.

### Barra de tareas a tu gusto

- **Todo junto en un grupo nuevo:** Ajustes tiene el grupo **Barra de tareas**, con 15 opciones (las que ya estaban repartidas por otros grupos y seis nuevas). Escribí "barra de tareas" en el buscador y te lleva directo.
- **Botones e íconos:** íconos y botón Inicio a la izquierda, cada ventana con su botón y su nombre (sin agrupar, ahora también en Windows 10), íconos pequeños, y **"Finalizar tarea" con el clic derecho** para cerrar un programa colgado sin abrir el Administrador de tareas.
- **Menos ruido:** sin búsqueda ni Vista de tareas, sin Widgets o Noticias, sin el botón Chat, sin contadores sobre los íconos y sin destellos cuando un programa pide atención.
- **Reloj y monitores:** segundos en el reloj (ahora también en Windows 10), cada monitor con los botones de sus propias ventanas y mostrar el escritorio desde la esquina.
- **Cada Windows ve lo suyo:** si una opción no existe en tu versión, no aparece. Las que son de gusto nunca se marcan solas, ni con el asistente ni con los perfiles. Todas se deshacen desde Historial y vuelven al valor exacto que tenías.

### Utilidades nuevas para todos los días

- **Siempre visible:** deja la ventana que quieras por encima de las demás (un video, un chat, la calculadora) desde el panel rápido o con Ctrl + Alt + T. No toca juegos, programas antitrampas ni ventanas en pantalla completa, y al salir de Chauri Tune todo vuelve a la normalidad.
- **Tema de Windows:** un mosaico del panel rápido pasa Windows y las aplicaciones de claro a oscuro, y al revés.
- **Cada juego con sus opciones:** en la pestaña Juegos, la tarjeta de cada juego instalado tiene **GPU alta** (Windows usa siempre la placa de video más potente) y **Sin FSO** (apaga las optimizaciones de pantalla completa, solo si el juego da problemas). Muestran si ya están puestas, respetan las demás opciones que tenga ese juego y se deshacen tocando de nuevo. En los juegos de Xbox y Game Pass, un botón abre la página de Gráficos de Windows, que es donde se elige.
- **¿Qué programa usa un archivo?** (Herramientas): cuando Windows dice que un archivo o una carpeta está en uso, te muestra qué programa lo tiene abierto y qué hacer. Le pregunta a Windows con la misma función que usan los instaladores (Restart Manager) y no cierra nada.
- **Archivos olvidados** (Herramientas): busca descargas y temporales de más de 500 MB, volcados de errores, instalaciones anteriores de Windows y cachés. Esta búsqueda y la de archivos más grandes se pueden cancelar, y ninguna borra nada: te llevan a la limpieza que corresponde.
- **Red y entorno de Windows** (Salud): encuentra un proxy que quedó activo, sitios bloqueados o desviados en el archivo hosts y carpetas de PATH que ya no existen. Revisar solo lee. Si corregís algo, antes se guarda lo que había (del archivo hosts, una copia exacta) y se deshace desde Historial o con el rescate. El chequeo de salud también lo avisa.
- **Arranques ocultos** dice qué tareas corren al iniciar sesión o arrancar Windows y cuáles a ciertas horas, y pone primero las del arranque.
- **Instalar** suma Sysinternals Suite, las herramientas de diagnóstico oficiales de Microsoft en un solo paquete.

### Pestañas más claras

- **Juegos, rediseñada:** cinco tarjetas en el orden en que se usan (Modo partida, herramientas, tus juegos, modo juego automático y optimizar un juego). Cada juego tiene su tarjeta con su ícono y de qué tienda es, los consejos se despliegan por juego y las explicaciones largas quedan plegadas en "Cómo funciona".
- **Un bloque, una tarjeta:** Salud, Configuración, Respaldo, Medir FPS, Herramientas y Monitor de recursos separan cada tema en su recuadro, con su ícono, su título y su botón. En Arranque e Historial cada programa y cada cambio va en su fila, y las tablas largas de Desinstalar y Servicios alternan el tono de las filas.
- **Textos que no se cortan:** las casillas con texto largo bajan de renglón en vez de cortarse en el borde.

### Más rápida y con el aspecto de Windows 11

- **Abre antes y queda libre enseguida:** la ventana aparece antes y responde apenas se ve (se trababa unos segundos mientras terminaba de revisar el estado). La pestaña Ajustes se arma de a poco después de abrir: la primera vez que entrás tarda unos 0,5 segundos.
- **Aspecto nuevo, al estilo de Windows 11:** todos los textos se leen bien en los 10 temas (contraste AA); los botones cambian de verdad al pasar el mouse y al apretar, sin perder nitidez; la acción principal de cada vista se destaca y las demás son más sutiles; barras de desplazamiento finas que se agrandan al acercarte; un anillo de color marca dónde estás cuando usás el teclado; una sola escala de tamaños de letra; tarjetas, márgenes y esquinas parejos en todas las pestañas, el monitor chico y el reproductor.
- **Buscadores y filtros más claros:** los buscadores tienen lupa y el texto de ayuda adentro; los filtros y el orden de Desinstalar y Mis apps, los packs de Instalar y los perfiles de Ajustes son grupos de botones, con el elegido resaltado.
- **Sin pestañeo al abrir una pestaña:** la primera vez que abrías Instalar, Desinstalar, Mis apps, Arranque o Juegos con la ventana maximizada, toda la ventana se achicaba y se volvía a agrandar en un instante. Ya no pasa, y las listas que se cargan al abrir aparecen de una sola vez, sin que la pestaña se apague ni se corra lo de arriba.
- **Desinstalar abre sin la pausa de 2 segundos:** la lista aparece enseguida (unos 1,2 segundos la primera vez; antes, 2,3) y los íconos llegan de a poco, sin trabar la ventana.

### Junto al reloj: panel rápido, monitor y reproductor

- **Panel rápido nuevo, al estilo de Windows 11:** con Chauri Tune en la bandeja, un clic en su ícono (o Ctrl + Alt + C desde cualquier programa) abre un panel con los colores del tema. Arriba tiene un buscador de todo el programa (ajustes, herramientas, pestañas y arreglos; Enter lo hace o te lleva ahí) y la RAM en uso. Abajo, todo son mosaicos con ícono: Liberar RAM, Borrar temporales, Modo partida, Presentación, Mantener despierta, Siempre visible, Tema de Windows, Apagar más tarde, Pantalla (Hz), Energía, Brillo, Sonido, Micrófono, Volumen por app, Monitor, Reproductor y Solucionar. Los que están activos se pintan con el color del tema y cada uno muestra su valor actual (144 Hz, el plan, el dispositivo, el brillo, la hora del apagado). Pantalla, Energía, Sonido y Micrófono cambian con un solo clic cuando hay dos opciones (por ejemplo, parlantes y auriculares); con tres o más, despliegan la lista justo debajo de su fila, con un tilde en la elegida. Se mueve arrastrando el encabezado, se agranda o achica desde los bordes izquierdo y derecho, y los mosaicos se reacomodan solos (más ancho, más por fila, con las letras del mismo tamaño); recuerda el ancho.
- **Armá tu panel:** los mosaicos se ordenan en el mismo panel agarrando uno y soltándolo sobre otro: los dos intercambian su lugar (un marco del color del tema muestra con cuál) y el resto queda donde estaba. El engranaje de arriba deja tildar los que usás (quedan solo esos) y ordenarlos arrastrando, con flechas o mandando uno al final con un clic. Se guarda al momento y "Como venía" vuelve al original.
- **Ícono junto al reloj:** el clic izquierdo abre el panel rápido; el clic derecho, un menú corto (abrir el panel, abrir Chauri Tune, monitor de recursos, reproductor y salir). Cerrar la ventana con Chauri Tune ya junto al reloj solo la esconde, sin volver a preguntar.
- **Monitor chico:** desde el mosaico Monitor del panel rápido, el menú del clic derecho ("Monitor de recursos") o Ctrl + Alt + M se abre una ventanita con el uso del procesador, la RAM, el disco y, en placas NVIDIA, uso, frecuencia, temperatura, consumo y memoria de la placa de video. La temperatura del procesador aparece solo si Windows la informa o si tenés Libre Hardware Monitor abierto; la del disco, siempre que Windows la dé. Tiene Liberar RAM y Borrar temporales, se agranda y achica desde el borde (el contenido se escala con el ancho, así las letras no cambian de tamaño cuando aparece una fila) y ya no se abre solo al pasar el mouse por el ícono (se abría sin querer al ir a hacer clic).
- **Reproductor de música:** una ventanita con la canción que suena, la tapa del disco, play/pausa, anterior, siguiente, volumen y un buscador que abre los resultados en Spotify o YouTube Music. Funciona con cualquier reproductor que use los controles multimedia de Windows.
- **Liberar RAM dice cuánto liberó:** desde el panel, el monitor, el buscador o el atajo vacía la memoria en espera (lo mismo que la tarea programada, sin tocar lo que usan los programas abiertos) y muestra cuánto se vació y cuánta memoria quedó libre. Borrar temporales muestra cuántos archivos y cuánto espacio borró.
- **Atajos de teclado:** Ctrl + Alt + M abre el monitor de recursos, Ctrl + Alt + P el reproductor, Ctrl + Alt + R libera la RAM y Ctrl + Alt + T deja siempre visible la ventana activa, aunque estés jugando. Se apagan desde Configuración.
- **Arreglos de un clic** para los problemas más comunes, desde el panel, el buscador o Configuración: barra de tareas o menú Inicio que no responden (reinicia el Explorador), búsqueda que no funciona, hay internet pero las páginas no cargan, no se escucha el sonido, impresora trabada y fotos sin miniatura. Cada uno pide confirmación y avisa cómo terminó.
- **Modo presentación:** oculta los íconos del escritorio y silencia las notificaciones emergentes para compartir pantalla, grabar o transmitir. Al apagarlo vuelve todo como estaba (y si se cortó la luz con el modo activo, Chauri Tune lo avisa al abrir).
- **Frecuencia de la pantalla (Hz):** con todas las que admite tu monitor. En notebooks, opción para bajar a 60 Hz al desenchufar el cargador y volver al enchufarlo. Si la pantalla no acepta una frecuencia, el panel lo dice y sigue mostrando la real.
- **Sonido y micrófono con un clic:** cambia la salida (parlantes, auriculares, monitor) y el micrófono para todo: juegos, música y llamadas, con las funciones de sonido de Windows. Los programas abiertos que tenían su propio dispositivo elegido en Windows ("Volumen de la aplicación y preferencias de dispositivo") también pasan al nuevo, sin reiniciarlos (en Windows 11; en Windows 10 cambia solo el predeterminado). Lo que un programa elige dentro de su propia configuración (Discord, OBS, un juego) se cambia en ese programa. También desde Herramientas.
- **Más cosas de todos los días:** volumen por programa (por ejemplo, Discord más bajo que el juego), plan de energía, brillo (el mosaico aparece solo si tu pantalla permite cambiarlo desde Windows), apagar o reiniciar la PC más tarde (lo maneja Windows y se cancela desde el mismo panel) y "Mantener la PC despierta" mientras baja un juego.
- **Abrir junto al reloj al iniciar Windows** (opcional, apagado de fábrica): medio minuto después de iniciar sesión queda en la bandeja, sin ventana y sin el cartel de permisos.
- **Avisos que se pueden tocar:** si un programa se agrega solo a los que arrancan con Windows, avisa en el momento (tocando el aviso vas directo a la pestaña Arranque). Con el modo juego automático, avisa al empezar a jugar y, al cerrar el juego, cuánto jugaste y cuánta memoria se liberó (se apaga en Configuración). Si al disco de Windows le quedan menos de 10 GB (o menos del 8 %), avisa como mucho una vez por día.

### Modo partida: la PC lista para jugar y de vuelta a como estaba

- **Modo partida renovado:** además de cerrar los programas que elegís (ahora también fondos animados como Wallpaper Engine), mientras dura la partida activa el plan de energía de alto rendimiento (si ya usás uno, como el Máximo, lo deja), sube la pantalla a sus Hz máximos si estaba más baja, silencia las notificaciones y, si queda poca memoria libre, vacía una vez la memoria en espera. Opcionales: bajar la prioridad de los programas de fondo (nunca juegos, anti-cheats, audio, Discord ni OBS) y el temporizador de 0,5 ms solo durante la partida (Windows 11). Cada opción se elige en la pestaña Juegos y queda recordada. El mosaico Modo partida del panel rápido ofrece las dos formas: empezar (o terminar) la partida ahora, o prender el modo juego automático, y ahí mismo muestra los programas abiertos con una casilla para tildar qué cerrar (navegadores, apps junto al reloj, máquinas virtuales y demás); lo tildado se recuerda. Las máquinas virtuales nunca se cierran a la fuerza: se les pide cerrar y avisan antes de apagarse. Al terminar vuelve todo exactamente a como estaba y reabre lo que cerró (sin permisos de administrador). La lista de programas para cerrar ahora incluye también los que corren en segundo plano o solo junto al reloj (por ejemplo Discord minimizado), marcados como "en segundo plano"; nunca ofrece drivers, anti-cheats ni partes de Windows.
- **Si se corta la luz jugando**, se reinicia la PC o Chauri Tune se cierra de golpe, al volver a abrirlo se restaura todo (plan, Hz, notificaciones, prioridades). También lo hace el modo rescate. El modo juego fijo, que antes dejaba puesto el plan de juego después de un corte, ahora vuelve solo al plan de antes.
- **Modo juego automático:** usa las mismas opciones al abrir uno de tus juegos (sin cerrar programas ni cambiar los Hz con el juego ya abierto, para no dejar la pantalla en negro) y termina la partida al cerrarlo. Si ya empezaste una a mano, la respeta.
- **Juegos con anti-cheat:** Chauri Tune ya no toca la prioridad ni la afinidad del juego si está corriendo Vanguard, FACEIT, Easy Anti-Cheat, BattlEye, GamersClub, EA AntiCheat (Javelin), Ricochet (Call of Duty), Tencent ACE, nProtect GameGuard o PunkBuster, tampoco desde el modo juego fijo.
- **Lo que quedó afuera a propósito:** pausar la indexación de Windows (Windows ya la frena sola mientras usás la PC; en un SSD no se nota y detenerla puede romper la búsqueda del menú Inicio).

### Ventana principal

- **Paleta de temas:** el botón Tema abre una paleta con una vista previa de cada uno. Se suman siete temas: Neón (violeta), Rosa, Negro (negro puro, ideal para pantallas OLED), Esmeralda, Turquesa, Cereza y Atardecer, y Medianoche pasa a ser azul marino. En los temas de color el texto es neutro y el color queda para títulos, botones y lo seleccionado. El ícono (barra de tareas, junto al reloj, encabezado, pantalla de carga y accesos directos) toma el color del tema. La primera vez, Chauri Tune elige el tema que va con los colores de Windows.
- **Buscador más a mano:** una barra grande en el centro del encabezado (sigue abriendo con Ctrl + K). En ventanas angostas, los botones de punto de restauración y tema quedan solo con el ícono.
- **Menú lateral:** se agranda o achica arrastrando su borde derecho, o con el botón de arriba (solo íconos o con nombres); doble clic en el borde vuelve al tamaño automático. Configuración pasa a un engranaje al pie del menú, siempre a mano. Características opcionales y Reparaciones y accesos directos se mudaron al final de Herramientas. En pantallas bajas el menú se compacta solo.
- **Monitor de recursos:** la pestaña Monitor ahora se llama así y tiene liberar RAM y borrar temporales con un clic. Se pausa con la ventana minimizada o en otra pestaña.
- **Mi PC ahora se llama Inicio** y la pestaña de programas que arrancan con Windows pasa a llamarse **Arranque**. Inicio queda más limpio: la guía personalizada sigue en su propia pestaña (Mi guía), los perfiles se eligen en Ajustes o con las preguntas, y se sacó el "Orden sugerido" (está paso a paso en Guías y drivers).
- **Modo simple más simple:** muestra Inicio, Monitor de recursos, Instalar, Mis apps, Salud e Historial, e Inicio muestra solo lo principal del equipo.
- **Asistente más rápido:** si tenés impresora conectada, o si es una notebook, algunas preguntas vienen respondidas (las podés cambiar). Al terminar, "Optimizar ahora" aplica directo, salvo que haya algo para revisar.
- **Historial:** arriba de la lista se ve lo último que se deshizo (hasta 20 cambios).
- **Lo que Chauri Tune hizo por tu PC:** Inicio muestra el acumulado (memoria y disco liberados, optimizaciones restauradas, problemas resueltos, programas sacados del arranque y partidas con el modo juego) y una vez por semana llega un resumen corto.
- **Optimizaciones que se perdieron:** además de "Restaurar", Inicio tiene "Ver cuáles se perdieron", con el motivo de cada una, para verlas marcadas en Ajustes o restaurarlas. El aviso al iniciar sesión, si lo tocás, abre ese detalle.
- **Tiempo de arranque:** la pestaña Arranque muestra cuánto tardó Windows en arrancar la última vez (en total y hasta el escritorio).
- **Herramientas nuevas:** ver las contraseñas Wi-Fi guardadas (elegís una red y se muestra solo esa, sin guardarla ni copiarla a ningún lado) e informe de la batería de las notebooks.
- **Driver de video viejo:** si el de tu placa NVIDIA, AMD o Intel tiene más de 6 meses (un año en las integradas de Intel), Salud lo avisa y Configuración abre la página oficial de descarga. Se mira la fecha del driver instalado: no se conecta a internet.
- **¿Hay una versión nueva?** en Configuración abre la página de versiones en tu navegador (el programa nunca se conecta solo).
- **Una sola copia abierta:** si Chauri Tune ya está abierto (o junto al reloj) y lo abrís de nuevo, aparece la ventana que ya estaba. Si al abrir una versión nueva queda otra abierta, ofrece cerrarla, y las tareas automáticas y el ícono junto al reloj pasan a usar la versión que abriste.
- **Juegos:** aparecen en la grilla todos los juegos instalados de Steam y Epic, en cualquier disco, con su ícono (el mismo de su acceso directo). Marcados, cuentan para el modo juego automático, la limpieza de memoria mientras jugás y "GPU de alto rendimiento para mis juegos". Para el modo juego automático se toma el ejecutable real del juego.
- **Medir FPS explica los tirones:** si hubo tirones, dice si coincidieron con el disco al máximo o con poca memoria disponible.
- **Pendrive de técnico:** un `autoperfil.json` junto a Chauri Tune se ofrece en Inicio para marcarlo con un clic.

### Ajustes y Salud

- **Ajustes nuevos:** auriculares Bluetooth siempre en calidad alta (sin modo manos libres), solución para audio Bluetooth entrecortado (desactivar AAC), solución para tirones con joystick (Microsoft GameInput), pantalla de bloqueo sin Windows Spotlight, ruta completa en la barra de título del Explorador y volcados chicos en los pantallazos azules. Los que son "solo si te pasa" nunca se marcan solos.
- **Temporizador fijo en 0,5 ms** (avanzado, apagado de fábrica, solo Windows 11): una tarea muy liviana mantiene la resolución de temporizador más fina de la PC para todo el sistema, sin instalar nada. Sirve sobre todo en juegos con límite de FPS; corre sin ventana y se deshace desde la misma lista. En Windows 10 no se ofrece: desde la versión 2004 el pedido le sirve solo al programa que lo hace. Para no gastar energía en reposo, también se puede activar solo mientras dura el Modo partida. La tarea usa scripts en texto plano guardados en `C:\ProgramData\ChauriTune` (sin comandos codificados), y al deshacerlo se quita también lo que hayan dejado versiones anteriores.
- **Planes Máximo:** el estado mínimo del procesador pasa de 100 % a 10 % o menos. Con la preferencia energética en rendimiento, el Boost agresivo y la respuesta inmediata, el procesador sube al máximo apenas el juego lo pide: las pruebas no muestran diferencia en los FPS mínimos, y en reposo consume y calienta menos. Quien lo quiera siempre al máximo tiene el ajuste "Procesador siempre a frecuencia alta".
- **Equipos con espera moderna (Modern Standby):** Chauri Tune lo detecta. Como ahí Windows solo garantiza el plan Equilibrado, los planes propios dejan de recomendarse y se recomienda "Modo de energía: Mejor rendimiento"; el mosaico Energía del panel ofrece los tres modos de energía de Windows en lugar de los planes.
- "Placa de red sin ahorro de energía" también apaga la baja automática de velocidad de Realtek, y "Actualizadores de Google en manual" incluye el actualizador nuevo de Google (GoogleUpdater).
- **Borrar temporales también limpia la caché de los navegadores** (Chrome, Edge, Brave, Opera, Vivaldi y Firefox): nunca contraseñas, cookies, historial ni pestañas, y los navegadores abiertos se saltean.
- **Salud** avisa si Microsoft GameInput está duplicado, si la placa de red tuvo cortes (Realtek 2.5GbE e Intel I225/I226) y, si Windows Update falla una y otra vez, qué significa el código y cómo se arregla.
- "Prioridad al rendimiento del procesador (EPP y Boost)" ya no se recomienda en notebooks, y "Modo de energía de Windows: Mejor rendimiento" no se puede marcar junto con un plan de energía (Windows lo ignora apenas se activa otro plan).
- **Más seguro al deshacer:** si dos ajustes cambian el mismo servicio, deshacer uno no lo devuelve mientras el otro siga aplicado. Al deshacer un plan de energía de Chauri Tune se borran también los ajustes de energía hechos sobre ese plan. El modo rescate borra el registro de "última optimización" y apaga el modo presentación si quedó prendido.
- **Deshacer, todavía más exacto:** si un cambio tuvo que crear carpetas del registro, al deshacerlo también se borran (solo si quedaron vacías). El modo de energía, el último acceso de los archivos, Teredo y el menú F8 vuelven al valor que tenían antes, no a uno fijo. Si Windows no deja restaurar un servicio, queda anotado para reintentarlo, y "Volver a fábrica" ya no borra valores que Windows trae de fábrica: los pone en su valor.
- **"Restablecer la red" cuida lo tuyo:** vuelve a poner los DNS que habías elegido, y avisa antes si tenés una IP fija o un programa (algunas VPN y antivirus viejos) que habría que reinstalar.
- **Recomendaciones más finas:** en notebooks, que Windows no apague los puertos USB ya no se recomienda porque sí (gasta batería), y con Windows Insider la telemetría figura como no recomendada, porque sin ella dejan de llegar las versiones de prueba. "Desactivar telemetría" incluye la tarea nueva de Windows 11 24H2.

### Más rápido y liviano

- **Navegación instantánea:** el menú lateral se marca apenas lo tocás y la sección se arma enseguida después (Historial, Instalar, Desinstalar, Mis apps, Arranque y Servicios pasaron de 0,3 a 2,4 segundos a unos 10 a 25 ms en aparecer). Filtrar y ordenar listas, el buscador (Ctrl + K) y el cambio de tema son entre 2 y 7 veces más rápidos, y el panel rápido abre en alrededor de 0,1 segundos, también la primera vez: junto al reloj se prepara solo, sin mostrarse ni gastar memoria de más, y muestra los datos de la vez anterior mientras los actualiza al instante.
- **Consume menos junto al reloj:** al abrir, las consultas de tareas, permisos y hardware se hacen una sola vez y en paralelo. Junto al reloj usa unos 100 MB de memoria en vez de unos 380 MB y casi nada de procesador: libera lo que no necesita al ocultarse y al cerrar el panel, el monitor o el reproductor, se entera de los cambios de energía y de los pedidos de abrirse por avisos de Windows en vez de revisar cada pocos segundos, y busca los juegos abiertos con una sola lectura compartida.
- **Tareas automáticas más livianas:** las que corren sin ventana (tema claro/oscuro, aviso de disco, limpiezas, revisiones), los vigías de fondo, el modo rescate y la línea de comandos ya no cargan la parte gráfica: el tema y el aviso de disco terminan en 1 a 2 segundos en vez de 5 a 7, y la limpieza de memoria al jugar y el aviso de batería quedan en unos 15 MB en vez de más de 200 MB (el vigía del modo juego fijo, en unos 15 a 30 MB en vez de 80). Al iniciar sesión arrancan escalonadas (entre 30 y 90 segundos después) y los domingos tienen horarios separados (punto de restauración 11:45, limpieza 12:00, salud 12:10, actualizar 12:20, limpieza profunda 12:35 y revisión mensual 12:50); las que ya tenías se acomodan solas la próxima vez que abrís Chauri Tune. El modo rescate también borra la carpeta de Chauri Tune en el Programador de tareas.

### Arreglos

- **DNS:** Windows a veces guarda los DNS con relleno al final y, al deshacer el ajuste de DNS, no los aceptaba de vuelta. Ahora se limpian al leerlos, también en los respaldos que ya tenías.
- El ajuste de Teredo podía figurar como "no aplicado" si la PC estaba muy cargada al abrir. Ahora se vuelve a consultar antes de responder.
- "No registrar el último acceso de los archivos" ahora se aplica y se lee con `fsutil`, como lo maneja Windows, así no aparece como perdido después de reiniciar.
- El aviso de optimizaciones perdidas ya no le echa la culpa a una actualización de Windows: dice que la pudo cambiar Windows, un driver o algún programa.
- "Que Windows no apague los puertos USB" aparecía como "aplicado" y a la vez en "Sin aplicar". Ahora la revisión cuenta solo los dispositivos conectados y queda "en parte" si solo faltan los que conectaste después.
- Si un ajuste se aplicó pero ya no está en efecto (por ejemplo, la placa de red después de actualizar su driver), ya no dice "aplicado": dice "aplicado antes, ya no está en efecto" y explica por qué. "Que Windows no apague la placa de red" también reconoce lo que hacían las versiones anteriores.
- **Juegos que ya desinstalaste** (por ejemplo Dota 2) dejan de figurar como instalados y se desmarcan solos: Steam y Windows a veces dejan el registro del juego aunque la carpeta ya no esté, y ahora solo cuenta si la carpeta sigue ahí con archivos.
- **Colores:** los textos de las páginas ya no toman el color del tema por estar en la pestaña elegida (en Cereza, datos como el estado de Windows o los ajustes marcados salían en rojo y parecían errores). El color queda para títulos, botones y lo seleccionado. Doble clic en el ícono junto al reloj ya no deja el panel rápido a medio dibujar detrás de la ventana.
- Los juegos de Steam con símbolos en el nombre (por ejemplo "F1® 25") se leían mal y no se reconocían.
- Los mensajes dicen "1 ajuste" o "3 ajustes" según corresponda (antes, por ejemplo, "1 optimizaciones" o "cambio(s)"), y el estado del disco dice "en buen estado" en vez de "Healthy".
- Los botones de Servicios se habilitan recién al elegir uno; en una PC de escritorio, 60 Hz dice "ahorra energía" en vez de "ahorra batería"; la métrica de memoria libre del antes y después ya no se marca como mejor o peor; las fechas y cantidades del historial ya no van con el color de acento.
- "Medir" los archivos temporales ya no entra en enlaces de carpeta, igual que la limpieza: lo medido coincide con lo que se borra.
- Arranques ocultos: no repite el nombre del servicio cuando ya viene en su nombre visible y no muestra tareas internas de Windows sin programa. Restos: no sugiere borrar las carpetas de los anti-cheat (Easy Anti-Cheat, BattlEye y Riot Vanguard).
- Los cartelitos que aparecen al pasar el mouse en el panel rápido, el monitor y el reproductor toman los colores del tema, y el tilde de las casillas quedó centrado en su cuadrito.
- **Versión en inglés completa:** quedaban unos 300 textos en español (nombres de algunos ajustes y de los temas, mosaicos del panel rápido y mensajes del registro de actividad) y, en Modo Simple, la tarjeta de tu equipo no mostraba el sistema, el procesador ni el modelo. Ya está todo traducido.
- **Comunidad en Discord:** el botón pasa por la web del proyecto, que lleva a la invitación vigente. Así sigue andando aunque la invitación cambie.
- **Más robusto:** la carpeta de datos nunca sigue enlaces que otro usuario haya dejado preparados (ni al protegerla ni al medir carpetas de restos o de drivers).

## Cambios en la versión 7.7 (desde la 7.6)

- **Para usarlo día a día:**
  - Cuando una actualización de Windows deshace optimizaciones, Mi PC ofrece **Restaurar las optimizaciones que se perdieron**: te muestra la lista y las vuelve a aplicar con un clic.
  - **Cuidado automático:** un solo botón en Mi PC activa tres avisos que no borran ni cambian nada por su cuenta (si Windows deshizo optimizaciones, una revisión mensual de espacio y programas nuevos al inicio, y si al disco le queda poco espacio).
  - **Al cerrar la ventana**, Chauri Tune pregunta si querés salir o dejarlo junto al reloj (con su propio ícono, ya no el de PowerShell). Para que no pregunte más, se elige en Configuración > Al cerrar la ventana.
  - **Menú rápido en la bandeja:** cuando Chauri Tune sigue funcionando junto al reloj, el clic derecho en su ícono permite liberar memoria, activar el modo partida con los programas que ya elegiste (y volver a abrirlos), y cambiar el brillo de los monitores, sin abrir la ventana. Al pasar el mouse muestra la memoria disponible. El menú usa los colores del tema elegido (Claro, Oscuro o Medianoche) y cambia al momento si cambiás de tema.
- Compatible con Windows 10 desde la versión 1809 (incluidas la LTSC 2019, la LTSC 2021 y la 22H2). Se ocultan solos los 18 ajustes de funciones que solo existen en Windows 11 (menú contextual, Widgets, Inicio, Galería, Snap, etc.); en la 1809 / LTSC 2019 se ocultan además HAGS y el almacenamiento reservado, que esa versión no tiene. Todo lo demás funciona igual: ajustes, asistente, perfiles, Historial, Salud, Instalar, Desinstalar, Servicios y Juegos.
- Los textos que nombraban "Windows 11" ahora dicen la versión que tenés.
- Windows 10, después de probarlo en una 22H2: "Fondo nítido en la pantalla de inicio de sesión" vuelve a verse (esa opción existe desde Windows 10 1903), así que se ocultan exactamente 18 ajustes y no 19.
- Windows 10: "Quitar apps preinstaladas" no podía quitar las apps de fábrica (Clima, Obtener ayuda, Solitaire, Visor 3D, Películas y TV, etc.): Windows 10 devolvía el error 0x80070002. Ahora, si falla, las quita usuario por usuario y comprueba que no hayan quedado instaladas. El error, cuando lo hay, ocupa una sola línea en el registro.
- Windows 10: con el tema Oscuro o Medianoche, la barra de título de la ventana quedaba blanca hasta salir de pantalla completa. Ahora cambia de color al momento, también al cambiar de tema.
- Windows 10: más textos dicen "Windows 10" (Hyper-V, pantalla de bloqueo, BitLocker, barras de desplazamiento, la pregunta de Copilot del asistente) y la guía ya no pide "actualizar Windows 11 a 24H2". Con procesadores Intel de núcleos P y E avisa que Windows 10 no los aprovecha como Windows 11.
- Windows 10: VALORANT y League of Legends ya no dicen que sin Secure Boot "no van a iniciar" (en Windows 10 Vanguard no lo exige). Ahora explican lo que pide Riot: con la Seguridad basada en virtualización (VBS) activada hacen falta TPM 2.0 y BIOS en modo UEFI, y si la PC no los tiene (error VAN 9005), la solución es desactivar VBS.
- Arreglo: después de usar el modo simple, al volver al avanzado el modo simulación quedaba desmarcado (y así se guardaba para la próxima vez). Ahora vuelve como estaba y se guarda lo que elegiste en el modo avanzado.
- Arreglo: sin driver de video (adaptador básico de Microsoft) "Tu equipo" mostraba la pantalla "a 1 Hz" y avisaba que estaba a 60 Hz. Ahora muestra solo la resolución.
- La elección de modo dice cuántos ajustes hay de verdad en tu Windows (189 en Windows 11; en Windows 10, sin los que son solo de Windows 11), en vez de un "155" fijo.
- Plurales: "1 app detectada" y "1 mejora activa" en vez de "1 apps" y "1 mejoras".
- Windows 10, probado de nuevo en una 22H2 limpia: el ajuste "Desactivar Copilot y Recall" se llama "Desactivar Copilot (IA)", porque Recall no existe en Windows 10.
- Los .bat (Iniciar, Autoprueba y Rescate) ya no muestran dos veces el aviso "¿Querés abrir este archivo?" cuando el .zip no se desbloqueó: el segundo quedaba escondido detrás de otras ventanas y parecía que no pasaba nada.
- Autoprueba: el informe lista solo los errores y avisos que aparecieron durante la prueba (antes incluía los de todo el día), y el monitor de recursos tiene más tiempo para su primera lectura, que en una máquina recién encendida puede tardar.
- Encabezado: con la ventana angosta (por ejemplo una notebook con Chauri Tune a medio tamaño), los botones de arriba a la derecha pasan a una segunda fila en vez de quedar cortados, y siempre dejan lugar para el nombre y la frase.
- Para desarrolladores: `tests/Verificar.ps1` revisa que el script no descargue ni ejecute nada de internet (Invoke-WebRequest, Invoke-Expression, WebClient, etc.). Lo único permitido es la prueba de velocidad y el ping de "Red para jugar", que corren solo cuando los pedís.
- Los carteles de ayuda que aparecen al pasar el mouse (servicios, ajustes, botones) ahora usan los colores del tema (Claro, Oscuro o Medianoche) en vez del fondo blanco de Windows, el texto largo se acomoda en varias líneas en vez de cortarse y el cartel queda visible mientras el mouse esté encima.
- El modo simulación ahora queda como lo dejaste: si cerrás Chauri Tune con "Modo simulación" desmarcado, la próxima vez se abre desmarcado (la primera vez sigue arrancando en simulación). En ese caso el registro lo avisa al abrir, y el resumen antes de aplicar dice que los cambios se aplican de verdad (y, si también está desmarcado "Ofrecer punto de restauración", que tampoco se va a crear el punto).
- Arreglo: los perfiles (Gaming, Producción, etc.) y "Marcar recomendados" podían dejar marcadas dos opciones que se excluyen entre sí (por ejemplo, "Reducir animaciones" y "Efectos visuales: equilibrado"), y al aplicar saltaba el aviso. Ahora queda marcada una sola: la que pide el perfil.
- Perfil Gaming más completo: suma que Windows no frene Discord, OBS ni el navegador mientras jugás (PC de escritorio), que no baje el volumen del juego cuando hablás, sin notificaciones emergentes, sin compresión de memoria (con 16 GB o más), menos servicios de diagnóstico en segundo plano y sin informe de errores. Usa "Efectos visuales: equilibrado" en lugar de solo "Reducir animaciones". Ninguno de estos cambia los FPS por sí solo: hacen que la PC esté más libre y no te interrumpa mientras jugás.
- Desinstalar, "Los que no usás": ya no muestra juegos que sí usás. El uso ahora se calcula con cuatro registros (Prefetch, el registro de actividad de Windows, lo que abrís desde Inicio o el Escritorio, y Steam con la última vez que jugaste y las horas jugadas). Lo que no tiene ningún registro de uso ya no se sugiere para desinstalar.
- Desinstalar: nuevo filtro **"Lo que más usás"**, de más a menos según horas de uso (Steam y Windows) y uso reciente.
- Desinstalar: arreglada la fecha de instalación de algunos programas que la guardan al revés (por ejemplo Discord mostraba "2026-20-07"). Las fechas ahora se ven como día/mes/año.
- Perfil **Mínimo** más útil: pasa de 4 a 15 ajustes, solo de privacidad y lo esencial (sin tocar servicios, energía, apps ni el aspecto de Windows).
- Packs de Instalar actualizados: Gaming suma Libre Hardware Monitor (lo usa el monitor de temperaturas) y CrystalDiskInfo; Producción suma HandBrake, Audacity, Krita, ShareX, VLC y Visual C++ de 32 bits; Trabajo suma Notepad++, Greenshot y Visual C++ de 32 bits.
- **Pestaña Monitor (nueva, modo avanzado):** procesador, memoria, placa de video (uso y memoria de video), disco y red en vivo, con un gráfico de los últimos 60 segundos en cada uno. Abajo, los programas que más consumen (ordenables por procesador, memoria o disco y red, con el uso de la placa de video de cada uno) y la **red por programa**: qué programas bajan y suben datos ahora, para encontrar la descarga que te sube el ping. Corre solo mientras la pestaña está abierta.
- **Funciones de RAMMap:** desglose de la memoria (en uso, modificada, en espera y libre) y botones para vaciar la memoria en espera, la de prioridad baja, los conjuntos de trabajo y la memoria modificada. Cada uno explica qué hace de verdad: vaciar la memoria en espera no acelera la PC, solo sirve si algún juego da tirones con la memoria libre agotada.
- **Acceso directo "Liberar memoria":** desde la pestaña Monitor se crea en el Escritorio. Vacía la memoria en espera con un doble clic, sin abrir Chauri Tune y sin el cartel de permisos (usa una tarea de Windows), y avisa cuánto liberó. Se quita desde el mismo botón.
- **Limpieza automática de memoria (como ISLC):** opcional y desactivada de fábrica. Mientras uno de tus juegos está abierto, si la memoria libre baja del límite y la memoria en espera pasa el suyo, la vacía (como mucho una vez por minuto).
- La autoprueba ahora también prueba el monitor de recursos.
- **Limpieza de memoria con Chauri Tune cerrado:** opción nueva en la pestaña Monitor. Una tarea de Windows arranca al iniciar sesión y vacía la memoria en espera mientras jugás, sin abrir nada. Lo que hace queda anotado en `C:\ProgramData\ChauriTune\memoria.log`.
- Desinstalar, "Los que no usás": ahora reconoce cada programa por la ruta exacta de su .exe en el registro de Prefetch (antes un "update.exe" de otro programa podía hacer creer que lo usabas). Incluye las apps de la Tienda, como Xbox, y muestra lo que no tiene ningún uso registrado desde que se instaló hace más de 90 días.
- La barra de título de la ventana y de los mensajes toma el color del tema (en Windows 11; en Windows 10 queda oscura).
- **Pantalla completa** con F11 o con el botón nuevo arriba a la derecha (F11, Esc o el mismo botón para salir), y un botón para minimizar que sirve también en pantalla completa.
- Limpieza automática de memoria: recomienda los valores según tu RAM (memoria libre menor a 1 GB con 8 GB, 2 GB con 16, 4 GB con 32 y 8 GB con 64 o más; memoria en espera mayor a 1 GB) y los usa de entrada. Botón "Usar los valores recomendados" para volver a ellos.
- Los botones de vaciar memoria tienen todos su ícono.
- "Los que no usás": los actualizadores, reportes de errores y servicios que corren solos en segundo plano ya no cuentan como uso (hacían parecer usado cualquier programa con actualizador automático). En las apps de la Tienda cuenta solo lo que abriste vos. El registro de actividad dice cuántos quedaron afuera y por qué.
- La pantalla de carga ya aparece con el ícono de Chauri Tune en la barra de tareas (antes mostraba el de PowerShell hasta que terminaba de cargar).
- **Pestañas mejor marcadas:** la elegida se ve con el color de acento (texto, borde y una línea abajo), las demás se iluminan al pasar el mouse, y están separadas en cuatro grupos: tu PC, programas, juegos y rendimiento, y herramientas.
- **Batería de mouse, teclado y auriculares Bluetooth** (pestaña Monitor), con aviso opcional cuando un dispositivo baja del límite que elijas. Los que usan receptor USB propio no le informan la batería a Windows, así que no aparecen.
- **Modo partida** (pestaña Juegos): elegís qué programas cerrar antes de jugar (navegador, launchers, OneDrive, Teams...), los cierra con un botón y después los vuelve a abrir. Lo que marcás queda recordado.
- **Brillo de los monitores** (pestaña Herramientas): una barra por monitor para cambiar el brillo sin tocar sus botones (monitores con DDC/CI y pantallas de notebook).
- "Los que no usás": ahora elegís cuántos días sin uso (5, 10, 15, 30, 60 o 90). Queda recordado.
- Aviso de batería Bluetooth con Chauri Tune cerrado: opción nueva en la pestaña Monitor. Una tarea de Windows arranca al iniciar sesión, revisa cada 10 minutos y avisa con una notificación cuando un dispositivo baja del porcentaje que elegiste.
- **Apps sin telemetría (Ajustes, se deshacen desde Historial):** Google Chrome, Firefox, Visual Studio Code y Adobe Acrobat Reader, siempre con las políticas oficiales de cada fabricante. El ajuste de Brave ahora también apaga sus estadísticas de uso y el segundo plano. La pregunta "¿Qué navegadores usás?" suma Firefox.
- **Buscador general (Ctrl + K o el botón "Buscar" de arriba):** desde cualquier pestaña encontrás pestañas, secciones de Herramientas y Configuración, ajustes, programas para instalar, accesos y reparaciones, y características de Windows; Enter te lleva directo y marca dónde quedó. Se agranda o achica arrastrando la esquina (recuerda el tamaño) y se abre debajo del encabezado, sin taparlo.
- **Encabezado:** la frase del programa y los datos de Windows van en dos líneas, así no se cortan al lado de los botones.
- **Desinstalar:** al abrir "Más opciones" o "Restos" la lista de programas ya no desaparece (los desplegables se desplazan solos).
- **Asistente:** Firefox tiene su ícono en la pregunta de navegadores.
- **Desinstalar:** el uso de cada programa ("abierto N veces · último uso") va en una segunda línea y se lee completo, y dice "abierto 1 vez" en vez de "1 veces". Fechas de uso más confiables: League of Legends (y otros que anotan su carpeta con "/") ya se reconocen, los juegos también cuentan su propio registro de partidas, se descartan fechas imposibles, y si SysMain o Prefetch están desactivados se avisa que Windows dejó de anotar los programas abiertos: esas fechas se muestran como "último uso conocido" y no se sugiere quitar algo por eso. La columna Instalado se completa aunque el instalador no anote la fecha (se usa cuándo se creó su carpeta), y aparecen los íconos de Discord, VirtualBox, Python y otros instalados con MSI.
- **Apoyar el proyecto:** enlaces a Cafecito (desde Argentina) y Ko-fi (desde otros países); la versión en inglés muestra solo Ko-fi. Abren el navegador: Chauri Tune no se conecta a nada.
- **Lo que tenía WinUtil (Chris Titus) y faltaba, sin romper las reglas de Chauri Tune:** porcentaje de batería junto al reloj y notebook sin internet mientras está suspendida (solo se recomiendan en notebooks), menú de recuperación clásico con F8, seis DNS más (Quad9, Cloudflare con bloqueo de malware y para la familia, AdGuard sin publicidad y para la familia, OpenDNS), DirectPlay para juegos viejos, el Reproductor de Windows Media clásico y el cliente NFS en Características, once accesos a paneles clásicos (Panel de control, Conexiones de red, Opciones de energía, Sonido, Propiedades del sistema, Administración de equipos y más) y 70 programas nuevos en Instalar (152 en total, todos con su id verificado en el repositorio oficial de winget; se corrigió el de AnyDesk, que había cambiado).
- **Ctrl + F busca en la pestaña que estás viendo** (Ajustes, Instalar, Desinstalar, Inicio o Servicios). Antes siempre llevaba a Ajustes.
- **Pestaña nueva "Mis apps" (en PROGRAMAS, también en modo simple):** una tarjeta por cada app que tenés instalada (navegadores, Discord, Spotify, Steam, Epic, EA app, Ubisoft, Battle.net, G HUB, Zoom, Telegram, WhatsApp, VS Code, Acrobat, Office, Dropbox, Google Drive), con lo que se puede optimizar en cada una: sin telemetría (los mismos ajustes de la pestaña Ajustes), que no arranque con Windows, sin aceleración por hardware (Discord y Spotify) y limpiar caché (Discord con sus versiones viejas, Steam, EA app y Epic). Lo que solo se puede cambiar dentro de la app (el overlay y los widgets de Discord, la caché de canciones de Spotify) aparece como paso "a mano". Filtros por categoría, orden por más usadas, nombre o caché más pesada, y los resultados se ven en cada tarjeta. Todo se deshace desde la misma pestaña, salvo la caché, que cada app arma de nuevo sola.
- **Instalar:** se suman Opera GX, Google Drive, Dropbox y Logitech G HUB (Battle.net no: su instalador no tiene modo silencioso y se queda colgado; se baja de la página de Blizzard). Spotify y WhatsApp ahora se instalan desde la Microsoft Store: el instalador clásico de Spotify no se deja instalar con permisos de administrador y el código anterior de WhatsApp ya no existe en winget.
- **Abre más rápido:** los juegos y la guía personalizada se arman apenas aparece la ventana, en vez de antes (no se ven en la pestaña con la que arranca). En la máquina de prueba la ventana aparece unos 0,7 segundos antes. No cambia ningún ajuste ni resultado.
- **Íconos nuevos.** Chauri Tune: una "C" blanca que también es un velocímetro, con la aguja verde arriba. "Liberar memoria": el mismo velocímetro con la aguja abajo, sobre un módulo de RAM. Los tamaños chicos (barra de tareas, bandeja, Explorador) van simplificados para que se lean bien. Si ya tenías los accesos directos creados, se actualizan solos al abrir Chauri Tune.
- El botón de minimizar de arriba a la derecha aparece solo en pantalla completa, donde no está la barra de título de Windows.
- Los menús para filtrar la lista de Servicios (Estado, Inicio y Nota) usan los colores del tema; antes salían con fondo blanco.
- Si borrás a mano el acceso directo "Liberar memoria" del Escritorio, Chauri Tune lo nota: el botón vuelve a decir "Crear" y la tarea de Windows que quedó sola se quita.
- Pantallas con menos altura (notebooks): el panel de la izquierda en Ajustes e Historial ahora se desplaza entero, así "Ir a una categoría" y "Categoría" siempre se pueden ver.
- Desinstalar: el orden (Nombre, Tamaño, Más recientes) funciona en cualquier vista, también en "Lo que más usás". Las categorías se combinan con "Lo que más usás" y "Los que no usás" (por ejemplo, Juegos que no usás) y "Todo" vuelve a la lista completa. Los botones elegidos quedan resaltados. Tocar otra vez el orden elegido lo invierte: Nombre A-Z o Z-A, Tamaño "Más pesados" o "Más livianos", y Más recientes o Más antiguos.
- Barras de desplazamiento más anchas y con una parte para agarrar de tamaño mínimo: en las listas largas (como Ajustes) ya no queda una manija diminuta.
- Limpieza automática de memoria (pestaña Monitor): opción nueva "Aunque no haya ningún juego abierto". Con ella vacía la memoria en espera cada vez que la memoria libre baja del valor elegido, sin necesidad de tener un juego abierto (también con la tarea de Windows, con Chauri Tune cerrado). Sin marcarla, sigue actuando solo mientras jugás.
- Interfaz renovada:
  - Menú lateral en lugar de pestañas: las secciones van a la izquierda, agrupadas (Optimizar, Programas, Juegos y rendimiento, Sistema) como en Configuración de Windows 11. Ya no se parten en dos filas. En ventanas angostas (notebooks) el menú muestra solo los íconos y el nombre aparece al pasar el mouse.
  - Selector "Simple | Avanzado" arriba, que muestra en qué modo estás (antes el botón se podía leer al revés).
  - Mi PC arranca con una tarjeta principal más grande, con un ícono que muestra el estado (rayo antes de optimizar, tilde verde después) y el botón principal bien visible.
  - "Crear punto de restauración" pasa a botón gris, para que no compita con la acción principal.
  - La franja de modo real es más fina y neutra; se pinta de amarillo solo con la simulación activa.
  - El registro de actividad arranca plegado en modo simple y en pantallas bajas (se ve la última línea; "Mostrar" lo abre).
  - Ajustes: las descripciones ocupan dos renglones como máximo (el texto completo se ve al pasar el mouse), así entran más ajustes por pantalla. "Guardar como perfil", "Exportar" e "Importar" quedan juntos en el menú "Mis perfiles", y se quitó "Ninguno" porque hacía lo mismo que "Desmarcar todo".
  - El perfil de Ajustes y el pack de Instalar que marcaste quedan resaltados en azul, igual que los filtros de Desinstalar, así se ve qué tenés elegido. Se apaga al desmarcar todo o al marcar con otro criterio.
  - La pantalla de carga muestra el logo de Chauri Tune al lado del nombre.
  - Mi PC en modo simple resume el estado en una frase ("Tu Windows hoy: 62 mejoras activas y 6 a medio aplicar").
  - Salud: el chequeo se muestra como tarjetas, una por sección (discos, dispositivos, memoria, programas que se cerraron, estabilidad), con su estado en verde o amarillo y un resumen arriba ("Todo en orden" o "Hay 4 cosas para revisar"). En pantallas anchas van en dos columnas. "Ver como texto" muestra el informe de siempre, que es el que se copia.
  - Abajo del menú lateral figura la versión y, cuando se cargan los enlaces de apoyo, el botón "Apoyar el proyecto".
  - Herramientas, Configuración y Monitor: cada sección va en su propio recuadro. En Herramientas, una fila de atajos fija arriba lleva directo a cada herramienta.
  - Mi guía se muestra como tarjetas: un recuadro por paso, numerado, con casilleros para ir tildando, el estado actual en verde y amarillo y los datos del equipo en columnas. Se puede guardar como PDF (Chauri Tune arma el archivo solo: no necesita impresoras ni la cola de impresión) o como TXT, y "Ver como texto" muestra la versión de siempre.
  - Resumen antes de aplicar: dice cuántos cambios hay de cada tema (Privacidad, Rendimiento, Servicios...). En modo simple es una versión corta, con el detalle técnico plegado.
  - La categoría elegida en "Ir a una categoría" (Ajustes), y en Historial queda con recuadro azul; en los atajos de Herramientas, resaltada en azul.
  - Pantallas de 768 px de alto (1366 x 768): el menú lateral junta las secciones y deja solo un espacio entre grupos, así entran todas sin desplazar. "Desmarcar todo" pasa a la fila de perfiles de Ajustes para que todo entre en una línea.
  - Salud muestra al abrir el último chequeo guardado, y marca "Sin datos" (en gris) cuando Windows no deja leer algo, en vez de "Bien".
  - Al elegir una categoría o un atajo, la sección queda arriba de todo (antes quedaba pegada abajo).
  - Historial en modo simple muestra cada cambio sin las rutas del registro (el detalle sigue en modo avanzado).
  - Instalar: "Buscar" pasa a la fila de los packs, así no se corta en pantallas angostas.
  - "Abrir sin pedir permiso cada vez" cambia a "Volver a pedir permiso al abrir" cuando está activado.
  - Historial: cada cambio tiene su casilla para elegir varios y deshacerlos juntos ("Deshacer seleccionados"), y "Limpiar selección" quita las marcas.
  - Monitor: las cinco tarjetas (procesador, memoria, placa de video, disco y red) van siempre en una fila y se reparten el ancho.
  - Juegos: además de Steam y Epic, detecta los juegos de Riot (League of Legends, VALORANT) y los que figuran en los programas instalados de Windows (EA app con EA SPORTS FC, Battle.net, Ubisoft y otros), en cualquier disco. EA SPORTS FC, Call of Duty, Battlefield 6, Minecraft y Marvel Rivals ahora muestran su ícono; si no se encuentra el .exe, se usa el ícono que Windows tiene registrado para el juego.
- Los desplegables (días sin uso en Desinstalar y semanas en Pausar Windows Update) usan los colores del tema y quedan a la misma altura que los botones de al lado.
- Tema Claro: el encabezado y la barra de título de la ventana ahora también son claros (antes quedaban azul oscuro).
- Las listas (por ejemplo la de Desinstalar) ya no se ponen blancas mientras cargan: mantienen el color del tema.
- "Los que no usás": si un programa tiene fecha de último uso, manda esa fecha aunque se haya reinstalado hace poco. Si Windows se instaló hace menos de 30 días, avisa que todavía no hay historial suficiente.
- **Licencia nueva: GNU GPL v3** (antes MIT). Para vos no cambia nada: sigue siendo gratis y de código abierto, y funciona exactamente igual. Lo que cambia es que si alguien distribuye una copia o una versión modificada, tiene que dejarla abierta, con la misma licencia y tu crédito, y no puede llamarla "Chauri Tune".
- **Versión en inglés:** se descarga aparte (`ChauriTune-7.7-English.zip`). No es otro programa: se arma automáticamente desde este mismo código con los textos de `idiomas/en.json`, así las dos versiones tienen siempre las mismas funciones y arreglos. Los nombres de los planes de energía que crea en Windows quedan en español en las dos.
- Para traductores: `python3 idiomas/textos.py extraer en` actualiza la lista de textos y `python3 idiomas/textos.py armar en salida.ps1` arma el script traducido (revisa marcadores, variables y que el mismo texto se traduzca igual en el código y en la ventana).
- **Quitar apps preinstaladas** ya no saca las apps que usás: si abriste alguna vez una de la lista (Spotify, Netflix, etc.), se deja y el registro lo avisa. Se reconoce con lo que Windows anota de cada app (registro de actividad, lo que abrís desde Inicio y Prefetch). El resumen antes de aplicar tampoco las lista.
- Mis apps: la fecha de uso ahora combina Prefetch con el registro de actividad de Windows, lo que abrís desde Inicio y los programas abiertos en ese momento. Antes, con SysMain o Prefetch desactivados, las apps que usás a diario figuraban "sin datos de uso" o con una fecha vieja; lo que solo tiene una fecha del Prefetch congelado se muestra como "último uso conocido".
- Mis apps: Google Drive ahora muestra su ícono (antes se detectaba por un .bat y quedaba sin logo).
- Desinstalar: los programas cuyo ícono registrado es el del instalador (Adobe Acrobat, por ejemplo) ahora muestran el ícono del programa.
- Desinstalar: las columnas Editor, Tamaño, Instalado y Tipo ahora van centradas, con sus títulos.
- Pantalla completa: además de minimizar, ahora hay una X en el encabezado para cerrar Chauri Tune (sin barra de título no había cómo, salvo saliendo con F11 o Esc).
- La pantalla de carga usa el tema con el que cerraste Chauri Tune (Claro, Oscuro o Medianoche). La primera vez sigue el modo de Windows: claro u oscuro.
- Herramientas, analizador de espacio: terminaba de medir pero no mostraba ninguna barra. En Windows PowerShell 5.1 la lista de carpetas llegaba como un solo elemento; ahora se lee bien y, si la carpeta está vacía o no se puede leer, lo avisa en el registro. Mientras mide, en lugar de la lista anterior muestra "Midiendo…", así se nota que está trabajando. "Subir un nivel" estando en la raíz del disco (C:\) cerraba Chauri Tune con un error; ahora avisa que no hay un nivel más arriba.
- Si un botón falla por algo no previsto, el error se anota en el registro y Chauri Tune sigue abierto (antes se cerraba la ventana). Las verificaciones automáticas revisan que no vuelva a pasar.
- Ajuste nuevo en Privacidad: "Desactivar el reconocimiento de voz en línea y la personalización de escritura" (lo mismo que Configuración > Privacidad y seguridad > Voz y > Personalización de entrada manuscrita y escritura). Se recomienda si no usás el dictado por voz (Win + H).
- **Limpieza profunda** (Herramientas): mide y borra lo que Windows y los drivers dejan y no borran solos. Informes de cuelgues y errores (LiveKernelReports, minidumps, MEMORY.DMP, informes de errores de Windows y de las apps), restos de instaladores de drivers (C:\NVIDIA y C:\AMD) y registros de instalación de más de 30 días vienen marcados. Versiones viejas de drivers (queda la más nueva; las que están en uso Windows no deja borrarlas), puntos de restauración viejos (queda el más nuevo) y la instalación anterior de Windows (Windows.old, con el Liberador de espacio de Windows) hay que marcarlos a mano. "Ver cuánto ocupan" muestra el tamaño de cada cosa y avisa cuántos GB hay en Descargas de hace más de 3 meses (eso no lo borra). Todo pide confirmación y en modo simulación solo muestra qué haría.
- Analizador de espacio: botón **Archivos más grandes**, con los 30 archivos de más de 100 MB que más ocupan. Tocás uno y se abre en el Explorador; no borra nada.
- **Salud** avisa cuántos informes de cuelgues hay guardados y cuánto ocupan, y si pasan de 1 GB sugiere borrarlos y revisar el driver que se cuelga.
- **Aviso de programas nuevos en el inicio:** al abrir Chauri Tune, si desde la última vez se agregó algún programa que arranca con Windows, lo dice en el registro.
- **Tareas automáticas nuevas:** revisión mensual (una notificación con cuánto espacio se puede liberar y si hay programas nuevos en el inicio; no borra nada) y punto de restauración semanal.
- **Reparaciones nuevas:** revisar el disco (chkdsk /scan, sin reiniciar), sincronizar la hora, reconstruir el índice de búsqueda y vaciar la cola de impresión.
- **Personalización, 7 ajustes nuevos (opcionales):** barra de tareas sin agrupar (cada ventana con su nombre, Windows 11 23H2 o posterior), Alt + Tab sin las pestañas de Edge, desactivar "agitar para minimizar", casillas para seleccionar archivos en el Explorador, color de énfasis en las barras de título, menú Inicio con más lugar para las apps ancladas (Windows 11 22H2 o posterior) y abrir las carpetas en un proceso aparte (si una carpeta se cuelga, no se cae la barra de tareas). En total son 187 ajustes en Windows 11 y 167 en Windows 10.
- **Más tareas automáticas**, para que Chauri Tune trabaje solo día a día: limpieza profunda mensual (solo lo seguro), aviso al iniciar sesión si al disco de Windows le queda poco espacio (menos del 10 % o de 15 GB) y tema automático (Windows claro de 8:00 a 20:00 y oscuro de noche).
- **Reparaciones:** comprimir y descomprimir los archivos de Windows (Compact OS, la función de Windows que libera entre 2 y 5 GB en discos chicos).
- La autoprueba (Autoprueba-ChauriTune.bat) también recorre la limpieza profunda, el aviso de programas de inicio y las reparaciones nuevas, en simulación.
- **Comunidad en Discord:** botón nuevo abajo del menú lateral (arriba de "Apoyar el proyecto") y en Configuración > Apoyar el proyecto. Abre la invitación al servidor en el navegador: Chauri Tune no se conecta a nada.
- **Simuladores en Tus juegos:** ahora detecta y da consejos para Le Mans Ultimate, F1 (23 / 24 / 25), Assetto Corsa (AC, Competizione y EVO), iRacing y Euro / American Truck Simulator, con sus ajustes de Windows recomendados (entre ellos, la suspensión selectiva de USB desactivada para que el volante y los pedales no se desconecten). Antes aparecían solo en "También detecté".
- **Abre más rápido:** la ventana aparece unos 2,5 segundos antes y queda lista para usar unos 5 segundos antes (medido en una PC con i5-11600KF: de 17 a 12 segundos). El Historial, la lista de programas de Instalar, la lista de juegos y la guía personalizada se arman recién cuando abrís su pestaña (los juegos se siguen detectando al abrir); las tareas automáticas se revisan con la consulta que ya se hace en paralelo al arrancar, y la parte en C# del programa se guarda ya compilada en `C:\ProgramData\ChauriTune` (archivo `nativo-....dll`, armado en tu PC a partir del código del script; solo se usa si su dueño es Administradores y nadie más puede modificarlo). No cambia nada de lo que hace el programa.
- **Corrección importante en los planes de energía:** Chauri Tune leía las opciones de energía con un comando que no muestra las ocultas, así que nunca las aplicaba ni las revisaba. Afectaba al modo Boost, la preferencia energética (EPP), el estacionamiento de núcleos, la sensibilidad a la latencia y el ahorro de energía del USB 3 y del SATA. Además, "Apagar el disco duro tras" tenía mal su identificador y tampoco se aplicaba. Ahora todo se aplica. Si ya habías creado uno de los planes de Chauri Tune, "Revisar estado" lo muestra "en parte" con la lista de lo que le falta: volvé a aplicarlo y se completa.
- **Revisión del estado más precisa:** los planes de Chauri Tune se revisan también por sus valores, no solo por el nombre. "Plan de energía: Máximo rendimiento" y "Que Windows no apague la placa de red" ya no quedan sin estado. Las opciones que se excluyen entre sí (como los tres niveles de efectos visuales) ya no aparecen todas "en parte" a la vez: si una está en efecto, las otras figuran sin aplicar. Después de actualizar, esta revisión más precisa no se confunde con optimizaciones "perdidas".
- **Los planes de energía llevan el nombre de Chauri Tune:** "Chauri Tune Máximo (Intel)", "Chauri Tune Gaming (AMD Ryzen)", "Chauri Tune Trabajo y producción", etc. (antes empezaban con "Optimizador"). Los que ya tenías se siguen reconociendo igual y toman el nombre nuevo cuando volvés a aplicarlos.
- **3 ajustes nuevos (opcionales):** "Que la PC suspendida no se despierte sola" (temporizadores de activación y mantenimiento automático; las actualizaciones se instalan igual mientras la PC está encendida), "No guardar el historial de búsqueda en esta PC" y, solo en Windows 10, "Quitar 'Noticias e intereses' de la barra de tareas". Ahora son 189 ajustes en Windows 11 y 170 en Windows 10.
- **Arreglos:** "Quitar OneDrive" ya no da error si OneDrive ya estaba desinstalado. Si al desinstalar un programa su desinstalador ya no existe (se borró la carpeta a mano), Chauri Tune lo explica y sugiere "Probar con winget" o "Forzar eliminación". Deshacer el ahorro de energía de la placa de red aplicado con versiones viejas funciona también en los Windows que ya no tienen la opción que se usaba antes.
- **La carpeta de datos se llama `C:\ProgramData\ChauriTune`** (antes `OptimizadorChauri`). La primera vez que abrís esta versión se renombra sola: el respaldo para deshacer, el registro y la configuración quedan igual, y se actualizan las tareas de Windows de Chauri Tune y los accesos directos que la usaban. Si no se puede renombrar en ese momento (por ejemplo, porque algo la tiene abierta), sigue usando la anterior y lo intenta la próxima vez. Las tareas siguen en la carpeta "OptimizadorChauri" del Programador de tareas.
- **Revisión de seguridad antes de la beta:**
  - Las limpiezas (temporales, cachés de shaders, caché de apps, restos de instaladores de drivers) ya no entran a enlaces de carpeta (junctions o enlaces simbólicos): si alguno apunta a otra carpeta, se quita solo el enlace y su destino no se toca. Antes, un enlace dentro de TEMP o de una caché hacía que se borraran archivos de la carpeta a la que apuntaba.
  - "Buscar restos de programas" ya no puede ofrecer borrar la carpeta de datos de Chauri Tune.
  - La configuración se guarda de forma segura (primero en un archivo temporal), así los avisos de memoria y de batería que corren de fondo no se apagan solos si la leen justo cuando la ventana la está guardando.
- **Ajustes más precisos:**
  - "Bloq Num activado al iniciar" conserva el valor interno que usa Windows en vez de reemplazarlo.
  - "Barra de tareas sin agrupar" también se aplica en la barra de tareas de los otros monitores.
  - "Planificador multimedia optimizado para juegos" ya no lo marca el asistente: no hay mejoras medidas en Windows 10 y 11, así que queda como opcional, igual que dice la guía de ajustes de internet.
  - "Desactivar VBS" explica qué hacer si después de reiniciar sigue activa (bloqueo UEFI, Hyper-V o WSL 2).
  - Los recomendados de "Optimizar ahora" en modo simple tienen en cuenta las placas de video dedicadas AMD e Intel Arc, no solo NVIDIA.
  - Deshacer el DNS funciona aunque el adaptador de red haya cambiado de nombre (también para los DNS cambiados con versiones anteriores).
  - Deshacer ya no marca como error los casos en que Windows no deja borrar una clave de políticas que quedó vacía (pasaba con "Desactivar Widgets"): el valor ya se había restaurado bien.
  - "Optimizaciones para juegos en ventana" ya no borra otras preferencias de DirectX guardadas en el mismo lugar (por ejemplo, Auto HDR): cambia solo lo suyo.
  - "Programas de inicio sin retardo" también quita la espera a que la PC esté desocupada, que Windows 11 24H2 y posteriores agregan.
  - "No reiniciar solo con la sesión abierta" dejó de ser recomendado: Microsoft la considera una política vieja y Windows 11 no la respeta. Para evitar reinicios, lo que funciona son las horas activas.
  - En la versión en inglés quedaban algunos textos en español ("Actualizar todo" y la etiqueta "Opcional: a gusto"); ya están traducidos. Las descripciones de los DNS ya no hablan de "los dos" DNS.
- **Copiar las guías:** el botón "Copiar" de cada guía (y del glosario) ahora está arriba, a la vista apenas la abrís, y también aparece en "Ver qué cambia" de cada ajuste. El texto se puede seleccionar con el mouse para copiar solo una parte.
- **Ajustes, más cómodo:** después de aplicar o deshacer de verdad, los ajustes que usaste quedan desmarcados, así la próxima selección empieza de cero (en modo simulación quedan marcados, para que puedas aplicar lo mismo de verdad). Y la rueda del mouse desplaza la lista aunque el mouse esté en el espacio vacío a los costados (en pantallas anchas), en todas las pestañas.
- **Abre todavía más rápido:** las consultas lentas a Windows (enlace PCIe de la placa de video, VBS, bcdedit, plan de energía, placas de red y las revisiones de compresión de memoria, BitLocker, Teredo y TRIM) se hacen en paralelo mientras carga. La pestaña Inicio se arma recién cuando la abrís, y la ventana se arma con menos trabajo por cada elemento. En la PC de prueba (i5-11600KF), "Revisar estado" termina unos 2 segundos antes. No cambia nada de lo que hace el programa.

## Cambios en la versión 7.6 (desde la 7.5)

- Mi PC: el aviso de problemas después de optimizar ya no cuenta los errores de hardware corregidos que ya pasaban antes de optimizar (no los causó la optimización; siguen en Salud). Nuevo botón "Ocultar este aviso": vuelve a aparecer solo si hay problemas nuevos.
- Si no se puede identificar el dispositivo de un error PCI Express, sus datos quedan en el registro de actividad para mejorar la detección.

## Cambios en la versión 7.5 (desde la 7.4)

- Errores de hardware: ahora se identifica bien el dispositivo (antes podía mostrar un número de posición como "8086:0001") y también qué está enchufado en esa ranura (por ejemplo, la placa de video o el SSD NVMe). Los errores graves dicen de qué componente son. Mi PC muestra de qué fue el error, no solo la cantidad.
- Ajustes: "Marcar recomendados para mi PC" ya no marca los que están en efecto. El filtro "Marcados por vos" se actualiza solo al usar un perfil, los recomendados o "Desmarcar todo".
- Antes y después: las columnas dicen "Antes: el ..." y "Después: el ...".

## Cambios en la versión 7.4 (desde la 7.3)

- Salud: los errores de hardware (WHEA) ahora dicen de qué son (conexión PCI Express, procesador o memoria), qué dispositivo los generó, cuántas veces y qué probar. Nuevo botón "Copiar informe".
- Ajustes: ya no se marcan ajustes solos al abrir la pestaña. Nuevo filtro "Marcados por vos" en la barra lateral para revisar lo que tildaste antes de aplicar.
- Antes y después: las fechas de las columnas ya no se cortan.
- Instalar: los packs pasan a su propia fila.
- Configuración (y las pestañas que son una sola lista): la barra de desplazamiento queda pegada al borde y el texto usa todo el ancho.
- Mi PC: "1 error" en singular en el aviso de problemas después de optimizar.
- Perfiles (Básico, Gaming, Producción, Trabajo) al día: incluyen todo lo que dice "Recomendado" para tu equipo (igual que el asistente), así los ajustes nuevos entran solos. Se suman el Asistente de compatibilidad (Gaming y Producción), más tiempo para el driver de video (Producción) y el atajo del Narrador (todos).

## Cambios en la versión 7.3 (desde la 7.2)

- Abrir sin el cartel de permisos: en Configuración, "Abrir sin pedir permiso cada vez". Windows lo pide una sola vez y después el acceso directo del Escritorio abre Chauri Tune directo. Se desactiva desde el mismo botón.
- Ajustes nuevos de rendimiento y estabilidad: compresión de memoria (16 GB o más), Asistente para la compatibilidad de programas, experiencias entre dispositivos, nombres cortos 8.3, monitor de uso de datos NDU (avanzado), modo de energía "Mejor rendimiento" de Windows 11 y más tiempo antes de reiniciar el driver de video (renders pesados).
- Mouse y teclado: la velocidad del puntero 6 de 11 ahora es un ajuste aparte. Se suman desactivar la Iluminación dinámica (si usás el programa RGB de tu marca) y el atajo del Narrador.
- Mi PC avisa si el monitor está conectado a la placa madre en vez de a la placa de video, si la notebook tiene dos placas de video (y cómo usar la potente en cada juego) y si la velocidad del puntero no está en 6 de 11.
- Desinstalar: los juegos y programas cuyo instalador no informa el tamaño (como EA SPORTS FC) se miden en su carpeta en segundo plano. Si no se puede, dice "sin dato" y explica el motivo.

## Cambios en la versión 7.2 (desde la 7.1)

- Corregido: los discos sanos aparecían como "no saludables (0)" en Mi PC. Era un error de lectura, no un problema de los discos. Con el mismo arreglo, el tipo de disco (SSD, NVMe o HDD), los dispositivos (Bluetooth, impresora, lector de tarjetas, placa de video) y el estado de las tareas programadas se leen siempre bien.
- Historial: barra lateral como la de Ajustes, con buscador, filtro por tipo (se pueden deshacer o no), por fecha (hoy, 7 días, 30 días) y por categoría.
- Servicios: tocando los títulos Estado, Inicio o Nota se filtra la lista (por ejemplo, solo los que están en ejecución o solo los que cambiaste vos).
- Barra de tareas: Chauri Tune muestra su propio ícono y ya no se agrupa con PowerShell (aunque PowerShell esté anclado). El acceso directo del Escritorio se puede anclar y abre en el mismo botón.
- Los ajustes de mouse (sin aceleración, velocidad 6 de 11), teclado y transparencias se aplican al instante, sin cerrar sesión.
- Ajuste nuevo (opcional, Rendimiento): agrupar los servicios de Windows para tener menos procesos svchost.

## Cambios en la versión 7.1 (desde la 7.0)

- Ícono nuevo: la "C" es un velocímetro con una "T" adentro. Aparece en la barra de título, en la barra de tareas, al lado de "Chauri Tune" arriba a la izquierda y en el acceso directo del Escritorio (si ya lo tenías, se actualiza solo).
- El ícono va adentro del script, así se ve igual en todas las PC y no depende de fuentes ni de internet.
- Descripción nueva: "Optimizá Windows 11 al instalarlo y mantenelo rápido día a día".

## Cambios en la versión 7.0 (desde la 6.8)

- **Nuevo nombre: Chauri Tune** (antes "Optimizador by Chauri"). Cambian el título, la ventana y los archivos: ahora se abre con `Iniciar-ChauriTune.bat` y el script es `ChauriTune.ps1`. Tu respaldo, tu historial y tus tareas automáticas siguen en el mismo lugar (`C:\ProgramData\OptimizadorChauri`), así que podés deshacer lo que aplicaste con versiones anteriores. Si tenías el acceso directo viejo en el Escritorio, se reemplaza solo por uno llamado "Chauri Tune".
- **Filtro por estado en Ajustes:** en la barra lateral, "Mostrar según el estado" con Todos, En efecto, En parte y Sin aplicar, cada uno con su cantidad.

## Cambios en la versión 6.8 (desde la 6.7)

- **Tus propios perfiles:** en Ajustes, "Guardar como perfil" guarda lo que tenés marcado con el nombre que quieras y aparece como un botón más al lado de Gaming, Producción, etc. "Exportar" lo guarda en un archivo para llevarlo a otra PC o compartirlo, e "Importar" lo suma a tus perfiles. Con clic derecho sobre un perfil tuyo lo exportás o lo borrás. Los archivos de "Guardar selección" de versiones anteriores se pueden importar.
- **Se quitó el Perfil Chauri.**
- **Barras de desplazamiento más visibles** en todos los temas (sobre todo en Medianoche): más anchas, con un riel de fondo y el control resaltado al pasar el mouse.

## Cambios en la versión 6.7 (desde la 6.6)

- **Inicio: ahora aparecen las apps de la Tienda** que arrancan con Windows (el Teams nuevo, WhatsApp, Spotify, etc.), igual que en el Administrador de tareas. Antes no figuraban, por eso Teams parecía "volver a activarse" y no aparecía al activarlo desde el Administrador de tareas. Al desactivarlas quedan como "deshabilitadas por el usuario", y así la app no puede volver a activarse sola.
- **Mi PC con los pasos numerados:** "1. Optimizá respondiendo unas preguntas", "2. O elegí un perfil a mano" y "3. Tu guía personalizada" (antes el 1 arrancaba con "O elegí...").
- **Guías y drivers:** ninguna guía se abre sola al entrar.
- **Barra lateral de Ajustes más ancha y visible**, en un recuadro, con letra más grande y los íconos en color (se nota mejor en el tema Medianoche).

## Cambios en la versión 6.6 (desde la 6.5)

- **Diseño adaptable a la pantalla:** el contenido de cada pestaña ya no queda pegado a la izquierda. Se centra y puede ocupar hasta 1280 píxeles, así aprovecha mejor los monitores grandes.
- **Registro de actividad a la derecha en pantallas anchas:** con la ventana ancha (por ejemplo, pantalla completa en 1920 o más), el registro pasa a una columna a la derecha, con los botones debajo del título. Con la ventana angosta (notebooks, 1366, 1280) queda abajo como siempre. Se acomoda solo al cambiar el tamaño de la ventana, y "Ocultar" lo achica a una línea abajo en cualquiera de los dos casos.

## Cambios en la versión 6.5 (desde la 6.4)

- **Arranca mucho más rápido:** en una máquina virtual de prueba la ventana pasó de estar lista en unos 15 segundos a unos 9, y la revisión completa de unos 23 a unos 12. Las consultas lentas a Windows (procesador, discos, dispositivos, red, tareas programadas, apps) se hacen en paralelo mientras carga el resto; si alguna falla o tarda, se hace como antes. Además, la última optimización y las tareas automáticas se revisan en una sola pasada en vez de una por ajuste.
- **Antes y después automático:** al optimizar con "Optimizar ahora" se guarda cómo estaba la PC y, después de reiniciar, al abrir Chauri Tune se mide el "después" y se muestra la comparación (con el botón para crear la imagen para compartir).
- **Acceso directo en el Escritorio** con ícono propio (un velocímetro de colores dibujado por el programa, sin descargar nada). Se ofrece una sola vez, la primera vez que lo abrís, y se puede volver a crear desde Configuración.
- Los diálogos aparecen sobre la ventana que tenés al frente (por ejemplo, sobre el asistente) y no se salen de la pantalla al abrir el detalle.

## Cambios en la versión 6.4 (desde la 6.3.1) · pensada para quien no sabe de PC

- **Confirmación corta y en palabras simples** en "Optimizar ahora" y en el modo simple: cuántas mejoras se aplican, qué apps se quitan y qué revisar. El detalle técnico (registro, servicios, tareas) queda plegado en **Ver detalle**.
- **No se advierte lo que ya respondiste:** si en el asistente dijiste que no usás VPN, Xbox, Bluetooth, impresora o carpetas compartidas, el resumen ya no te avisa sobre eso.
- **Números claros:** el asistente y el resumen aclaran cuántos ajustes ya estaban activos en tu Windows y cuántos se aplican de verdad; la última optimización dice cuántos cambios podés deshacer.
- **Mi PC muestra que la PC ya está optimizada** (con la cantidad de mejoras activas) y el botón pasa a **Volver a responder**.
- **Reiniciar ahora / Más tarde** al terminar de optimizar, de aplicar ajustes que lo necesitan y de deshacer la última optimización.
- **Diálogos con los colores del tema** en lugar de las ventanas blancas de Windows, con el texto seleccionable para copiarlo.
- **Modo simple sin modo simulación:** no aparece el cartel amarillo y "Aplicar seleccionados" funciona igual que "Optimizar ahora" (una confirmación y un punto de restauración).
- **El reinicio del Explorador vuelve a abrir las carpetas que tenías abiertas** (y la ventana de Chauri Tune vuelve al frente); se avisa antes.
- **La consola negra de fondo se oculta apenas aparece la pantalla de carga.**
- **Arranque más rápido y más claro:** la consulta de activación de Windows (la más lenta) corre en paralelo mientras carga el resto; la pantalla de carga explica qué hace y la revisión inicial muestra su avance ("Revisando tu Windows: 80 de 155...").
- **LEEME:** qué hacer si Windows o el antivirus no te dejan abrirlo (SmartScreen, desbloquear el .zip, verificar la huella).

## Cambios en la versión 6.3.1 (desde la 6.3)

- **Buscadores más tolerantes** (Ajustes, Instalar, Inicio, Servicios y Desinstalar): no importan las tildes ("telemetria" encuentra "telemetría"), los espacios ("one drive" encuentra "OneDrive") ni el orden de las palabras ("chrome google").

## Cambios en la versión 6.3 (desde la 6.2) · segunda ronda de pruebas en Windows real

Probado en la máquina virtual: Windows arranca bien después de optimizar y reiniciar, y la optimización queda puesta. También se probaron el asistente avanzado (18 preguntas, incluidas las de opción múltiple), "Deshacer todo" desde Historial (deja solo lo que no se puede deshacer), los tres temas y las pestañas Inicio, Servicios, Desinstalar, Juegos, Herramientas y Configuración. Lo que se corrigió:

- **Pantalla de carga más temprana**, y los **tiempos de arranque quedan en el registro** para ver qué demora. En la máquina virtual la ventana está lista a los 22 segundos y la revisión del estado termina a los 29.
- **El resumen muestra las apps con su nombre de la Tienda** ("Noticias" y no "Microsoft.BingNews") y solo las que siguen instaladas.
- **Pestañas:** si no entran en una fila pasan a la segunda, pero ya no se intercambian las filas al elegir una.
- **Historial:** aclara cuántos ajustes se pueden deshacer y cuántos no (limpiezas y apps quitadas). Antes decía 53 y el aviso de "Deshacer todo" decía 51.
- **La tarjeta "Última optimización" se oculta** cuando ya se deshizo todo desde Historial.
- **Microsoft To Do** tenía el ícono de "Un poco de todo" en el asistente.

## Cambios en la versión 6.2 (desde la 6.1.2) · primera ronda de pruebas en Windows real

Probado en una máquina virtual con Windows 11 26H2: autoprueba (18/18 pasos bien), modo simple de punta a punta (asistente, optimizar, deshacer la última optimización) y chequeo de salud, sin errores en el registro. Deshacer devolvió Windows exactamente al estado inicial. Lo que se corrigió:

- **Optimizar ahora en un solo paso:** antes había 5 carteles seguidos (salir de simulación, resumen, punto de restauración, reiniciar y reiniciar el Explorador). Ahora es un solo resumen con *Sí / No*: sale de simulación, crea el punto de restauración, aplica, reinicia el Explorador solo y termina con un único mensaje.
- **Pantallas chicas (1366 × 768, 1280 × 720):** la primera vez la ventana se abre maximizada y el registro de actividad plegado. El registro tiene un botón **Ocultar / Mostrar**; plegado igual muestra la última línea. Se recuerda cómo lo dejaste.
- **Modo simple en Ajustes:** oculta la fila de Estado, Mínimo, Ninguno, Perfil Chauri y "Deshacer seleccionados". Queda la lista con los perfiles principales y Aplicar.
- **"Plan de energía activo" aparecía vacío** con los planes de Chauri Tune, porque su nombre lleva paréntesis ("Optimizador Máximo (Intel)"). Ahora se lee bien.
- **Asistente:** la tarjeta de Mi PC decía 6 preguntas y el asistente mostraba 5, porque una se respondía sola. Ahora coinciden. "Para jugar" viene marcada de entrada.
- El texto de los botones pasa a dos renglones en vez de cortarse con "...".
- La autoprueba informa bien cuando Windows no da la velocidad de la RAM (pasa en máquinas virtuales).

## Cambios en la versión 6.1.2 (desde la 6.1.1)

- **Asistente sin saltos en la numeración:** antes, si una pregunta se respondía sola por tu equipo, el contador saltaba (por ejemplo, de la 8 a la 10) y parecía una falla. Ahora se cuentan solo las preguntas que se muestran.
- **Avisa qué se salteó y por qué:** debajo de la pregunta siguiente aparece, por ejemplo, *Salteamos una pregunta porque ya lo sabemos: "Usás una VPN..." → sí (detectamos una VPN instalada: TAP-Windows Adapter V9)*. El resumen final lista todas las que se respondieron solas.
- La ventana del asistente se puede desplazar si el resumen no entra.

## Cambios en la versión 6.1.1 (desde la 6.1)

- Las opciones redondas (el filtro de Inicio y las respuestas del asistente) tenían letra negra en los temas oscuros. Ahora usan los colores del tema y un círculo propio que se resalta con el color de acento.

## Cambios en la versión 6.1 (desde la 6.0.1)

- **El asistente cambia según el modo:**
  - **Simple: 6 preguntas básicas.** Para qué usás la PC, Bluetooth, impresora, Xbox / Game Pass, Copilot y VPN. Lo que no se pregunta queda del lado seguro: no se apaga nada.
  - **Avanzado: 20 preguntas.** Son las básicas, más clips de la Barra de juegos, PC compartida y conexiones remotas, más 11 nuevas:
    - Discord, OBS o música de fondo mientras jugás.
    - Generación de fotogramas (DLSS / FSR 3), que activa HAGS.
    - Drivers de video desde la web del fabricante.
    - **Qué apps de Microsoft usás** (OneDrive, Teams, Outlook, To Do, Vincular con el teléfono, Office). Es de opción múltiple y las que destildás se quitan.
    - **Qué navegadores usás** (Chrome, Brave, Edge), también de opción múltiple.
    - Ubicación y mapas, búsqueda desde Inicio y notificaciones.
    - Si programás, si te falta espacio y si tenés arranque dual con Linux.
- Las preguntas que se deducen del equipo se siguen salteando solas: generación de fotogramas sin placa NVIDIA / AMD, Discord en uso de oficina, etc.
- La tarjeta de Mi PC muestra cuántas preguntas tiene el modo actual.

## Cambios en la versión 6.0.1 (desde la 6.0)

- **La pregunta por el modo ahora aparece la primera vez** que abrís la 6.0, aunque vengas de una versión anterior. Antes podía no salir.
- **El modo simple incluye Ajustes**, pero solo con los recomendados y los "recomendados si..." para tu equipo. No muestra los avanzados ni los que no corresponden, ni los detalles técnicos. Los perfiles de Mi PC también quedan visibles en modo simple.

## Cambios en la versión 6.0 (desde la 5.14)

Pensada para que la use tanto alguien que no sabe nada de PC como alguien que sabe lo que hace.

### Modo simple y modo avanzado
- La primera vez elegís cómo usar la herramienta. Se cambia cuando quieras con el botón de arriba a la derecha o con Ctrl + M.
- **Simple:** Mi PC, Ajustes (solo los recomendados para tu equipo), Instalar, Salud e Historial. Mi PC queda con lo esencial: el estado, optimizar, los perfiles, deshacer, antes y después, y tu equipo.
- **Avanzado:** todo, como hasta ahora.

### Optimizar con un botón
- Al terminar el asistente aparecen **Optimizar ahora** y **Revisar en Ajustes**. "Optimizar ahora" sale del modo simulación (con confirmación), muestra el resumen, ofrece el punto de restauración, aplica y avisa si hay que reiniciar.

### Deshacer la última optimización
- Mi PC muestra la fecha y la cantidad de ajustes de la última optimización, con un botón para deshacerla entera. Las apps quitadas no vuelven solas: se reinstalan desde la Microsoft Store.

### Aviso si algo falla después de optimizar
- Al abrir, revisa si desde la última optimización se cerró algún juego solo o Windows registró errores de hardware, pantallazos azules o apagados inesperados. Si encuentra algo, lo muestra en Mi PC (resaltado) y en el registro, con la opción de deshacer.

### Para los que saben
- **Atajos de teclado:** F1 (ayuda), F5, Ctrl + 1 a 9 (pestañas), Ctrl + F, Ctrl + Enter (aplicar), Ctrl + M (modo), Ctrl + T (tema) y Esc.
- **Línea de comandos:** `-Listar`, `-Perfil`, `-Ids`, `-Excluir`, `-Aplicar`, `-SinPunto` y `-DeshacerUltima`, sin abrir la ventana. Si hace falta, pide permisos de administrador solo.

### Más claro para todos
- **¿Es seguro?:** cada ajuste tiene una línea que lo dice en criollo (seguro para casi todos, seguro si se cumple la condición, cuidado porque no se deshace, o solo si sabés lo que hacés).
- **Glosario:** al pasar el mouse por la descripción de un ajuste se explican sus palabras técnicas (servicio, telemetría, DNS, C-states, XMP...). El glosario completo, con 36 términos, está al principio de "Guías y drivers".
- **Modo simple:** oculta los detalles técnicos ("Qué dicen las pruebas", el pie de cada ajuste y "Ver qué cambia").
- La autoprueba también revisa los modos, el glosario y la última optimización.

## Cambios en la versión 5.14 (desde la 5.13)

- **Pestaña Inicio:** filtro *Todos / Arrancan con Windows / Deshabilitados*, con la cantidad de cada uno, y un buscador por nombre o ruta.
- Cada programa muestra su estado real (*arranca con Windows* o *deshabilitado*). Si tocás la casilla, aparece *sin aplicar* hasta que confirmes con "Aplicar cambios de inicio". Después de aplicar, la lista se actualiza sola.

## Cambios en la versión 5.13 (desde la 5.12)

- **Chequeo de la RAM contra el procesador** (pestaña Salud y "Qué conviene revisar" en Mi PC): compara la velocidad a la que trabaja tu RAM con la que garantiza tu procesador (Intel de 8.ª a 14.ª generación y Core Ultra, AMD Ryzen de escritorio de las series 1000 a 9000) y avisa si está por encima (XMP / EXPO u overclock) o si el voltaje supera 1,38 V. Sale todo de Windows, sin programas extra.
- **Programas y juegos que se cerraron solos:** el chequeo de salud lista los cierres que registró Windows en los últimos 30 días, con cuántas veces pasó, la fecha, el motivo en castellano (por ejemplo, "acceso inválido a memoria") y el módulo que falló. Los juegos aparecen primero.
- Si se cerró algún juego, indica qué probar de a un cambio por vez: primero la RAM si está por encima de lo garantizado, después el overclock, la afinidad del Modo juego, el driver de video y las temperaturas.
- La autoprueba también revisa la RAM y los cierres.

## Cambios en la versión 5.12 (desde la 5.11)

- **El DNS de Cloudflare ya no se marca como "Recomendado" para todos.** Ahora dice *Recomendado si no usás VPN de trabajo ni programas que se conectan a un servidor de tu red*. Fijar el DNS en 1.1.1.1 puede impedir que una VPN conecte (cuando su servidor solo se encuentra con el DNS de tu red) o que un programa encuentre su servidor por nombre, por ejemplo `SERVIDOR\SQLEXPRESS`.
- **Detección de VPN:** reconoce OpenVPN, WireGuard, FortiClient, Cisco AnyConnect, GlobalProtect, SonicWall, ZeroTier, Tailscale, Hamachi y otras por su adaptador de red, aunque la VPN esté desconectada. Si encuentra una:
  - Marca como *No recomendado* el DNS de Cloudflare o de Google, el DNS cifrado y desactivar LLMNR.
  - Lo avisa en "Tu equipo" y en el resumen antes de aplicar.
  - Si alguno de esos ajustes ya estaba aplicado, al abrir la herramienta avisa cuáles son y cómo deshacerlos.
- **Asistente:** pregunta nueva (ahora son 9): *¿Usás una VPN o un programa que se conecta a un servidor (SQL, sistema de gestión)?* Si ya hay una VPN instalada o la PC está en un dominio, no la pregunta y no toca el DNS.

## Cambios en la versión 5.11 (desde la 5.10)

- **Se retiró el plan de energía "Competitivo (latencia mínima)".** Era el plan Máximo más los estados de reposo del procesador (C-states) apagados, y en algunas PC hacía que los juegos se cerraran solos. Los planes Máximo (Intel, AMD Ryzen y Ryzen X3D) no cambian.
  - Si lo tenías aplicado, al abrir la herramienta aparece un aviso en el registro.
  - Para sacarlo, cualquiera de estas opciones vuelve todo como estaba: aplicar el plan Máximo de tu procesador (reemplaza al Competitivo solo), tocar Deshacer en Historial o usar Configuración > "Quitar el plan Competitivo (versiones anteriores)".
  - El modo juego automático ya no lo elige.
- **Configuración > Reparaciones y accesos directos:** los botones son más anchos, el texto se acomoda en dos renglones en vez de cortarse y los íconos quedan alineados en columna.

## Cambios en la versión 5.10 (desde la 5.9)

### Íconos en toda la interfaz (sin internet)
- **Tus juegos:** cada juego detectado muestra el ícono real de su ejecutable. Se busca una sola vez y queda guardado (`iconos-juegos.json`), así la próxima vez abre al instante.
- **Inicio de Windows, arranques ocultos y Medir FPS:** el ícono real de cada programa, leído de su .exe o de su acceso directo.
- **Botones:** todos tienen un símbolo según lo que hacen (aplicar, deshacer, buscar, guardar, desinstalar, medir...).
- **Títulos de sección** de todas las pestañas, **guías**, **reparaciones y accesos directos**, **características de Windows** y los datos de **Tu equipo** (procesador, RAM, placa de video, disco, BIOS...).
- **Ajustes:** cada ajuste muestra qué tipo de cambio hace (servicios, tareas, apps, energía, red, driver de video, registro). Pasá el mouse por el ícono para verlo.
- **Servicios:** un símbolo de color indica si está en ejecución, detenido, desactivado o protegido.
- **Historial:** cada cambio aplicado lleva el ícono de su sección.
- **Asistente:** las opciones tienen ícono (jugar, trabajar, producir, sí, no, no estoy seguro).
- **Restos de programas:** ícono de carpeta en cada resultado.
- La autoprueba ahora también revisa los íconos e informa cuántos juegos tienen su ícono real.

## Cambios en la versión 5.9 (desde la 5.8)

### Asistente de preguntas
- Nueva tarjeta en Mi PC: **Empezar el asistente**. Pregunta para qué usás la PC y si usás Bluetooth, impresora, Game Pass/Xbox, clips de la Barra de juegos, Copilot, si la PC es compartida y si te conectás a ella desde otra o compartís carpetas.
- "No estoy seguro" cuenta como "sí": ante la duda no se apaga nada que puedas estar usando.
- Se saltan las preguntas que se deducen solas: sin Bluetooth no pregunta por Bluetooth; en uso de trabajo o producción no pregunta por clips; en PC de empresa (dominio) no toca los servicios de red.
- Nunca marca ajustes avanzados, "No recomendado", "Solo si te pasa", los que no corresponden a tu hardware, ni dos opciones que se excluyen. Recuerda tus respuestas para la próxima vez.
- No aplica nada: te lleva a Ajustes con todo marcado para que revises.

### Antes y después
- Nueva sección en Mi PC que mide tiempo de arranque (según Windows), procesos, servicios, programas al inicio, memoria en uso, espacio libre, optimizaciones en efecto y FPS (de la pestaña Medir FPS).
- La primera vez que aplicás ajustes de verdad se guarda sola la medición de "antes".
- **Crear imagen para compartir:** genera una tarjeta PNG de 1200 x 675 con tu hardware y las mejoras, la guarda en Imágenes y la copia al portapapeles para pegarla en WhatsApp o Discord.

### Ayuda y diagnóstico
- **Crear informe para soporte** (Configuración): junta en un .zip del Escritorio el registro, el estado de cada ajuste, los datos del equipo y los valores guardados para deshacer. No incluye contraseñas ni archivos personales.
- **Autoprueba** (botón en Configuración o `Autoprueba-ChauriTune.bat`): prueba temas, los 156 ajustes, el asistente, los perfiles, el resumen, la aplicación en simulación, las mediciones y la tarjeta, y deja un informe. No cambia nada.
- Sección opcional para apoyar el proyecto: aparece solo si el autor completa sus enlaces en el script.

## Cambios en la versión 5.8 (desde la 5.7)

**Errores corregidos**
- *Horas activas de Windows Update* escribía en una clave del registro equivocada y no tenía efecto. Ahora usa la correcta y además apaga "Ajustar automáticamente las horas activas", que si no las pisaba. Si lo habías aplicado con la 5.7, va a figurar "en parte": volvé a aplicarlo.
- En modo simulación, aplicar un plan de energía que ya no existía borraba su registro del Historial. Ahora la simulación no toca nada.
- El aviso "tenés una impresora pero la cola de impresión está desactivada" salía en todas las PC, porque contaba "Imprimir como PDF" y las otras impresoras virtuales.
- *Quitar OneDrive* no encontraba el desinstalador en Windows 11 recientes (ya no está en SysWOW64): ahora lo busca también en la instalación por usuario y en Archivos de programas.
- Los desinstaladores registrados con variables (`%ProgramFiles%`, `%SystemRoot%`) no se abrían.
- Si la carpeta de los .bat tenía una comilla simple (por ejemplo `C:\Users\D'Angelo`), no se podían pedir permisos de administrador.
- El informe de cambios no listaba los ajustes que comparten valores con otro, y mandaba a deshacer desde Ajustes en vez del Historial.
- El script vuelve a guardarse con UTF-8 con BOM y saltos de línea de Windows: sin el BOM, Windows PowerShell 5.1 muestra mal los acentos.

**Seguridad**
- Antes de leer cualquier archivo (también en el Rescate y en las tareas automáticas), aparta los que no creó un administrador o que otro usuario podía modificar. Antes de la 5.7 la carpeta heredaba los permisos de ProgramData y alguien podía dejar un respaldo armado.
- Si `C:\ProgramData\OptimizadorChauri` es un enlace (junction) a otra carpeta, se quita el enlace (no su destino) antes de escribir nada.
- *Desactivar las conexiones entrantes de Escritorio remoto* se omite si estás conectado por Escritorio remoto (te cortaba la conexión sin vuelta atrás), y *Netlogon* se omite si la PC está en un dominio, aunque estén marcados.
- El resumen antes de aplicar advierte según tu equipo: Bluetooth, impresora real, lector de huella, lector de tarjetas o token, app Xbox, notebook, ajustes para otro hardware y reinicio pendiente.
- Aviso nuevo en Mi PC si Chauri Tune se abrió con otra cuenta que la de la sesión (por ejemplo, una cuenta estándar que pidió permisos con la clave de otro administrador): los ajustes de usuario irían a la otra cuenta. La limpieza de cachés, los íconos y las carpetas para excluir de Defender ahora incluyen también al usuario de la sesión.

**Deshacer más confiable**
- El respaldo se guarda en un archivo temporal y después se reemplaza, con una copia `respaldo.json.bak`. Si se corta la luz justo mientras guarda, se recupera la copia en vez de perder todo el historial.
- DNS de Cloudflare y de Google: ahora también se ponen las direcciones IPv6 (si tu conexión usa IPv6). Antes el router seguía entregando su DNS por IPv6 y Windows lo podía usar igual. Al deshacer se restauran también los DNS IPv6 que tuvieras puestos a mano.

**Rendimiento**
- Aplicar ajustes con muchos valores (puertos USB, placa de red) ya no reescribe el respaldo entero por cada valor: se guarda por tandas y al terminar.
- Revisar el estado y refrescar la lista ya no recorre el respaldo una vez por cada ajuste.
- La comprobación de activación de Windows al abrir es más rápida.
- Las búsquedas (Ajustes, Instalar, Servicios, Desinstalar) esperan a que dejes de escribir en vez de rehacer la lista con cada tecla. Esc borra la búsqueda.
- Pantalla de carga al abrir: aparece al instante con el paso en curso, en lugar de la consola negra esperando.
- Al abrir se consulta una sola vez la lista de dispositivos y de discos (antes eran siete consultas lentas).
- La lista de servicios se arma recién al abrir su pestaña, y los nombres de las apps de la Tienda quedan en caché: la pestaña Desinstalar abre mucho más rápido desde la segunda vez.

**Ajustes nuevos**
- *No mostrar notificaciones en la pantalla de bloqueo* (privacidad).
- *No volver a abrir las apps al iniciar sesión*.
- *Solución: Discord, Chrome o VS Code se congelan al salir de un juego (Windows 11 24H2)*: más suave que desactivar MPO. Solo si te pasa.

**Interfaz**
- Cada ajuste tiene una etiqueta de recomendación adaptada a tu equipo: **Recomendado** (verde), **Recomendado si...** (por ejemplo, "Recomendado si no usás nada por Bluetooth"), **Opcional**, **Solo si te pasa** (soluciones a un problema puntual) o **No recomendado**. Cambia sola según tu PC: en una notebook, con Windows en un disco mecánico, con un Ryzen X3D de dos CCD o en un dominio de empresa.
- Botón **Marcar recomendados para mi PC**, un botón *Marcar recomendados* en cada grupo y filtro **Solo recomendados**. El resumen antes de aplicar avisa si marcaste algo no recomendado.
- Cada grupo de Ajustes tiene ícono, cantidad de ajustes y cuántos son recomendados; el índice "Ir a" también lleva íconos.
- Pestaña **Instalar**: cada programa muestra su ícono real si ya está en tu PC (con la etiqueta *instalado*) o el de su categoría si no. Pestaña **Desinstalar**: ícono real de cada programa y de cada app de la Tienda. Se leen de tu PC, sin conectarse a internet.
- El perfil que antes se llamaba "Recomendado" ahora se llama **Básico**, para no confundirlo con las etiquetas.
- Cada ajuste y cada programa es una tarjeta con borde redondeado que se resalta al pasar el mouse y queda marcada en color cuando está seleccionada.
- Íconos de Windows en todas las pestañas.
- Listas (Desinstalar, Servicios, Medir FPS) con selección legible en los temas oscuros, y barra de progreso con el color del tema.
- La ventana recuerda su tamaño, posición, si estaba maximizada y el alto del registro de actividad.
- El contador de la pestaña Ajustes indica cuántos de los marcados son avanzados.
- Textos más precisos: qué deja de funcionar al apagar la indexación (búsqueda de Outlook clásico y de Configuración) y evidencia mixta de *desactivar MPO* en 24H2.

## Cambios en la versión 5.7 (desde la 5.5)

**Seguridad**
- *Forzar eliminación* ya no manda a la papelera carpetas del sistema, carpetas compartidas (Common Files, Steam con juegos, etc.) ni carpetas que contengan otros programas instalados, aunque el registro del programa roto las indique.
- Las tareas automáticas ya no ejecutan el script desde Descargas o el Escritorio, sino una copia protegida (ver *Seguridad y transparencia*). Las tareas creadas con la 5.5 se pasan solas a la copia protegida al abrir la 5.7.
- La carpeta `C:\ProgramData\OptimizadorChauri` queda solo con permisos de escritura para administradores.

**Deshacer más confiable**
- DNS: si venía automático del router, al deshacer vuelve a automático. Antes quedaba fija la IP del router, y en una notebook te quedabas sin internet al cambiar de red.
- Si un cambio no se puede deshacer, su valor original queda guardado para reintentar. Antes se perdía.
- Cuando dos ajustes tocan el mismo valor (por ejemplo *Quitar transparencias* y *Efectos visuales*), al deshacer uno el valor se mantiene mientras el otro siga aplicado. El original vuelve recién al deshacer el último.
- Al aplicar una opción de un grupo excluyente (plan de energía, DNS, efectos visuales, velocidad de menús, Sensor de almacenamiento), primero se deshace la que estaba aplicada.
- Deshacer un valor del registro ya no borra la clave entera: borra solo el valor, y la clave únicamente si quedó vacía.
- *Volver a valores de fábrica*: Detección de hardware shell vuelve a automático, Registro remoto vuelve a desactivado, y Windows Search y Mapas vuelven a inicio retrasado.

**Limpieza de temporales**
- Nueva sección en *Herramientas*: elegís qué limpiar (%TEMP% de tu usuario y/o C:\Windows\Temp), podés ver cuánto ocupan antes y, si querés, borrar también los archivos recientes.
- Limpia la carpeta TEMP del usuario con la sesión abierta aunque los permisos de administrador sean de otra cuenta.
- Informa lo que de verdad se borró y cuántos archivos quedaron porque estaban en uso. También quita las carpetas vacías que quedan.
- Si la variable TEMP de una PC apunta a una carpeta que no es de temporales, no la toca.

**Ajustes nuevos**
- *Microsoft Office sin telemetría ni experiencias conectadas opcionales* (perfiles Producción y Trabajo). OneDrive, coautoría y activación siguen funcionando.
- *Carpetas de juegos para excluir de Defender* (pestaña Herramientas): detecta Steam, Epic Games, Riot y las cachés de shaders, te copia la lista y abre Seguridad de Windows para que las agregues vos. Chauri Tune **no** modifica la configuración del antivirus: un script que agrega exclusiones solo es bloqueado por Defender, con razón, porque es lo que hace el malware.
- AVANZADO: *Temporizador de alta resolución global*, con evidencia marcada como dudosa. No lo marca ningún perfil.
- *Pausar Windows Update* de 1 a 5 semanas desde la pestaña Herramientas (también en Windows Home).

**Planes de energía nuevos**
- *Optimizador Máximo (AMD Ryzen)* y *Optimizador Máximo (Intel)*: parten de "Máximo rendimiento" y agregan procesador al 100 %, Boost agresivo, sin estados de limitación ni ciclo de trabajo, respuesta inmediata al mouse y al teclado (indicio de sensibilidad a la latencia), todos los núcleos despiertos y sin ahorro de energía en PCI Express, USB (incluido el enlace USB 3), SATA, Wi-Fi ni suspensión. En Intel con núcleos P y E, el juego va preferentemente a los núcleos P.
- *Optimizador Máximo (Ryzen X3D de dos CCD)*: parte de "Equilibrado" para no romper el estacionamiento de núcleos que manda los juegos a la caché 3D.
- AVANZADO: *Optimizador Competitivo (latencia mínima)*: el plan Máximo más los estados de reposo del procesador (C-states) desactivados. Conviene medir con *Medir FPS*.
- El perfil Gaming marca el plan Máximo que corresponde a tu procesador (en notebooks, ninguno). Los planes *Gaming* anteriores quedan como versión suave.
- Si un plan ya existía, aplicarlo de nuevo actualiza sus valores en vez de no hacer nada.

**Juegos**
- *Prioridad Alta fija para este juego* (pestaña Juegos): Windows le da prioridad Alta cada vez que el juego se abre, sin dejar nada corriendo de fondo. No se aplica a programas de Windows ni de uso general, y pide confirmación si el nombre del .exe es genérico. Al quitarlo, se respetan otras opciones que el .exe ya tuviera.

**Interfaz**
- *Ver qué cambia*: debajo de cada ajuste, los cambios exactos (claves del registro, servicios, tareas, comandos).
- *Resumen antes de aplicar*: cuántos valores, servicios y tareas cambian, cuáles piden reinicio, cuáles son avanzados y cuáles no se pueden deshacer. Reemplaza las confirmaciones sueltas.
- Pestaña *Historial*: lo aplicado, con fecha, y deshacer por ajuste o todo junto.
- Registro de actividad con colores y filtro *Solo problemas*.

**Otros**
- La limpieza profunda no toca la caché de Windows Update si hay una actualización instalándose o un reinicio pendiente.
- Plan *Gaming (Intel)*: el estado mínimo del procesador baja de 100 % a 5 %, en línea con lo que la propia herramienta mide para *Procesador siempre a frecuencia alta*. En reposo no calienta y Turbo Boost sube igual al instante.
- *Reducir animaciones* pasa al grupo excluyente de *Efectos visuales*, porque toca los mismos valores.
- Textos más precisos: la telemetría en 0 solo existe en Enterprise y Education, y *Posponer actualizaciones* no funciona en Windows Home (ahora también avisa al aplicarlo).
