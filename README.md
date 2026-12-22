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

**What tests showed:** earlier fixes for scaling and copying depth buffers did not help. The picture
is right with full size depth buffers (Test C), but that also makes Eden draw the whole scene at full
size, so it is slower and does not show which part is broken.

**Result so far:** the three fixes below were all active in a test with `Start Eden.bat`, and the
picture was still broken. The cause is not known yet.

- **Copy barriers:** when the game changes its rendering size, Eden copies the picture between images.
  The GPU was not told to finish those copies, or texture uploads, before pixel shaders read them.
- **Shader flags:** some draws overwrote the flags that tell a shader which textures are scaled.
- **Scale factor:** shaders got the scale factor only when it changed. It is now sent for each draw.

| Launcher | Copy barriers | Shader flags | Scale factor | Earlier depth fixes | Full size depth |
| --- | --- | --- | --- | --- | --- |
| `Start Eden.bat` | yes | yes | yes | yes | no |
| `Test A - copy barrier fix only.bat` | yes | no | no | no | no |
| `Test B - shader flags fix only.bat` | no | yes | no | no | no |
| `Test C - full size depth.bat` | no | no | no | no | yes |
| `Test D - scale factor fix only.bat` | no | no | yes | no | no |

With a scaled resolution, this version records two frames about every 300 frames in
`%APPDATA%\eden\log\scale_trace_<number>.txt`. It lists the images the game draws to and reads, their
sizes and addresses. The game can stutter for a moment while it records. Close Eden completely before
you start another launcher.

### Recording pictures

`Record pictures.bat` uses the same fixes as `Start Eden.bat`. From frame 900 on, it also saves the
images that the recorded frames draw and read, to find the step where the picture breaks. The game
freezes for a moment each time. The file is `%APPDATA%\eden\log\scale_pictures_1021.bin`. It can be
several hundred MB and can be deleted afterwards.
