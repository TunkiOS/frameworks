# CoreMedia

An implementation of [Core Media](https://developer.apple.com/documentation/coremedia): the times, buffers, descriptions and clocks that
pass between what reads, decodes and plays media. It exports the public C interface of the system's library for 64-bit macOS, and builds for
Mac Catalyst and iOS too.

## What works

- **Times**, ranges and mappings, with their arithmetic, rounding, descriptions and dictionaries.
- **Block buffers** over memory of the program, of an allocator, or of other buffers, and **memory pools**.
- **Sample buffers** with timing, sizes, attachments, output trimming and speed, data that becomes ready later, and audio buffer lists.
- **Format descriptions** of video, audio, text, time codes, metadata and layered video, and H.264 and HEVC parameter sets to and from them.
- **Queues**: simple ones, and buffer queues with order, triggers and validation.
- **Metadata** identifiers, and the registry of data types.
- **Tags**, their collections, and tagged buffer groups.
- **Clocks and timebases**, with conversion between them, timers and dispatch sources.

The rules are in the module `CoreMediaPrivate`, which needs no Apple framework. The sources here give them the C interface.

## What is different

- These stop the program: the functions that read and write the big-endian sample descriptions of QuickTime and ISO files, those that swap
  their bytes, the clocks of audio devices, and `CMAudioFormatDescriptionCreateSummary`.
- Tag collections can't be made from the description of layered video: that always fails with `kCMFormatDescriptionError_InvalidParameter`.
- When one change sets off several triggers of a buffer queue, their order can differ.
- Merging a metadata description with one of video fails, where the system's library returns no error.
- `CFCopyDescription` tells less of an object.
- The value of `kCMSampleAttachmentKey_SMPTE_ST_2094_50Data`, which macOS 27.3 adds, wasn't observed: it is the constant's own name.

## Tests

`Private/Tests` tests the rules, and `Tests/main.m` the public interface. The latter holds for the system's framework too:

```sh
swift test --filter CoreMediaPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreMedia
clang -fobjc-arc Frameworks/CoreMedia/Tests/main.m -framework CoreMedia -framework Foundation -o .build/core-media-tests
Scripts/check-scaffold.py CoreMedia
```

The numbers were observed on macOS 27.0, through the public interface.
