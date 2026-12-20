# Eden Kirby test build 2

Close Eden between runs. Use Vulkan and the same scene and settings. Start with 0 for a baseline. Compare the character edges against open scenery and a wall. No screenshots needed.

| Launcher | Log mask | Experiment |
|---|---|---|
| 0 | 0 | Baseline |
| A | 128 | Use the legacy barrier path in the Vulkan command buffer wrapper |
| B | 256 | Skip matching single-sample depth + stencil blits |
| C | 512 | Skip matching single-sample depth-only blits |

B and C intentionally omit rendering work. Other graphics may break or flicker. Use only for a brief comparison, then close Eden. Look for [KirbyTest] diagnostic skipped blit in the log to confirm a hit. Save the log before restarting. The six boolean fields cover only the original tests. Launcher 9 still combines only tests 1–6.

## Original build notes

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
