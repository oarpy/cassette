{
  description = "cassette — a themeable Quickshell desktop shell";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # `nix run` starts the shell straight from the flake.
      packages = forAll (pkgs: {
        default = pkgs.writeShellApplication {
          name = "cassette";
          runtimeInputs = with pkgs; [ quickshell matugen brightnessctl networkmanager cliphist wl-clipboard curl ];
          text = ''exec qs -p ${self} "$@"'';
        };
      });

      # `nix develop` gives everything the headless test harness needs.
      devShells = forAll (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [ quickshell matugen sway grim wf-recorder ffmpeg dbus mesa python3 ];
          shellHook = ''
            export MESA_EGL_VENDOR=${pkgs.mesa}/share/glvnd/egl_vendor.d/50_mesa.json
            echo "cassette: tests/capture.sh · tests/dynamic.sh · tests/record.sh"
          '';
        };
      });
    };
}
