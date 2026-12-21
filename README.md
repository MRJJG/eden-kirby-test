# Eden Kirby diagnostic build 3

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
