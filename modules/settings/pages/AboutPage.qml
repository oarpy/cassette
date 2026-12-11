import QtQuick
import Quickshell
import qs.config
import qs.theme
import qs.components
import qs.modules.common
import qs.modules.settings
import qs.services

Column {
    spacing: 22

    PageHeader {
        width: parent.width
        title: "cassette"
        sub: "Un shell de Quickshell con ocho estilos intercambiables en caliente."
    }

    Section {
        width: parent.width
        title: "Sesión"

        SettingRow { label: "Compositor"; Txt { role: "mono"; text: Compositor.backend } }
        SettingRow { label: "Estilo · paleta"; Txt { role: "mono"; text: Theme.style.key + " · " + Theme.palette.name } }
        SettingRow { label: "matugen"; Txt { role: "mono"; text: Matugen.ready ? "listo" : "sin generar" } }
        SettingRow { label: "Configuración"; Txt { role: "mono"; text: Config.dir.replace(Config.home, "~") + "/config.json" } }
        SettingRow { label: "Modo demo"; Txt { role: "mono"; text: Config.demo ? "activado" : "apagado" } }
        SettingRow {
            label: "Guía de bienvenida"
            sub: "La que aparece en el primer inicio: estilo, colores, disposición y atajos."
            Btn { variant: "tonal"; icon: "sparkles"; text: "Abrir"; onClicked: Panels.openWelcome(0) }
        }
    }

    Section {
        width: parent.width
        title: "IPC"

        SettingRow {
            label: "Atajos de teclado"
            sub: "qs -c cassette ipc call cassette launcher | controlCenter | clipboard | lock | welcome | nextStyle | nextPalette | setStyle <clave> | setWallpaper <ruta> | volume 0.05 | brightness -0.05"
            stacked: true
            Item { width: 1; height: 1 }
        }
    }
}
