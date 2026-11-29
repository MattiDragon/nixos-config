{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        (prismlauncher.override {
          # Manually apply https://github.com/NixOS/nixpkgs/pull/509002
          glfw3-minecraft =
            let
              patched-glfw = pkgs.fetchFromGitHub {
                owner = "Moraxyc";
                repo = "nixpkgs";
                rev = "ce6e84faa4fdeb74c3f356260297fde1ad1a4637"; # "lwjgl-glfw";
                sha256 = "sha256-GMyVQXkCWErYKzGO7QBsVTkma3r3ZT/cJxY42/1wFX8=";
              };
            in
            pkgs.callPackage "${patched-glfw}/pkgs/by-name/gl/glfw3-minecraft/package.nix" {
              glfw3 = pkgs.callPackage "${patched-glfw}/pkgs/by-name/gl/glfw3/package.nix" { };
            };
          additionalLibs = [
            libxt
            libxtst
            libxkbcommon
            libxinerama
          ];
        })
        waywall # MC wrapper for speedrunning

        # Minecraft Dev
        temurin-bin-25
        vineflower
        fabricmc-cli
      ];

      xdg.mimeApps.defaultApplications = {
        "application/x-modrinth-modpack+zip" = "org.prismlauncher.PrismLauncher.desktop";
      };
    };
}
