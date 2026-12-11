# AGENTS.md

Guía para cualquier persona o agente que trabaje en **cassette**, un shell de
escritorio para Wayland escrito en [Quickshell](https://quickshell.org) (QML +
Qt 6). Leela entera antes de tocar código.

## Qué es

Un shell completo (barra, dock, launcher, centro de control, notificaciones,
OSD, pantalla de bloqueo, ajustes y widgets de escritorio) con **ocho estilos
visuales intercambiables en caliente**. Cada estilo trae **cuatro paletas
curadas** y una **paleta dinámica** generada desde el fondo de pantalla con
**matugen**.

| Clave        | Estilo                 | Idea                                            |
|--------------|------------------------|-------------------------------------------------|
| `expressive` | Material 3 Expressive  | formas que se transforman, resortes, onda       |
| `pill`       | Pill                   | todo es una cápsula de dos tonos                |
| `glass`      | Cristal                | paneles esmerilados sobre luz de color          |
| `block`      | Bloque                 | neobrutalismo: tinta, sombras duras             |
| `terminal`   | Terminal               | CRT de fósforo, tipeo, todo instantáneo         |
| `y2k`        | Y2K Cromo              | cromo, brillo especular, burbujas               |
| `pixel`      | Píxel                  | 8 bits, movimiento por cuadros a 4 px           |
| `clay`       | Arcilla                | neumorfismo, relieve, movimiento acolchado      |

Compositores soportados: **Hyprland** y **Umbriel**. En cualquier otro (o con
`CASSETTE_DEMO=1`) se usa un backend de demostración.

## Mapa del repositorio

```
shell.qml                 punto de entrada: compone los módulos
greeter.qml               segundo punto de entrada: la pantalla de login de greetd
config/Config.qml         configuración persistente (JSON, recarga en caliente)
theme/
  Theme.qml               resuelve estilo + paleta en tokens animados
  Matugen.qml             paleta dinámica (matugen --json / plantilla)
  base/StyleBase.qml      contrato de un estilo (solo datos)
  base/Palette.js         esquema de paleta + utilidades de color
  base/Fonts.qml          fuentes OFL incluidas (assets/fonts)
  styles/*.qml            los ocho estilos
services/                 estado del sistema, sin UI
  Compositor.qml          fachada; backends/ Hyprland, Umbriel, Demo
  Audio, Brightness, Network, Bluetooth, Battery, Media, Notifs, Apps,
  Clipboard, Toggles, Power, Weather, Time, Panels
  Greeter.qml             greetd: usuarios, sesiones, autenticación (solo greeter)
  GreeterSync.qml         copia el aspecto del shell al tema del greeter
components/               primitivas que se adaptan al estilo
  Surface, Btn, IconBtn, Toggle, Slider, Tile, Chip, Segmented, Progress,
  Reveal, MorphShape, Digit, TypeText, Txt, Icon(s)
modules/                  piezas del shell (cada una es una ventana o capa)
  wallpaper/ (+ decor/)   fondo generativo por estilo
  desktop/ bar/ dock/ launcher/ controlcenter/ notifications/ osd/ lock/
  settings/ (+ pages/)    ventana de ajustes
  welcome/                guía del primer inicio (un Step por paso)
  greeter/                ventana y contenido del greeter
  common/                 piezas compartidas entre módulos: LoginCard,
                          StyleCard, PaletteSwatch, WallpaperPicker, Section…
ipc/Ipc.qml               superficie IPC (`qs ipc call cassette …`)
ipc/GreeterIpc.qml        IPC del greeter (`cassette-greeter`)
greeter/cassette-greeter  lo ejecuta greetd: compositor mínimo + greeter
matugen/                  config + plantilla para usar matugen desde afuera
scripts/                  install.sh, greeter-install.sh
tests/                    harness headless: capturas, video, matugen
docs/                     capturas y videos generados por los tests
docs/logo/                logo en SVG y su guía de uso (docs/logo/README.md)
assets/                   fuentes (OFL) y fondos de ejemplo
```

## Reglas de arquitectura

Las capas solo dependen hacia abajo:

```
modules  →  components  →  theme  →  config
   ↘           ↘
    services  ───────────→  config
```

1. **Un estilo es datos.** `theme/styles/*.qml` solo asigna propiedades de
   `StyleBase`. Nunca contiene UI, lógica ni imports de `components`.
2. **Nada visual lee el estilo directo para colores o radios.** Se usan los
   tokens de `Theme` (`Theme.surface`, `Theme.radius`, `Theme.normal`…). Así un
   cambio de paleta o de estilo se anima en todo el shell a la vez. Leer
   `Theme.style.<flag>` está bien para *decisiones* (por ejemplo
   `Theme.style.toggle === "square"`).
3. **Los servicios no dibujan.** Exponen estado y funciones. Cada servicio
   funciona en modo demo (`Config.demo`) con datos fijos y deterministas.
4. **Los módulos se comunican por servicios**, nunca entre sí. Abrir o cerrar
   paneles pasa por `Panels`. Lo que dos módulos necesitan dibujar igual (la
   tarjeta de un estilo, una fila de ajustes) va a `modules/common`.
5. **El compositor está detrás de `Compositor`.** Los backends se cargan con
   `LazyLoader`, así el módulo de Hyprland nunca se toca en Umbriel y viceversa.
   Contrato: `workspaces`, `activeTitle`, `activeAppId`, `switchTo()`,
   `next()`, `previous()`, `quit()`.
6. **Las primitivas resuelven variantes internamente.** Un `Toggle` sabe
   dibujarse como `expressive`, `pill`, `capsule`, `square`, `text` o `check`;
   los módulos solo dicen `Toggle { checked: … }`.

## Animación

El foco del proyecto. Reglas:

- **Duraciones y curvas salen del tema**: `Theme.fast | normal | slow`,
  `Theme.easing`, `Theme.overshoot`. Respetan `Config.animationSpeed` y
  `Config.reduceMotion` (que pone todo en 0).
- **Entradas de paneles con `Reveal`**, que interpreta `Theme.enter`:
  `slide | pop | fade | drop | type | blur | shine | press`.
- **Píxel mueve por cuadros**: pasá posiciones animadas por `Theme.px(v)`
  (redondea a la grilla de 4 px) y cuantizá opacidades.
- **Cambio de paleta o estilo**: `Theme` toma una foto de los tokens en
  pantalla y los interpola hacia los nuevos con una sola animación.
- **No uses `Behavior` dentro de un `Singleton` de Quickshell** con valores
  que dependan de otros singletons: hace caer Quickshell 0.3. Usá un tween
  explícito (ver `Theme.qml`). En `Item`s comunes, `Behavior` está bien.
- Listas: usá transiciones `add`, `remove` y `displaced` para que nada salte.
- **Entradas escalonadas** dentro de una página: un solo driver `0→1` y cada
  elemento lee su tramo según su orden (ver `Step.at(i)` en `modules/welcome`).
  Es más barato y más fácil de cuantizar para Píxel que una animación por item.

## Trampas conocidas de QML

- **Nunca nombres una propiedad `onAlgo`** (por ejemplo `onAccent`): QML la
  interpreta como manejador de señal. Los tokens de primer plano se llaman
  `accentFg`, `bgFg`, `dangerFg`…
- No asignes `undefined` a propiedades `color` desde un binding.
- `anchors.x: cond ? parent.x : undefined` no libera el ancla de forma fiable
  al cambiar de estilo. Para alineaciones que dependen del estilo, usá `x`.
- Los archivos cargados por URL (`Loader { source }`) no ven tipos de su
  carpeta: importá el módulo `qs.*` explícitamente.
- `Surface` no tiene `border.*`; usá `borderColor` y `borderWidth`.
- **`Config` carga el JSON de forma asíncrona.** Antes de `Config.loaded`
  todas las propiedades valen su valor por defecto. Una decisión que se toma
  una sola vez (como abrir la bienvenida) tiene que esperar a `loaded`.
- **En los tests, guardá el PID de lo que lances.** `qs` es un enlace, así que
  el proceso se llama `quickshell` y `pkill -f "qs -p …"` no lo encuentra (ver
  `stop_pid` en `tests/lib.sh`).
- Para texto en color de acento usá `Theme.accentText`, no `Theme.accent`: hay
  paletas con acentos pensados para rellenos (el amarillo de Bloque) que no se
  leen sobre la superficie.

## Cómo agregar un estilo

1. Creá `theme/styles/MiEstilo.qml` extendiendo `StyleBase`, con cuatro
   paletas `P.make({...})` y `fromMaterial` para la dinámica.
2. Registralo en `Theme.qml` (`styles` y una instancia con `id`).
3. Creá `modules/wallpaper/decor/MiEstiloDecor.qml` y sumalo al mapa de
   `WallpaperContent.qml`.
4. Si necesita una variante nueva de control, agregala en la primitiva
   correspondiente de `components/`, no en los módulos.
5. Corré `tests/capture.sh miestilo` y revisá cada captura.

## Cómo probar

Todo se prueba **headless** con sway sin pantalla, D-Bus propio y modo demo:

```bash
tests/capture.sh                 # todas las pantallas de los 8 estilos + paletas
tests/capture.sh pixel clay      # solo algunos estilos
tests/dynamic.sh                 # pipeline de matugen con los fondos de ejemplo
tests/record.sh                  # video del recorrido: docs/videos/tour.mp4
tests/welcome.sh                 # bienvenida: primer inicio, pasos y persistencia
tests/greeter.sh                 # greeter: estilos, protocolo greetd, sincronización
tests/greeter-launcher.sh        # greeter/cassette-greeter de punta a punta
```

Los tests arrancan con `welcomeDone: true` para que la guía no tape las
capturas; `FIRST_RUN=1` la deja abrirse.

Sin GPU, exportá `MESA_EGL_VENDOR` apuntando al `50_mesa.json` de Mesa para
renderizar con llvmpipe (con `nix develop` ya queda listo). Después de cada
cambio visual:

1. Corré el script del estilo afectado.
2. **Mirá las capturas.** Que no haya errores de QML no alcanza.
3. Si el cambio es de movimiento, grabá con `tests/record.sh` y revisá cuadro
   a cuadro (`ffmpeg -ss … -vf fps=8,tile=4x3`).
4. Revisá las advertencias que imprime `qml_errors` al final.

## Greeter (greetd)

- `greeter.qml` comparte todo el árbol con el shell pero no carga sus
  módulos: solo `modules/greeter`, `Theme` y los servicios que necesita.
  Nada del greeter puede depender de la sesión del usuario (Compositor,
  Notifs, Media…).
- greetd lo corre como su propio usuario, que no lee `~`. El tema llega por
  `GreeterSync` a `/var/lib/cassette-greeter/theme` (de tu usuario, legible por
  todos), y el greeter lo lee con `CASSETTE_CONFIG_DIR` apuntando ahí.
- La autenticación vive en `services/Greeter.qml`: la UI solo llama
  `login()` y `start()` y escucha `failed` y `readyToStart`. El modo demo
  simula greetd. `tests/fake-greetd.py` habla el protocolo real para los
  tests.
- `login()` por IPC solo existe en modo demo: el socket nunca debe servir
  para tipear una contraseña en un greetd real.

## Estilo de código

- QML con 4 espacios, `id: root` en la raíz, propiedades → señales →
  funciones → hijos.
- Comentarios en inglés explicando el *porqué*; textos de UI en español.
- Sin números mágicos de color en módulos: todo viene de `Theme`.
- Commits en español con Conventional Commits (`feat(bar): …`, `fix(theme): …`).
  No menciones herramientas de IA en commits ni en nombres de ramas.
