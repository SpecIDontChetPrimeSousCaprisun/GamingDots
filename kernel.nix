{ pkgs, ... }:
{
    boot.kernelPackages = pkgs.linuxPackages_zen;
    boot.kernel.sysctl."vm.max_map_count" = 2147483642;
    boot.kernelParams = [ "pcie_aspm=off" ];
}
