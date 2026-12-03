pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

Singleton {
    id: root

    readonly property string statePath: 
        (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") 
	+ "/quickshell/theme-state.json"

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
	},
	ULTRAKILL: {
	    accent: "#fc5d5d",
	    accentTwo: "#b22121",
	    background: "#0f2435",
	    backgroundTwo: "#1d3142",
	    bgFormat: ".jpg"
	},
	"Kill It With Fire": {
	    accent: "#dd5211",
	    accentTwo: "#dd9311",
	    background: "#191815",
	    backgroundTwo: "#2b2b2b",
	    bgFormat: ".jpg"
	},
	"Ready or Not": {
	    accent: "#c933e8",
	    accentTwo: "#9731e0",
	    background: "#092451",
	    backgroundTwo: "#072a68",
	    bgFormat: ".jpg"
	},
	"Sober": {
	    accent: "#fc1414",
	    accentTwo: "#9e1717",
	    background: "#0f0202",
	    backgroundTwo: "#3d3d3d",
	    bgFormat: ".jpg"
	}
    })

    Process {
	id: bgProc
    }

    Process {
	id: hyprEvalProc
    }

    Process {
	id: kittyColorsFileProc
	command: [ "touch", "/home/chevre/.config/kitty/colors.conf" ]
    }

    FileView {
	id: kittyColorsFile
	path: "/home/chevre/.config/kitty/colors.conf"  
	atomicWrites: true  
    }

    FileView {
        id: stateFile
        path: root.statePath
        watchChanges: false
        
        onLoaded: {

        }
        
        onAdapterUpdated: writeAdapter()
        
        JsonAdapter {
            id: themeState
            property string currentTheme: "Satisfactory"  
            
            onCurrentThemeChanged: {
                if (themeState.currentTheme !== "") {
                    root.applyTheme(themeState.currentTheme)
                }
            }
        }
    }

    function updateKittyColors(themeData) {
	let bg = themeData.background
	let fg = themeData.accent
	let cursor = themeData.accentTwo

	let content = `
	    background ${bg}
	    foreground ${fg}
	    cursor ${cursor}
	    `.trim()

	kittyColorsFile.setText(content)
    }

    function loadTheme(theme) {
	if (!themes[theme]) return;

	themeState.currentTheme = theme
    }

    function applyTheme(theme) {
	if (!themes[theme]) return;

	let bgFormat = themes[theme].bgFormat ? themes[theme].bgFormat : ".png"

	accent = themes[theme].accent
	accent2 = themes[theme].accentTwo
	background = themes[theme].background
	background2 = themes[theme].backgroundTwo
	bgProc.command = [ "awww", "img", "--transition-type", "wipe", "--transition-angle", String(Math.floor(Math.random() * 360)), "--transition-step", "90", "/etc/nixos/walls/" + theme + bgFormat ]
	bgProc.running = true
	hyprEvalProc.command = [ "hyprctl", "eval", `hl.config({ general = { col = { active_border = { colors = { "${accent}", "${accent2}" }, angle = 45} } } })` ]
	hyprEvalProc.running = true
	updateKittyColors(themes[theme])
    }
}
