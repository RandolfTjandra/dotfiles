#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd -P)
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
bin_dir="$HOME/.local/bin"

link_component() {
  src=$1
  dest=$2
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    echo "Cannot install coordinator: $dest already exists." >&2
    return 1
  fi
  ln -s "$src" "$dest"
  echo "Linked $src -> $dest"
}

mkdir -p "$config_dir/agents" "$config_dir/plugins" "$bin_dir"
link_component "$root/opencode/agents/coordinator.md" "$config_dir/agents/coordinator.md"
link_component "$root/opencode/plugins/project-coordinator" "$config_dir/plugins/project-coordinator"
link_component "$root/bin/opencode-coordinator" "$bin_dir/opencode-coordinator"
