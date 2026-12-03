{ pkgs, inputs, ... }:
{
    fonts.packages = with pkgs; [
	nerd-fonts.jetbrains-mono
    ];

    environment.systemPackages = with pkgs; [
	kitty
	librewolf
	pavucontrol
	vesktop
	fastfetch
	awww
	quickshell
	grim
	slurp
	wl-clipboard
	mpv
	inputs.drift.packages.${pkgs.system}.default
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

    #services.greetd = {
    #	enable = true;
    #	settings = {
    #	    initial_session = {
    #		command = "${pkgs.hyprland}/bin/start-hyprland -- -c /etc/greetd/hyprland.lua";
    #		user = "chevre";
    #	    };	    
    #	};
    #};
}
