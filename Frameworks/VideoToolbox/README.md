# VideoToolbox

The C and Objective-C interface is declared in `include/VideoToolbox` and implemented in Swift, in
`Sources`: the functions with `@c`, the frame processor classes with `@objc @implementation`. The
portable behavior lives in `VideoToolboxPrivate` (`Private`): decoding, encoding, picture conversion and
rotation, motion estimation, frame storage and multi-pass bookkeeping, and the rules of frame processor parameters.

The headers declare every class, function, enumeration and constant of the macOS, iOS and iOS Simulator
SDKs of Xcode 27.3. The Swift API the SDK builds into the framework binary is in `Sources/Overlay`, which
the Swift package leaves out.

## Behavior

`VideoToolboxPrivate` codes and converts pictures with the `VideoCodec` and `PixelBuffers` modules of
[Media](https://github.com/PureSwift/Media) (MIT), over the FFmpeg libraries installed on the machine and
found with pkg-config. None of the types of either appear in its interface. The libraries are those of
macOS and Linux: elsewhere there are no codecs, and creating a session fails with
`kVTCouldNotFindVideoDecoderErr` or `kVTCouldNotFindVideoEncoderErr`.

- **Decompression** decodes what the installed libavcodec does, into the pixel format and size asked for.
- **Compression** encodes H.264, HEVC, JPEG and ProRes 422, as far as the installed libavcodec has the
  encoders. `VTCopyVideoEncoderList` lists those it has. H.264 can take several passes.
- **Pixel transfer and rotation** convert between the BGRA, gray and 4:2:0 formats of 8 and 10 bits, and
  between their matrices, ranges and sizes.
- **Motion estimation** compares blocks on the CPU.

## Not implemented

- Hardware codecs. No session reports hardware acceleration.
- The frame processors (frame rate conversion, motion blur, optical flow, temporal noise filter and the
  super resolution scalers). Their configurations report that they are unsupported, and
  `VTFrameProcessor` fails to start a session. Parameter objects check and keep their values.
- Conversion of HDR pictures' colors that needs tone mapping, which fails with
  `kVTPixelTransferNotSupportedErr`. The ICC profile and downsampling mode are kept without effect.
- HDR metadata generation: creating a session fails with `kVTCouldNotCreateInstanceErr`.
- RAW processing and media extensions: there are no RAW processors or extensions to find.
- Coding stereo pictures, as in MV-HEVC.

## Differences from the system's

- Decoded pictures of a stream that reorders them come in presentation order, and may come after
  `VTDecompressionSessionDecodeFrame` returns, where the system gives them in decode order at once.
- ProRes 422 decodes to a 4:2:0 format unless another one is asked for.
- Decompression sessions refuse some properties the system takes, among them
  `kVTDecompressionPropertyKey_PixelTransferProperties`, and ignore frame options.
- Compression sessions keep `kVTCompressionPropertyKey_RealTime` and other hints without effect, so
  H.264 and HEVC samples can lag their pictures by many frames. The quality is turned into a bit rate,
  the data rate limits only lower the average rate, and profile levels aren't enforced.
- H.264 and HEVC need even sizes of at least 16 pixels. The encoders behind them log to standard error.
- Frame silos stay in memory, and a file of multi-pass storage can't be opened again.
- `VTSessionCopySerializableProperties` succeeds for a session with nothing to serialize, where the
  system gives `kVTParameterErr` for pixel transfer, rotation and motion estimation.
- Processing with a `VTFrameProcessor` that has no session reports `VTFrameProcessorSessionNotStarted`,
  where the system reports no error.

## Deferred exports

The SDK's library also exports functions, constants and classes that no public header declares. They are
not part of the documented interface and are not implemented.

## Building and testing

```sh
brew install pkgconf ffmpeg
FRAMEWORK_TARGET=arm64-apple-macos15.0 Scripts/build-implemented-framework.sh VideoToolbox .build/frameworks
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh VideoToolbox
swift test --filter VideoToolboxPrivateTests
```

The declarations were written from the installed SDK's declarations and Apple's public
documentation. No Apple implementation source was used.
