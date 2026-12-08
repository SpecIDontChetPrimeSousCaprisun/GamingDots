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
	},
	"Dead by Daylight": {
	    accent: "#f96d02",
	    accentTwo: "#f92b02",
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

    FileView {
	id: vesktopCss
	path: "/home/chevre/.config/vesktop/settings/quickCss.css"
	atomicWrites: true
    }

    FileView {
	id: millenniumCss
	path: "/home/chevre/.config/millennium/quick.css"
	atomicWrites: true
    }

    function updateVesktopCss(themeData) {
	let current = vesktopCss.text() || ""
	
	// Define variable block with marker comments
	let vars = `/* QS_VARS_START */
    :root {
	--qs-accent: ${themeData.accent};
	--qs-accent2: ${themeData.accentTwo};
	--qs-bg: ${themeData.background};
	--qs-bg2: ${themeData.backgroundTwo};

	--red-1: ${themeData.accent};
	--red-2: ${themeData.accent};
	--red-3: ${themeData.accent};
	--red-4: ${themeData.accent};
	--red-5: ${themeData.accent};

	--purple-1: ${themeData.accent};
	--purple-2: ${themeData.accent};
	--purple-3: ${themeData.accent};
	--purple-4: ${themeData.accent};
	--purple-5: ${themeData.accent};
    }
    /* QS_VARS_END */`
	
	// If markers exist, replace the block between them; otherwise append to the end
	if (current.includes("/* QS_VARS_START */")) {
	    current = current.replace(/\/\* QS_VARS_START \*\/[\s\S]*?\/\* QS_VARS_END \*\//, vars)
	} else {
	    current = vars + "\n" + current
	}
	
	vesktopCss.setText(current)
	millenniumCss.setText(`
/* Quick CSS file created by Millennium */
* {
    --minimal_dark_color: ${themeData.accent} !important;
    --minimal_dark_blacker: ${themeData.backgroundTwo} !important;
    --minimal_dark_blacker_alt: ${themeData.background} !important;
    border-radius: 0px !important;
    font-family: JetbrainsMono Nerd Font;
}
	`.trim())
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
	updateVesktopCss(themes[theme])
    }

    Component.onCompleted: {
	vesktopCss.setText(`
/**
 * @name system24
 * @description a tui-style discord theme.
 * @author refact0r
 * @version 2.0.0
 * @invite nz87hXyvcy
 * @website https://github.com/refact0r/system24
 * @source https://github.com/refact0r/system24/blob/master/theme/system24.theme.css
 * @authorId 508863359777505290
 * @authorLink https://www.refact0r.dev
*/

/* import theme modules */
@import url('https://refact0r.github.io/system24/build/system24.css');

body {
    /* font, change to '' for default discord font */
    --font: 'DM Mono'; /* change to '' for default discord font */
    --code-font: 'DM Mono'; /* change to '' for default discord font */
    font-weight: 300; /* text font weight. 300 is light, 400 is normal. DOES NOT AFFECT BOLD TEXT */
    letter-spacing: -0.05ch; /* decreases letter spacing for better readability. recommended on monospace fonts.*/

    /* sizes */
    --gap: 12px; /* spacing between panels */
    --divider-thickness: 4px; /* thickness of unread messages divider and highlighted message borders */
    --border-thickness: 2px; /* thickness of borders around main panels. DOES NOT AFFECT OTHER BORDERS */
    --border-hover-transition: 0.2s ease; /* transition for borders when hovered */

    /* animation/transition options */
    --animations: on; /* off: disable animations/transitions, on: enable animations/transitions */
    --list-item-transition: 0.2s ease; /* transition for list items */
    --dms-icon-svg-transition: 0.4s ease; /* transition for the dms icon */

    /* top bar options */
    --top-bar-height: var(--gap); /* height of the top bar (discord default is 36px, old discord style is 24px, var(--gap) recommended if button position is set to titlebar) */
    --top-bar-button-position: titlebar; /* off: default position, hide: hide buttons completely, serverlist: move inbox button to server list, titlebar: move inbox button to channel titlebar (will hide title) */
    --top-bar-title-position: off; /* off: default centered position, hide: hide title completely, left: left align title (like old discord) */
    --subtle-top-bar-title: off; /* off: default, on: hide the icon and use subtle text color (like old discord) */

    /* window controls */
    --custom-window-controls: off; /* off: default window controls, on: custom window controls */
    --window-control-size: 14px; /* size of custom window controls */

    /* dms button options */
    --custom-dms-icon: off; /* off: use default discord icon, hide: remove icon entirely, custom: use custom icon */
    --dms-icon-svg-url: url(''); /* icon svg url. MUST BE A SVG. */
    --dms-icon-svg-size: 90%; /* size of the svg (css mask-size property) */
    --dms-icon-color-before: var(--icon-subtle); /* normal icon color */
    --dms-icon-color-after: var(--white); /* icon color when button is hovered/selected */
    --custom-dms-background: off; /* off to disable, image to use a background image (must set url variable below), color to use a custom color/gradient */
    --dms-background-image-url: url(''); /* url of the background image */
    --dms-background-image-size: cover; /* size of the background image (css background-size property) */
    --dms-background-color: linear-gradient(70deg, var(--blue-2), var(--purple-2), var(--red-2)); /* fixed color/gradient (css background property) */

    /* background image options */
    --background-image: off; /* off: no background image, on: enable background image (must set url variable below) */
    --background-image-url: url(''); /* url of the background image */

    /* transparency/blur options */
    /* NOTE: TO USE TRANSPARENCY/BLUR, YOU MUST HAVE TRANSPARENT BG COLORS. FOR EXAMPLE: --bg-4: hsla(220, 15%, 10%, 0.7); */
    --transparency-tweaks: off; /* off: no changes, on: remove some elements for better transparency */
    --remove-bg-layer: off; /* off: no changes, on: remove the base --bg-3 layer for use with window transparency (WILL OVERRIDE BACKGROUND IMAGE) */
    --panel-blur: off; /* off: no changes, on: blur the background of panels */
    --blur-amount: 12px; /* amount of blur */
    --bg-floating: var(--bg-3); /* set this to a more opaque color if floating panels look too transparent. only applies if panel blur is on  */

    /* other options */
    --small-user-panel: on; /* off: default user panel, on: smaller user panel like in old discord */

    /* unrounding options */
    --unrounding: on; /* off: default, on: remove rounded corners from panels */

    /* styling options */
    --custom-spotify-bar: on; /* off: default, on: custom text-like spotify progress bar */
    --ascii-titles: on; /* off: default, on: use ascii font for titles at the start of a channel */
    --ascii-loader: system24; /* off: default, system24: use system24 ascii loader, cats: use cats loader */

    /* panel labels */
    --panel-labels: on; /* off: default, on: add labels to panels */
    --label-color: var(--text-muted); /* color of labels */
    --label-font-weight: 500; /* font weight of labels */
}

/* color options */
:root {
    --colors: on; /* off: discord default colors, on: midnight custom colors */

    /* text colors */
    --text-0: var(--bg-4); /* text on colored elements */
    --text-1: oklch(95% 0 0); /* other normally white text */
    --text-2: oklch(85% 0 0); /* headings and important text */
    --text-3: oklch(75% 0 0); /* normal text */
    --text-4: oklch(60% 0 0); /* icon buttons and channels */
    --text-5: oklch(40% 0 0); /* muted channels/chats and timestamps */

    /* background and dark colors */
    --bg-1: oklch(31% 0 0); /* dark buttons when clicked */
    --bg-2: oklch(27% 0 0); /* dark buttons */
    --bg-3: oklch(23% 0 0); /* spacing, secondary elements */
    --bg-4: oklch(19% 0 0); /* main background color */
    --hover: oklch(54% 0 0 / 0.1); /* channels and buttons when hovered */
    --active: oklch(54% 0 0 / 0.2); /* channels and buttons when clicked or selected */
    --active-2: oklch(54% 0 0 / 0.3); /* extra state for transparent buttons */
    --message-hover: var(--hover); /* messages when hovered */

    /* accent colors */
    --accent-1: var(--purple-1); /* links and other accent text */
    --accent-2: var(--purple-2); /* small accent elements */
    --accent-3: var(--purple-3); /* accent buttons */
    --accent-4: var(--purple-4); /* accent buttons when hovered */
    --accent-5: var(--purple-5); /* accent buttons when clicked */
    --accent-new: var(--red-2); /* stuff that's normally red like mute/deafen buttons */
    --mention: linear-gradient(to right, color-mix(in hsl, var(--accent-2), transparent 90%) 40%, transparent); /* background of messages that mention you */
    --mention-hover: linear-gradient(to right, color-mix(in hsl, var(--accent-2), transparent 95%) 40%, transparent); /* background of messages that mention you when hovered */
    --reply: linear-gradient(to right, color-mix(in hsl, var(--text-3), transparent 90%) 40%, transparent); /* background of messages that reply to you */
    --reply-hover: linear-gradient(to right, color-mix(in hsl, var(--text-3), transparent 95%) 40%, transparent); /* background of messages that reply to you when hovered */

    /* status indicator colors */
    --online: var(--green-2); /* change to #40a258 for default */
    --dnd: var(--red-2); /* change to #d83a41 for default */
    --idle: var(--yellow-2); /* change to #cc954c for default */
    --streaming: var(--purple-2); /* change to ##9147ff for default */
    --offline: var(--text-4); /* change to #82838b for default offline color */

    /* border colors */
    --border-light: var(--hover); /* general light border color */
    --border: var(--active); /* general normal border color */
    --border-hover: var(--accent-2); /* border color of panels when hovered */
    --button-border: hsl(220, 0%, 100%, 0.1); /* neutral border color of buttons */

    /* base colors */
    --green-1: oklch(75% 0.12 170);
    --green-2: oklch(70% 0.12 170);
    --green-3: oklch(65% 0.12 170);
    --green-4: oklch(60% 0.12 170);
    --green-5: oklch(55% 0.12 160);

    --blue-1: oklch(75% 0.11 215);
    --blue-2: oklch(70% 0.11 215);
    --blue-3: oklch(65% 0.11 215);
    --blue-4: oklch(60% 0.11 215);
    --blue-5: oklch(55% 0.11 215);

    --yellow-1: oklch(80% 0.12 90);
    --yellow-2: oklch(75% 0.12 90);
    --yellow-3: oklch(70% 0.12 90);
    --yellow-4: oklch(65% 0.12 90);
    --yellow-5: oklch(60% 0.12 90);
}

/* QS_VARS_START */
/* QS_VARS_END */
	`.trim())
    }
}
