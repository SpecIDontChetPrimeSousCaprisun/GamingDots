{ pkgs, inputs, ... }:
{
    fonts.packages = with pkgs; [
	nerd-fonts.jetbrains-mono
    ];

    environment.systemPackages = with pkgs; [
	kitty
	pavucontrol
	fastfetch
	awww
	quickshell
	grim
	slurp
	wl-clipboard
	mpv
	cava
	cmatrix
	btop
	nix-search-tv
    ];

    programs.zsh.enable = true;
    programs.hyprland = {
	enable = true;
	withUWSM = true;
	xwayland.enable = true;
    };

    xdg.portal = {
	enable = true;
	extraPortals = with pkgs; [
	    xdg-desktop-portal-gtk
	];
    };

    home-manager.users.chevre = {
	dconf = {
	    enable = true;
	    settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
	};
    };
}
