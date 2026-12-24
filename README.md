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

## Stretched ghost heads in Luigi's Mansion 3 (new fix being tested)

**Problem:** the heads of some ghosts turn into huge colored triangles.

**Cause:** a geometry shader makes thin fur strips from the edges of an animated model. With Intel's
Windows driver, those strips can use vertices left over from an earlier draw with a geometry shader. A
small test program without Eden shows the same spikes. Barriers do not prevent it.

**Fix:** with that driver, such a draw is first done with an empty drawing area, which shows nothing,
until at least 8192 hidden vertices are drawn. Anything left over then belongs to the same draw. This
removed the constant spikes and the large shapes in the game, but small spikes were left near the ghost's
hand and fur. `Record spikes.bat` showed that the graphics chip had the right data for those draws while
spikes were visible. Waiting for the graphics chip before each of these draws removed the spikes in an
earlier test, so Eden now does that. This costs some speed. Spikes were still seen once with it, so this is
not a complete fix yet. Cheaper waits left more spikes and were removed from the launchers.
The first version did not wait before draws with fewer than 64 vertices or draws that also write to memory,
and quick spikes were still seen. No spikes were seen in one run that waited before those too, so
`Start Eden.bat` now does that.

**Also fixed:** when Eden's upload buffer wrapped around while its start was still in use, a later upload
could overwrite data the graphics chip was still reading. It is not known if this caused a visible error.

## Timer that keeps a processor thread busy (being tested)

**Problem:** on Intel processors with the UMWAIT instruction, Eden's timer thread used about 95% of one
processor thread all the time, because it waits with that instruction and Windows cannot use the thread
for anything else.

**Change:** the timer now sleeps between its events, as Eden already does on processors without the
instruction. Events can be up to about a millisecond late. In one run the timer thread went from about 95%
to about 3% of a processor thread, and the game felt a bit faster. The speed was not measured exactly.

**Also:** Eden's threads now have names in this kind of build, so tools can show which one is busy.

| Launcher | What it changes |
| --- | --- |
| `Start Eden.bat` | nothing, for normal play |
| `Record timing.bat` | like `Start Eden.bat`, and writes where the time of each frame goes to `frame_times.txt`, now with each step of preparing a draw and which code holds the cache locks |
| `Faster - may show spikes.bat` | the earlier behavior: does not wait before the tiny draws |
| `Record spikes.bat` | checks whether each of those draws had the right data, and writes `geometry_check.txt` |

Both recording launchers write to `%APPDATA%\eden\log`. They do not fix anything.

Close Eden completely before you start another launcher.

`Record spikes.bat` can also write a `geometry_*.bin` file, which contains game data, so do not share it publicly.
The files can be deleted afterwards.
