# NixOS settings shared by every NixOS machine: the login, shell, SSH and Nix
# itself. The user environment (tools, dotfiles, git) comes from home.nix
# through Home Manager, exactly as on the Mac.
{ pkgs, user, ... }:

{
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" user ];
  };

  # Weekly cleanup of old generations, so the VM disk does not fill up.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  programs.zsh.enable = true;
  # Lets zsh find completions for packages installed by Home Manager.
  environment.pathsToLink = [ "/share/zsh" ];

  users.users.${user} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" ];
    shell = pkgs.zsh;
    # Public key of the Mac (~/.ssh/id_ed25519.pub). Public keys are not secret.
    openssh.authorizedKeys.keyFiles = [ ./ssh.pub ];
  };

  # The login has no password; it is reached over SSH with the key above.
  security.sudo.wheelNeedsPassword = false;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Docker runs natively here, without Docker Desktop.
  virtualisation.docker.enable = true;

  environment.systemPackages = [ pkgs.git ];

  # GitHub's published host key, so the first clone does not ask to trust it.
  programs.ssh.knownHosts."github.com".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";

  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_US.UTF-8";
}
