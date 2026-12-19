# NixOS VM in UTM on the Mac (Apple Silicon). Everything hypervisor-specific
# lives here and in hardware/vm-utm.nix, so moving to another hypervisor means
# replacing these two files.
#
# UTM settings: Virtualize, Linux, "Use Apple Virtualization", 4+ CPU cores,
# 8 GB+ memory, 64 GB+ disk, network "Shared". See README, "NixOS VM".
{ user, ... }:

{
  imports = [ ./hardware/vm-utm.nix ];

  networking.useDHCP = true;
  networking.firewall.enable = true;

  # UTM hands out a new address now and then. Announcing the VM over mDNS makes
  # it reachable from the Mac as vm-utm.local whatever its address is.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
    publish = {
      enable = true;
      addresses = true;
    };
  };

  # To run x86_64 Linux binaries, enable Rosetta in UTM first (VM settings >
  # Virtualization), then uncomment. Enabled without the share, boot waits on it.
  # virtualisation.rosetta.enable = true;

  home-manager.users.${user} = {
    my.shell = "zsh";
    my.agentSandbox = true;
  };

  system.stateVersion = "26.05";
}
