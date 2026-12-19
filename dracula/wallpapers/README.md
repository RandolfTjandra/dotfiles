# Dracula / Alucard wallpaper

`dracula-alucard.heic` follows the system appearance: Alucard in light mode,
Dracula in dark mode. Add it in System Settings > Wallpaper and choose
Automatic if there's a menu. `setup.sh` doesn't link or set it.

`alucard.svg` and `dracula.svg` are the source drawings. To rebuild, render them
to the two PNGs (3840x2160, cropped to 3456x2160 from the center), then run
[wallpapper](https://github.com/mczachurski/wallpapper) in this folder:

```sh
wallpapper -i wallpaper.json -o dracula-alucard.heic
```

`other-versions/` has the alternatives, numbered in the order they were made.
The main files are version 5.

## Credits

The drawings are based on `Art/4k/Dracula.png` from
[aynp/dracula-wallpapers](https://github.com/aynp/dracula-wallpapers), with
character designs inspired by Ayami Kojima's Castlevania art.
`other-versions/v1.heic`, `v2.heic` and `v1-dracula-original.png` contain the
original picture, cropped to 16:10. Everything here is shared under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
