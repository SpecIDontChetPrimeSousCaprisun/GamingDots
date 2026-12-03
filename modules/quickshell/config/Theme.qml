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

    function hexToHsl(hex) {
	hex = String(hex).replace(/^#/, "")  // accept both "#rrggbb" and "rrggbb"

	let r = parseInt(hex.slice(1,3),16)/255
	let g = parseInt(hex.slice(3,5),16)/255
	let b = parseInt(hex.slice(5,7),16)/255
	let max = Math.max(r,g,b), min = Math.min(r,g,b)
	let l = (max+min)/2
	let h = 0, s = 0
	if (max !== min) {
	    let d = max - min
	    s = l > 0.5 ? d/(2-max-min) : d/(max+min)
	    if (max === r) h = (g-b)/d + (g < b ? 6 : 0)
	    else if (max === g) h = (b-r)/d + 2
	    else h = (r-g)/d + 4
	    h *= 60
	}
	return { h, s, l }
    }

    function hslToHex(h, s, l) {
	s /= 100; l /= 100
	let c = (1 - Math.abs(2*l - 1)) * s
	let x = c * (1 - Math.abs((h/60) % 2 - 1))
	let m = l - c/2
	let r,g,b
	if (h < 60)      [r,g,b] = [c,x,0]
	else if (h < 120)[r,g,b] = [x,c,0]
	else if (h < 180)[r,g,b] = [0,c,x]
	else if (h < 240)[r,g,b] = [0,x,c]
	else if (h < 300)[r,g,b] = [x,0,c]
	else             [r,g,b] = [c,0,x]
	const hex = v => Math.round((v+m)*255).toString(16).padStart(2,'0')
	return `#${hex(r)}${hex(g)}${hex(b)}`
    }

    function updateKittyColors(themeData) {
	let bg = themeData.background
	let fg = themeData.accent
	let cursor = themeData.accentTwo

	const accentHsl = hexToHsl(themeData.accent)  // e.g. hue 285 for your purple

	// Standard ANSI hues, rotated to match the accent's family
	const baseHues = [0, 60, 120, 180, 240, 300]  // red..magenta
	const rotated = baseHues.map(h => (h + accentHsl.h) % 360)

	// Then define black & white from the background/foreground you already have
	const ansiHues = {
	    color0: themeData.background,   // black  — from your theme
	    color7: themeData.accent,   // white  — from your theme
	    color1: rotated[0],   // red
	    color2: rotated[2],   // green
	    color3: rotated[1],   // yellow
	    color4: rotated[4],   // blue
	    color5: rotated[5],   // magenta
	    color6: rotated[3],   // cyan
	}

	let content = `
	    background ${bg}
	    foreground ${fg}
	    cursor ${cursor}
	    selection_foreground ${themeData.accentTwo}
	    selection_background ${themeData.backgroundTwo}
	    color0 ${themeData.background}
	    color8 ${themeData.background}
	    color1 ${hslToHex(ansiHues["color1"], 55, 55)}
	    color9 ${hslToHex(ansiHues["color1"], 70, 72)}
	    color2 ${hslToHex(ansiHues["color2"], 55, 55)}
	    color10 ${hslToHex(ansiHues["color2"], 70, 72)}
	    color3 ${hslToHex(ansiHues["color3"], 55, 55)}
	    color11 ${hslToHex(ansiHues["color3"], 70, 72)}
	    color4 ${hslToHex(ansiHues["color4"], 55, 55)}
	    color12 ${hslToHex(ansiHues["color4"], 70, 72)}
	    color5 ${hslToHex(ansiHues["color5"], 55, 55)}
	    color13 ${hslToHex(ansiHues["color5"], 70, 72)}
	    color6 ${hslToHex(ansiHues["color6"], 55, 55)}
	    color14 ${hslToHex(ansiHues["color6"], 70, 72)}
	    color7 ${themeData.accent}
	    color15 ${themeData.accent}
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
