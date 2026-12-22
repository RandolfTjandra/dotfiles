# StableBar audio output and themes

Launch StableBar once so it creates its config. From the dotfiles root run
`python3 stablebar/tools/install.py`. If the config syncs through iCloud,
run this once for that shared config.

The installer adds the AirPlay icon beside the Sound widget (ID `sound`)
in existing screen layouts. For a custom layout without Sound, place
`audio-output` in the bar using StableBar settings. Hover or click the icon
and choose an output. The checkmark identifies the current device.

The installer also copies missing Dracula and VI packages. Select a theme
in StableBar settings. Existing themes, widget customizations and the active
theme are preserved.
