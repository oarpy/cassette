//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1

import QtQuick
import Quickshell
import qs.theme.base
import qs.modules.greeter
import qs.ipc

// cassette greeter: the login screen greetd shows before any session.
//
// A second entry point of the same tree, so it shares styles, palettes,
// fonts and components with the shell. It reads its theme from
// $CASSETTE_CONFIG_DIR (the copy the shell keeps in sync under
// /var/lib/cassette-greeter/theme) and is started by greeter/cassette-greeter.
ShellRoot {
    readonly property string fontsReady: Fonts.robotoFlex

    GreeterWindow {}
    GreeterIpc {}
}
