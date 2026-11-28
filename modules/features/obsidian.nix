# Obsidian - Knowledge base and note-taking app, and its command line interface
# https://obsidian.md/help/cli
#
# The app comes from nixpkgs, pinned by flake.lock: `nix flake update` moves
# it, and Home Manager's programs.obsidian sets updateDisabled so the app does
# not update its installer behind the pin. Home Manager copies the bundle to
# ~/Applications/Home Manager Apps/.
#
# The CLI is a client of the running app. programs.obsidian turns it on (`cli`
# in ~/Library/Application Support/obsidian/obsidian.json, the "Command line
# interface" toggle) and registers the vaults there. It merges into that file
# with jq, so the keys Obsidian adds survive and the declared ones win.
#
# WHAT IS NOT HERE, ON PURPOSE
#
# - A vault's .obsidian/ settings. Each vault tracks them in its own
#   repository, and Obsidian rewrites them: a link into the store would break
#   at the first change (ADR-009). So no vault sets `settings`.
# - Obsidian's "Register" button: skip it. It links /usr/local/bin/obsidian
#   through an admin prompt, outside this configuration.
_: {
  flake.modules.homeManager.obsidian = {pkgs, ...}: let
    # dontFixup keeps the bundle as Obsidian signed it. The fixup phase strips
    # the binaries and re-signs them ad hoc: the Developer ID, the notarization
    # and the hardened runtime are gone, and macOS ties Keychain items and
    # privacy grants (the vault in ~/Documents) to an identity that changes
    # with every build. Without it, `codesign --verify --deep --strict` passes
    # and spctl reports "Notarized Developer ID", as for the cask.
    obsidian = pkgs.obsidian.overrideAttrs {dontFixup = true;};
  in {
    programs.obsidian = {
      enable = true;

      # nixpkgs names the app launcher bin/obsidian and the CLI
      # bin/obsidian-cli. Obsidian's docs and the obsidian-skills plugin call
      # the CLI `obsidian`, so this package carries the bundle and names the
      # CLI `obsidian`; the app opens from ~/Applications or Spotlight.
      package = pkgs.runCommand "obsidian-${obsidian.version}" {inherit (obsidian) version meta;} ''
        mkdir -p $out/Applications $out/bin
        ln -s ${obsidian}/Applications/Obsidian.app $out/Applications/Obsidian.app
        ln -s ${obsidian}/bin/obsidian-cli $out/bin/obsidian
      '';

      cli.enable = true;

      # The vaults the CLI can reach: Obsidian knows only the ones registered
      # here (or opened by hand), and the CLI answers "Vault not found" until
      # one is open. Paths are relative to the home directory. A vault's name
      # is its folder's name, so both repository vaults are called "docs".
      vaults = {
        family.target = "Documents/family";
        headless.target = "Developer/work/project/headless/docs";
        infrastructure.target = "Developer/work/cloud/infrastructure/docs";
      };
    };
  };
}
