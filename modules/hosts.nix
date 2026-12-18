# Concrete host and user definitions.
# Sets the dotfiles.* options declared in options.nix.
_: {
  dotfiles = {
    user = {
      username = "suddenlygiovanni";
      fullName = "Giovanni Ravalico";
      homeDirectory = "/Users/suddenlygiovanni";
      dotfilesPath = "/Users/suddenlygiovanni/Developer/dotfiles";
    };

    hosts = {
      personal = {
        hostname = "suddenlyGiovannis-MacBook-Personal";
        hostRole = "personal";
        dock.persistent-apps = [
          "/Applications/Safari.app"
        ];
        homebrew.casks = [
          "pearcleaner" # Utility to uninstall apps and remove leftover files from old/uninstalled apps
          "transmission" # Open-source BitTorrent client
          "ungoogled-chromium" # Google Chromium, sans integration with Google
        ];
      };

      work = {
        hostname = "suddenlyGiovannis-MacBook-Work";
        hostRole = "work";
        homebrew.casks = [
          # Vaultwarden desktop app: Touch ID unlock for bwbio (features/bitwarden). Not greedy: the
          # app is held at 2026.10.4, because bwbio 1.4.4 gets no answer from Desktop 2026.11.x
          # (jeanregisser/bitwarden-cli-bio#12). Not greedy only stops brew: the app's own updater
          # is held off by the launchd agent in features/bitwarden (BITWARDEN_NO_UPDATER). Make it
          # greedy again, and drop that agent, once bwbio supports 2026.11.
          {
            name = "bitwarden";
            greedy = false;
          }
          "claude" # Anthropic's official Claude AI desktop app
          "figma@beta" # Collaborative team software
          "jetbrains-toolbox" # Installs and updates WebStorm and Android Studio in ~/Applications. The cask, not nixpkgs: Toolbox replaces itself when it updates
          "microsoft-teams" # Microsoft Teams
          "segger-jlink" # J-Link USB drivers for embedded dev (ESP32 serial)
          "zoom" # Video conferencing client
          {
            name = "google-chrome";
            args = {require_sha = false;};
          } # Web browser (no checksum published)
        ];
      };
    };
  };
}
