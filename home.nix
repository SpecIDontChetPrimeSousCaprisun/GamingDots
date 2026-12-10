{ inputs, pkgs, config, ... }:
{
    home.username = "chevre";
    home.homeDirectory = "/home/chevre";
    home.stateVersion = "26.05";

    xdg.configFile."hypr".source = ./modules/hypr;
    xdg.configFile."fastfetch".source = ./modules/fastfetch;
    xdg.configFile."tmux".source = ./modules/tmux;
    xdg.configFile."nvim".source = ./modules/nvim;

    home.file.".zshrc".source = ./modules/zshrc;
    home.file.".zprofile".source = ./modules/zprofile;

    xdg.configFile."kitty/kitty.conf".source = ./modules/kitty/kitty.conf;

    programs.librewolf = {
	enable = true;
	settings = {
	    "webgl.disabled" = false;
	    "privacy.resistFingerprinting" = false;
	    "privacy.fingerprintingProtection" = true;
	    "privacy.fingerprintingProtection.overrides" = "+AllTargets,-CSSPrefersColorScheme";
	    "privacy.sanitize.sanitizeOnShutdown" = false;
	};
	policies = {
	    ExtensionSettings = {
		"{3c078156-979c-498b-8990-85f7987dd929}" = {
		    installation_mode = "force_installed";
		    install_url = "https://addons.mozilla.org/firefox/downloads/latest/sidebery/latest.xpi";
		};
		"addon@darkreader.org" = {
		    install_url = "https://addons.mozilla.org/firefox/downloads/latest/darkreader/latest.xpi";
		    installation_mode = "force_installed";
		};
	    };
	};
	profiles.default = {
	    userChrome = builtins.readFile ./modules/librewolf/userChrome.css;
	    userContent = builtins.readFile ./modules/librewolf/userContent.css;
	};
    };

    programs.vesktop = {
	enable = true;
    };
}
