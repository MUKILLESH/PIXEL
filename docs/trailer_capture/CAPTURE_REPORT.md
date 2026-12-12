# ASHVALE: THE THIRTEENTH BELL — Cinematic Intro Capture Report

## 1. Summary
- **Asset Purpose:** Source screenshots (`15 × 1920×1080` PNG) and silent animated clips (`11 × 1920×1080` H.264 MP4 @ `30 FPS`, totaling `60.0s` of raw runtime footage) captured directly from Godot 4.7.2 for assembling a **60–75s spoiler-free opening introduction**.
- **Scaling Pipeline:** Native `640×360` Godot viewport scaled `3×` via strict **nearest-neighbor** filtering (`Image.INTERPOLATE_NEAREST` for screenshots, `ffmpeg -vf scale=1920:1080:flags=neighbor` for video). Zero bilinear blur, smoothing, or upscaling artifacts.
- **Zero Gameplay / Save Impact:** Captured via isolated temporary script [capture_cinematic_intro.gd](file:///d:/MUKI PROJECT/VIT_After_Hours/tests/capture_cinematic_intro.gd) with `$env:APPDATA` redirected to scratch storage so real user saves (`ashvale_save.json`, `ashvale_audio_settings.json`) and completed game code remained untouched.

---

## 2. Cinematic Capture Mode Protections
During rendering inside Godot, the temporary capture script disabled:
- All `$HUD` elements (title plate, clock/chapter display, footer objectives, `[M] MENU`, `[I] SATCHEL`, interaction hints, region banners, transition fades)
- Player follow `Camera2D` (replaced per scene by an independent `CinematicCaptureCamera` with cubic smoothstep pans)
- Interactive `$Indicator` labels on NPCs and objects (`set_dialogue_open(true)` + per-frame indicator hiding)
- All audio buses (`AudioServer.set_bus_mute(b, true)`) and exported `-an` video-only MP4s so gameplay soundtrack does not collide with custom trailer music

---

## 3. Deliverable Inventory

| Shot ID | Subject | Region | Screenshot (`1920×1080`) | Clip (`1920×1080 H.264 @ 30fps`) | Duration |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `CAPTURE_01` | Bellhaven Establishing | Bellhaven | `01_bellhaven_establishing.png` | `01_bellhaven_establishing.mp4` | `6.00s` (180f) |
| `CAPTURE_02` | The Village Bell | Bellhaven Belfry | `02_village_bell.png` | `02_village_bell.mp4` | `7.00s` (210f) |
| `CAPTURE_03` | Aren, Protagonist | Bellhaven Square | `03_aren_protagonist.png` | `03_aren_protagonist.mp4` | `5.00s` (150f) |
| `CAPTURE_04` | Elena's Clues | Bellhaven Cottage | `04_elenas_clues.png` | `04_elenas_clues.mp4` | `4.00s` (120f) |
| `CAPTURE_05a` | Master Caelen | Bellhaven Square | `05a_master_caelen.png` | — | Still |
| `CAPTURE_05b` | Mira the Blacksmith | Bellhaven Hearth | `05b_mira_blacksmith.png` | — | Still |
| `CAPTURE_05c` | Sister Elara | Bellhaven Basin | `05c_sister_elara.png` | — | Still |
| `CAPTURE_06` | Briarwood Forest | Briarwood | `06_briarwood_forest.png` | `06_briarwood_forest.mp4` | `6.00s` (180f) |
| `CAPTURE_07` | Lyra at Campsite | Briarwood Edge | `07_lyra_campsite.png` | `07_lyra_campsite.mp4` | `5.00s` (150f) |
| `CAPTURE_08` | The Old Bridge (Broken) | Briarwood Stream | `08_old_bridge_broken.png` | `08_old_bridge_broken.mp4` | `5.00s` (150f) |
| `CAPTURE_09` | Mirror Grove (Unsolved) | Briarwood Grove | `09_mirror_grove_unsolved.png` | — | Still |
| `CAPTURE_10` | Floodmill & Watermill | Floodmill Wetlands | `10_floodmill_village.png` | `10_floodmill_village.mp4` | `5.00s` (150f) |
| `CAPTURE_11` | Ironwatch Keep | Ironwatch Courtyard | `11_ironwatch_fortress.png` | `11_ironwatch_fortress.mp4` | `5.00s` (150f) |
| `CAPTURE_12` | Dawnspire Mountain | Dawnspire Chasm | `12_dawnspire_mountain.png` | `12_dawnspire_mountain.mp4` | `5.00s` (150f) |
| `CAPTURE_13` | The Thirteenth Toll | Bellhaven Belfry | `13_the_thirteenth_toll.png` | `13_the_thirteenth_toll.mp4` | `7.00s` (210f) |

- **Overview Visual Index:** `contact_sheet.png` (`2016×2198`)
- **Machine-Readable Metadata:** `shot_manifest.json`
- **ZIP Package:** `ashvale_intro_capture_pack.zip`

---

## 4. Typography & Audio Guidance for Final Edit
- **No Text Burned Into Footage:** All clips and screenshots are clean source canvases for compositing in your NLE.
- **Recommended Fonts (SIL Open Font License 1.1 — download cleanly from Google Fonts; not bundled):**
  - **Main Title (`ASHVALE: THE THIRTEENTH BELL`):** **Cinzel** (SemiBold / Bold, all-caps, tracked +120).
  - **Character & Region Names:** **Cinzel** or **Cormorant SC** (small uppercase, tracked +150).
  - **Narrative Captions:** **Cormorant Garamond**, **EB Garamond**, or **Spectral** (Regular / Italic).
- **Color Palette:** Warm Ivory (`#F2EBDC`), Antique Gold (`#E6B85C`), Muted Parchment (`#B8AD96`), Dark Title Card Backdrop (`#09080E`).
- **Title Hook Integration:** `13_the_thirteenth_toll.mp4` darkens naturally into pure `#000000` over the final ~1.5 seconds so the editor can dissolve directly into a gold Cinzel title card.
- **Soundtrack & SFX:** All MP4 clips contain no baked audio (`-an`), leaving full headroom for custom fantasy music. Optional clean isolated SFX `.ogg` assets already exist under `assets/audio/sfx/` (e.g., `sfx_bell_toll.ogg`, `sfx_distant_thunder.ogg`, `sfx_mountain_wind.ogg`) if you want to layer natural bell tolls beneath `CAPTURE_02` and `CAPTURE_13`.

---

## 5. Known Visual Limitations
1. **Static Terrain Wayfinding Text:** Subtle `8px` labels drawn directly inside regional ground layers (`VILLAGE SQUARE`, `WHISPERING FORK`, `OLD BRIDGE`, `MIRROR GROVE`, `OLD WATERMILL`) are baked into world geometry (`*_ground.gd`) and preserved untouched to avoid modifying production art files.
2. **Overhead World Quest Diamonds:** NPCs draw a subtle gold diamond cue (`◇`) directly in `npc.gd._draw()`; proximity `[E]` interaction labels are completely suppressed.
3. **13th Toll Impact:** `CAPTURE_02` and `CAPTURE_13` reproduce the story's atmospheric darkening via `CanvasModulate` transitions paired with subtle damped bell-strike camera vibration while preserving the Belfry's original static pixel silhouette.

---

## 6. Verification Checklist
- [x] **All 15 screenshots verified `1920×1080` PNG** (strict `3×` nearest-neighbor).
- [x] **All 11 MP4 clips verified via `ffprobe`:** `1920×1080`, `h264`, `30/1` fps, `yuv420p`, exact target durations (`4.00s–7.00s`).
- [x] **Contact sheet visually inspected** for framing, clarity, and absence of HUD / UI / debug text / missing textures.
- [x] **Zero Spoilers Confirmed:** Pre-repair Briarwood bridge, unsolved Mirror Grove, pre-sluice Floodmill (no Warden twist), Last Warden hidden/out-of-frame in Ironwatch, Dawnspire summit sanctuary inactive, Great Bell Sanctum and ending omitted.
- [x] **Real user saves & gameplay untouched** (`APPDATA` isolated cleanly).
