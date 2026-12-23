# Narmer chapter 1 - state after the night of 8-9 December 2026

## Finished
- The court: ground, walls, gate, colonnade, dais, street outside the gate, NPC crowd.
- The king's chamber, as a place: hung off the inside of the north wall west of the gate at
  Vector3(-14, 0, -18.15), granite doorway facing the court, stone threshold that ramps the
  floor from 0.06 up to 0.20, and collision on floor and all walls. Walk-in checked by
  sampling the ground along the path (CAPTURE=route) and by a chest-height ray through the door.
- The deathbed scene inside it: bed frame with the mattress inset, sheet that keeps the body's
  form with the feet under it, linen bolster, clay lamp on a stand with a visible flame, low
  chest at the foot. One warm key, a small cool fill from the doorway, everything else dark.
- The cast: the rigged king (narmer-king-standing-b7024a04.glb, already posed, origin at the
  feet) and the five reweighted LOD characters, all at scale 1, feet on the ground found by a
  ray under each, posed by aiming the arm bones (CAST_POSE in scripts/world.gd).
- Export fault found and fixed: the game used to load the cast from the raw .glb at run time,
  which is not in an exported pack. It now loads the imported scenes, so a build carries them.

## The build
- Version 1.1 (export_presets.cfg version/code=2, version/name="1.1").
- /downloads/gt/out/Narmer.exe   127,706,496 bytes  (Windows x86_64, pck embedded)
- /downloads/gt/out/Narmer.apk    88,784,194 bytes  (arm64-v8a + armeabi-v7a, minSdk 21,
  targetSdk 34, package com.narmer.chapter1, signed with /downloads/gt/debug.keystore,
  certificate CN=Android Debug - installable, not a store key).
- Verified: all six cast scenes are inside the APK pack (assets/.godot/imported/*.scn with
  their textures), and the exported Linux build loads all six at run time.
- The GitHub release v1.0 has NOT been touched; its assets are unchanged.

## Open
- The sheet at the foot end still steps into small ridges where it leaves the body instead of
  falling as one curve. Foot lobes were softened and a smoothing pass added; not solved.
- The cast placement is the judgement layout, not a final one, and the district layout that
  should hold the crowd is not designed yet.
- The walk-in has not been driven by a player in game; it was verified by ground sampling and
  a doorway ray only.
- The distant crowd is the game's own procedural NPCs; they are hidden only in CAPTURE=cast.

## How to rebuild
- Godot 4.3 at /downloads/gt/Godot_v4.3-stable_linux.x86_64, project at /downloads/narmer.
- After editing any .obj or .glb: timeout 40 <godot> --headless --path . --import
- Frames: CAPTURE=bedroom (chamber from the doorway), CAPTURE=cast (the six in the court),
  CAPTURE=route (walk-in ground profile), CAPTURE=vendor (shoulder close-up),
  CAPTURE=roomdump (lists every chamber mesh with its albedo colour).
  All under: timeout 100 xvfb-run -a -s "-screen 0 1280x720x24" <godot> --path . --rendering-driver opengl3
- Export: <godot> --headless --path . --export-release "Windows Desktop" /downloads/gt/out/Narmer.exe
          <godot> --headless --path . --export-release "Android" /downloads/gt/out/Narmer.apk

## Dec 9, stage one (commit 363f52f)
The parent's painted six are in the game as sprites: assets/sprites/*.png cut from
his sheet (floor grey, sheet shadows and captions removed, 1px eroded soft matte),
stood as Sprite3D billboards by world.gd `_build_sprite_cast()` on the open court
approach at z 9.6, scale SPRITE_K = 0.006318 m per sheet pixel (official 277 px =
1.75 m = player capsule). The GLB mannequins are retired and not built. CAPTURE=cast
shoots cast_lineup.png (fov 34, cam (0,1.62,18.4)) and cast_court.png, HUD hidden.

## Next: stage two, 3D from the sheet
Royal guard, then pharaoh: model from the front and back views, skin to the 23-joint
skeleton, textured from the painted render. Parent's notes to carry: pectoral is a
narrow band on and above the shoulders with bare chest below (never a sash); lady and
official jewellery fitted at the neck and shoulder line; props held in the correct
hand at the sheet's angle (spear, white staff, crook+flail, axe, basket, lady none);
the six must read as six different classes. If the geometry cannot match the painting,
say so plainly instead of shipping a different-looking character.

## Chapter 2 (9:20 PM)

- `scripts/chapter2.gd`: the army review (the PDF's four lines word for word, subtitled, no voice
  available for these lines) then an invented stealth course in a friendly camp: three tents,
  three patrolling guards with ground sight cones, a permit chest, a way back out.
- The adviser حور-م-حب is the official sprite recoloured lapis blue (`assets/sprites/hor_m_hb.png`,
  `hor_m_hb_back.png`), same leg rig, same split (tag "official").
- Story flow: `story._coronation()` calls `Chapter2.begin()` when chapter 1 ends.
- Test hooks: `CH2TEST=1` starts chapter 2 on its own; `CH2SHOT=1` runs it headless-ish and saves
  frames to /downloads/shots/ch2_*.png, then quits. Both skip the menu and chapter 1.
- Sound: `permit.wav` (chime) and `caught.wav` (thud), synthesised, imported.
- Not run: the handoff from chapter 1's coronation to chapter 2 end to end, and play-testing the
  patrol timing on a real device. Chapter 2 was exercised from its own start path only.
- APKs built, not published: /downloads/out/NarmerA.apk (85,317,850 B, arm64 + armeabi-v7a),
  /downloads/out/NarmerB.apk (61,388,859 B, arm64 only, "1.4-lite"), both versionCode 5.
  Both carry 12 imported audio samples and the recoloured adviser sprites.
- Phone crash suspects now closed: the project already exported with rendering_method
  gl_compatibility for mobile (commit 3b5f075, before test-2), and the APK sets
  extractNativeLibs=true with compressed libs, so neither the Vulkan path nor 16 KB page
  alignment can be what killed test-2 at the splash.

## Chapter 5 - the ground truth from the PDF (read at high zoom, 22 Dec)
- Title: "الفصل الخامس: سيدة المستنقعات (الأدوات والخرائط)" - the LADY, not the lord. The
  old placeholder in chapter4.gd said سيد and is fixed.
- The scene: a village in the deep Delta, marsh water and reeds, بيت-حت's people under a
  crushing levy by the king's soldiers. نعرم breaks the levy, she gives him an old leather
  map, a quiver of arrows and smoke bombs, and sends him to the temple of the Delta where the
  priest (خوفو-نخت) raises money for the war the next day.
- بيت-حت is a woman and she is the one who speaks: chapter 5 is the chapter that needs the
  rigged female mesh, which has not been sent yet. Do not patch a male body into her.
- The arrows and smoke bombs are the tools chapter 6 uses, so they should be handed over as
  usable items, not props.
- scripts/chapter5.gd holds the verbatim text and the line table. Not wired into world.gd yet.

## Chapter 5 - the village block-out (22 Dec, 05:15)
- scripts/chapter5.gd builds the village at VIL=(340,0,60): a 56 m island of wet earth in
  marsh water, reed beds on the shore and out in the water, 7 thatched mudbrick huts with a
  door, bench and jar, a raised granary, two drying racks, a boat pulled half out, a fire pit
  with pots, a reed fence, and the levy: a cart loaded with grain, three sacks, two soldiers
  with spears and four villagers standing back.
- It is scenery only. No gameplay, no dialogue scene, no بيت-حت (waiting on the rigged
  female mesh), and chapter 4's end still shows the "قيد الإعداد" line - nothing is wired.
- Capture: CH5SHOT=1 writes /downloads/shots/ch5_village.png, ch5_levy.png, ch5_huts.png
  from the packed build (see NOTES.md for the export-then-main-pack recipe).
- Known weak: the thatch is an untextured flat brown, the huts are plain boxes, the reeds are
  sticks, the ground is bare, the figures are the shared body rig in plain kilts. It reads as
  a village at gameplay distance; it is not at the chapter 3 court's standard yet.

## Chapter 5 - the levy beat (22 Dec, 10:07)
- Chapter 4's _end() now hands over to Chapter5.begin(): the player arrives on the south
  causeway (ARRIVE = VIL + (0,0,-68)) with the objective "اتجه إلى القرية" and a marker ring.
- Walking within 7 m of the cart starts the levy beat: camera over the cart, نعرم stands in
  front of the collectors, two captions and two spoken lines, the collectors walk off and
  leave the grain, the villagers come out, then the HUD returns with "ابحث عن (بيت-حت)".
- INVENTED and marked as such in the file: every word spoken in this beat. The PDF gives the
  situation and no dialogue for it.
- CH5TEST=1 runs the beat and writes /downloads/shots/ch5_beat.png and ch5_beat_b.png.
- Known gap: the compass ring is empty in the village (it is drawn for the palace), and
  بيت-حت's scene still waits on the rigged female mesh.

## Chapter 5 - the close-range pass (Dec 22, afternoon)

- The sun is back in the sky, as its own object rather than the procedural sky's disc. `world.gd::_sun_disc()` builds a 256 px radial texture (a near-white warm core, then a halo that falls away fast), puts it on a billboarded additive quad 64 units wide, and places it 620 units down the directional light's own axis, so the disc and the shadows agree. `sky_mat.sun_angle_max` stays 0: at 22 degrees the procedural disc rendered as a wide brown smudge that survived hiding the whole level. The halo mixes rather than adds: an additive glow over a saturated blue sky always reads cool, and at 3x the first version's alpha edge stair-stepped into a dithered ring, so the field is one continuous falloff on a 512 px texture with mipmaps and linear filtering. `SUN=0` switches the new disc off for comparison. Verified as an on/off pair from the same camera at 2x. It applies to every chapter, since it lives in the shared world.
- The roof material no longer uses triplanar UVs. On the 44 degree slopes triplanar blended the X and Y projections and smeared diagonal bands across the straw. Thatch now uses box UVs at uv scale 2.2 (triplanar used world-unit scale 0.22; box UVs need a tiling count, not a world size).
- Thatch: straw strokes in courses plus a course normal map, a rounded ridge roll, and a ragged eave fringe built as one MultiMesh per side. The courses are still shading, not geometry: a real drop per course is the next step.
- Timber: rack and fence posts 16 to 17 cm, rails thicker, wood darkened; the reed bundles are varied sheaves with a thinner one behind.
- Capture cameras: CH5SHOT now also writes close_a (hut at standing height) and close_b (granary). There is still no capture mode for chapter 1's street.

## Chapter 5 - village look, open items (Dec 22, evening)

Main judged the wide village frame and named four, worst first. This is the plan for the next pass.

1. The horizon reads as three horizontal stripes: a bright white band, a green-grey band under it, then tan ground, each with a hard edge. Fading everything to one flat fog colour is what created it. The far ground has to dissolve into the sky's own colour over a long gradient with no plateau, and the sky at the horizon must not be near-white. Test: the eye cannot find a line where the ground ends. Likely levers: `fog_light_color` matched to `sky_horizon_color`, a lower `fog_density` with a much longer falloff, and the dunes tinted to the same family instead of a flat colour of their own.
2. Near ground and far ground look like two terrains: dark brown blotches in front, pale cream behind. Unify the sand colour family first, then lay the two-scale variation on top. The dark patches read as damp soil, not sand. The blotches come from the ground shader's slow variation multiplying too hard (`0.88 + 0.16 * slow + 0.10 * slow2`); flatten that range and keep the tile break.
3. The left foreground hut's roof end is a smooth rounded roll with lengthwise lines and reads as a wooden log at 4x. It is the closest object in the frame. The ridge roll and the eave end need straw texture across them, not along them, and a broken end silhouette.
4. Middle-distance hut roofs are flat pale slabs with no thickness at the eave. The eave needs a broken silhouette: the fringe alone is not enough when the roof plane itself ends in a clean line.

Order: 1 and 2 together (one colour problem), then 3, then the ground repeat at 2x, then the wall plaster. Nothing is uploaded and no version changes until Main says.

## Palette pass (Dec 23, small hours)

Main set measured targets: dry thatch in sun ~200,180,130; thatch in shade ~120,110,95; mudbrick plaster ~190,175,150; sand ~205,190,160 in light, and shadowed sand lighter than the huts' shadows. The whole frame was 40 to 60 points darker than that.

What was changed, and what it measured in the new village frame (village_palette2.png, sampled in flat areas):
- Ground: the village floor material was 0.30, the darkest thing in the frame. It is 0.62 now. Near ground went from 78,55,30 to 156,120,76. Still short of 205,190,160 in light.
- Wall: the orange dirt texture could not be tinted into plaster, so the wall now uses a generated plaster texture (a desaturated tan with soft wrapped patches). Wall went from 89,63,36 to 156,131,102. It is now too light in the sunlit areas (reads near white) because the tint is 1.18; bring the tint back to about 0.95 next pass.
- Roof: the straw texture tint was cooled from (v, 0.92v, 0.71v) to (v, 0.96v, 0.87v) and the course material is less orange. Shaded roof went from 146,105,56 to 150,115,75. Still too warm and too dark against 120,110,95: it needs the layered-course rebuild, not more tinting.
- Ambient sky light went 0.29 to 0.37, which lifted every shaded surface.

Next: the roof as three or four overlapping bands with a soft shadow line where each overlaps, an eave silhouette of individual strands of visibly different lengths (the fringe still reads as drips), and the wall tint back down. Then eave silhouette, ground repeat at 2x, plaster.

## Light-first pass (Dec 23, ~1:35)

Main's diagnosis: the frame was being chased with material tints when the cause was the light. Done, commit d1e5d37:
- Sun elevation 31 to 47 degrees; sun energy 1.55; sky ambient 0.45.
- Every tint back near 1.0 (wall 1.00, floor 1.00, straw 1.00, sand 1.00). Colour lives in the textures.
- Four proud course bands with a dark step strip under each lip; ridge pressed down, stopped at the gable, same straw material as the roof; anisotropic filtering plus a normal map on all straw surfaces.

Measured on the render: blown-out pixels 13,645 then 420. Lit wall 234,210,173 and 151,130,108; roof in sun 176,141,96; ridge 199,163,115; ground median 227,200,160 (target 205,190,160).

Still wrong, in this order:
1. Texel size, not tint. The mottle in the straw tile survives at this distance but the 1-pixel strokes do not, so the roof is a smooth tan field. Rebuild the tile at 512 px with strokes 2 to 3 px wide and a lower repeat; same for plaster, which reads as flat concrete.
2. Course bands are in the geometry and invisible in the frame. Render one hut with them exaggerated to find out whether they are too shallow or hidden before tuning them.
3. Eave fringe is a comb again: even spacing, width and length. Density alone was the wrong fix; the spacing has to break into bunches.
4. Ridge sits with a visible gap under it at the gable ends and is 35 points brighter than the roof.
5. Doorway is a wooden panel flush in the wall.

## Clump-scale pass (Dec 23, ~1:43), commit 9aa0f61

Main's rule, from the numbers: at this camera the roof is ~40 px/m, so 1 cm of straw is 0.4 px. Single strands cannot exist in the image; what reads is clumps 5-15 cm, courses 30-50 cm, eave raggedness 10-20 cm.

In: 512 px straw tile built from 620 overlapping clumps with a shadow under each; 512 px plaster tile from 150 patches 20-60 cm, wall uv scale 0.20 -> 1.15; eave as irregular bunches 4.5-13 cm wide; ten course bands; doorway recessed 34 cm with returns and a soffit; exposure sun 1.22 / ambient 0.60 and the straw emission removed. Blown-out pixels 95.

Still failing, and why:
1. Courses invisible: a 2.6 cm lip is 1 px. Bands exist in geometry but the silhouette never steps. Needs 5-10 cm lips or a stepped mesh with a vertical face at each lip.
2. Ridge is a pipe: a cylinder on the apex reads as a beam whatever its colour; ends visible against the sky. Must be built as the top of the roof surface.
3. Fringe reads as blocks: bunches 4-13 cm are 2-5 px, hard-edged rectangles. Needs tapered tips and a darker tip tone, or no separate pieces at all.
4. Wall patches read as grey concrete: needs a warmer albedo and more patch contrast.
5. Ground sample 235,211,182 against 205,190,160.

The pattern: the roof, courses, ridge and fringe are separate boxes and cylinders sitting on the roof, and at 40 px/m separate objects read as separate objects. Next pass builds the roof as ONE stepped mesh (slopes + course lips + ridge as its top, single material), with the eave silhouette from the lowest course's edge.

## Roof as one mesh (Dec 23, ~1:47), commit 2dc6fb4

The roof of each hut is now a single generated ArrayMesh (`_roof()` in chapter5.gd): nine courses per slope as strips ending in a proud 8.5 cm butt end with a darker vertex-coloured step face; the ridge as a cap on the same mesh (56 cm across the apex, edges landing on both slopes, no separate roll); the eave as the lowest course's own edge hanging 6-20 cm past the eave line with a per-column drop, so the raggedness is in the silhouette. The slab, the course boards, the ridge cylinders and the fringe boxes are all deleted.

Straw warmed to 0.96,0.88,0.72; clump contrast raised. Measured: blown-out pixels 105, roof in sun 192,164,117, ridge 166,140,98, lit wall 165,144,119.

Still short:
1. Courses read like shingles: strips between the lips too even, straw texture still faint. Vary lip depth and strip width per course, and raise clump visibility.
2. A few eave drops still read as notches.
3. Wall is grey-beige concrete: needs a warmer plaster albedo and more patch contrast.
4. Ground pale, ~235 at the sample, target 205,190,160.
5. Marsh band behind the huts still reads as a rule.

## Step faces and joints (Dec 23, ~1:50), commit 56c44b7

Main: the step faces were lit (bright tile edges) and each course showed a vertical joint every metre. Both had one cause: the roof mesh had no explicit normals, so every quad carried a normal computed from its own corners, which shaded each metre-wide column separately and lit the step faces from the wrong side. Quads now take an explicit normal: slope normal for straw strips, a down-into-shadow normal for step faces, side normals for the gable ends.

Also: courses of random depth weighted so the bottom ones are thickest; the step is a short slope not a vertical wall and the lip is 5.5 cm; eave tips darker than the body; straw 0.84,0.74,0.57.

Measured: blown-out pixels 105; roof median 168,147,121, strips at p80 234,209,170, lip shadows 65,48,25; lit wall 163,142,117.

Read of it: courses read as layers with a shadow line under each. Strips still too pale and too even, so it reads as stacked boards rather than straw. Next fix is strip colour and clump contrast inside the strips, not the mesh shape.
Outstanding: wall plaster colour, ground, marsh band, ground repeat, plaster pass, chapter 1.

## Roof contrast pass (Dec 23, ~1:50), commit a52cd23 - NOT RENDERED

Main's numbers on village_mesh2.png: the roof ran 58,43,22 at p10 to 241,216,179 at p90 with median 231,204,165, i.e. about 180 points inside one material. Thatch is low contrast: strips and shadow lines together should live between about 140 and 205, strips near 200,180,130, lip shadow near 150,130,95, and four or five courses, not nine.

In the code, unrendered: N = 5 with the bottom course thickest; strip albedo 0.74,0.66,0.47; lip shadow lifted to near-strip value with its normal turned back toward the slope normal (soft gradient, not a hard band); per-course tint variation.

Next run: render, measure p10/p50/p90 against 140-205 and 200,180,130, tune from the numbers. Then wall (190,175,150), ground (205,190,160 median), marsh band.

## Roof contrast + wall, ground, marsh (Dec 23 ~6:12), commit 31bd22b

Roof contrast measured over roof pixels: p10 124,96,48, p50 207,178,126, p90 226,199,149 (target median 200,180,130, whole roof inside 140-205). Five courses, bottom thickest, strips at straw value, lip shadow a soft slanted face, extra contrast in the texture clumps.

Gable panels deleted (they were poking through the roof mesh as two grey squares; the mesh's own end faces close the triangle).

Wall: plaster warmer/lighter, lit wall 161,139,111 shaded / 225,199,163 sunlit against 190,175,150.
Ground: median 217,187,146 against 205,190,160.
Marsh: the green rule is gone. The four water boxes ended at 820 m and their far edge was the stripe; water is now a ring around the island out past 3000 m, dissolving in fog, with the shore as the only line.

Still short: a few pale blocks left in the eave among the ragged drops; wall patch contrast too low (reads smooth); ground ~15 points warm. Then ground repeat at 2x, plaster repeat, chapter 1.

## Straw direction (Dec 23 ~6:16), commit b160c11

Main: the straw ran along each course, which is what made the roof read as planks. Cause: the roof uv scale was 0.85 across the width and 2.30 down the slope, stretching every tile feature 2:1 along the course. Fixed by squaring the scale (1.70 across, 2.30 down) and by elongating the clumps down-slope in the tile (rx 4-9, ry 9-22). The grit dots are replaced by 7000 short soft lines running down the slope.

Also: every eave piece straw-toned and darker than the body, deeper drops; wall patches 34-104 px (20-60 cm), warmer albedo, damp band 30 cm at the foot; light softened (sun 1.10, ambient 0.74).

Measured: roof strips p90 221,194,143, roof median 163,139,110, darkest roof pixels 88,67,32 (those are eave undersides; the course shadow lines are about 150,130,95). Lit wall 220,195,158, shaded 149,125,97 against 190,175,150. Ground median 212,182,143.

Still short: wall patches read like watermarks at this distance; sunlit wall face over target; ground ~15 warm. Then ground repeat, chapter 1.

## Eave tone and plaster (Dec 23 ~6:20), commit 71dbf72

Eave tips off black to mid-tone: 152,129,100 measured on the tips, shadow under them 48,35,25, widths and drops uneven.
Wall rebuilt: 42 patches at 60-150 px with tone 0.030-0.040 (8-10 points) instead of 110 at 34-104 px with up to 25 points; warm rather than cool; harder edge. Seam fixed: the base mottle was built from sines that were not periodic across the tile, so every repeat left a step; both axes periodic now, patch centres wrap. Checked a row across the wall: the only jump left is the hut's corner.
Door: plain vertical planks, mid-tone, no speckle.
Measured: lit wall 220,195,158, shaded 163,138,110 against 190,175,150 (spread 57).

Still short: patches read slightly as soft clouds; sunlit wall 30 over; ground ~15 warm. Then ground repeat, chapter 1.

## Plaster shape and door (Dec 23 ~6:22), commit 994ba84

Plaster patches irregular: the round blobs were a radial falloff on evenly spread centres. Now five cluster centres, 26 patches around them, each three overlapping lobes of different radius, 38-120 px, so outlines are irregular, several merge, and coverage is uneven.
Door: mid-tone plank timber with a seam, timber jambs and lintel, recess shadow on the wall beside it.
Leftmost hut: 0 pixels >= 250 in the left third; 42 in the whole frame, all on the sun disc and rim.

Two frames sent to Main: village_mesh6.png (working camera) and village_street1.png (lower angle across the village, from ch5_close_a).

Known and stated, not fixed: ground is the weakest surface in a wide shot, the granary is a plain white drum, the marsh water is a flat sheet with no wind on it.

## Wall flattened, wide-frame items (Dec 23 ~6:27), commit 400a15f

Wall: 13 patches (was 26), tone 0.013-0.017 (3-5 points, was 8-10). Lit face 220,195,158, shaded 167,144,113 against 190,175,150. Reads even at 1x.

Wide frame: the framing Main liked is restored (moving the camera shrank the huts). Foreground geometry added: a stone trough with a dark water line and timber feet at VIL + (-13.4, 0, -4.6), a fallen wall stub at VIL + (-6.2, 0, -4.2), a boat pulled up at VIL + (-17.2, 0, 0.6). Only the trough is in frame at this angle; the stub and boat are behind the camera.
Marsh: generated ripple normal (_ripple_tex, two crossing wave sets) with a slow uv drift in _process, which runs even in testing mode. Reads as slight unevenness at distance: half done.
Granary: two darker banding rings and a shadow line under the platform.
Dunes: NOT done. No crest line, no leeward face, no shadow.

Two frames sent: village_mesh7.png (working camera) and village_street2.png (wide).

## Trough and dunes (Dec 23 ~6:29), commit 7c228c1

Trough moved out of the frame corner to stand against the hut wall at VIL + (-15.2, 0, -12.6), fully in frame.
Dunes: each far dune now has a narrower crest ridge set slightly windward of centre and a darker leeward shoulder (a separate darker sand material), so there is a crest line and a shadow under it instead of a smooth dome. Geometry in world.gd::_build_far_land.

Wide frame sent: village_street3.png. Honest note given: the near third is plain sand with the trough in it and the sand texture is thin when it fills that much of the frame.

Main's verdict so far: frame one (the hut at the working camera, village_mesh7.png) is the one to show the user.

## Ground relief (Dec 23 ~11:17)

The village floor was albedo only: no normal map, one tile every twelve metres. That is why the near third of a wide frame read as flat paper with speckles. It now uses the same sand material as the world ground (albedo + normal + roughness) at 0.16, a tile every six metres, normals softened to 0.45, tint pulled off red toward the 205,190,160 target.

Measured, near ground in the working-camera frame: 215,187,151 -> 203,181,149. Wide frame ground mid: 213,183,143 -> 208,187,155 (target 205,190,160). Blown pixels >= 250: 0 in the wide frame.

Wall: the palette-target darkening was reverted. Main's 6:27 message says the wall is right, and darkening the albedo moved the shaded front face 166 -> 144 as well as the lit one. Wall is byte-identical to the approved frame now (166,141,112 left face, 163,138,108 above the door).

World ground (outside the village island) also went to 0.20 repeat and a cooler tint, which affects the far ground only.

## Combat core (Dec 23 ~11:28)

New: scripts/enemy.gd. A fighter with health (100), a Hit_Chest flinch, a knockback, a physical
flinch tilt between clips, and Death01 on zero health, after which it leaves the enemy group's
usable set (collision off, further swings do nothing). It closes in once engaged, because the
knockback otherwise pushed it out of reach and the fight stalled at arm's length.

Player: attack on J or F (or hud.consume_attack() when that exists), Sword_Attack clip, hit
resolved 0.26 s into the swing, 2.4 m reach, 34 damage, arc tested against the camera forward
rather than the body forward. A khopesh-like blade is attached to hand_r so the swing has a
weapon in it.

Measured by the harness (COMBATTEST=1 STORY=0): hp 100 -> 66 -> 32 -> 0 in three swings, ENEMY
DEAD printed, fourth swing lands on nothing. Frame: shots/combat_kill.png.

NOT built: the enemy does not attack back, there is no player damage or death, no block or
dodge, no encounter state machine, and no hud touch button for the attack yet.

## Khopesh and the navy rectangle (Dec 23 ~11:32)

Blade rebuilt as a silhouette instead of a rod: five tapering segments (width 0.055 -> 0.090 then
narrowing), each leaning forward 2-16 degrees so the last third hooks toward the point, a raised
darker spine down the middle, a 0.155 m crossguard and a wrapped grip. In the frame it now reads
as a hooked blade at 4 m, not a gold line.

The navy rectangle Main saw in the yard is the processional way: a 3.8 m x 37 m granite slab down
the courtyard centre with 0.16 m gold edging strips and gold cross bars every 4.4 m
(world.gd::_build_processional_way, m_granite tint 0.76,0.74,0.70). In the palace's shadow it
measures 113,109,115 - a neutral grey that reads blue against the warm 141,136,112 stone around
it, and the hard edge plus the gold border is what makes it read as a mat. Not a shadow catcher,
not a light cookie.

## Khopesh second pass and processional way (Dec 23 ~11:35)

Blade: the reason it read as a ribbon was not only scale. It was modelled in the hand bone's XY
plane, which left it edge-on to the camera, so what showed was the blade's thickness. The root is
turned a quarter about its long axis now. Widths go 11 cm at the guard to 20 cm at the widest, the
hook sweeps 24 cm forward, a dark rim plate behind draws the outline, the bronze is darker and
warmer (0.50,0.31,0.12) so it separates from the sand and the gold inlay, and the guard and grip
are sized to meet the blade instead of reading as a separate pale stick.

Known rough: the segments are boxes, so the edge is a staircase rather than a smooth curve. At
four metres it reads as a hooked blade; at 3x it reads as steps.

Processional way (Main approved): granite tinted warm (0.86,0.78,0.63), sand-dusted edge strips
plus scattered stones along both sides so the join is not a cut line, gold edging 0.16 -> 0.06 m
and the cross bars 0.12 -> 0.05 m.

## Khopesh outline mesh (Dec 23 ~11:38), commit eb47475

Rebuilt as one smooth outline mesh: 0.90 m long, 6 cm at the guard, widest 9.5 cm where the hook
begins, straight for the first two thirds then a 8.2 cm sweep in the last third, tapering to a
point; lens cross-section (two faces meeting at a 9 mm spine) so a metallic material highlights the
spine; a 1.055x dark copy behind it draws the outline. Bronze is now 0.58,0.38,0.15 metallic 0.78
roughness 0.30. Harness now takes the proof frame 0.26 s into a fresh swing so the blade is clear
of the body.

OPEN: in that mid-swing pose the blade presents its edge to the camera and still reads as a line,
because the hand rolls through the swing. The roll of the blade about its long axis relative to
the hand is the remaining variable; it needs one test of the other orientation (or a roll that
follows the swing plane) before the prop is called done.

## Khopesh roll settled (Dec 23 12:13)

Two-frame test from a side camera, four frames total (BLADETEST=1 STORY=0, saves blade_idle_*.png
and blade_swing_*.png): no single fixed roll shows the flat both standing still and at the blow.
Roll 0 shows the bronze face at rest; roll 90 shows the wide face and the hook at the blow. So the
roll is keyed through the swing (player.gd _tick_attack): 0 at rest, PI/2 by the moment the hit
lands, back to 0 at the end. Judge it in those two poses; the in-between frames are ignored by
design. Blade is now closed.

## The enemy hits back (Dec 23 12:19)

enemy.gd: he engages when the player is within 4 m (not only when hit), winds up for 0.52 s with
the Sword_Attack clip, deals 12 at the blow if the player is within 2.5 m, then a 1.5 s cooldown.
player.gd: hp/max_hp 100, hurt() takes the Hit_Chest clip and a shove, hud.health drives the ring,
_die() plays Death01 and respawns at full health 2.2 s later at the spawn point (the encounter
restarts rather than freezing).

Harness (COMBATTEST=1 STORY=0 ATKLOG=1), one run, both directions:
  enemy -> player: 100 -> 88 -> 76 -> 64 -> 52, one hit per swing
  player -> enemy: 100 -> 66 -> 32 -> 0
  at 10 hp: PLAYER DEAD, then PLAYER RESPAWN hp=100
Frame: shots/combat_hit.png, side camera, taken at the moment the player is struck (HUD shows
الصحة 76).

NOT built: block, dodge, enemy variety, the HUD attack button, and the enemy is still a bare
placeholder body.

## Enemy dressed, HUD attack button (Dec 23 12:25)

enemy.gd no longer builds a bare body with a flat linen override. It builds a body_npc (the same
body and wardrobe the villagers use: tunic, kilt, hair, gold armbands) with kilt_tint
(0.86,0.74,0.52) so the two fighters are not two white kilts. The flat wrap survives only as the
fallback path.

Side fix found on the way: body_npc._add_hair looked only for mixamorig_Head, and this rig names
its bones Head/Neck, so it returned -1 and no hair was ever built - the whole cast in the yard has
been standing about bald. It falls back to Head/Neck now, and the hair mass moved from 0.55 to 1.05
units above the head bone, because at 0.55 it sat across the eyes like a visor.

hud.gd: attack button at (w-236, h-120), radius BTN_R+6, red-brown when held, "ض" glyph, queues
attack_queued; player.gd _attack_wanted already consumes it.

Frame: shots/enemy_dress.png (3x crop of the side-camera proof frame).

## Hair tamed, touch button proven (Dec 23 12:29)

Hair: radius 0.72 -> 0.52 of the head unit, height 1.30 -> 0.98, back mass 0.52/1.55 -> 0.40/1.10,
colour 0.10,0.07,0.05 -> 0.17,0.12,0.08 (warm dark brown). It sits on the skull now instead of
being a hood, but it still comes down over the brow and hides the eyes. Next nudge: raise the centre
from 1.05 to about 1.25 head units.

Touch attack button: it does draw. The earlier frame was taken with the desktop touch UI off -
hud.touch_ui is only true when a touchscreen is present, and the test build has none. Run with
SHOW_TOUCH=1 and the button is there: a ring with ض, left of the jump ring and larger than it.
Frame: shots/buttons_zoom.png.

Encounter: scripts/encounter.gd + world.start_yard_fight() spawns two enemies and forwards
on_enemy_died / on_player_died. FIGHTTEST=1 STORY=0 ran as far as ENCOUNTER spawn=2 and
ENCOUNTER alive=1 before the run's time ran out, so the loss and restart path is still unproven.

## Encounter proven both ways (Dec 23 12:34)

FIGHTTEST=1 STORY=0 SHOW_TOUCH=1 NOBOOTLOG=1, two runs:
  WIN:  ENCOUNTER spawn=2, alive=1, alive=0, ENCOUNTER WON, won=true
  LOSS: PLAYER DEAD, ENCOUNTER LOST restarting, PLAYER RESPAWN hp=100, ENCOUNTER spawn=2,
        alive=2, player 100, dead=false
So both down is a win, and the player dying puts both enemies back on their feet and the player
back at full health. That is a fight that can be lost.

bootlog.gd: NOBOOTLOG=1 suppresses the build log overlay, which was printing across the top of
every capture.

Owed from Main, not done: headcloth instead of hair for the enemy and the villagers (a linen cap
or wig shape close to the skull, warm off-white or dark brown, clean edge); darker fill on the HUD
buttons so they read against stone outdoors; raise/lower nothing else on the hair - it is replaced.

## Headcloth (Dec 23 12:37)

body_npc._add_hair replaced with a headcloth: a linen cap (squashed sphere, radius 0.56 and height
0.62 of the head unit) sitting at 1.02 units above the head bone, plus a fold hanging at the back
of the neck, in warm off-white (0.86,0.80,0.68) and no specular. The face is clear, the edge is
clean, and it reaches the whole cast, not just the enemy. Frame: shots/enemy_dress.png.

Still owed: darker fill on the HUD buttons; then the chapter-1 street capture mode and stills.

## Stills for the user (Dec 23 13:13)

YARDSTILL=1 STORY=0 NOBOOTLOG=1: one frame from the player's own follow camera at walking height,
HUD hidden, no bootlog. Saved shots/yard_still.png -> sent as ch1_yard.png.
Fight still: COMBATTEST=1 STORY=0 NOBOOTLOG=1, side camera at the moment the player is struck,
saved shots/combat_hit.png -> sent as ch1_fight.png.

Known weakness in the courtyard frame, not fixed: a large untextured brown panel sits above the
palace gate and reads as a blank billboard in the middle of the shot.

## The brown panel was the deathbed room (Dec 23 13:26)

Found by unprojecting meshes and then by a raycast through the panel: the ray hit a StaticBody3D at
z=+3, y 5.7-7.2, facing the camera. That is the deathbed chamber, which deathbed.gd builds at the
courtyard centre four metres up, and which nothing ever hid - so a 5.8 m dark wall hung over the
gate in every courtyard frame, with an invisible collider standing in the middle of the yard.

Fix: world.set_room_visible(false) after the player spawns, which hides the room and zeroes its
StaticBody3D collision layer; story._deathbed() calls set_room_visible(true) when chapter 1 reaches
the scene. Deathbed is also added to batch.gd's SKIP_PREFIX so the room can never be baked into the
static batch again (baking made it permanent and unhideable).

Doors: m_red 0.42,0.10,0.09 -> 0.48,0.27,0.16 and the dais door red 0.62,0.10,0.08 -> 0.50,0.29,0.17,
so they read as warm wood/terracotta (measured 133,69,39) instead of pillar-box red.
Re-shot the yard from the same camera: shots/yard_still.png -> ch1_yard.png.

## Fresh chapter-2 still (Dec 23 13:33)

The chapter-2 capture needs BOTH flags: CH2TEST=1 starts the driver and CH2SHOT=1 lets _shot()
write (chapter2.gd::_shot returns early unless CH2SHOT is set). CH2SHOTS=1 picks the beat list.
Command that works:
  CH2TEST=1 CH2SHOT=1 CH2SHOTS=1 STORY=0 NOBOOTLOG=1
It writes shots/ch2_00_camp_top.png, ch2_01_army, ch2_02_line2, ch2_03_line4, ch2_04_after_lines,
ch2_05_camp, ch2_06_permit and the ch2_beat_* frames. Fresh still sent as ch2_camp_fresh.png.

Also verified after the room-visibility change: STORYTEST=death TS=8 runs the deathbed scene
through to LOOP step=9 with no errors, so the chapter-1 scene still finds its room.

## Playtest APK (Dec 23 13:36)

build/Narmer_2026-12-23_playtest.apk, 93,456,664 bytes (89.1 MB), signed with the debug
keystore, package com.narmer.chapter1, versionCode 1 / versionName 1.0 (unchanged),
minSdk 21, targetSdk 34, ABIs arm64-v8a + armeabi-v7a.
Export needs the SDK paths in ~/.config/godot/editor_settings-4.3.tres (java_sdk_path
/downloads/gt/jdk, android_sdk_path /downloads/gt/android-sdk) and the release keystore
entries in export_presets.cfg blanked, or export fails on configuration errors.
Command: godot --headless --path /downloads/narmer --export-debug "Android" <out.apk>
Takes about 13 s. Never run on a real phone here.

Tents: panels are now ArrayMesh cloth grids (sag down the slope and between the poles,
5 cm darker inner skin, rolled hem) instead of thin boxes.

## Block and dodge (Dec 23 14:00, commit 1072ada)

Player: `blocking`, `_iframe`, `_dodge_t`, constants DODGE_LEN 0.40, DODGE_SPEED 9.0,
DODGE_IFRAME 0.30, DODGE_COST 0.28, BLOCK_COST 0.16, BLOCK_ARC 0.30.
Keys: K or right mouse holds the guard, L dodges. HUD: guard button `د` at (w-236, h-232),
dodge `ت` at (w-364, h-120), `is_blocking()`, `consume_dodge()`, `block_flash`.
The guard pose is a procedural arm offset (`_apply_guard_pose`) on upperarm_r/lowerarm_r/l/r;
the rig is UE-named (upperarm_r), not mixamorig. The clip is paused while guarding so the pose
survives, and `_update_anim` returns early during a guard.

Harness: DEFENCETEST=1 STORY=0 ATKLOG=1 -> prints A (unguarded), B (guard), C (dodge), C2 (window
open vs closed) and saves shots/def_block.png and shots/def_dodge.png.
Measured: unguarded 2 blows x 12 = 24 hp in 3.4 s; guard 2 blows absorbed, 0 hp, stamina 1.0 ->
0.84; dodge fired at atk_t 0.517 (blow lands 0.52), hp 100 -> 100, moved 2.42 m, range 1.73 -> 3.10;
a 12 blow with the window open does 0, with it closed 12.

## HUD consolidation and guard blade roll (Dec 23 14:06, commit b8bd378)

Four touch buttons in a 2x2 block, bottom-right, clear of the minimap:
attack (w-118, h-118) large, block (w-118, h-250), dodge (w-252, h-118), jump (w-252, h-250).
The sprint button is gone: `is_sprinting()` returns true when the stick is past 0.92 of its travel.
The disguise button is gone from touch (the story sets disguise in ch3 and ch4; G still toggles it on
desktop). `_sprint_center` and the disguise drawing are removed; `_disguise_center` remains unused.
The guard rolls the blade PI/2 about its long axis while held, the same roll the swing is keyed through,
and resets it when the guard drops, so it reads bronze instead of edge-on black.

Regression checks after this: COMBATTEST kills the enemy in 3 swings (100 -> 66 -> 32 -> 0), player hit;
DEFENCETEST unchanged; STORYTEST=death TS=8 reaches LOOP step=9. The APK on disk predates all of it.

## Face, lappets, guard blade, enemy spear (Dec 23 14:23)

FACETEST=1 STORY=0 -> _face_test(): front, three-quarter, hand and guard frames of the player from
the front (shots/face_*.png). The camera must be at -basis.z: the model's forward is -Z here, and
+basis.z puts the camera behind him.
Lappets: angles 76..132 deg and stopping at the jaw (y 1.845 -> 1.684) instead of hanging to 1.636,
so they frame the face. Guard blade: rolled PI/2 AND pitched -0.50 about X, which drops the point to
chest height and clears the eye line; both reset when the guard drops.
Enemy spear: _attach_spear() on the hand bone, shaft 1.85 m, bronze leaf blade and binding.
STILL WRONG: the aim follows the hand bone and does not point at the player during the strike; the
hand bone axes were never measured (the ATKLOG print added at 14:22 did not fire, so it is unverified).
Next step is to measure the hand bone basis at the hit moment or hang the spear off the enemy root
instead of the bone.
Commoner kilt (body_npc / villager bodies) is NOT done: still a truncated cone, and the thigh pushes
through its side wall, which is a skin-weight problem as much as a shape one.

## 2:26-2:36 PM - three bugs from Main
- blade: dark backing copy removed (on a 4.6 cm slab it enclosed the bronze and was the black sliver); bronze less metallic (0.30 / rough 0.55) so no face goes black; guard roll 0, elbow folds 1.85/1.75 bring the arms into a raised guard.
- spear: hung off the body root, 1.90 m, shaft 0.016/0.019 r, thrust in z; points along the enemy's forward, not at the ground.
- shoulder shards: guard pose base cache (_guard_base) - the offset was being applied on top of itself every frame.
- crown: 26 cm -> 21 cm across, band top 0.099, dome starts inside the band at 1.844.
- kilt: inner skin inset 1.1 -> 2.2 cm; the fold valleys were letting it show as a dark tear low right.

## 2:41 PM - phone aspect ratio
- stretch aspect was the default "keep": at 1560x720 (his OPPO, 19.5:9) the game letterboxed to 1280x720 with 140 px black bars each side.
- now window/stretch/aspect="expand": the view widens to the screen, HUD anchors to the real edges.
- RES=1560x720 env flag in menu.gd lets the harness run at any aspect; combat_hit.png is now 1560x720 with the four buttons and the stick inside the frame.

## 2:44-2:51 PM - khopesh silhouette, spear held
- khopesh: hook starts at a third of the length and bends 17 cm (was 8 cm at two thirds); half-width goes 0.020 at the grip to 0.057 at the belly then a point. Straight out of the grip, then sickle, then point.
- spear: butt at his hand, 0.8 scale, 1.44 m beyond the grip, and aimed at the player every frame with an explicit basis (local +Y -> target) instead of a baked rotation guessed from the rig axes. The two baked guesses each sent 1.8 m of pole out across the yard; the second left him looking empty-handed.
