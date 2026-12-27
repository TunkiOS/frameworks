# vecLib

The public C interface of vecLib for 64-bit macOS, with vDSP, vForce, Quadrature and the BLAS threading setting
written; the rest is placeholders that stop the program when called.

## What is here

- 39 headers, with the declarations the SDK fixes.
- 421 functions with behavior, in Swift, with no vector instructions of their own. The work is in the
  `vecLibPrivate` module (`Private/Sources/vecLibPrivate`), which uses nothing of the system but the C math library
  and builds on Linux; it is written once for both precisions. `Sources` holds the C functions, each a line or two
  that calls the module:
  - `Arithmetic.swift`: element-by-element arithmetic, limits, and conversions between number types.
  - `Reductions.swift`: sums, means, extremes, dot products, normalizing and zero crossings.
  - `Vectors.swift`: ramps, sorting, running and sliding sums, integration, interpolation, table lookups,
    polynomials, matrices and windows.
  - `Complex.swift`: complex vectors.
  - `Transforms.swift`: the Fourier and cosine transforms and their setups.
  - `Filters.swift`: biquad cascades for one and many channels, the two-pole two-zero filter, decimation and the
    two-dimensional filters.
  - `Force.swift`: the elementary functions over arrays.
  - `Quadrature.swift`: `quadrature_integrate`.
  - `Threading.swift`: `BLASSetThreading` and `BLASGetThreading`.
- The Swift sources don't import the headers (`SwiftWithoutHeaders`): they name each C function themselves, with the
  types the headers give it. `Tests/main.m` calls every one through the headers. Programs can import the headers as a
  module.
- Placeholders for the other 2560 functions (`Sources/Placeholders-*.m`, one file for each header).

## Behavior

- Results are those of the formulas in Apple's documentation, computed in double precision and rounded once. Apple's
  library sums in the element's own precision and in an order of its own, so sums, means, filters and products of
  single-precision data can differ in the last digits; the tests compare within a tolerance.
- The mean of nothing is not a number; the sum of nothing is 0.
- `vDSP_vclip`, `vDSP_vmax`, `vDSP_vmin`, `vDSP_vthr` and their magnitudes give NaN in single precision when either
  value is NaN; in double precision they give what the comparison leaves. With its bounds in the wrong order
  `vDSP_vclip` gives the high bound and `vDSP_vclipD` with unit strides the low one. Both were observed.
- A DFT setup is made for the lengths Apple's library makes one for (see `Fourier.accepts` in the module), and
  refused for the others.
- `quadrature_integrate` refuses the options Apple's refuses, with the same status.
- The options a sparse factorization has when it is given none, and the matrix that stands for none, are in the headers
  with the values of macOS 27.0, though the solvers aren't written.

## Differences

- Conversions to integers of values outside the integer's range keep the low bits of the whole number, and NaN
  gives 0. Apple's results for those differ from function to function and are documented as undefined.
- Where Apple's library gives different results for NaN depending on the element's place in the array (`vDSP_maxv`,
  `vDSP_minv`, `vDSP_vsort`), this one gives one result: comparisons with NaN are false.
- Apple's `vDSP_vmsb` skips elements when every stride is 3 or -3 (macOS 27.0); this one doesn't.
- `vDSP_normalize` takes the deviation from the differences to the mean. Apple's loses digits when the data is
  nearly constant, and then gives a different deviation.
- `quadrature_integrate` uses a 15-point Gauss-Kronrod rule for every integrator and bisects without
  extrapolation: `QUADRATURE_INTEGRATE_QNG` tries 1, 2 and 4 pieces; `QUADRATURE_INTEGRATE_QAG` ignores the number
  of points asked for once it has checked it; `QUADRATURE_INTEGRATE_QAGS` needs more intervals than Apple's for an
  integrand with a singularity, and reports `QUADRATURE_INTEGRATE_MAX_EVAL_ERROR` when it runs out. The error
  estimates and the number of evaluations differ from Apple's.
- A workspace given to `quadrature_integrate` is checked for size and not used.
- `BLASSetThreading` keeps the model and changes nothing else, as there is no BLAS here yet.
- The Fourier transforms take time proportional to N log N for powers of two and to N squared for other lengths.

## Not implemented

vDSP: the transforms with a temporary buffer (`vDSP_fft_zipt` and the like), of many signals (`vDSP_fftm_*`), in two
dimensions other than `vDSP_fft2d_zop`, of 3 or 5 times a power of two (`vDSP_fft3_zop`, `vDSP_fft5_zop`) and of fixed
size (`vDSP_FFT16_*`, `vDSP_FFT32_*`), `vDSP_DFT_CreateSetup` and `vDSP_DFT_zop`; changing a biquad setup after it is
made; the fixed-point and 24-bit operations; the integer vector operations (`vDSP_vaddi` and the like); complex
matrices, spectra and coherence (`vDSP_zmm*`, `vDSP_zaspec`, `vDSP_zcspec`, `vDSP_zcoher`, `vDSP_ztrans`);
`vDSP_wiener`, `vDSP_venvlp`, `vDSP_vgenp`, `vDSP_vqint`, `vDSP_vgathra`, `vDSP_zconv`, `vDSP_zrdesamp`,
`vDSP_zrdotpr`, `vDSP_dotpr2`, `vDSP_vrampmuladd2`, and the complex multiply-and-add family (`vDSP_zvma`,
`vDSP_zvcma`, `vDSP_zvsma`, `vDSP_zvmmaa`, `vDSP_zvmgsa`).

## What is not

- BLAS, LAPACK, the sparse solvers, BNNS, the big-number and vector-of-integer operations, and the 135 vDSP functions under "Not implemented" above: each is a placeholder that stops the program when called.
- Inline functions, which compile into the program: `SparseCleanup`, `SparseConjugateGradient`, `SparseConvertFromCoordinate`, `SparseConvertFromOpaque`, `SparseCreatePreconditioner`, `SparseCreateSubfactor`, `SparseFactor`, `SparseGMRES`, `SparseGetConjugateTranspose`, `SparseGetStateSize_Complex_Double`, `SparseGetStateSize_Complex_Float`, `SparseGetStateSize_Double` and 41 more.
- Function-like macros: `SPARSE_CHECK_CONSISTENT_DS_MAT_IN_PLACE`, `SPARSE_CHECK_CONSISTENT_DS_MAT_OUT_PLACE`, `SPARSE_CHECK_CONSISTENT_DS_VEC_IN_PLACE`, `SPARSE_CHECK_CONSISTENT_DS_VEC_OUT_PLACE`, `SPARSE_CHECK_CONSISTENT_MAT_OUT_PLACE`, `SPARSE_CHECK_MATCH_SYMB_FACTOR`, `SPARSE_CHECK_VALID_MATRIX_STRUCTURE`, `SPARSE_CHECK_VALID_MATRIX_STRUCTURE_COMMON`, `SPARSE_CHECK_VALID_NUMERIC_FACTOR`, `SPARSE_CHECK_VALID_SYMBOLIC_FACTOR`, `SPARSE_CLOSED_ENUM`, `SPARSE_ENUM` and 10 more.
- Declarations the SDK's stub does not export are declared only: `_SPARSE_VARIANT`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh vecLib
swift test --filter vecLibPrivateTests
Scripts/test-implemented-framework.sh vecLib
Scripts/check-scaffold.py vecLib
```

`Tests/main.m` also holds for the system's library: compile it with `-DSYSTEM -framework Accelerate` to run it there.
