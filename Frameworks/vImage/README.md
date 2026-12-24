# vImage

The public C interface of vImage for 64-bit macOS, with about half of it written; the rest is placeholders that stop
the program when called.

## What is here

- 12 headers, with the declarations the SDK fixes.
- 288 functions with behavior, in Swift, with no vector instructions of their own. The work is in the
  `vImagePrivate` module (`Private/Sources/vImagePrivate`), which uses nothing of the system and builds on Linux;
  `Sources` holds the C functions, each a few lines that check its arguments and call the module:
  - `Buffers.swift`: `vImageBuffer_Init`, copying, channel permutes, and three channels to four and back.
  - `Alpha.swift`: premultiplying and its reverse, and the blends.
  - `Conversion.swift`: between 8-bit, 16-bit, half and float pixels, the packed 16-bit formats, 1-, 2- and
    4-bit planes, channel extraction and overwriting, table lookups, flattening, and Y'CbCr 4:2:0 to ARGB.
  - `Convolution.swift`: convolution with integer and float kernels, with a bias, box and tent blurs, and
    separable kernels.
  - `Geometry.swift`: reflection, quarter turns, rotation, scaling, shears, and affine and perspective warps.
  - `Histogram.swift`: histograms, equalization, specification and contrast stretch.
  - `Morphology.swift`: dilate, erode, max and min.
  - `Transform.swift`: matrix multiplication, gamma, piecewise polynomials, lookup tables with and without
    interpolation, tables of several dimensions, and flood fill.
  - `ImageFormats.swift` and `ImageObjects.swift`: converters between `vImage_CGImageFormat`s and Core Video
    formats (`vImageConvert_AnyToAny`), buffers from and to `CGImage` and `CVPixelBuffer`, and
    `vImageCVImageFormat`. The module's `ImageFormats.swift` has the pixel work; what reads a colour space, an
    image or a pixel buffer is here.
- Three files of C, for what Swift can't say:
  - `Constants.c`: the exported matrices, which are data.
  - `ArrayParameters.c`: the two functions that take a pointer to arrays of floats.
  - `ReferenceCounts.c`: retain and release of converters and `vImageCVImageFormat`s, which Swift doesn't import.
- Placeholders for the other 298 functions (`Sources/Placeholders.m`).
- The four Y'CbCr matrices, with the values of ITU-R BT.601 and BT.709. `kvImageDecodeArray_16Q12Format` has no
  value yet.

## Behavior

- `vImageBuffer_Init` pads rows under 64 bytes to 16 bytes and longer rows to 128, and aligns the pixels the same
  way, as Apple's does; told not to allocate, it answers that alignment.
- A destination smaller than its source takes the source's top left corner. A source smaller than its destination
  is refused with `kvImageRoiLargerThanInputBuffer`, and by `vImageCopyBuffer` with `kvImageBufferSizeMismatch`.
- Premultiplied sums stop at 255, and flattening a premultiplied pixel takes a colour above its alpha as the alpha.
- The sRGB and BT.709 "forward" gamma curves go from the encoded value to the linear one.

## Differences

- Every operation is done pixel by pixel in floating point or exact integers, on one thread. Apple's results for blends, blurs,
  resampling and gamma can differ by one or two in 255; the tests allow for that where it happens.
- Scaling averages the source area under each destination pixel, and rotation, shears and warps interpolate between
  the four nearest pixels, whatever resampling filter is asked for. Apple's uses a Lanczos filter.
- A converter matches colour spaces by their model, gray or RGB. Between two RGB spaces, or from a Y'CbCr format's
  space to another, the colours are left as they are; RGB to gray uses the BT.709 weights. Apple's converts between
  the spaces.
- Converters and `vImageCVImageFormat`s are objects of classes of our own, counted by Core Foundation's retain and
  release as Apple's are.
- Temporary buffers that a caller passes are not used.

## Not implemented

155 of the conversions between pixel formats (among them the 16-bit and float ARGB orders, RGB to Y'CbCr, the 4:2:2
and 4:4:4 formats, and `vImageByteSwap_Planar16U`); `vImageBufferFill_*`; `vImageClipToAlpha_*`; the shears and
warps of the other pixel formats; resampling filters of the caller's (`vImageNewResamplingFilter` and the like);
`vImageRichardsonLucyDeConvolve_*`; `vImageEndsInContrastStretch_*`; the symmetric piecewise functions and
`vImagePiecewiseRational_PlanarF`; `vImagePNGDecompressionFilter`; blends with a permute; the lookup tables to 48,
64 and 128 bits; `vImageMatrixMultiply_Planar16S`, `vImageConvolveMultiKernel_ARGBFFFF`, the 16-bit separable
convolutions, `vImageMultiDimensionalInterpolatedLookupTable_Planar16Q12` and
`vImageMultidimensionalTable_Retain`; `vImageBuffer_GetSize`, `vImageCGImageFormat_IsEqual`, and the colour spaces
from primaries (`vImageCreateRGBColorSpaceWithPrimariesAndTransferFunction`,
`vImageCreateMonochromeColorSpaceWithWhitePointAndTransferFunction`).

## Checking

```sh
swift test --filter vImagePrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh vImage
Scripts/check-scaffold.py vImage
```

`Tests/main.m` holds for Apple's library too: compiled with `-DSYSTEM` and linked to Accelerate, it tests that.
