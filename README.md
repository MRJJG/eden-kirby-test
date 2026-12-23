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

## Stretched ghost heads in Luigi's Mansion 3 (being investigated)

**Problem:** the heads of some ghosts turn into huge colored triangles.

**Known so far:** a geometry shader makes thin fur strips from the edges of an animated model. Waiting for
the graphics chip before those draws (Test L) removes the problem. A barrier, or sending the draws on their
own without waiting, does not. The cause is not known yet. All launchers include the fixes above.

**Also fixed:** when Eden's upload buffer wrapped around while its start was still in use, a later upload
could overwrite data the graphics chip was still reading. It is not known if this caused a visible error.

| Launcher | What it changes |
| --- | --- |
| `Start Eden.bat` | nothing, for normal play |
| `Test L - wait before hair.bat` | only waits before those draws |
| `Test M - pause before hair.bat` | pauses Eden 8 ms before those draws, without waiting for the graphics chip, slow |
| `Test N - wait for driver only.bat` | sends earlier work and waits until the driver has accepted it, not until it is done |
| `Record geometry.bat` | records what the game gives to those draws and what the graphics chip receives |

Close Eden completely before you start another launcher.

`Record geometry.bat` writes `geometry_17408.bin` and `geometry_shaders_17408.bin` to
`%APPDATA%\eden\log`, usually 100 MB at most. They contain game data, so do not share them publicly.
They can be deleted afterwards.
