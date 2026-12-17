# ChatGPT desktop themes

- Light uses Alucard Classic with Gruvbox syntax highlighting.
- Dark uses Dracula with Dracula syntax highlighting.

Run these from the dotfiles root with Python 3.11 or newer.

```sh
# Save both themes after changing them in ChatGPT.
python3.12 codex/themes/sync-themes.py export

# Restore both saved themes. setup.sh also runs this step.
python3.12 codex/themes/sync-themes.py apply
```

Export any local changes you want to keep before running setup again.
The script updates the two desktop theme tables and code theme IDs in
`~/.codex/config.toml`. Light, dark, or system mode stays local.
Restart the app if it still shows the old colors.

Each text file also works with Settings → Appearance → Import.
