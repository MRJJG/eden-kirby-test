# Eden with fixes for Kirby's Return to Dream Land Deluxe on Intel graphics

This is Eden 8aeb5cdd3d with the changes in `kirby-test.patch`, built with the PGO profile from Eden.

**Problem:** on Vulkan with Intel's Windows driver, the edges of the characters are broken up
with pixels of the wrong color.

**Cause:** the game's color grading shader uses one 3D color table for the background and another
for the characters. When both kinds of pixel are processed together, sampling a 3D texture with an
automatic detail level gives some character pixels the wrong position. In a RenderDoc capture of
the title screen, 5,932 pixels were wrong.

**Fix:** with that driver, 3D textures are sampled at their base detail level. In the same capture
this leaves 0 wrong pixels. Other drivers are not affected.

**Limit:** a 3D texture that has several detail levels will always use the sharpest one.

## Square blocks and missing outlines at reduced resolution

**Problem:** at 0.5x, glow effects showed white square blocks and parts of a character's outline
disappeared. Both effects read the depth buffer.

**Cause:** with Intel's Windows driver, depth cleared with a clear command can read back wrong in
places that are never drawn over afterwards.

**Fix:** with that driver, depth is cleared by drawing over every pixel. In-game, this removed both
glitches with no noticeable slowdown. Other drivers are not affected.

**Also:** Eden checks whether a draw reads the depth buffer it is drawing to. It reused an old
answer when only the textures changed; it now checks each draw. This was not the cause here.

## Broken pictures in Luigi's Mansion 3 at 0.5x resolution

**Problem:** on Vulkan at 0.5x, the title screen showed pieces of the scene in wrong places and black
areas. At 1x it looked right.

**Cause:** when Eden made the 0.5x copy of a depth image with a draw, it never told the driver that the
new image had no valid contents yet. The game's dynamic resolution makes new depth images all the time.

**Fix (confirmed in the game):** new scaled images are set up before they are drawn to. This fix alone
is enough, so `Start Eden.bat` no longer turns on the earlier experimental scaling fixes.

## Stretched ghost heads in Luigi's Mansion 3 (small spikes left, new fix being tested)

**Problem:** the heads of some ghosts turn into huge colored triangles.

**Cause:** a geometry shader makes thin fur strips from the edges of an animated model. With Intel's
Windows driver, those strips can use vertices left over from an earlier draw with a geometry shader. A
small test program without Eden shows the same spikes. Barriers do not prevent it.

**Fix:** with that driver, such a draw is first done with an empty drawing area, which shows nothing,
until at least 8192 hidden vertices are drawn. Anything left over then belongs to the same draw. This
removed the constant spikes and the large shapes in the game, but small spikes were left near the ghost's
hand and fur. The test program shows the same with the game's smaller fur pieces: hidden draws are not
enough when other such draws come before them in the same command buffer. Each of these draws now also
starts its own submission, without waiting for the graphics chip. In the test program neither part is
enough alone, and both together left no spikes. In the game
some small spikes are still left, so there is a second cause, which `Record spikes.bat` looks for.
Draws with fewer than 64 vertices, and draws that also write to memory, are not changed.

**Also fixed:** when Eden's upload buffer wrapped around while its start was still in use, a later upload
could overwrite data the graphics chip was still reading. It is not known if this caused a visible error.

| Launcher | What it changes |
| --- | --- |
| `Start Eden.bat` | nothing, for normal play |
| `Test P - hair alone.bat` | also gives each of those draws its own submission on an idle graphics chip |
| `Test L - wait before hair.bat` | also stops Eden before each of those draws, slow |
| `Record spikes.bat` | checks whether each of those draws had the right data, and writes `geometry_check.txt` |
| `Record geometry.bat` | records what the game gives to those draws and what the graphics chip receives |

`Record spikes.bat` also writes to `%APPDATA%\eden\log`. It does not fix anything.

Close Eden completely before you start another launcher.

`Record geometry.bat` writes `geometry_17408.bin` and `geometry_shaders_17408.bin` to
`%APPDATA%\eden\log`, usually 100 MB at most. They contain game data, so do not share them publicly.
They can be deleted afterwards.
