# Eden Kirby test build 7

Use Vulkan and unchanged settings. Extract the ZIP into a new writable folder. Run 0, then O, then P in the same scene, closing Eden fully after each. Take a screenshot of the characters each time. Logs are saved in test-logs beside eden.exe.

| Test | Attempt | What to check |
|---|---|---|
| O | Copy the main depth buffer with vkCmdCopyImage instead of the shader fallback used when the driver has no D24S8 blits | Log shows bypass_shader=true for 1120x630 |
| P | O together with the D32S8 fallback from K | Same, with K depth image lines |

In pass 6, L only changed the 640x640 D16 copy. The main 1120x630 D24S8 copy still used the shader fallback, so its result was not a test of that copy.

## Pass 6

Use Vulkan. Extract the complete build into a new writable folder. Run K, L, M and N separately, closing Eden and waiting for the console after each. Compare the same open background and a wall. Stop if the scene breaks. Use 0 to return to the normal renderer. Each test has separate cache files. First runs may stutter.

| Test | Attempt | What to check |
|---|---|---|
| K | Request Eden's 32-bit floating-point depth and stencil fallback for compatible 24-bit depth images | Check for D32S8=true. May use more GPU memory. |
| L | Use direct Vulkan image copies for matching single-sample depth regions | Look for L exact copy. Preserves stencil where present. |
| M | Request no contraction for arithmetic that uses the SPIR-V floating-point decoration helper | Check edges and lighting. May cost performance. |
| N | Use explicit LOD zero for eligible ordinary 2D implicit samples without bias or LOD clamp | Check for changes in corruption and distant texture shimmer. |

K–N are renderer-wide experiments for this session. No draw calls are intentionally removed. The timestamped text files in test-logs include sampled image view slots and one generated fragment shader dump as hexadecimal SPIR-V words if the target is compiled. The slots represent the combined view list, not necessarily Vulkan binding numbers. Review logs for paths and shader data before sharing. Keep logs private.

## Pass 5

Use Vulkan. Keep the same graphics settings. Start with H. Compare the same scene with the normal game, then fully close Eden and wait for the console to exit before the next test. Each test saves a timestamped log beside eden.exe in test-logs. Review personal paths before sharing.

| Launcher | Mask | Target fragment shader e7aae3b7ae457eb9 |
|---|---|---|
| H | 16384 | Reject draw requests using this fragment shader. Record which objects or effects disappear. |
| I | 32768 | For invalid type 15 at texture index zero, test rectangle coordinates instead of normalized 2D coordinates. |
| J | 65536 | Switch between min/max and native floating-point clamp emission for this shader. |

These are brief diagnostic tests. H may hide part or all of the scene. Close Eden if visibility is impaired. I and J leave the draws enabled. Separate cache names keep the three experiments independent. The first launch may stutter.

Search logs for target=true, skip=true, use_rect, use_min_max and fingerprint. Draw request counts are sampled before configuration and do not prove a visible result. A matching fingerprint suggests the emitted SPIR-V did not change. A different fingerprint alone does not establish a fix. The index-zero warning is a lead, not proof of the cause.

## Pass 4 trace mode

Run G twice with Vulkan and disk shader caching enabled. Fully exit Eden between runs and wait for the console to close. Use the same scene and settings both times. G saves separate timestamped logs in test-logs beside eden.exe. Review for personal paths before sharing.

G (mask 8192) uses kirby4.bin and kirby4_driver.bin in the title shader cache directory. The first run populates those separate files. Later runs can reuse them. Normal cache files are untouched by this mode. No changes to rendering are intended. Tracing and first-time compilation may slow the game.

Search for [KirbyTest]. Translation source live means runtime translation and disk means a serialized guest shader environment. Driver cache bytes indicate input, not a guaranteed driver cache hit. Stages 0 through 6 are vertex A, vertex B, tessellation control, tessellation evaluation, geometry, fragment and compute. A merged vertex or generated geometry stage may lack a one-to-one match. Invalid TIC reads are sampled and do not establish a failure. Module ready means Vulkan accepted a shader module. Vulkan ready records successful pipeline creation. A successful pipeline can still render incorrectly.

## Previous experiments

Use Vulkan and unchanged settings. Extract the entire ZIP to a writable directory. Close Eden before each run. Start with 0 and compare D, E and F separately in the same scene. Exit Eden fully and let the launcher finish. Each of these launchers and C saves a fresh matching log beside eden.exe under test-logs. If verification fails, the console stays open. Review logs for personal paths before sharing.

| Launcher | Mask | Change |
|---|---|---|
| 0 | 0 | Baseline |
| D | 1024 | Request disabled driver optimization for graphics pipelines. May slow rendering. |
| E | 2048 | Request nearest sampling for linear depth and depth/stencil views |
| F | 4096 | Request nearest sampling for linear color views. Expect pixelation. |
| C | 512 | Optional repeat of the depth-only copy test |

E and F use Eden's nearest sampler variant, including nearest mip selection and disabled anisotropy. Check for "nearest sampler requested" to verify a matching sampler. Invalid type 15 descriptor reads log stage and index up to 16 times per thread. Cached shaders can skip these reads. A diagnostic change does not establish the root cause.

Launchers 1–6, 9, A and B retain their old behavior without log archiving. Launcher 9 combines only 1–6. B and C intentionally skip rendering work and may break visuals.

Unofficial GPL-3.0-or-later test patch for Eden 8aeb5cdd3d. See the build workflow for source and build steps. No games, keys or firmware included.
