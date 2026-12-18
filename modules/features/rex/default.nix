# Rex - terminal workspace for people and agents
# https://www.superlogical.com/rex/docs/installation
# https://www.superlogical.com/rex/docs/customize/config
#
# Installed from the rex-app Homebrew cask (stable channel). The app updates
# itself; the cask also links the rex CLI from inside the bundle to
# /opt/homebrew/bin/rex and generates its bash, zsh and fish completions.
# Removing the cask zaps ~/.config/rex (the link below) and the preferences;
# the repository keeps both.
#
# This module also tracks everything that configures it:
#
#   What                    Where Rex reads it                  Tracked as
#   init.lua and its Lua    ~/.config/rex/                      ./config/, linked
#   Settings window         macOS preferences, com.superlogical.rex   ./preferences.json, written on switch
#   Claude Code skill       ~/.config/claude/skills/rex         agents/skills/rex, linked
#   Claude Code hook        ~/.config/claude/settings.json      claude-code/settings.json
#
# WHY TWO MECHANISMS
#
# - ./config is an out-of-store link (ADR-009). Rex never writes init.lua, and
#   the link makes an edit live: `rex config check` validates it, `rex config
#   reload` applies it, no switch. Rex does not watch the file.
# - The Settings window cannot be linked. macOS replaces a preferences file
#   when it writes one, so a link into the repository becomes a plain file at
#   the first change (tested 2026-11-16). Instead, a switch writes the values
#   of ./preferences.json, and `rex-settings-capture` copies the live values
#   back into that file (capture.nu). Change a setting in the app, run the
#   capture, review the diff, commit.
#
# NOT TRACKED, ON PURPOSE
#
# - State in the preferences: window frames, the servers this Mac connects to
#   (RexSync.servers), the last session, what was seen, update timestamps.
#   capture.nu lists them.
# - ~/.local/state/rex (sessions, scrollback, logs), ~/Library/Caches and
#   ~/Library/Application Support/rex (the server socket, the bundled server).
# - The terminfo entry and the SSH include of `rex terminfo setup`: not set up
#   on this Mac. Rex terminals use xterm-256color without it.
# - ~/.codex/hooks.json, written by `rex skill setup` for Codex: these dotfiles
#   do not manage ~/.codex.
{config, ...}: let
  inherit (config.dotfiles.user) dotfilesPath;
  moduleDir = "${dotfilesPath}/modules/features/rex";
in {
  flake.modules.darwin.rex = {
    homebrew.casks = ["rex-app"];

    system.defaults.CustomUserPreferences."com.superlogical.rex" =
      builtins.fromJSON (builtins.readFile ./preferences.json);
  };

  flake.modules.homeManager.rex = {
    config,
    lib,
    pkgs,
    ...
  }: let
    link = config.lib.file.mkOutOfStoreSymlink;
  in {
    xdg.configFile = {
      "rex".source = link "${moduleDir}/config";

      # `rex skill setup` wrote this skill as a plain folder; the same file is
      # tracked for every agent in agents/skills/rex (~/.agents/skills/rex).
      "claude/skills/rex".source = link "${dotfilesPath}/modules/features/agents/skills/rex";
    };

    home.packages = [
      # The formats plugin reads .plist files; nixpkgs builds it for the same
      # Nushell version, and --plugins loads it for this run only.
      (pkgs.writeShellApplication {
        name = "rex-settings-capture";
        text = ''
          exec ${lib.getExe pkgs.nushell} --no-config-file \
            --plugins ${lib.escapeShellArg "[${lib.getExe pkgs.nushellPlugins.formats}]"} \
            ${./capture.nu} ${lib.escapeShellArg "${moduleDir}/preferences.json"}
        '';
      })
    ];
  };
}
