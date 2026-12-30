{ inputs, lib, pkgs, ... }:

{
  imports =
    [
      inputs.disko.nixosModules.disko
      ./hardware-configuration.nix
      ./disko.nix
    ];

  networking = {
    useDHCP = lib.mkForce true;
    networkmanager.enable = true;
    hostName = "nixos";
    nat = {
      enable = true;
      enableIPv6 = true;
    };
    firewall = {
      enable = true;
      allowedTCPPorts = [ 8000 ];
    };
  };

  users = {
    defaultUserShell = pkgs.zsh;
    users.root = {
      extraGroups = [ "networkmanager" ];
      initialPassword = "odroid";
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGfF2ouJnCnpjYLfQ73S+C1/vG3AgQmlbMhuCRm2YlBu thing-hanlim@wisdom-root-m4"
      ];
    };
  };

  environment.systemPackages = with pkgs; [ mmc-utils nvme-cli smartmontools ];

  # This repo is public, so the initial root password is too.
  services.openssh.settings = {
    PermitRootLogin = "prohibit-password";
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
  };

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "server";
  };

  system.stateVersion = "25.11";
}
