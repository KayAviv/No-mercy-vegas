# Production art input

This directory has no production assets. Only use original or appropriately licensed material.

Import two skeletal meshes named Player and Rival. Both must share the same skeleton asset. Place feet at the root and face positive Y. Import seven in-place animation sequences named Idle, Run, Jab, Kick, Guard, Hit and Down. Keep the same skeleton on all sequences. Use a looping held block for Guard and a one-shot fall for Down. Bake motion in the hips without root translation. Check hand and foot contact against the timings in Source/Vegas/Duel.h before shipping. The runtime uses the temporary joint model until the complete set is present.

The optional Coupe static mesh faces positive X with tires at Z=0. Center it laterally and longitudinally. Use centimeters. Rebuild the cooked project after import. Inspect wheel contact, glass and paint on a physical device.
