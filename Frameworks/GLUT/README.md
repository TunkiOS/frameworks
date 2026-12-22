# GLUT

The public C and Objective-C interface of GLUT for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 16 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 182 functions (`Sources/Placeholders.m`).
- 10 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `ACCUM_OUTER_PRODUCT_2X2`, `ACCUM_OUTER_PRODUCT_3X3`, `ACCUM_OUTER_PRODUCT_4X4`, `ACCUM_SCALE_MATRIX_2X2`, `ACCUM_SCALE_MATRIX_3X3`, `ACCUM_SCALE_MATRIX_4X4`, `ADJOINT_2X2`, `ADJOINT_3X3`, `ADJOINT_4X4`, `AVAL`, `BACK`, `BACKst` and 105 more.
- Constants whose value could not be read here: `_gle_gc`, `glutBitmap8By13`, `glutBitmap9By15`, `glutBitmapHelvetica10`, `glutBitmapHelvetica12`, `glutBitmapHelvetica18`, `glutBitmapTimesRoman10`, `glutBitmapTimesRoman24`, `glutStrokeMonoRoman`, `glutStrokeRoman`.
- Declarations the SDK's stub does not export are declared only: `__smapDrawSphereMapMeshBack`, `__smapDrawSphereMapMeshSide`, `__smapValidateSphereMapMesh`, `bisecting_plane`, `draw_angle_style_back_cap`, `draw_angle_style_front_cap`, `draw_binorm_segment_c_and_edge_n`, `draw_binorm_segment_c_and_facet_n`, `draw_binorm_segment_edge_n`, `draw_binorm_segment_facet_n`, `draw_raw_style_end_cap`, `draw_round_style_cap_callback` and 26 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GLUT .build/scaffolds/GLUT
Scripts/check-scaffold.py GLUT
```
