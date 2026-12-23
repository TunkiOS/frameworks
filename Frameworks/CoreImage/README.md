# CoreImage

Images as recipes, contexts that compute their pixels, and filters, for 64-bit macOS. The declarations in
`include/CoreImage/` are those the SDK fixes. The CPU does all the work.

`Private/Sources/CoreImagePrivate` holds everything that needs no Objective-C, and builds on Linux: the tree an
image is made of and how it is rendered, transforms, resampling, blurs, compositing, the filters with their
inputs, bitmap formats, and the texts of colors and vectors. `Sources/` puts the classes on top of it.

## What is here

- `CIImage` from colors, bitmaps, Core Graphics images and layers, files, pixel buffers, surfaces, Metal
  textures and providers, with everything that is made from an image: transforms, orientations, cropping,
  clamping, compositing, alpha, color spaces, L\*a\*b\*, blurs and sampling.
- `CIContext`, which renders to memory, Core Graphics images and contexts, pixel buffers, surfaces, textures and
  files, and `CIRenderDestination` with its tasks.
- 63 built-in filters: the blend modes and compositing, color adjustments, sepia, monochrome, false color,
  posterize, Gaussian blur, sharpening, scaling, cropping, clamping, and transitions.
  `[CIFilter filterNamesInCategories:nil]` lists them.
- Filters of a program's own, registered constructors, filter generators, and image units with code.
- The built-in blend kernels, samplers, filter shapes, image processors (one or more outputs, and tiles) and
  accumulators.
- Barcode descriptors.

## What differs or is missing

- The other built-in filters. Their names aren't listed, and their constructors return nil.
- The Bars Swipe, Copy Machine, Flash, Mod, Page Curl and Ripple transitions are drawn as a dissolve.
- Kernels in source code or Metal libraries: nothing is compiled, and the constructors return nil.
- Detectors find nothing. RAW files can't be read, and `CIRAWFilter`'s constructors return nil (Apple's return a
  filter even for a file that isn't one).
- `autoAdjustmentFilters` is always empty.
- Gain maps, headroom beyond the number itself, brightness statistics, depth data and mattes have no effect.
- Metal and OpenGL do no work. Textures that only the GPU can reach can't be read or written, and OpenGL textures
  are empty.
- Pixel buffers of luma and chroma can't be read or written.
- Of the filters' metadata only the list of filters is written and read, not cropping and straightening.
- The attributes that tell which system version has a filter are absent.
- Files of filter generators have a format of their own. Image units without code aren't loaded.
- `CIKL_DEPRECATED`, `CI_GL_DEPRECATED`, `CI_GL_DEPRECATED_IOS` and `CI_GL_DEPRECATED_MAC` aren't defined.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreImage
swift test --filter CoreImagePrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreImage .build/scaffolds/CoreImage
Scripts/check-scaffold.py CoreImage
```

The public tests also pass over Apple's framework (macOS 27).
