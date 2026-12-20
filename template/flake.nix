{
  description = "Python development environment with uv";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;

      forAllSystems = f: lib.genAttrs lib.systems.flakeExposed (system: f nixpkgs.legacyPackages.${system});

      latestStablePython =
        pkgs:
        let
          isStableRelease =
            name:
            let
              version = builtins.tryEval pkgs.${name}.version;
            in
            version.success && builtins.match "[0-9]+\\.[0-9]+\\.[0-9]+" version.value != null;

          candidates = builtins.filter (
            name: builtins.match "python3[0-9]+" name != null && isStableRelease name
          ) (builtins.attrNames pkgs);

          newest = lib.last (lib.sort (a: b: lib.versionOlder pkgs.${a}.version pkgs.${b}.version) candidates);
        in
        pkgs.${newest};
    in
    {
      devShells = forAllSystems (
        pkgs:
        let
          python = latestStablePython pkgs;
        in
        {
          default = pkgs.mkShell {
            packages = [
              python
              pkgs.uv
            ];

            env = {
              UV_PYTHON_PREFERENCE = "only-system";
              UV_PYTHON_DOWNLOADS = "never";
            }
            // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
              LD_LIBRARY_PATH = lib.makeLibraryPath [
                pkgs.stdenv.cc.cc.lib
                pkgs.zlib
              ];
            };
          };
        }
      );
    };
}
