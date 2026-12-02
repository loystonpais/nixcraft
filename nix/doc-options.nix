{localFlake, ...}: {
  perSystem = {
    pkgs,
    lib,
    flakeConfig,
    ...
  }: let
    optionDocs = {
      nixcraft = let
        evaluated = lib.evalModules {
          modules = [
            flakeConfig.nixcraft.module
          ];

          specialArgs = {
            clientDirPrefix = "/(root)/.local/share/nixcraft/client/instances";
            clientAuthDirPrefix = "/(root)/.local/share/nixcraft/client/auth";
            serverDirPrefix = "/(root)/.local/share/nixcraft/server/instances";
            clientExternalAssetsDirPrefix = "/(root)/.local/share/nixcraft/client/assets";
            clientSkinsDirPrefix = "/(root)/.local/share/nixcraft/client/skins";
            clientExternalAssetsLookupPaths = [
              "/(root)/.local/share/PrismLauncher/assets"
              "/(root)/.minecraft/assets"
              "/var/cache/nixcraft/asset-objects"
            ];
            name = "nixcraft";
            inherit pkgs;
            moduleType = "package";
          };
        };
      in
        pkgs.nixosOptionsDoc {
          options = builtins.removeAttrs evaluated.options ["_module"];
          warningsAreErrors = false;
          transformOptions = opt:
            opt
            // {
              declarations =
                map (
                  decl: let
                    prefix = "${toString ../.}/";
                    declStr = toString decl;
                  in
                    if lib.hasPrefix prefix declStr
                    then let
                      rel = lib.removePrefix prefix declStr;
                      file = builtins.head (lib.splitString ", " rel);
                    in {
                      name = rel;
                      url = "../${file}";
                    }
                    else decl
                )
                opt.declarations;
            };
        };
    };

    update-doc-options = pkgs.writeShellScriptBin "update-doc-options" ''
      rm -f docs/NIXCRAFT-OPTIONS.gen.md
      install -m 0644 \
        ${optionDocs.nixcraft.optionsCommonMark} \
        docs/NIXCRAFT-OPTIONS.gen.md
    '';
  in {
    nixcraft.runInRepoRoot.update-doc-options = update-doc-options;
  };
}
