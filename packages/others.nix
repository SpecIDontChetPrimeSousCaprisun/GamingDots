{ pkgs, ... }:
{
    security.polkit.enable = true;

    environment.systemPackages = with pkgs; [
	efibootmgr
	gparted
	krita
	lxqt.lxqt-policykit
    ];
}
