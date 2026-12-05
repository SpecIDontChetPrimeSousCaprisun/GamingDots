{ pkgs, inputs, ... }: 
{
    nixpkgs.overlays = [ inputs.millennium.overlays.default ];

    programs.steam.enable = true;
    programs.steam.gamescopeSession.enable = true;
    programs.steam.package = pkgs.millennium-steam;
    programs.gamemode.enable = true;
    hardware.amdgpu.overdrive.enable = true;
    services.flatpak.enable = true;

    environment.systemPackages = with pkgs; [
	mangohud
	prismlauncher
    ];
}
