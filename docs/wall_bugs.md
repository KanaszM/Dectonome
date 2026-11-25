# Wall bugs

On the wall's existing material, set **Next Pass** to
`res://resources/materials/mat_wall_bugs.tres`. Keep the original wall material
assigned to the mesh; the new material only draws the animated bugs over it.
No bug textures or scripts are needed.

The overlay works on UV-mapped 3D surfaces. Its UV Scale defaults to `(0.5, 0.5)`
to match the wall materials. Match this to the wall's UV1 scale if you change it.

Make the overlay material unique before changing settings for just one wall:

- **Density**: grid cells per scaled UV axis; higher values produce more, smaller bugs.
- **Population**: fraction of cells eligible for bugs; zero hides all bugs.
- **Appearance Chance**: chance for each eligible cell to show a bug per interval.
- **Appearance Interval**: seconds between independent appearance attempts per cell.
- **Visible Duration**: maximum seconds a bug stays visible, randomized per appearance
  and capped at 80% of the interval so bugs always have an absent period.
- **Fade Duration**: seconds to fade in and out, capped at half the visible duration.
- **Bug Size**: insect size within each cell.
- **Speed**: crawling and leg animation speed; zero freezes motion, not appearances.
- **Bug Color**: insect color and opacity.
- **Seed**: changes placement and animation phases between walls.

Bugs wander within their cells rather than crossing mesh edges. Their apparent
size and proportions follow the mesh UVs. This is a flat surface effect, not
geometry or a simulation; it does not cast insect shadows.
The default size, opacity, and movement are intentionally subtle.

Appearances use engine time independently of crawling speed. Set Appearance Chance
to zero to hide bugs entirely. Give walls different Seed values to avoid matching
patterns. To combine with dust, make this material unique and set its Next Pass to
`res://resources/materials/mat_shifting_dust.tres`.
