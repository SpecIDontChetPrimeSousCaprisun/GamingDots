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
