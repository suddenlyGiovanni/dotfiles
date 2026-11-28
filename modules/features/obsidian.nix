# Obsidian - Knowledge base and note-taking app, and its command line interface
#
# The cask installs the app. The app bundles its CLI at
# Contents/MacOS/obsidian-cli (installer 1.12.7+). The CLI is a client: it talks
# to the running app, which needs Settings → General → "Command line interface"
# turned on. https://obsidian.md/help/cli
#
# The app's own "Register" button runs `sudo ln -sf … /usr/local/bin/obsidian`
# through an admin prompt: a link outside this configuration that no switch
# would know about. Instead, Home Manager links the CLI into ~/.local/bin, which
# home-core.nix puts on PATH, and which the login-environment agent
# (session.nix) exports to GUI apps such as Claude.app. Skip the app's prompt.
#
# mkOutOfStoreSymlink: the target is the cask's bundle, not a store path, so the
# link follows the app across Homebrew updates.
_: {
  flake.modules.darwin.obsidian = _: {
    homebrew.casks = ["obsidian"];
  };

  flake.modules.homeManager.obsidian = {config, ...}: {
    home.file.".local/bin/obsidian".source =
      config.lib.file.mkOutOfStoreSymlink "/Applications/Obsidian.app/Contents/MacOS/obsidian-cli";
  };
}
