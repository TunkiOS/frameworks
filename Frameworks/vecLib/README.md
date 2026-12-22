# vecLib

The public C and Objective-C interface of vecLib for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 39 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 2981 functions (`Sources/Placeholders.m`).

## What is not

- Inline functions, which compile into the program: `SparseCleanup`, `SparseConjugateGradient`, `SparseConvertFromCoordinate`, `SparseConvertFromOpaque`, `SparseCreatePreconditioner`, `SparseCreateSubfactor`, `SparseFactor`, `SparseGMRES`, `SparseGetConjugateTranspose`, `SparseGetStateSize_Complex_Double`, `SparseGetStateSize_Complex_Float`, `SparseGetStateSize_Double` and 41 more.
- Function-like macros: `SPARSE_CHECK_CONSISTENT_DS_MAT_IN_PLACE`, `SPARSE_CHECK_CONSISTENT_DS_MAT_OUT_PLACE`, `SPARSE_CHECK_CONSISTENT_DS_VEC_IN_PLACE`, `SPARSE_CHECK_CONSISTENT_DS_VEC_OUT_PLACE`, `SPARSE_CHECK_CONSISTENT_MAT_OUT_PLACE`, `SPARSE_CHECK_MATCH_SYMB_FACTOR`, `SPARSE_CHECK_VALID_MATRIX_STRUCTURE`, `SPARSE_CHECK_VALID_MATRIX_STRUCTURE_COMMON`, `SPARSE_CHECK_VALID_NUMERIC_FACTOR`, `SPARSE_CHECK_VALID_SYMBOLIC_FACTOR`, `SPARSE_CLOSED_ENUM`, `SPARSE_ENUM` and 10 more.
- Declarations the SDK's stub does not export are declared only: `_SPARSE_VARIANT`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh vecLib .build/scaffolds/vecLib
Scripts/check-scaffold.py vecLib
```
