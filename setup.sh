#!/bin/sh

# Sourcing this from zsh runs it as zsh, where an unmatched glob is a fatal
# error, so it would stop halfway through linking.
if [ -n "${ZSH_VERSION:-}" ]; then
  echo "Run ./setup.sh instead of sourcing it or running it with zsh." >&2
  return 1 2>/dev/null || exit 1
fi

# Set DOTFILES variable if not already set
if [ -z "$DOTFILES" ]; then
  echo "Setting DOTFILES to current directory: $(pwd)"
  export DOTFILES="$(pwd)"
fi
dotslocation="${DOTFILES}"

# Ensure ~/.config exists
if [ ! -d "$HOME/.config" ]; then
  echo "Creating $HOME/.config directory"
  mkdir -p "$HOME/.config"
fi

echo "Linking config directories..."

for dir in cmux fzf ghostty lsd kitty neofetch nvim sketchybar skhd tmux yabai zsh karabiner; do
  src="${dotslocation}/${dir}"
  dest="$HOME/.config/${dir}"
  # ln -sfn would nest the link inside an existing real directory.
  if [ -d "$dest" ] && [ ! -L "$dest" ]; then
    echo "Warning: $dest is a real directory, skipping."
    continue
  fi
  if [ -e "$src" ]; then
    ln -sfn "$src" "$dest"
    echo "Linked $src -> $dest"
  else
    echo "Warning: $src does not exist, skipping."
  fi
done

# Keep these ~/.config dirs as real directories and link only the individual
# files owned by this repository, so app-written state stays local.
for dir in herdr rex; do
  per_file_src="${dotslocation}/${dir}"
  per_file_dest="$HOME/.config/${dir}"
  if [ -L "$per_file_dest" ]; then
    echo "Warning: $per_file_dest is a symlink, skipping."
    continue
  elif [ -e "$per_file_dest" ] && [ ! -d "$per_file_dest" ]; then
    echo "Warning: $per_file_dest exists and is not a directory, skipping."
    continue
  elif [ ! -d "$per_file_src" ]; then
    echo "Warning: $per_file_src does not exist, skipping."
    continue
  fi

  if [ ! -d "$per_file_dest" ]; then
    echo "Creating $per_file_dest directory"
    mkdir -p "$per_file_dest"
  fi

  for per_file in "$per_file_src"/* "$per_file_src"/.[!.]* "$per_file_src"/..?*; do
    [ -f "$per_file" ] || continue
    dest="${per_file_dest}/${per_file##*/}"
    if [ -d "$dest" ] && [ ! -L "$dest" ]; then
      echo "Warning: $dest is a real directory, skipping."
      continue
    fi
    ln -sfn "$per_file" "$dest"
    echo "Linked $per_file -> $dest"
  done
done

# Ghostty cursor effects: the herdr-aware signal helper the Claude Code and zsh
# hooks call (see ghostty/cursor-fx/README.md). cursor-fx itself is installed
# separately from https://github.com/Avarce/ghostty-cursor-fx (its install.sh).
fx_src="${dotslocation}/ghostty/cursor-fx/cursor-fx-signal"
fx_dest="$HOME/.local/bin/cursor-fx-signal"
if [ -f "$fx_src" ]; then
  mkdir -p "$HOME/.local/bin"
  if [ -d "$fx_dest" ] && [ ! -L "$fx_dest" ]; then
    echo "Warning: $fx_dest is a real directory, skipping."
  else
    ln -sfn "$fx_src" "$fx_dest"
    echo "Linked $fx_src -> $fx_dest"
  fi
fi

echo "Linking home files..."

for file in .bashrc .fzf.bash .fzf.zsh .gitconfig .gitmessage .p10k.zsh .screenrc .zprofile .zshrc; do
  src="${dotslocation}/home/${file}"
  dest="$HOME/${file}"
  if [ -e "$src" ]; then
    ln -sfn "$src" "$dest"
    echo "Linked $src -> $dest"
  else
    echo "Warning: $src does not exist, skipping."
  fi
done

# tmux reads ~/.tmux.conf (or ~/.config/tmux/tmux.conf, without the leading dot),
# so the tracked tmux/.tmux.conf is not found through ~/.config/tmux alone.
tmux_conf_src="${dotslocation}/tmux/.tmux.conf"
tmux_conf_dest="$HOME/.tmux.conf"
if [ -e "$tmux_conf_src" ]; then
  ln -sfn "$tmux_conf_src" "$tmux_conf_dest"
  echo "Linked $tmux_conf_src -> $tmux_conf_dest"
else
  echo "Warning: $tmux_conf_src does not exist, skipping."
fi

hammerspoon_src="${dotslocation}/hammerspoon"
hammerspoon_dest="$HOME/.hammerspoon"
if [ -d "$hammerspoon_src" ]; then
  ln -sfn "$hammerspoon_src" "$hammerspoon_dest"
  echo "Linked $hammerspoon_src -> $hammerspoon_dest"
else
  echo "Warning: $hammerspoon_src does not exist, skipping."
fi

codex_root_dest="$HOME/.codex"
if [ ! -d "$codex_root_dest" ]; then
  echo "Creating $codex_root_dest directory"
  mkdir -p "$codex_root_dest"
fi

# ~/.codex/config.toml is deliberately NOT tracked or linked. Codex owns it and
# writes machine state into it (project trust entries, absolute paths,
# marketplace timestamps, MCP credentials). Instead we link a profile that
# Codex layers on top of it via `codex -p dots`.
codex_profile_src="${dotslocation}/codex/dots.config.toml"
codex_profile_dest="${codex_root_dest}/dots.config.toml"
if [ -e "$codex_profile_src" ]; then
  ln -sfn "$codex_profile_src" "$codex_profile_dest"
  echo "Linked $codex_profile_src -> $codex_profile_dest"
else
  echo "Warning: $codex_profile_src does not exist, skipping."
fi

# Restore only desktop appearance themes. The CLI profile is separate.
if command -v python3.12 >/dev/null 2>&1; then
  theme_python=python3.12
elif command -v python3.11 >/dev/null 2>&1; then
  theme_python=python3.11
else
  theme_python=python3
fi
if "$theme_python" -c 'import tomllib' 2>/dev/null; then
  "$theme_python" "$dotslocation/codex/themes/sync-themes.py" apply ||
    echo "Warning: could not restore ChatGPT themes." >&2
else
  echo "Warning: ChatGPT theme sync needs Python 3.11 or newer. Skipping." >&2
fi

# Codex discovers global guidance from ~/.codex/AGENTS.md.
codex_agents_src="${dotslocation}/codex/AGENTS.md"
codex_agents_dest="${codex_root_dest}/AGENTS.md"
if [ -e "$codex_agents_src" ]; then
  ln -sfn "$codex_agents_src" "$codex_agents_dest"
  echo "Linked $codex_agents_src -> $codex_agents_dest"
else
  echo "Warning: $codex_agents_src does not exist, skipping."
fi

# Command rules are Codex-specific and must live under ~/.codex/rules/.
codex_rules_src="${dotslocation}/codex/rules/default.rules"
codex_rules_root_dest="${codex_root_dest}/rules"
codex_rules_dest="${codex_rules_root_dest}/default.rules"
mkdir -p "$codex_rules_root_dest"
if [ -e "$codex_rules_src" ]; then
  ln -sfn "$codex_rules_src" "$codex_rules_dest"
  echo "Linked $codex_rules_src -> $codex_rules_dest"
else
  echo "Warning: $codex_rules_src does not exist, skipping."
fi

# ~/.codex/skills is a real directory, not a symlink to this repo. Codex vendors
# its own built-ins into .system/ there; those stay local and out of git. Only
# the skills this repo owns are linked in, one at a time.
codex_skills_dest="${codex_root_dest}/skills"
if [ -L "$codex_skills_dest" ]; then
  echo "Removing legacy symlink $codex_skills_dest"
  rm "$codex_skills_dest"
fi
mkdir -p "$codex_skills_dest"

codex_skills_src="${dotslocation}/codex/skills"
if [ -d "$codex_skills_src" ]; then
  for skill_dir in "$codex_skills_src"/*/; do
    [ -d "$skill_dir" ] || continue
    # Skip incomplete directories; a skill is defined by its SKILL.md.
    [ -f "${skill_dir}SKILL.md" ] || continue
    skill_name="$(basename "$skill_dir")"
    dest="${codex_skills_dest}/${skill_name}"
    # ln -sfn links inside a real directory rather than replacing it.
    if [ -d "$dest" ] && [ ! -L "$dest" ]; then
      echo "Warning: $dest is a real directory (locally installed?), skipping."
      continue
    fi
    ln -sfn "${skill_dir%/}" "$dest"
    echo "Linked ${skill_dir%/} -> $dest"
  done
else
  echo "Warning: $codex_skills_src does not exist, skipping."
fi

# ~/.agents is a real directory, not a symlink to this repo. Tools that write
# there (skills CLI, plugins CLI) keep their state local; we link in only the
# individual components this repo owns.
agents_root_dest="$HOME/.agents"
if [ -L "$agents_root_dest" ]; then
  echo "Removing legacy symlink $agents_root_dest"
  rm "$agents_root_dest"
fi
if [ ! -d "$agents_root_dest" ]; then
  echo "Creating $agents_root_dest directory"
  mkdir -p "$agents_root_dest"
fi

agents_lock_src="${dotslocation}/agents/.skill-lock.json"
agents_lock_dest="${agents_root_dest}/.skill-lock.json"
if [ -e "$agents_lock_src" ]; then
  ln -sfn "$agents_lock_src" "$agents_lock_dest"
  echo "Linked $agents_lock_src -> $agents_lock_dest"
else
  echo "Warning: $agents_lock_src does not exist, skipping."
fi

agents_skills_dest="${agents_root_dest}/skills"
mkdir -p "$agents_skills_dest"
agents_skills_src="${dotslocation}/agents/skills"
if [ -d "$agents_skills_src" ]; then
  for skill_dir in "$agents_skills_src"/*/; do
    [ -d "$skill_dir" ] || continue
    skill_name="$(basename "$skill_dir")"
    dest="${agents_skills_dest}/${skill_name}"
    # ln -sfn links *inside* a real directory rather than replacing it, so an
    # existing non-symlink here would silently nest. Warn instead of deleting.
    if [ -d "$dest" ] && [ ! -L "$dest" ]; then
      echo "Warning: $dest is a real directory (locally installed?), skipping."
      continue
    fi
    ln -sfn "${skill_dir%/}" "$dest"
    echo "Linked ${skill_dir%/} -> $dest"
  done
else
  echo "Warning: $agents_skills_src does not exist, skipping."
fi

claude_root_dest="$HOME/.claude"
if [ ! -d "$claude_root_dest" ]; then
  echo "Creating $claude_root_dest directory"
  mkdir -p "$claude_root_dest"
fi

claude_settings_src="${dotslocation}/claude/settings.json"
claude_settings_dest="${claude_root_dest}/settings.json"
if [ -e "$claude_settings_src" ]; then
  ln -sfn "$claude_settings_src" "$claude_settings_dest"
  echo "Linked $claude_settings_src -> $claude_settings_dest"
else
  echo "Warning: $claude_settings_src does not exist, skipping."
fi

claude_statusline_src="${dotslocation}/claude/statusline.sh"
claude_statusline_dest="${claude_root_dest}/statusline.sh"
if [ -e "$claude_statusline_src" ]; then
  ln -sfn "$claude_statusline_src" "$claude_statusline_dest"
  echo "Linked $claude_statusline_src -> $claude_statusline_dest"
else
  echo "Warning: $claude_statusline_src does not exist, skipping."
fi

# Helper scripts the hooks call (e.g. worktree-tab). Linked per file so
# anything else placed in ~/.claude/bin stays local.
claude_bin_dest="${claude_root_dest}/bin"
mkdir -p "$claude_bin_dest"
claude_bin_src="${dotslocation}/claude/bin"
if [ -d "$claude_bin_src" ]; then
  for bin_file in "$claude_bin_src"/*; do
    [ -f "$bin_file" ] || continue
    dest="${claude_bin_dest}/${bin_file##*/}"
    if [ -d "$dest" ] && [ ! -L "$dest" ]; then
      echo "Warning: $dest is a real directory, skipping."
      continue
    fi
    ln -sfn "$bin_file" "$dest"
    echo "Linked $bin_file -> $dest"
  done
else
  echo "Warning: $claude_bin_src does not exist, skipping."
fi

claude_hooks_src="${dotslocation}/claude/hooks"
claude_hooks_dest="${claude_root_dest}/hooks"
if [ -d "$claude_hooks_src" ]; then
  ln -sfn "$claude_hooks_src" "$claude_hooks_dest"
  echo "Linked $claude_hooks_src -> $claude_hooks_dest"
else
  echo "Warning: $claude_hooks_src does not exist, skipping."
fi

claude_themes_src="${dotslocation}/claude/themes"
claude_themes_dest="${claude_root_dest}/themes"
if [ -d "$claude_themes_src" ]; then
  ln -sfn "$claude_themes_src" "$claude_themes_dest"
  echo "Linked $claude_themes_src -> $claude_themes_dest"
else
  echo "Warning: $claude_themes_src does not exist, skipping."
fi

# Linked per-agent rather than as a whole directory: Claude Code writes into
# ~/.claude/agents itself (the /agents command), so symlinking the directory
# would land locally-created agents in this repo.
claude_agents_dest="${claude_root_dest}/agents"
mkdir -p "$claude_agents_dest"
claude_agents_src="${dotslocation}/claude/agents"
if [ -d "$claude_agents_src" ]; then
  for agent_file in "$claude_agents_src"/*.md; do
    [ -e "$agent_file" ] || continue
    agent_name="$(basename "$agent_file")"
    dest="${claude_agents_dest}/${agent_name}"
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
      echo "Warning: $dest is a real file (locally created?), skipping."
      continue
    fi
    ln -sfn "$agent_file" "$dest"
    echo "Linked $agent_file -> $dest"
  done
else
  echo "Warning: $claude_agents_src does not exist, skipping."
fi

claude_skills_dest="${claude_root_dest}/skills"
mkdir -p "$claude_skills_dest"

# Agent-agnostic skills first, then Claude-specific ones. Both link into the
# same destination, so a name present in both means claude/skills wins.
for claude_skills_src in "${dotslocation}/agents/skills" "${dotslocation}/claude/skills"; do
  if [ ! -d "$claude_skills_src" ]; then
    echo "Warning: $claude_skills_src does not exist, skipping."
    continue
  fi
  for skill_dir in "$claude_skills_src"/*/; do
    [ -d "$skill_dir" ] || continue
    skill_name="$(basename "$skill_dir")"
    dest="${claude_skills_dest}/${skill_name}"
    # See note above: ln -sfn would nest inside an existing real directory.
    if [ -d "$dest" ] && [ ! -L "$dest" ]; then
      echo "Warning: $dest is a real directory (locally installed?), skipping."
      continue
    fi
    ln -sfn "${skill_dir%/}" "$dest"
    echo "Linked ${skill_dir%/} -> $dest"
  done
done

echo "Linking binaries..."

mkdir -p "$HOME/.local/bin"

for bin in diff-so-fancy; do
  src="${dotslocation}/bin/${bin}"
  dest="$HOME/.local/bin/${bin}"
  if [ -e "$src" ]; then
    ln -sfn "$src" "$dest"
    echo "Linked $src -> $dest"
  else
    echo "Warning: $src does not exist, skipping."
  fi
done

# Install the OpenCode agent and server plugin globally as individual links.
sh "$dotslocation/opencode/install-coordinator.sh" ||
  echo "Warning: could not fully install the OpenCode coordinator." >&2

# StableBar widget scripts. ~/.config/stablebar may be a link into iCloud, so
# they go in ~/.local/bin instead: widgets/NAME.sh becomes stablebar-NAME.
for widget in "${dotslocation}/stablebar/widgets"/*.sh; do
  [ -f "$widget" ] || continue
  widget_name="$(basename "$widget" .sh)"
  dest="$HOME/.local/bin/stablebar-${widget_name}"
  if [ -d "$dest" ] && [ ! -L "$dest" ]; then
    echo "Warning: $dest is a real directory, skipping."
    continue
  fi
  ln -sfn "$widget" "$dest"
  echo "Linked $widget -> $dest"
done

# Link git hooks if they exist
if [ -e "${dotslocation}/git/hooks" ]; then
  ln -sfn "${dotslocation}/git/hooks" "$HOME/.git-hooks"
  echo "Linked ${dotslocation}/git/hooks -> $HOME/.git-hooks"
else
  echo "Warning: ${dotslocation}/git/hooks does not exist, skipping."
fi

# Symlink the entire gitconfig directory for environment-specific git configs
if [ -d "${dotslocation}/gitconfig" ]; then
  ln -sfn "${dotslocation}/gitconfig" "$HOME/.config/gitconfig"
  echo "Symlinked ${dotslocation}/gitconfig -> $HOME/.config/gitconfig"
else
  echo "Warning: ${dotslocation}/gitconfig does not exist, skipping."
fi

echo "Dotfiles setup complete."
