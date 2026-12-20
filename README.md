# Eden test build for the blocky character glitch

An unofficial, modified build of the [Eden](https://git.eden-emu.dev/eden-emu/eden) emulator
(commit `8aeb5cdd3d`), used to find which part of its Vulkan renderer makes characters look blocky
on Intel UHD graphics. It is not made or supported by the Eden team. License: GPL-3.0-or-later.
The full change is in `kirby-test.patch`. No games, keys or firmware are included.

## How to test

1. Close every Eden window.
2. Start with `9 - Everything on.bat`, open the game and look at the characters.
3. If they look right, close Eden and try files 1 to 6 one at a time to see which one fixes it.
4. If they still look wrong, close Eden. The log now has the details for the next attempt.

Slightly jagged edges with file 6 or 9 are expected. If file 9 crashes, try files 1 to 6 instead.
The first start with a new file can stutter while shaders are rebuilt.

`0 - Normal.bat` has every switch off. The build uses your normal Eden settings and saves.
