# Shifting dust

Set the wall material's **Next Pass** to
`res://resources/materials/mat_shifting_dust.tres`. Keep the original material on
the mesh. The overlay adds translucent, drifting dust patches without replacing
the wall texture. It requires no textures or scripts.

Make the overlay material unique before adjusting it for individual walls:

- **Dust Color**: dust tint; its alpha controls opacity.
- **Coverage**: amount of surface dust; zero hides it.
- **Cloud Scale**: patch frequency; higher values make smaller patches.
- **Speed**: movement and swirling speed; zero freezes the effect.
- **Drift Direction**: movement along the wall's UV axes.
- **UV Scale**: defaults to `(0.5, 0.5)`; match the wall material's UV1 scale.
- **Seed**: changes the dust pattern between walls.

This is a flat, UV-based surface effect, not airborne particles or volumetric fog.
To combine it with bugs, chain the wall material's Next Pass to a unique bug
material, then that material's Next Pass to the dust material. Set the dust
material's Render Priority to `2` so it renders after the bug overlay.
