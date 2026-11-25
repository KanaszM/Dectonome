# Wall creature and falling effects

Assign one of these materials as **Next Pass** on a wall's existing material:

- `res://resources/materials/mat_wall_worms.tres`: slowly undulating worms.
- `res://resources/materials/mat_wall_spiders.tres`: crawling spiders.
- `res://resources/materials/mat_falling_dust.tres`: drifting puffs falling down the wall.
- `res://resources/materials/mat_falling_debris.tres`: small falling stones.

The original wall material remains assigned to the mesh. These are translucent,
UV-based surface overlays, not physical creatures, particles, or geometry. Make
an overlay unique before changing it on an individual wall.

For worms and spiders, **Density**, **Population**, **Appearance Chance**,
**Appearance Interval**, **Visible Duration**, **Fade Duration**, **Speed**,
size, color, **UV Scale**, and **Seed** behave like the bug overlay. Movement
can be frozen with Speed = 0 without freezing appearance timing.

For dust and stones, **Columns** controls independent falling lanes. Each lane
has an independent **Appearance Chance** per **Appearance Interval**; events
fade in and out and **Fall Duration** is capped to 80% of the interval. Use
different **Seed** values on different walls. Color alpha adjusts opacity.
Dust exposes **Plume Width** and **Turbulence**; debris exposes **Stone Size**.
Set Appearance Chance to zero to hide either effect.

The falling overlays assume wall UVs run from 0 to 1 from top to bottom;
UV.y increases downward. Adjust the mesh UVs for other orientations or tiling.
To combine overlays, chain their **Next Pass** materials and increase each
subsequent material's **Render Priority**. They share the wall surface and do
not cast shadows.
