pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.services

Singleton {
    property string user: ""

    Process {
	id: usrProc
	running: true

	command: [ "whoami" ]

	stdout: StdioCollector {
	    onStreamFinished: user = text.trim()
	}

	onExited: {
	    Theme.kittyColorsFileProc.command = [ "touch", "/home/" + user + "/.config/kitty/colors.conf" ]
	    Theme.kittyColorsFile.path = "/home/" + user + "/.config/kitty/colors.conf"  
	}
    }
}
