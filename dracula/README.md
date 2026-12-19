# Dracula / Alucard wallpaper

`dracula-alucard.heic` follows the system appearance: Alucard in light mode,
Dracula in dark mode. Add it in System Settings > Wallpaper and choose
Automatic. `setup.sh` doesn't link or set it.

`alucard.svg` is the source for the light picture. To rebuild, render it to PNG
and combine it with the dark picture using
[wallpapper](https://github.com/mczachurski/wallpapper), with `isForLight` on
one and `isForDark` on the other.

## Credits

The dark picture is `Art/4k/Dracula.png` from
[aynp/dracula-wallpapers](https://github.com/aynp/dracula-wallpapers), cropped
to 16:10. The light picture is a new drawing based on it. Both are shared under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
