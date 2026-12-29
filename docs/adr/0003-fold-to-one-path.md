# 3. Fold every layer into one path

Status: accepted, 2026-12

A filled icon with cutouts is often shipped as stacked shapes, some painted in the background colour. That breaks on any other background.

We fold the layers into one path instead. Coordinates are snapped to a fine lattice first, so touching edges meet exactly and leave no slivers. Curves stay curves where they can.

Folding is easy to get subtly wrong. So `check` draws each icon a second way, by stacking its layers as pixels, and compares the two. A difference is the finding `fold.mismatch`.
