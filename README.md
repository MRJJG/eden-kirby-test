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

**What the recorded pictures show:** in the broken frames, most of the scene is already missing from
the first pass that draws it, although its depth buffer was just cleared. The missing parts are blocks
of about 8x4 pixels or larger areas.

**Likely cause:** when Eden makes the 0.5x copy of an image with a draw, it never told the driver that
the new image had no valid contents yet. The driver's hidden depth data could then start as garbage and
reject parts of the scene. The game's dynamic resolution makes new depth buffers all the time. Images
at 1x were set up correctly.

**Fix (not confirmed in the game yet):** new scaled images are set up before they are drawn to.

| Launcher | New fix | Earlier experimental scaling fixes |
| --- | --- | --- |
| `Start Eden.bat` | yes | yes |
| `Test E - new depth fix only.bat` | yes | no |

Close Eden completely before you start another launcher.

### Recording pictures

`Record pictures.bat` uses the same fixes as `Start Eden.bat`. It also records two frames about every
300 frames: what they draw, and from frame 900 on also their images. The game freezes for a moment each
time. The files are `scale_trace_2045.txt` and `scale_pictures_2045.bin` in `%APPDATA%\eden\log`. They
can take several hundred MB and can be deleted afterwards.
