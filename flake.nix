{
  description = "Flake template: Python development shell with the latest stable CPython from nixpkgs and uv, loaded by direnv";

  outputs =
    { self }:
    {
      templates.default = {
        path = ./template;
        description = "Python devShell with the latest stable CPython and uv, loaded by direnv";
        welcomeText = ''
          # Python + uv dev shell

          Next steps:

          ```sh
          git init && git add .
          direnv allow
          uv init --bare
          uv add <package>
          ```

          Without direnv, run `nix develop` and then `uv venv` yourself.
        '';
      };

      templates.python = self.templates.default;
    };
}
