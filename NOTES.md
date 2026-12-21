# Narmer chapter 1 - Godot 4.3 project

Working dir: /downloads/narmer   Engine: /downloads/gt/Godot_v4.3-stable_linux.x86_64
Export templates installed at ~/.local/share/godot/export_templates/4.3.stable
Android: JDK /downloads/gt/jdk, SDK /downloads/gt/android-sdk, debug keystore /downloads/gt/debug.keystore
Editor settings with those paths: ~/.config/godot/editor_settings-4.3.tres

## Commands (run in workspace box)
Import after adding assets:
  cd /downloads/gt && ./Godot_v4.3-stable_linux.x86_64 --headless --path /downloads/narmer --import

Screenshots (writes /downloads/shots/shotN.png, edit shot list in scripts/capture.gd):
  xvfb-run -a -s "-screen 0 1280x720x24" env LIBGL_ALWAYS_SOFTWARE=1 CAPTURE=shots \
    ./Godot_v4.3-stable_linux.x86_64 --path /downloads/narmer --rendering-driver opengl3 --resolution 1280x720

Movie (CAPTURE=movie, timeline in scripts/capture.gd; then ffmpeg avi -> mp4):
  ... env CAPTURE=movie ... --write-movie /downloads/shots/gameplay.avi --fixed-fps 24

Exports:
  --headless --path /downloads/narmer --export-release "Windows Desktop" /downloads/out/Narmer_Chapter1.exe
  --headless --path /downloads/narmer --export-debug "Android" /downloads/out/Narmer_Chapter1.apk
Android needs project setting rendering/textures/vram_compression/import_etc2_astc=true or the export is
refused with an empty error message. That cost 20 minutes once; do not remove it.

## Structure
project.godot, main.tscn (Node3D + scripts/world.gd)
scripts/world.gd   builds environment, materials, level geometry, player, HUD, capture hook
scripts/player.gd  CharacterBody3D: movement, parkour (vault/mantle via raycasts), camera, animation
scripts/hud.gd     Arabic RTL HUD, health + disguise meters, touch joystick and buttons
scripts/capture.gd screenshot and movie driver, active only when CAPTURE env var is set
scripts/debug.gd   prints imported glb node tree (scene-tree script)
scripts/bones.gd   prints skeleton bone names and materials
scripts/costume.gd Egyptian dress built from meshes attached to bones (nemes, collar, tunic, kilt,
                   belt, armbands, skin forearms/shins, sandals, spear). Units are centimetres because
                   the imported rig lives in a cm space under a 0.01-scaled node. Y is up in bone space.

## Assets and their sources (all free, re-downloadable)
assets/Soldier.glb           placeholder character, Mixamo rig, clips Idle/Walk/Run
                             raw.githubusercontent.com/mrdoob/three.js/dev/examples/models/gltf/Soldier.glb
assets/textures/*.jpg        Poly Haven CC0 1k jpg, slugs: clay_block_wall, granite_tile, coast_sand_01
                             pattern: https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/<slug>/<slug>_<diff|nor_gl|rough|ao>_1k.jpg
assets/Amiri-Regular.ttf     google/fonts ofl/amiri, needed because the default font has no Arabic glyphs

## Gotchas
- Soldier.glb import: root child "Character" already carries scale 0.01 and rotation -90 X. Do not re-fit the
  model; scaling it again makes a 0.2 m character lying on the floor.
- The character faces +Z, so MODEL_YAW = PI in player.gd.
- Headless dummy renderer spams "mesh_get_surface_count" errors; harmless, ignore.

## State at end of this run
Working: courtyard, character with blended locomotion, spring-arm camera, vault and mantle, sun shadows,
materials, Arabic HUD with health and disguise meters, map screen (M key, or MAP=1 env to open at start)
with player/civilian/enemy markers over six real NPC figures, APK and exe export clean.
Next, in order (his priority): 1) replace the modern soldier with an ancient-Egyptian rigged character,
2) animation weight and no foot sliding, 3) sky, haze and laid paving, 4) throne, fallen column, palms.
Then: disguise button that swaps the outfit, street district with mudbrick houses and vendors, cinematic
with Narmer and his father. Windows exe is the primary target now; Android only needs mid-range.
Known weak spots: character is still a modern rig wearing Egyptian dress (nemes, collar, tunic, kilt, skin
limbs, sandals, spear) because no free realistic Egyptian character exists; the paid option is the CGTrader
"Ancient Egyptian Warrior Character Model Rigged and Animated" (Mixamo rig, LODs, PBR). Free alternatives
found are blocky (brojekgames pharaoh, saved at assets/pharaoh.glb) and were rejected on style.
Materials: courtyard floor is now stone_tiles paving, walls clay_block_wall, plus a warm fill light.

## 2026-12-07 late: character + anim + env passes
- tools/stride.gd measures the rig's real ground speed per clip (walk 1.58 m/s, run 4.10 m/s, 47%/23% contact).
  player.gd scales each clip by actual_speed / clip_speed, so feet match the ground. Re-run it if the model changes:
  `./Godot_v4.3-stable_linux.x86_64 --headless --path /downloads/narmer --script res://tools/stride.gd`
- SLIP=1 in the env prints the planted-foot ground speed each time the player stops (debug only).
- Costume is built in scripts/costume.gd on the Mixamo rig: flat warm skin over the placeholder mesh, striped nemes
  (procedural stripe texture), gold brow band, lappets, usekh collar cone, kilt, gold belt, spear.
- Face has small eye/brow meshes added blind (no close-up camera yet) - needs a close-up check.

## Head / face: what I learned (unfinished)
- Head-bone space: +y is up, the FACE points to -z (so costume pieces in front of the face need negative z).
- The idle clip pitches the head ~15 deg down. player.gd levels it in _process with
  Quaternion(Vector3.RIGHT, -0.22) on mixamorig_Head, with process_priority = 100 so the AnimationPlayer
  does not overwrite it. Probe: `env CAPTURE=head ... --headless` prints the head/neck axes.
- Close-up capture: `env CAPTURE=face` writes /downloads/shots/face1..4.png (front, 3/4, other side, back).
- A sphere hood does not read as cloth: it renders as a ball behind the skull. Next attempt should build the
  nemes from flat panels (brow band + two side wings + back panel) hugging the skull, or a hemisphere
  (SphereMesh.is_hemisphere) rotated so the open cut faces the face.
- The placeholder head is very low-poly and the face is nearly featureless; eyes placed by eye float in front
  of it. Measure the face surface first (raycast from the front at eye height) before placing features.
- Face is now PAINTED, per main: a procedural 256x256 face texture (brows, eye whites, irises, pupils, mouth)
  drawn in GDScript in costume.gd (_face_mat/_disc) and shown on a QuadMesh card in front of the skull.
  Sphere UVs would not put the texture where expected; a quad card is fully controllable (u left-right, v top-bottom).
  Still to fix: card edges show as a flat panel, the card sits a little high so the mouth is occluded by the
  mesh chin, and the skull shell (radius 11.2) is a touch large.

## Body rebuild (2026-12-08)
- The player's placeholder mesh is hidden with `_hide_meshes()` (hides only MeshInstance3D nodes, never the model root, or the skeleton and every bone attachment disappears with it).
- Torso, upper arms, hands and neck are primitives attached to Spine / Arm / Hand / Neck bones, same units as the rest of the costume (~1 unit = 1 cm in bone space).
- Player and NPCs now share the same stylized low-poly language: skin cylinders, linen kilts, painted-face heads.

## Disguise, street, opening scene (2026-12-08, night)
- Two wardrobes live in costume.gd. `build()` returns {"royal": [...], "common": [...]}: the royal entries are the
  holder nodes (hips, chest, each armlet holder, and a `crown` node inside the head holding the nemes and gold),
  the common entries are the plain kilt, the cloth cap and the head band. `set_disguised(wardrobe, on)` only flips
  `visible` on those holders, so nothing is rebuilt at runtime.
- `player.set_disguised()` drives it. G toggles; the HUD touch button (round ز above sprint) queues the same call.
  `hud.set_disguise_hint()` swaps the bottom hint line while he is disguised.
- Suspicion is gameplay now: `player._tick_disguise()` raises it near any npc whose kind is not "civ" (16 m falloff,
  faster while sprinting) and drops it while disguised. It writes `hud.disguise`, which the minimap reads.
  `SUSPICION=0..1` pins it for captures; `scripted` freezes it during the opening scene.
- Capture harness: `DISGUISE=1` dresses him as a commoner, `CAPTURE=street` (street1..3), `CAPTURE=hands`,
  `CAPTURE=intro` (intro1 at 1.4 s, intro2 at 15 s). intro.gd skips itself in every capture mode except intro,
  or when `INTRO=0`, otherwise it runs on load and hands control back after the third line (~11.5 s).
  It prints "INTRO END control back to player"; that is the quick handover check (`--headless` is enough).
- The street district is built by `_build_street()` from z -22 to -72, and it registers its own rects in
  `map_rects`, so `_build_map_data()` APPENDS the palace rects instead of assigning the array.
- The minimap is player-centred (`po` offset in hud._draw_minimap), so it works out in the street; marks outside
  the disc are skipped rather than clipped.
- Walkers get scripts/walker.gd (drift along z, bob, turn at the ends); every other NPC gets scripts/sway.gd
  (slow weight shift). Both move a `figure` child, never the npc root, because the root carries the facing rotation.
- Palms are rebuilt: 8 ringed trunk segments on a slight curve, 9 fronds of 3 tapered segments each with the pitch
  dropping 0.42 per segment so the tip droops, plus a date cluster. Fronds are green (`leaf`), the trunk warm grey.

## open items after 12:35 checkpoint (for the next pass)
- courtyard fallen column still reads as a log: straight uniform shaft, rounded caps,
  clay_block_wall texture triplanar gives horizontal grain. grooves are now flush dark
  lines instead of raised ridges (better, not enough). next: yaw it ~12 deg so it is not
  parallel to the camera, and/or swap to a stone texture with a smaller uv scale.
- a bright oval of paving shows under the hero at z~13-15 in shot2 (camera 4.4 m behind
  the hero at z=12). not identified yet; not the contact blob (that is 0.92 m) and not
  the sand drift at z=7.3. check the granite path end cap (world.gd:256) or the paving plane.
- hands are still flat paddles, no fingers.
- 12:39 flattened the sand drift (it was a 6 x 1.8 m sphere 0.2 m tall and blew out to a
  bright oval on the paving in shot2; flattening it removed the oval). yawed the fallen
  shaft and its collider 13 deg so it is not parallel to the camera. shot2 is clean now.
- 12:42 shot3 camera moved to (0,1.4,10.2) sprint, spring 5.0. the frame now shows the
  hero facing the terrace block and the fallen column is not readable in it. needs a
  better action camera before the 2:35 checkpoint, e.g. a vault-on-the-column shot.

## Hero body: Quaternius base + regalia (open bug)

- Body: assets/hero/Superhero_Male_FullBody.gltf (Quaternius Universal Base Characters, CC0),
  65 bones, rest in metres, feet on y=0, top of head 1.81, faces +Z.
- Clips: assets/hero/UAL1_Standard.glb (Universal Animation Library, CC0) copied onto an
  AnimationPlayer named HeroAnim in player.gd::_attach_ual.
- Dress: scripts/regalia.gd - builds only the royal items in metres and mounts each one with
  BoneAttachment3D + holder.transform = bone_rest.affine_inverse() * world_transform, so the
  geometry is authored in plain rest space and never has to deal with bone axes.
  (scripts/costume.gd is the OLD procedural body in centimetres; it is 100x too big on this rig
  and is only used for the non-Quaternius model path.)
- OPEN BUG: the head does not render. The body mesh ends in a flat stump at the neck, and the
  Eyes, Eyebrows and the whole crown are missing with it. Ruled out: UAL head/neck tracks
  (stripped, no change), node visibility/layers/visibility_range (all normal), crown attachment
  (verified at rest: crown pieces sit at y 1.5-2.0 around the head). The three meshes are all
  visible and skinned. Next suspects: skin bind pose for the Head bone, or a bone whose pose
  scale is zero. Check with Skeleton3D.get_bone_global_pose(Head).basis.get_scale() inside a
  running scene, and compare mesh.skin bind poses.
- Capture: CAPTURE=views renders views_front/back/side/legs/away to /downloads/shots.
  Rendering needs xvfb-run; full run takes about 60-90 s at 800x450.

Stills from the built game (not the editor), which is what the parent judges on:
  ./Godot_v4.3-stable_linux.x86_64 --headless --path /downloads/narmer --export-pack "Windows Desktop" /downloads/narmer/build/Narmer.pck
  xvfb-run -a -s "-screen 0 1280x720x24" env LIBGL_ALWAYS_SOFTWARE=1 CAPTURE=<mode> ./Godot_v4.3-stable_linux.x86_64 --main-pack /downloads/narmer/build/Narmer.pck --rendering-driver opengl3 --resolution 1280x720
