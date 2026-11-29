{
  flake.modules.nixos.core =
    { pkgs, ... }:
    {
      services.openssh = {
        enable = true;
        settings.PasswordAuthentication = false;
      };
    };

  flake.modules.nixos.user-matti =
    { pkgs, ... }:
    {
      users.users.matti.openssh = {
        authorizedKeys.keys = [
          (builtins.readFile ./_keys/yubikey_primary.pub)
          (builtins.readFile ./_keys/yubikey_secondary.pub)
        ];
      };
    };

  flake.modules.homeManager.user-matti =
    { pkgs, config, ... }:
    let
      sshKeyLocation = "${config.xdg.configHome}/ssh_keys";
    in
    {
      systemd.user.tmpfiles.rules = [
        "C+ ${sshKeyLocation}/yubikey_primary - - - - ${./_keys/yubikey_primary}"
        "C+ ${sshKeyLocation}/yubikey_secondary - - - - ${./_keys/yubikey_secondary}"
        "z ${sshKeyLocation}/yubikey_primary 0600 matti users"
        "z ${sshKeyLocation}/yubikey_secondary 0600 matti users"
      ];

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        settings =
          let
            IdentityFile = [
              "${sshKeyLocation}/yubikey_primary"
              "${sshKeyLocation}/yubikey_secondary"
            ];
          in
          {
            "mattidragon.dev" = {
              HostName = "mattidragon.dev";
              User = "matti";
              inherit IdentityFile;
              IdentityAgent = "none";
            };
            "github.com" = {
              HostName = "github.com";
              User = "matti";
              inherit IdentityFile;
              IdentityAgent = "none";
            };
            "server.yrttimaa" = {
              HostName = "server.yrttimaa";
              User = "truenas_admin";
            };
          };
      };
    };
}
