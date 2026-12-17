{ pkgs, ... }:
{
    environment.systemPackages = with pkgs; [
	neovim 
	git
	tmux 
	libnotify
	ripgrep
	devenv
	blender
	p7zip
	bat
    ];
}
