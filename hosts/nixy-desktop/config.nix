{ ... }:
{
  imports = [
    ../../profiles/system/common.nix
    ../../profiles/system/base.nix
    ../../profiles/system/client.nix
    ../../profiles/system/desktop.nix
    ./hardware.nix
    ./users.nix
  ];

  # Preserve the existing default when Plasma and Niri are both enabled.
  services.displayManager.defaultSession = "plasma";
}
