pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

Singleton {
    property color accent: "#630199"
    property color accent2: "#8005c1"
    property color background: "#06000a"
    property color background2: "#392249"
    property string font: "Jetbrains Mono Nerd"
    property var accentGradient: Gradient {
	orientation: Gradient.Vertical
	GradientStop { position: 1.0; color: Theme.accent }
	GradientStop { position: 0.0; color: Theme.accent2 }
    }

    property var themes: ({
	Satisfactory: {
	    accent: "#630199",
	    accentTwo: "#8005c1",
	    background: "#06000a",
	    backgroundTwo: "#392249"
	},
	"Prism Launcher": {
	    accent: "#3dd362",
	    accentTwo: "#60a571",
	    background: "#1c3538",
	    backgroundTwo: "#23565b",
	    bgFormat: ".jpg"
	}
    })

    Process {
	id: bgProc
    }

    Process {
	id: hyprEvalProc
    }

    function loadTheme(theme) {
	if (!themes[theme]) return;

	let bgFormat = themes[theme].bgFormat ? themes[theme].bgFormat : ".png"

	accent = themes[theme].accent
	accent2 = themes[theme].accentTwo
	background = themes[theme].background
	background2 = themes[theme].backgroundTwo
	bgProc.command = [ "awww", "img", "/etc/nixos/walls/" + theme + bgFormat ]
	bgProc.running = true
	hyprEvalProc.command = [ "hyprctl", "eval", `hl.config({ general = { col = { active_border = { colors = { "${accent}", "${accent2}" }, angle = 45} } } })` ]
	hyprEvalProc.running = true
	console.log(hyprEvalProc.command)
    }

    Component.onCompleted: {
	loadTheme("Satisfactory");
    }
}
