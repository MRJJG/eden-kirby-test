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

## Square blocks and missing outlines at 0.5x resolution (being tested)

**Problem:** at 0.5x, glow effects can lose square blocks and parts of a character's outline can
disappear. Both effects read the depth buffer.

**What this version changes:**

- **Barrier:** Eden checks whether a draw reads the depth buffer it is drawing to. It reused an old
  answer when only the textures changed, and skipped reads through the same view. It now checks each
  draw. This applies to all drivers, when the feedback loop barrier setting is on.
- **Drawn clear:** on Intel's Windows driver, depth is cleared by drawing over it.
- **Layout change:** on Intel's Windows driver, depth leaves and re-enters the general layout after
  each render pass.

The cause is not confirmed: it could not be reproduced outside the game. These launchers separate
the changes:

| Launcher | Barrier | Drawn clear | Layout change |
| --- | --- | --- | --- |
| `Start Eden.bat` | yes | yes | yes |
| `Test A - barrier only.bat` | yes | no | no |
| `Test B - drawn clear.bat` | yes | yes | no |
| `Test C - layout change.bat` | yes | no | yes |

Close Eden completely before you start another launcher.
