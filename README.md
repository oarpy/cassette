<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo/cassette-horizontal-dark.svg">
    <img src="docs/logo/cassette-horizontal.svg" alt="cassette" width="360">
  </picture>
</h1>

Un shell de escritorio para Wayland hecho en [Quickshell](https://quickshell.org),
con **ocho estilos visuales intercambiables en caliente**. Cada uno trae **cuatro
paletas** y una paleta **dinámica** generada desde tu fondo de pantalla con
[matugen](https://github.com/InioX/matugen).

Funciona sobre **Hyprland** y **Umbriel**.

![Material 3 Expressive](docs/screenshots/expressive-desktop.webp)

## Estilos

| | Estilo | Escritorio | Launcher | Centro de control | Bloqueo |
|---|---|---|---|---|---|
| `expressive` | **Material 3 Expressive** · formas que se transforman, resortes, progreso ondulado | ![](docs/screenshots/expressive-desktop.webp) | ![](docs/screenshots/expressive-launcher.webp) | ![](docs/screenshots/expressive-controlcenter.webp) | ![](docs/screenshots/expressive-lock.webp) |
| `pill` | **Pill** · todo es una cápsula de dos tonos, rebote elástico | ![](docs/screenshots/pill-desktop.webp) | ![](docs/screenshots/pill-launcher.webp) | ![](docs/screenshots/pill-controlcenter.webp) | ![](docs/screenshots/pill-lock.webp) |
| `glass` | **Cristal** · paneles esmerilados sobre luz de color, entrada con desenfoque | ![](docs/screenshots/glass-desktop.webp) | ![](docs/screenshots/glass-launcher.webp) | ![](docs/screenshots/glass-controlcenter.webp) | ![](docs/screenshots/glass-lock.webp) |
| `block` | **Bloque** · neobrutalismo, sombras duras que se hunden al presionar | ![](docs/screenshots/block-desktop.webp) | ![](docs/screenshots/block-launcher.webp) | ![](docs/screenshots/block-controlcenter.webp) | ![](docs/screenshots/block-lock.webp) |
| `terminal` | **Terminal** · CRT de fósforo, paneles que se dibujan línea a línea | ![](docs/screenshots/terminal-desktop.webp) | ![](docs/screenshots/terminal-launcher.webp) | ![](docs/screenshots/terminal-controlcenter.webp) | ![](docs/screenshots/terminal-lock.webp) |
| `y2k` | **Y2K Cromo** · cromo, brillo especular, burbujas y destello al abrir | ![](docs/screenshots/y2k-desktop.webp) | ![](docs/screenshots/y2k-launcher.webp) | ![](docs/screenshots/y2k-controlcenter.webp) | ![](docs/screenshots/y2k-lock.webp) |
| `pixel` | **Píxel** · 8 bits, todo se mueve por cuadros sobre una grilla de 4 px | ![](docs/screenshots/pixel-desktop.webp) | ![](docs/screenshots/pixel-launcher.webp) | ![](docs/screenshots/pixel-controlcenter.webp) | ![](docs/screenshots/pixel-lock.webp) |
| `clay` | **Arcilla** · neumorfismo, relieve suave y movimiento acolchado | ![](docs/screenshots/clay-desktop.webp) | ![](docs/screenshots/clay-launcher.webp) | ![](docs/screenshots/clay-controlcenter.webp) | ![](docs/screenshots/clay-lock.webp) |

Las cuatro paletas de cada estilo están en `docs/screenshots/<estilo>-paletas.webp`.
El recorrido animado completo está en [`docs/videos/tour.mp4`](docs/videos/tour.mp4).

### Primer inicio

La primera vez que arranca, cassette abre una guía de bienvenida
([video](docs/videos/welcome.mp4)):

![Los seis pasos de la bienvenida](docs/screenshots/bienvenida-pasos.webp)

| | | | |
|---|---|---|---|
| ![](docs/screenshots/expressive-bienvenida.webp) | ![](docs/screenshots/pill-bienvenida.webp) | ![](docs/screenshots/glass-bienvenida.webp) | ![](docs/screenshots/block-bienvenida.webp) |
| ![](docs/screenshots/terminal-bienvenida.webp) | ![](docs/screenshots/y2k-bienvenida.webp) | ![](docs/screenshots/pixel-bienvenida.webp) | ![](docs/screenshots/clay-bienvenida.webp) |

### Paleta dinámica (matugen)

![Paleta dinámica](docs/screenshots/dinamica.webp)

El mismo fondo, traducido por cuatro estilos. Cada estilo decide cómo usar los
roles de Material You: Terminal lo vuelve fósforo, Bloque lo aplana sobre
papel, Cristal lo usa como luz detrás del vidrio.

## Qué incluye

- **Bienvenida** en el primer inicio: una guía de seis pasos para elegir estilo,
  paleta y fondo, acomodar barra, dock y animaciones, y copiar los atajos para
  tu compositor. Todo se aplica en vivo detrás de la guía. Se puede volver a
  abrir desde Ajustes → Acerca de o con `ipc call cassette welcome`.
- **Barra**: en islas o de lado a lado, arriba, abajo o a la izquierda según el
  estilo (o fijada por vos). Espacios de trabajo, ventana activa, reloj con
  dígitos que ruedan, velocidad de red, bandeja del sistema y estado.
- **Dock** con magnificación que tiene en cuenta los vecinos. En los estilos
  con barra inferior, la barra funciona como barra de tareas.
- **Launcher** en cuadrícula o paleta de comandos, búsqueda difusa, categorías,
  acciones e historial del portapapeles (cliphist). Se maneja entero con teclado.
- **Centro de control** como panel lateral, modal o panel inferior: brillo,
  volumen, Wi‑Fi, Bluetooth, VPN, No molestar, luz nocturna, mantener despierto,
  micrófono, paleta y estilo, reproductor e historial de notificaciones.
- **Notificaciones** (servidor freedesktop propio): entran deslizando, se
  reordenan animadas, muestran su tiempo de vida y se descartan deslizándolas.
- **OSD** de volumen y brillo.
- **Pantalla de bloqueo** con `ext-session-lock` y PAM, sacudida al fallar y
  animación de salida.
- **Greeter para greetd** con el mismo diseño que el bloqueo, selector de
  usuario y sesión, y tema sincronizado con tu escritorio.
- **Ajustes**: galería de estilos, paletas, fondo y matugen, barra y dock,
  velocidad de animación, notificaciones, bloqueo.
- **Fondos generativos** por estilo (formas que se transforman, burbujas,
  píxeles, log de arranque…) o tu propia imagen.

## Requisitos

- Quickshell ≥ 0.3 (Qt ≥ 6.8)
- Hyprland o Umbriel
- `matugen` para la paleta dinámica
- Opcionales: `brightnessctl`, NetworkManager (`nmcli`), `cliphist` +
  `wl-clipboard`, `hyprsunset` o `wlsunset`, `curl` (clima), PipeWire, UPower
  y BlueZ.

Las fuentes vienen incluidas (`assets/fonts`, licencia OFL), así cada estilo se
ve igual en cualquier máquina.

Con Nix: `nix run` arranca el shell y `nix develop` te deja todo lo necesario
para las pruebas.

## Instalación

cassette vive en `~/.config/quickshell/cassette`, que es donde Quickshell busca
las configuraciones con nombre:

```bash
git clone https://github.com/oarpy/cassette ~/.config/quickshell/cassette
~/.config/quickshell/cassette/scripts/install.sh
qs -c cassette
```

El script crea `~/.config/cassette` (ajustes) y `~/.cache/cassette` (paleta de
matugen) y copia los fondos de ejemplo a `~/Pictures/Wallpapers`. Si clonaste
en otro lado, correlo desde ahí: clona el repo a `~/.config/quickshell/cassette`
y después podés borrar la copia original. Para actualizar:

```bash
git -C ~/.config/quickshell/cassette pull
```

| Ruta                              | Qué guarda                       |
|-----------------------------------|----------------------------------|
| `~/.config/quickshell/cassette`   | el shell (este repo)             |
| `~/.config/cassette/config.json`  | estilo, paleta, fondo y ajustes  |
| `~/.cache/cassette/matugen.json`  | paleta dinámica generada         |

### Hyprland

```ini
exec-once = qs -c cassette

$ipc = qs -c cassette ipc call cassette
bind = SUPER, SPACE, exec, $ipc launcher
bind = SUPER, V, exec, $ipc clipboard
bind = SUPER, A, exec, $ipc controlCenter
bind = SUPER, L, exec, $ipc lock
bind = SUPER, comma, exec, $ipc settings style
bind = SUPER SHIFT, S, exec, $ipc nextStyle
bind = SUPER SHIFT, P, exec, $ipc nextPalette
bindel = , XF86AudioRaiseVolume, exec, $ipc volume 0.05
bindel = , XF86AudioLowerVolume, exec, $ipc volume -0.05
bindl  = , XF86AudioMute, exec, $ipc mute
bindel = , XF86MonBrightnessUp, exec, $ipc brightness 0.05
bindel = , XF86MonBrightnessDown, exec, $ipc brightness -0.05

# Desenfoque detrás de los paneles (clave en el estilo Cristal).
# La sintaxis de layerrule cambia entre versiones de Hyprland; ajustala a la tuya.
layerrule = blur, ^(cassette-.*)$
layerrule = ignorezero, ^(cassette-.*)$
```

### Umbriel

cassette detecta Umbriel por `UMBRIEL_SOCKET` (o `XDG_CURRENT_DESKTOP`) y se
suscribe a sus eventos `workspaces` y `windows` por el socket de IPC. Para
cambiar de espacio usa `umbriel msg workspace-switch`. Asigná los mismos
comandos `qs -c cassette ipc call cassette …` a atajos desde la configuración
de Umbriel, y activá el desenfoque para las capas con prefijo `cassette-`.

## Pantalla de inicio (greetd)

cassette trae su propio greeter para [greetd](https://sr.ht/~kennylevinsen/greetd/).
Es la pantalla donde iniciás sesión al encender la máquina. Usa los mismos
estilos, paletas y animaciones que el shell y la misma tarjeta que la pantalla
de bloqueo ([video](docs/videos/greeter.mp4)).

| | | | |
|---|---|---|---|
| ![](docs/screenshots/expressive-greeter.webp) | ![](docs/screenshots/pill-greeter.webp) | ![](docs/screenshots/glass-greeter.webp) | ![](docs/screenshots/block-greeter.webp) |
| ![](docs/screenshots/terminal-greeter.webp) | ![](docs/screenshots/y2k-greeter.webp) | ![](docs/screenshots/pixel-greeter.webp) | ![](docs/screenshots/clay-greeter.webp) |

- Elegís usuario y sesión Wayland: Tab cambia el usuario y ↑ ↓ cambian la
  sesión. Recuerda los últimos que usaste.
- Lee los usuarios de `/etc/passwd` y las sesiones de `wayland-sessions`. Si
  hay foto en AccountsService, la muestra.
- Muestra la distribución de teclado, para que no te equivoques con la
  contraseña. También responde mensajes extra de PAM, como un código o un
  lector de huellas.
- **Se viste solo como tu escritorio**: cada vez que cambiás el estilo, la
  paleta o el fondo, el shell copia lo necesario a
  `/var/lib/cassette-greeter/theme`, sin `sudo`.

Requiere greetd, y Hyprland o sway para dibujar el greeter.

```bash
sudo ~/.config/quickshell/cassette/scripts/greeter-install.sh
```

El instalador:
- Copia el shell a `/usr/local/share/cassette`, porque el usuario de greetd no
  puede leer tu `~`.
- Prepara `/var/lib/cassette-greeter` con tu distribución de teclado.
- Apunta `/etc/greetd/config.toml` al greeter y guarda el anterior como
  `config.toml.cassette-bak`.

No activa ni desactiva gestores de inicio: te dice qué comando correr (por
ejemplo `systemctl disable sddm && systemctl enable greetd`). Para verlo antes
sin cerrar tu sesión, usá el modo demo; Esc sale:

```bash
CASSETTE_DEMO=1 qs -p /usr/local/share/cassette/greeter.qml
```

Después de actualizar cassette, volvé a correr el instalador. Para volver
atrás:

```bash
sudo ~/.config/quickshell/cassette/scripts/greeter-install.sh --uninstall
```

## IPC

```bash
qs -c cassette ipc show                         # lista completa con tipos
qs -c cassette ipc call cassette setStyle pixel
qs -c cassette ipc call cassette setPalette 2    # 0..3 o "dynamic"
qs -c cassette ipc call cassette setWallpaper ~/Pictures/Wallpapers/x.png
qs -c cassette ipc call cassette status
qs -c cassette ipc call cassette welcome        # volver a abrir la bienvenida
```

## Paletas y matugen

Elegí un fondo en **Ajustes → Paleta y fondo**, o desde un script:

```bash
scripts/wallpaper.sh ~/Pictures/Wallpapers/atardecer.png
```

Si ya usás matugen para otras apps, sumá la plantilla incluida: escribe en
`~/.cache/cassette/matugen.json` y el shell se recolorea solo.

```bash
matugen image fondo.png -c ~/.config/quickshell/cassette/matugen/config.toml
```

## Configuración

`~/.config/cassette/config.json` se genera en el primer arranque, se recarga
en caliente y se escribe cada vez que cambiás algo desde la interfaz: estilo,
paleta, fondo, posición de la barra, espacios de trabajo, dock, velocidad de
animación, reducir movimiento, No molestar y más.

## Desarrollo

La arquitectura, las reglas y las trampas conocidas están en
[AGENTS.md](AGENTS.md). Las pruebas corren headless (sway sin pantalla, D-Bus
propio y modo demo) y generan capturas y video:

```bash
nix develop
tests/capture.sh            # todas las pantallas de los 8 estilos y sus paletas
tests/dynamic.sh            # paleta dinámica con los fondos de ejemplo
tests/record.sh             # docs/videos/tour.mp4
tests/welcome.sh            # primer inicio, cada paso en cada estilo (RECORD=1: video)
tests/greeter.sh            # greeter: estilos, protocolo de greetd y sincronización
tests/greeter-launcher.sh   # el lanzador como lo corre greetd: sway, login y salida
```

`CASSETTE_DEMO=1 qs -p .` arranca el shell con datos de prueba en cualquier
sesión.
