# Eden with fixes for Kirby's Return to Dream Land Deluxe on Intel graphics

This is Eden 8aeb5cdd3d with the changes in `kirby-test.patch`.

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

## Broken pictures in Luigi's Mansion 3 at 0.5x resolution (being tested)

**Problem:** on Vulkan at 0.5x, the title screen shows pieces of the scene in wrong places and black
areas. At 1x, or with a mod that turns off the game's dynamic resolution, it looks right.

**What tests showed:** the picture is right when depth buffers are kept at full size (Test C), but the
game runs slower. So the problem is in the scaled depth buffers.

**Suspected causes:** neither is confirmed in the game yet.

- **Depth scaling:** Intel's Windows driver cannot scale depth images directly, so Eden scales them
  with a draw. That draw read the new, empty image instead of the original one.
- **Depth copies:** the game changes its rendering size all the time, and Eden copies depth between
  images of different sizes. Intel's driver may return wrong values for depth that was not drawn.

| Launcher | Depth scaling fix | Depth copy fix | Depth buffers kept at full size |
| --- | --- | --- | --- |
| `Start Eden.bat` | yes | yes | no |
| `Test A - depth scaling fix only.bat` | yes | no | no |
| `Test B - depth copy fix only.bat` | no | yes | no |
| `Test C - full size depth.bat` | no | no | yes |

With a scaled resolution, this version also writes lines with `[scale]` to Eden's log. They show
whether the game runs into these problems. Close Eden completely before you start another launcher.
