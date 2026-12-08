#!/usr/bin/env bash
# install.sh — set up obsidian-daily-todo and run it every morning.
#
#   ./install.sh                              ask for the vault and the time
#   ./install.sh --vault NOTUM --time 06:00   no questions
#   ./install.sh --uninstall                  stop running it every morning
#
# Links obsidian-daily-todo into ~/.local/bin, saves the vault in
# ~/.config/obsidian-daily-todo/config, adds a LaunchAgent that runs it at login and
# every day at the time you pick, and links the daily-todo skill for Claude Code.
#
# Safe to run again: it asks with your current answers as the defaults.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P) # this tool's folder: bin/
bin_dir=$HOME/.local/bin
config=${XDG_CONFIG_HOME:-$HOME/.config}/obsidian-daily-todo/config
label=com.dev-utils.obsidian-daily-todo
plist=$HOME/Library/LaunchAgents/$label.plist
log=$HOME/Library/Logs/obsidian-daily-todo.log

say() { printf '→ %s\n' "$*"; }
warn() { printf 'install: %s\n' "$*" >&2; }
die() { warn "$*"; exit 1; }

vault='' time=''
while [ $# -gt 0 ]; do
  case $1 in
    --vault) [ $# -ge 2 ] || die "--vault needs a vault name"; vault=$2; shift 2 ;;
    --time) [ $# -ge 2 ] || die "--time needs HH:MM"; time=$2; shift 2 ;;
    --uninstall)
      launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
      rm -f "$plist"
      say "removed the LaunchAgent; obsidian-daily-todo and its config are still there"
      exit 0 ;;
    -h | --help) sed -n '4,12s/^# \{0,1\}//p' "$0"; exit 0 ;;
    *) die "unknown option $1 (see --help)" ;;
  esac
done

[ "$(uname -s)" = Darwin ] || die "the morning run uses launchd, so this is macOS only"
command -v python3 >/dev/null || die "obsidian-daily-todo needs python3"
cli=$(command -v obsidian || true)
[ -n "$cli" ] || die "can't find the obsidian command; turn on the CLI in Obsidian's settings (General → Command line interface)"

# 1. The command, linked so a `git pull` here updates it.
mkdir -p "$bin_dir"
ln -sfn "$here/bin/obsidian-daily-todo" "$bin_dir/obsidian-daily-todo"
say "linked $bin_dir/obsidian-daily-todo"

# 2. Settings: current values are the defaults.
old_vault='' old_time=06:00
if [ -f "$config" ]; then
  old_vault=$(sed -n 's/^vault=//p' "$config" | tail -1)
  old_time=$(sed -n 's/^time=//p' "$config" | tail -1)
  old_time=${old_time:-06:00}
fi
if [ -z "$vault" ] && [ -t 0 ]; then
  echo
  echo "Your vaults:"
  "$cli" vaults 2>/dev/null | sed 's/^/  /' || true
  read -r -p "Vault with your daily notes [${old_vault}]: " vault || vault=''
  read -r -p "Time to create the day's note, HH:MM [$old_time]: " time || time=''
fi
vault=${vault:-$old_vault} time=${time:-$old_time}
[ -n "$vault" ] || die "no vault given; pass --vault NAME"
[[ $time =~ ^([01]?[0-9]|2[0-3]):([0-5][0-9])$ ]] || die "time must be HH:MM, e.g. 06:00, not $time"
hour=$((10#${BASH_REMATCH[1]})) minute=$((10#${BASH_REMATCH[2]}))

mkdir -p "$(dirname "$config")"
cat >"$config" <<EOF
# obsidian-daily-todo settings. Run install.sh again to change them.
vault=$vault
time=$time
EOF
say "saved settings to $config"

# 3. The LaunchAgent: at login, and every day at $time. A Mac asleep at that
# time runs it when it wakes. PATH has to be set: launchd's is bare.
path_dirs="$(dirname "$cli"):$(dirname "$(command -v python3)"):/usr/bin:/bin"
mkdir -p "$(dirname "$plist")" "$(dirname "$log")"
cat >"$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key>
  <array><string>$bin_dir/obsidian-daily-todo</string><string>new</string></array>
  <key>EnvironmentVariables</key>
  <dict><key>PATH</key><string>$path_dirs</string></dict>
  <key>RunAtLoad</key><true/>
  <key>StartCalendarInterval</key>
  <dict><key>Hour</key><integer>$hour</integer><key>Minute</key><integer>$minute</integer></dict>
  <key>StandardOutPath</key><string>$log</string>
  <key>StandardErrorPath</key><string>$log</string>
</dict>
</plist>
EOF
plutil -lint -s "$plist" || die "wrote a broken $plist"
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$plist"
say "loaded $plist (runs at login and daily at $time, logs to $log)"

# 4. The Claude Code skill.
"$here/../skills/install.sh" daily-todo

echo "✓ obsidian-daily-todo is set up for vault $vault. Try: obsidian-daily-todo new --dry-run"
