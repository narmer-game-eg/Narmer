# The father: next steps

Direction set by the parent, 9:47 PM and 9:51 PM:

- He appears in one shot only: lying in bed in the dark king's chamber in the opening scene.
  Head, neck and upper chest on a pillow, eyes closed or half open, thin arms above a linen
  sheet. No legs, no staff, no sandals, no standing pose.
- One warm lamp close to him, dark room. Judge the head under that light, not the courtyard sun.
- No sash, no cap sleeves. Plain pleated wrap.
- The aging must be geometry. Primitives on the young Quaternius head failed three times and
  painted texture aging does not read. A different head is needed.

State at 23cef5d:
- scripts/father.gd: pleated wrap (10% pleat depth, 24 pleats, 192 segments), muted linen copy
  at 0.72/0.68/0.58, beard as eleven hanging blocks, tight hair band, staff, sandals.
  The beard and hair blocks are the known-bad parts.
- scripts/regalia.gd: the king is back on his approved linen (0.94/0.93/0.88, roughness 0.92).
  Do not touch him to suit the father.
- scripts/capture.gd: CAPTURE=lamp renders /downloads/shots/lamp_head.png and lamp_head_front.png
  with the sun at 0.06 and one warm omni. Use it for every head judgement.
- /downloads/shots/lamp_head.png shows why the current head fails: flat white cards for beard
  and hair, young face underneath.

Next run, in order:
1. Get a head whose skull is old. MakeHuman core assets are CC0
   (https://static.makehumancommunity.org/about/license.html), so age, weight and muscle
   sliders can produce a real elderly skull with a brow ridge, hollow cheeks, sunken sockets
   and a jaw that has lost its muscle. Record the exact asset and licence in the commit.
2. Rebuild the beard as a soft broken mass with a ragged silhouette, never blocks or a lathe.
3. Build the bed shot: bed, pillow, sheet, dark room, one lamp. Shoot it with CAPTURE=lamp style
   lighting and report it to the parent.
4. If it still does not read as an old man, say so and fall back to a face in shadow.

## Added scope (noted 10:03 PM, not started)
- Markets and houses as decoration for the city and the kingdom, so both read as lived-in places rather than empty streets.
- The hall with the king's palace stairs, set apart from the common people: the palace approach is not shared with the town.
- Order: after the father's bed shot. Nothing here is started, and nothing here touches the release.

## Measured landmarks on the MakeHuman head (assets/father/mh_head.obj, local space)
- Head spans y 0.640 (chin/neck bottom) to 0.911 (crown).
- Nose tip y 0.741, z 0.167. Mouth line about y 0.705. Chin about y 0.655.
- Eyes about y 0.795. Widest point y 0.660-0.670, half width 0.115.
- So the beard shell's top edge belongs at the cheekbone (about 0.775 at the sides, lower at the front), not at 0.800, which is eye level and was the first shell's mistake. Bottom edge ragged around 0.645-0.665. Moustache band y 0.700-0.720 inside about 40 degrees of the front.
- The first shell took its radius from the widest vertex in each band, which pulled it off the face. Take the radius at the same height as the ring instead.
