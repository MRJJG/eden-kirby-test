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

**Problem:** on Vulkan at 0.5x, the title screen shows pieces of other images and black areas. At 1x
it looks right.

**Suspected cause:** when Eden copies between images whose pixels have different sizes, it uses the
full size of the images even if they were shrunk. The copy then goes past their edges. It is not
confirmed yet that the game does this.

| Launcher | Corrected copy size | Depth buffers kept at full size |
| --- | --- | --- |
| `Start Eden.bat` | yes | no |
| `Test A - old copy size.bat` | no | no |
| `Test B - full size depth.bat` | yes | yes |

With a scaled resolution, this version also writes lines with `[scale]` to Eden's log. They list
the images that were scaled or copied. Close Eden completely before you start another launcher.
