# cassette: guía de uso del logo

## 1. El logo

**Idea:** un cassette con la etiqueta a franjas de los 80. Cada franja es una paleta: cassette cambia de estilo
como quien cambia de cinta.

Versiones (todas en esta carpeta, en SVG):

| Versión | Fondo claro | Fondo oscuro |
|---|---|---|
| Horizontal (principal) | `cassette-horizontal.svg` | `cassette-horizontal-dark.svg` |
| Apilada | `cassette-stacked.svg` | `cassette-stacked-dark.svg` |
| Símbolo | `cassette-symbol.svg` | `cassette-symbol-dark.svg` |
| Símbolo chico (menos de 48 px) | `cassette-symbol-small.svg` | `cassette-symbol-small-dark.svg` |
| Solo nombre | `cassette-wordmark.svg` | `cassette-wordmark-dark.svg` |
| Ícono de app | `cassette-app-icon.svg` (y `-small` para 32–64 px) | |
| Un color | `cassette-horizontal-black.svg`, `-white.svg` y `cassette-symbol-black.svg`, `-white.svg` | |

El nombre está en Geist SemiBold, en minúsculas y convertido a trazos. Las dos "t" comparten la barra, que hace de
cinta entre las dos letras. No lo reescribas con la fuente: usá siempre los archivos.

## 2. Espacio libre

Dejá alrededor del logo un margen igual a **la altura de la ventana** (la cápsula oscura con las bobinas). El margen
crece y se achica con el logo.

## 3. Tamaño mínimo

| Versión | Pantalla | Impresión |
|---|---|---|
| Horizontal | 120 px de ancho | 30 mm |
| Apilada | 80 px de ancho | 20 mm |
| Símbolo | 48 px | 10 mm |
| Símbolo chico | 24 px | 6 mm |
| Favicon | 16 px: `cassette-favicon-16.svg`, dibujado píxel a píxel | — |

## 4. Color

![Paleta](paleta.png)

| Nombre | Uso | HEX | RGB | CMYK | Pantone (aprox.) |
|---|---|---|---|---|---|
| Cinta | carcasa, nombre, fondos oscuros | #1E1B2E | 30 27 46 | 35 41 0 82 | 5255 C |
| Naranja | franja de arriba | #FF6B3D | 255 107 61 | 0 58 76 0 | 171 C |
| Ámbar | franja de abajo | #FFB020 | 255 176 32 | 0 31 87 0 | 1235 C |
| Crema | carcasa y nombre sobre fondo oscuro | #FFF4E0 | 255 244 224 | 0 4 12 0 | — |

Los Pantone son una aproximación: confirmalos con una guía impresa antes de imprimir.

**Combinaciones aprobadas:** color sobre blanco o crema · versión oscura sobre Cinta · negro sobre blanco · blanco
sobre cualquier fondo oscuro y liso.

**Franjas dinámicas:** dentro del propio shell, las franjas pueden tomar dos colores de la paleta activa (por ejemplo
`primary` y `tertiary` de matugen). En todo lo demás (README, redes, impresiones) se usan naranja y ámbar.

## 5. Tipografía

- Nombre del logo: Geist SemiBold, ya convertido a trazos (licencia SIL OFL).
- Textos que acompañan: Geist (títulos y texto) y Geist Mono (código y comandos).

## 6. Qué no hacer

No estires ni deformes el logo · no cambies los colores fuera de la paleta (salvo las franjas dentro del shell) · no
lo rotes · no le agregues sombras, contornos ni degradados · no cambies la distancia ni el tamaño entre el símbolo y el
nombre · no lo pongas sobre fondos cargados sin un recuadro liso · no reescribas el nombre con una fuente.

## 7. En el README

```html
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo/cassette-horizontal-dark.svg">
    <img src="docs/logo/cassette-horizontal.svg" alt="cassette" width="360">
  </picture>
</p>
```

