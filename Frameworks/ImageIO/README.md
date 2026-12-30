# ImageIO

An implementation of [ImageIO](https://developer.apple.com/documentation/imageio): reading and writing files with images, and what those files
say of them. It exports the public C interface of the system's library for 64-bit macOS, and is built for Mac Catalyst and iOS too.

## What works

- **Reading** PNG, JPEG, GIF, TIFF, BMP, ICO, CUR and ICNS files, from data, URLs and data providers, whole or as their bytes come in.
- **Writing** PNG (animated too), JPEG, GIF, TIFF, BMP, ICO and ICNS files, to data, URLs and data consumers.
- **Properties** of files and images: Exif, TIFF, GPS, IPTC, JFIF, PNG and GIF, the resolution, the orientation and the name of the profile.
- **Metadata**: the tree of XMP tags, with paths, lists, structures and qualifiers; packets of XMP; and which tag says the same as which property.
- **Copying** a JPEG file with other metadata and the same pixels, to the byte (`CGImageDestinationCopyImageSource`).
- **Thumbnails**, made from the image, and turned the way it is shown.
- **Animation** of GIF and PNG files (`CGAnimateImageAtURLWithBlock`, `CGAnimateImageDataWithBlock`).

The formats, the metadata and the names of properties are in the module `ImageIOPrivate`, which needs no Apple framework. The sources here give
them the C interface, and make Core Graphics' images of their pixels.

| Package | License | Used for |
|---|---|---|
| [swift-jpeg](https://github.com/PureSwift/swift-jpeg) | MIT | The pixels of JPEG files |

`CGImageDestinationCreateWithDataConsumer` hands its bytes to `CGDataConsumerPutBytes`, which Core Graphics exports and no header declares.

## What is different

- There is no JPEG 2000, WebP, HEIF, AVIF, PDF, PSD, TGA, OpenEXR, ASTC, KTX, DDS or camera's raw format.
- Auxiliary data, gain maps and the thumbnails inside files are neither read nor written.
- TIFF files are never written with JPEG's compression; they aren't compressed then.
- The pixels of JPEG files and those of scaled images differ by a little, and so do the sizes of files.
- Core Graphics' public interface has no way to say which type of file an image is from, so `CGImageGetUTType` answers `NULL`.
- Fractions of Exif are kept as they are, where the system rounds some that come from metadata (0.01 becomes 0).
- A tag whose type doesn't suit its value, or whose namespace isn't known and comes without a prefix, isn't made. The system makes an empty one.
- Of a GIF or TIFF file that was cut off, the images that are whole are there. The system has none.
- An animation that is told to start behind the last image fails with -22140, and removing a member of a list works. Both stop the program with
  the system's library.
- An icon of 48 pixels at two to a point isn't written.

## What the headers leave out

- Function-like macros for availability (`IMAGEIO_AVAILABLE_…`, `GET_IMAGEIO_AVAIL_…`) and `IIO_BRIDGED_TYPE`.
- Exports that no public header declares, and any Swift interface. Three that SwiftUICore binds exist as placeholders (`Sources/PrivatePlaceholders.c`): two functions that stop the program, and an option key whose value is its own name, not the system's.

## Tests

`Private/Tests` tests the formats and the metadata, and `Tests/main.m` the public interface. The latter holds for the system's framework too:

```sh
swift test --filter ImageIOPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh ImageIO
clang -fobjc-arc Frameworks/ImageIO/Tests/main.m -framework ImageIO -framework Foundation -o .build/image-io-tests
Scripts/check-scaffold.py ImageIO
```
