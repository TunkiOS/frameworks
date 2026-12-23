#pragma once
#include <os/availability.h>
#include <CoreGraphics/CGBase.h>
#include <ImageIO/ImageIOBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The dictionary of the properties that TIFF has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that GIF has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGIFDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that JFIF has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyJFIFDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that HEIF has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHEIFDictionary API_AVAILABLE(macos(13.0), ios(16.0));
/// The dictionary of the properties that HEICS has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHEICSDictionary API_AVAILABLE(macos(10.15), ios(13.0));
/// The dictionary of the properties that Exif has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that PNG has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that IPTC has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that GPS has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that raw files have.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyRawDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that CIFF has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that the maker Canon has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerCanonDictionary API_AVAILABLE(macos(10.5), ios(4.0));
/// The dictionary of the properties that the maker Nikon has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonDictionary API_AVAILABLE(macos(10.5), ios(4.0));
/// The dictionary of the properties that the maker Minolta has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerMinoltaDictionary API_AVAILABLE(macos(10.5), ios(4.0));
/// The dictionary of the properties that the maker Fuji has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerFujiDictionary API_AVAILABLE(macos(10.5), ios(4.0));
/// The dictionary of the properties that the maker Olympus has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerOlympusDictionary API_AVAILABLE(macos(10.5), ios(4.0));
/// The dictionary of the properties that the maker Pentax has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerPentaxDictionary API_AVAILABLE(macos(10.5), ios(4.0));
/// The dictionary of the properties that Photoshop has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageProperty8BIMDictionary API_AVAILABLE(macos(10.4), ios(4.0));
/// The dictionary of the properties that DNG has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGDictionary API_AVAILABLE(macos(10.5), ios(4.0));
/// The dictionary of the properties that Exif's additions for lenses have.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxDictionary API_AVAILABLE(macos(10.5), ios(4.0));
/// The dictionary of the properties that OpenEXR has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyOpenEXRDictionary API_AVAILABLE(macos(10.9), ios(11.3));
/// The dictionary of the properties that the maker Apple has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerAppleDictionary API_AVAILABLE(macos(10.10), ios(7.0));
/// The dictionary of the properties that the contents of the file have.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyFileContentsDictionary API_AVAILABLE(macos(10.13), ios(11.0));
/// The dictionary of the properties that WebP has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyWebPDictionary API_AVAILABLE(macos(11.0), ios(14.0));
/// The dictionary of the properties that AVIS has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyAVISDictionary API_AVAILABLE(macos(13.0), ios(16.0));
/// The dictionary of the properties that TGA has.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTGADictionary API_AVAILABLE(macos(11.0), ios(14.0));
/// The size of the file in bytes.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyFileSize API_AVAILABLE(macos(10.4), ios(4.0));
/// How many pixels an image is high.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPixelHeight API_AVAILABLE(macos(10.4), ios(4.0));
/// How many pixels an image is wide.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPixelWidth API_AVAILABLE(macos(10.4), ios(4.0));
/// The pixels per inch from top to bottom.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDPIHeight API_AVAILABLE(macos(10.4), ios(4.0));
/// The pixels per inch from side to side.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDPIWidth API_AVAILABLE(macos(10.4), ios(4.0));
/// The bits of each channel of a pixel.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDepth API_AVAILABLE(macos(10.4), ios(4.0));
/// Which side of the image is up, from 1 to 8.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyOrientation API_AVAILABLE(macos(10.4), ios(4.0));
/// Whether the pixels are floating-point numbers.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIsFloat API_AVAILABLE(macos(10.4), ios(4.0));
/// Whether the pixels are places in a table of colors.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIsIndexed API_AVAILABLE(macos(10.4), ios(4.0));
/// Whether the image has an alpha channel.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHasAlpha API_AVAILABLE(macos(10.4), ios(4.0));
/// The kind of colors, such as RGB.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyColorModel API_AVAILABLE(macos(10.4), ios(4.0));
/// The name of the ICC profile of the colors.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyProfileName API_AVAILABLE(macos(10.4), ios(4.0));
/// Which image stands for the file.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPrimaryImage API_AVAILABLE(macos(10.13), ios(11.0));
/// Red, green and blue.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyColorModelRGB API_AVAILABLE(macos(10.4), ios(4.0));
/// Gray alone.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyColorModelGray API_AVAILABLE(macos(10.4), ios(4.0));
/// Four inks: cyan, magenta, yellow and black.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyColorModelCMYK API_AVAILABLE(macos(10.4), ios(4.0));
/// Lightness and two opponent colors.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyColorModelLab API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: compression.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFCompression API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: photometric interpretation.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFPhotometricInterpretation API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: document name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFDocumentName API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: image description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFImageDescription API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: make.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFMake API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: model.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFModel API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: orientation.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFOrientation API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: XR esolution.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFXResolution API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: YR esolution.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFYResolution API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: XP osition.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFXPosition API_AVAILABLE(macos(14.4), ios(17.4));
/// TIFF: YP osition.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFYPosition API_AVAILABLE(macos(14.4), ios(17.4));
/// TIFF: resolution unit.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFResolutionUnit API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: software.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFSoftware API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: transfer function.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFTransferFunction API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: date time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFDateTime API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: artist.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFArtist API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: host computer.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFHostComputer API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: copyright.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFCopyright API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: white point.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFWhitePoint API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: primary chromaticities.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFPrimaryChromaticities API_AVAILABLE(macos(10.4), ios(4.0));
/// TIFF: tile width.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFTileWidth API_AVAILABLE(macos(10.11), ios(9.0));
/// TIFF: tile length.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTIFFTileLength API_AVAILABLE(macos(10.11), ios(9.0));
/// JFIF: version.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyJFIFVersion API_AVAILABLE(macos(10.4), ios(4.0));
/// JFIF: XD ensity.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyJFIFXDensity API_AVAILABLE(macos(10.4), ios(4.0));
/// JFIF: YD ensity.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyJFIFYDensity API_AVAILABLE(macos(10.4), ios(4.0));
/// JFIF: density unit.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyJFIFDensityUnit API_AVAILABLE(macos(10.4), ios(4.0));
/// JFIF: is progressive.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyJFIFIsProgressive API_AVAILABLE(macos(10.4), ios(4.0));
/// HEICS: loop count.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHEICSLoopCount API_AVAILABLE(macos(10.15), ios(13.0));
/// HEICS: delay time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHEICSDelayTime API_AVAILABLE(macos(10.15), ios(13.0));
/// HEICS: unclamped delay time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHEICSUnclampedDelayTime API_AVAILABLE(macos(10.15), ios(13.0));
/// HEICS: canvas pixel width.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHEICSCanvasPixelWidth API_AVAILABLE(macos(10.15), ios(13.0));
/// HEICS: canvas pixel height.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHEICSCanvasPixelHeight API_AVAILABLE(macos(10.15), ios(13.0));
/// HEICS: frame information array.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHEICSFrameInfoArray API_AVAILABLE(macos(10.15), ios(13.0));
/// Exif: exposure time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifExposureTime API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: FN umber.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFNumber API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: exposure program.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifExposureProgram API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: spectral sensitivity.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSpectralSensitivity API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: ISO speed ratings.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifISOSpeedRatings API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: OECF.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifOECF API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: sensitivity type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSensitivityType API_AVAILABLE(macos(10.9), ios(7.0));
/// Exif: standard output sensitivity.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifStandardOutputSensitivity API_AVAILABLE(macos(10.9), ios(7.0));
/// Exif: recommended exposure index.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifRecommendedExposureIndex API_AVAILABLE(macos(10.9), ios(7.0));
/// Exif: ISO speed.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifISOSpeed API_AVAILABLE(macos(10.9), ios(7.0));
/// Exif: ISO speed latitudeyyy.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifISOSpeedLatitudeyyy API_AVAILABLE(macos(10.9), ios(7.0));
/// Exif: ISO speed latitudezzz.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifISOSpeedLatitudezzz API_AVAILABLE(macos(10.9), ios(7.0));
/// Exif: version.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifVersion API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: date time original.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifDateTimeOriginal API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: date time digitized.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifDateTimeDigitized API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: offset time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifOffsetTime API_AVAILABLE(macos(10.15), ios(13.0));
/// Exif: offset time original.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifOffsetTimeOriginal API_AVAILABLE(macos(10.15), ios(13.0));
/// Exif: offset time digitized.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifOffsetTimeDigitized API_AVAILABLE(macos(10.15), ios(13.0));
/// Exif: components configuration.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifComponentsConfiguration API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: compressed bits per pixel.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifCompressedBitsPerPixel API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: shutter speed value.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifShutterSpeedValue API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: aperture value.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifApertureValue API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: brightness value.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifBrightnessValue API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: exposure bias value.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifExposureBiasValue API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: most aperture value.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifMaxApertureValue API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: subject distance.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSubjectDistance API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: metering mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifMeteringMode API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: light source.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifLightSource API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: flash.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFlash API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: focal length.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFocalLength API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: subject area.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSubjectArea API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: maker note.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifMakerNote API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: user comment.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifUserComment API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: subsec time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSubsecTime API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: subsec time original.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSubsecTimeOriginal API_AVAILABLE(macos(10.11), ios(10.0));
/// Exif: subsec time digitized.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSubsecTimeDigitized API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: flash pix version.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFlashPixVersion API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: color space.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifColorSpace API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: pixel XD imension.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifPixelXDimension API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: pixel YD imension.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifPixelYDimension API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: related sound file.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifRelatedSoundFile API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: flash energy.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFlashEnergy API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: spatial frequency response.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSpatialFrequencyResponse API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: focal plane XR esolution.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFocalPlaneXResolution API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: focal plane YR esolution.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFocalPlaneYResolution API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: focal plane resolution unit.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFocalPlaneResolutionUnit API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: subject location.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSubjectLocation API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: exposure index.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifExposureIndex API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: sensing method.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSensingMethod API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: file source.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFileSource API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: scene type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSceneType API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: CFA pattern.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifCFAPattern API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: custom rendered.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifCustomRendered API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: exposure mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifExposureMode API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: white balance.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifWhiteBalance API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: digital zoom ratio.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifDigitalZoomRatio API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: focal len in 35mmFilm.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifFocalLenIn35mmFilm API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: scene capture type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSceneCaptureType API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: gain control.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifGainControl API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: contrast.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifContrast API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: saturation.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSaturation API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: sharpness.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSharpness API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: device setting description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifDeviceSettingDescription API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: subject dist range.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSubjectDistRange API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: image unique identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifImageUniqueID API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: camera owner name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifCameraOwnerName API_AVAILABLE(macos(10.7), ios(5.0));
/// Exif: body serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifBodySerialNumber API_AVAILABLE(macos(10.7), ios(5.0));
/// Exif: lens specification.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifLensSpecification API_AVAILABLE(macos(10.7), ios(5.0));
/// Exif: lens make.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifLensMake API_AVAILABLE(macos(10.7), ios(5.0));
/// Exif: lens model.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifLensModel API_AVAILABLE(macos(10.7), ios(5.0));
/// Exif: lens serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifLensSerialNumber API_AVAILABLE(macos(10.7), ios(5.0));
/// Exif: gamma.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifGamma API_AVAILABLE(macos(10.4), ios(4.0));
/// Exif: composite image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifCompositeImage API_AVAILABLE(macos(10.15.1), ios(13.1));
/// Exif: source image number of composite image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSourceImageNumberOfCompositeImage API_AVAILABLE(macos(10.15.1), ios(13.1));
/// Exif: source exposure times of composite image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSourceExposureTimesOfCompositeImage API_AVAILABLE(macos(10.15.1), ios(13.1));
/// Exif: subsec time orginal.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifSubsecTimeOrginal API_DEPRECATED("No longer supported.", macos(10.4, 10.11), ios(4.0, 10.0));
/// Exif, for lenses: lens information.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxLensInfo API_AVAILABLE(macos(10.5), ios(4.0));
/// Exif, for lenses: lens model.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxLensModel API_AVAILABLE(macos(10.5), ios(4.0));
/// Exif, for lenses: serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxSerialNumber API_AVAILABLE(macos(10.5), ios(4.0));
/// Exif, for lenses: lens identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxLensID API_AVAILABLE(macos(10.5), ios(4.0));
/// Exif, for lenses: lens serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxLensSerialNumber API_AVAILABLE(macos(10.5), ios(4.0));
/// Exif, for lenses: image number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxImageNumber API_AVAILABLE(macos(10.5), ios(4.0));
/// Exif, for lenses: flash compensation.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxFlashCompensation API_AVAILABLE(macos(10.5), ios(4.0));
/// Exif, for lenses: owner name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxOwnerName API_AVAILABLE(macos(10.5), ios(4.0));
/// Exif, for lenses: firmware.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyExifAuxFirmware API_AVAILABLE(macos(10.5), ios(4.0));
/// GIF: loop count.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGIFLoopCount API_AVAILABLE(macos(10.4), ios(4.0));
/// GIF: delay time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGIFDelayTime API_AVAILABLE(macos(10.4), ios(4.0));
/// GIF: image color map.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGIFImageColorMap API_AVAILABLE(macos(10.4), ios(4.0));
/// GIF: has global color map.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGIFHasGlobalColorMap API_AVAILABLE(macos(10.4), ios(4.0));
/// GIF: unclamped delay time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGIFUnclampedDelayTime API_AVAILABLE(macos(10.7), ios(4.0));
/// GIF: canvas pixel width.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGIFCanvasPixelWidth API_AVAILABLE(macos(10.15), ios(13.0));
/// GIF: canvas pixel height.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGIFCanvasPixelHeight API_AVAILABLE(macos(10.15), ios(13.0));
/// GIF: frame information array.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGIFFrameInfoArray API_AVAILABLE(macos(10.15), ios(13.0));
/// PNG: author.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGAuthor API_AVAILABLE(macos(10.7), ios(5.0));
/// PNG: chromaticities.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGChromaticities API_AVAILABLE(macos(10.4), ios(4.0));
/// PNG: comment.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGComment API_AVAILABLE(macos(10.14), ios(12.0));
/// PNG: copyright.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGCopyright API_AVAILABLE(macos(10.7), ios(5.0));
/// PNG: creation time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGCreationTime API_AVAILABLE(macos(10.7), ios(5.0));
/// PNG: description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGDescription API_AVAILABLE(macos(10.7), ios(5.0));
/// PNG: disclaimer.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGDisclaimer API_AVAILABLE(macos(10.14), ios(12.0));
/// PNG: gamma.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGGamma API_AVAILABLE(macos(10.4), ios(4.0));
/// PNG: interlace type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGInterlaceType API_AVAILABLE(macos(10.4), ios(4.0));
/// PNG: modification time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGModificationTime API_AVAILABLE(macos(10.7), ios(5.0));
/// PNG: software.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGSoftware API_AVAILABLE(macos(10.7), ios(5.0));
/// PNG: source.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGSource API_AVAILABLE(macos(10.14), ios(12.0));
/// PNG: s RGB intent.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGsRGBIntent API_AVAILABLE(macos(10.4), ios(4.0));
/// PNG: title.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGTitle API_AVAILABLE(macos(10.7), ios(5.0));
/// PNG: warning.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGWarning API_AVAILABLE(macos(10.14), ios(12.0));
/// PNG: XP ixels per meter.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGXPixelsPerMeter API_AVAILABLE(macos(10.4), ios(4.0));
/// PNG: YP ixels per meter.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGYPixelsPerMeter API_AVAILABLE(macos(10.4), ios(4.0));
/// PNG: pixels aspect ratio.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGPixelsAspectRatio API_AVAILABLE(macos(12.0), ios(15.0));
/// APNG: loop count.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyAPNGLoopCount API_AVAILABLE(macos(10.10), ios(8.0));
/// APNG: delay time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyAPNGDelayTime API_AVAILABLE(macos(10.10), ios(8.0));
/// APNG: unclamped delay time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyAPNGUnclampedDelayTime API_AVAILABLE(macos(10.10), ios(8.0));
/// APNG: frame information array.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyAPNGFrameInfoArray API_AVAILABLE(macos(10.15), ios(13.0));
/// APNG: canvas pixel width.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyAPNGCanvasPixelWidth API_AVAILABLE(macos(10.15), ios(13.0));
/// APNG: canvas pixel height.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyAPNGCanvasPixelHeight API_AVAILABLE(macos(10.15), ios(13.0));
/// WebP: loop count.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyWebPLoopCount API_AVAILABLE(macos(11.0), ios(14.0));
/// WebP: delay time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyWebPDelayTime API_AVAILABLE(macos(11.0), ios(14.0));
/// WebP: unclamped delay time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyWebPUnclampedDelayTime API_AVAILABLE(macos(11.0), ios(14.0));
/// WebP: frame information array.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyWebPFrameInfoArray API_AVAILABLE(macos(11.0), ios(14.0));
/// WebP: canvas pixel width.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyWebPCanvasPixelWidth API_AVAILABLE(macos(11.0), ios(14.0));
/// WebP: canvas pixel height.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyWebPCanvasPixelHeight API_AVAILABLE(macos(11.0), ios(14.0));
/// GPS: version.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSVersion API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: latitude reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSLatitudeRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: latitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSLatitude API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: longitude reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSLongitudeRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: longitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSLongitude API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: altitude reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSAltitudeRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: altitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSAltitude API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: time stamp.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSTimeStamp API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: satellites.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSSatellites API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: status.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSStatus API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: measure mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSMeasureMode API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: DOP.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDOP API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: speed reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSSpeedRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: speed.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSSpeed API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: track reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSTrackRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: track.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSTrack API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: image direction reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSImgDirectionRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: image direction.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSImgDirection API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: map datum.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSMapDatum API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: destination latitude reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDestLatitudeRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: destination latitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDestLatitude API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: destination longitude reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDestLongitudeRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: destination longitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDestLongitude API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: destination bearing reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDestBearingRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: destination bearing.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDestBearing API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: destination distance reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDestDistanceRef API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: destination distance.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDestDistance API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: processing method.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSProcessingMethod API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: area information.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSAreaInformation API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: date stamp.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDateStamp API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: differental.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSDifferental API_AVAILABLE(macos(10.4), ios(4.0));
/// GPS: HP ositioning error.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGPSHPositioningError API_AVAILABLE(macos(10.10), ios(8.0));
/// IPTC: object type reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCObjectTypeReference API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: object attribute reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCObjectAttributeReference API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: object name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCObjectName API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: edit status.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCEditStatus API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: editorial update.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCEditorialUpdate API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: urgency.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCUrgency API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: subject reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCSubjectReference API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: category.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCCategory API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: supplemental category.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCSupplementalCategory API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: fixture identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCFixtureIdentifier API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: keywords.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCKeywords API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: content location code.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContentLocationCode API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: content location name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContentLocationName API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: release date.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCReleaseDate API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: release time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCReleaseTime API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: expiration date.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExpirationDate API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: expiration time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExpirationTime API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: special instructions.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCSpecialInstructions API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: action advised.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCActionAdvised API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: reference service.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCReferenceService API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: reference date.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCReferenceDate API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: reference number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCReferenceNumber API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: date created.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCDateCreated API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: time created.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCTimeCreated API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: digital creation date.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCDigitalCreationDate API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: digital creation time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCDigitalCreationTime API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: originating program.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCOriginatingProgram API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: program version.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCProgramVersion API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: object cycle.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCObjectCycle API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: byline.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCByline API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: byline title.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCBylineTitle API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: city.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCCity API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: sub location.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCSubLocation API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: province state.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCProvinceState API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: country primary location code.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCCountryPrimaryLocationCode API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: country primary location name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCCountryPrimaryLocationName API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: original transmission reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCOriginalTransmissionReference API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: headline.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCHeadline API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: credit.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCCredit API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: source.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCSource API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: copyright notice.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCCopyrightNotice API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: contact.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContact API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: caption abstract.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCCaptionAbstract API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: writer editor.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCWriterEditor API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: image type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCImageType API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: image orientation.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCImageOrientation API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: language identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCLanguageIdentifier API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: star rating.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCStarRating API_AVAILABLE(macos(10.4), ios(4.0));
/// IPTC: creator contact information.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCCreatorContactInfo API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC: rights usage terms.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCRightsUsageTerms API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC: scene.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCScene API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC, extension: about vocabulary term.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtAboutCvTerm API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: about vocabulary term vocabulary identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtAboutCvTermCvId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: about vocabulary term identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtAboutCvTermId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: about vocabulary term name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtAboutCvTermName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: about vocabulary term refined about.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtAboutCvTermRefinedAbout API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: additional model information.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtAddlModelInfo API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork or object.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkOrObject API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork circa date created.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkCircaDateCreated API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork content description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkContentDescription API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork contribution description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkContributionDescription API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork copyright notice.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkCopyrightNotice API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork creator.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkCreator API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork creator identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkCreatorID API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork copyright owner identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkCopyrightOwnerID API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork copyright owner name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkCopyrightOwnerName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork licensor identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkLicensorID API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork licensor name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkLicensorName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork date created.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkDateCreated API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork physical description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkPhysicalDescription API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork source.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkSource API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork source inventory no.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkSourceInventoryNo API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork source inv URL.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkSourceInvURL API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork style period.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkStylePeriod API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: artwork title.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtArtworkTitle API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: audio bitrate.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtAudioBitrate API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: audio bitrate mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtAudioBitrateMode API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: audio channel count.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtAudioChannelCount API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: circa date created.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtCircaDateCreated API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: container format.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtContainerFormat API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: container format identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtContainerFormatIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: container format name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtContainerFormatName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: contributor.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtContributor API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: contributor identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtContributorIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: contributor name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtContributorName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: contributor role.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtContributorRole API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: copyright year.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtCopyrightYear API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: creator.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtCreator API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: creator identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtCreatorIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: creator name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtCreatorName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: creator role.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtCreatorRole API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: controlled vocabulary term.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtControlledVocabularyTerm API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: data on screen.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDataOnScreen API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: data on screen region.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDataOnScreenRegion API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: data on screen region d.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDataOnScreenRegionD API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: data on screen region h.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDataOnScreenRegionH API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: data on screen region text.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDataOnScreenRegionText API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: data on screen region unit.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDataOnScreenRegionUnit API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: data on screen region w.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDataOnScreenRegionW API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: data on screen region x.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDataOnScreenRegionX API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: data on screen region y.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDataOnScreenRegionY API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: digital image GUID.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDigitalImageGUID API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: digital source file type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDigitalSourceFileType API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: digital source type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDigitalSourceType API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: dopesheet.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDopesheet API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: dopesheet link.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDopesheetLink API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: dopesheet link link.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDopesheetLinkLink API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: dopesheet link link qualifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtDopesheetLinkLinkQualifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: embedded encoded rights expression.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtEmbdEncRightsExpr API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: embedded encoded rights expression.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtEmbeddedEncodedRightsExpr API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: embedded encoded rights expression type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtEmbeddedEncodedRightsExprType API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: embedded encoded rights expression language identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtEmbeddedEncodedRightsExprLangID API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: episode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtEpisode API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: episode identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtEpisodeIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: episode name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtEpisodeName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: episode number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtEpisodeNumber API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: event.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtEvent API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: shown event.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtShownEvent API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: shown event identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtShownEventIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: shown event name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtShownEventName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: external metadata link.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtExternalMetadataLink API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: feed identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtFeedIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: genre.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtGenre API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: genre vocabulary identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtGenreCvId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: genre vocabulary term identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtGenreCvTermId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: genre vocabulary term name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtGenreCvTermName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: genre vocabulary term refined about.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtGenreCvTermRefinedAbout API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: headline.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtHeadline API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: IPTC last edited.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtIPTCLastEdited API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: linked encoded rights expression.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLinkedEncRightsExpr API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: linked encoded rights expression.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLinkedEncodedRightsExpr API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: linked encoded rights expression type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLinkedEncodedRightsExprType API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: linked encoded rights expression language identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLinkedEncodedRightsExprLangID API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location created.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationCreated API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location city.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationCity API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location country code.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationCountryCode API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location country name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationCountryName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location GPS altitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationGPSAltitude API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location GPS latitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationGPSLatitude API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location GPS longitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationGPSLongitude API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location location identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationLocationId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location location name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationLocationName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location province state.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationProvinceState API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location sublocation.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationSublocation API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location world region.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationWorldRegion API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: location shown.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtLocationShown API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: most available height.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtMaxAvailHeight API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: most available width.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtMaxAvailWidth API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: model age.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtModelAge API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: organisation in image code.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtOrganisationInImageCode API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: organisation in image name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtOrganisationInImageName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person heard.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonHeard API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person heard identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonHeardIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person heard name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonHeardName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImage API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image with details.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImageWDetails API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image characteristic.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImageCharacteristic API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image vocabulary term vocabulary identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImageCvTermCvId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image vocabulary term identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImageCvTermId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image vocabulary term name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImageCvTermName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image vocabulary term refined about.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImageCvTermRefinedAbout API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImageDescription API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImageId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: person in image name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPersonInImageName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: product in image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtProductInImage API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: product in image description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtProductInImageDescription API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: product in image GTIN.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtProductInImageGTIN API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: product in image name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtProductInImageName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: publication event.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPublicationEvent API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: publication event date.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPublicationEventDate API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: publication event identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPublicationEventIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: publication event name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtPublicationEventName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRating API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRatingRegion API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region city.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionCity API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region country code.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionCountryCode API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region country name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionCountryName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region GPS altitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionGPSAltitude API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region GPS latitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionGPSLatitude API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region GPS longitude.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionGPSLongitude API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region location identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionLocationId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region location name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionLocationName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region province state.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionProvinceState API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region sublocation.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionSublocation API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating region world region.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingRegionWorldRegion API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating scale most value.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingScaleMaxValue API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating scale least value.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingScaleMinValue API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating source link.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingSourceLink API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating value.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingValue API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: rating value logo link.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRatingValueLogoLink API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: registry identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRegistryID API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: registry entry role.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRegistryEntryRole API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: registry item identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRegistryItemID API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: registry organisation identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtRegistryOrganisationID API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: release ready.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtReleaseReady API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: season.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSeason API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: season identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSeasonIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: season name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSeasonName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: season number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSeasonNumber API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: series.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSeries API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: series identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSeriesIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: series name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSeriesName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: storyline identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtStorylineIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: stream ready.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtStreamReady API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: style period.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtStylePeriod API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: supply chain source.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSupplyChainSource API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: supply chain source identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSupplyChainSourceIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: supply chain source name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtSupplyChainSourceName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: temporal coverage.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtTemporalCoverage API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: temporal coverage from.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtTemporalCoverageFrom API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: temporal coverage to.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtTemporalCoverageTo API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: transcript.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtTranscript API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: transcript link.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtTranscriptLink API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: transcript link link.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtTranscriptLinkLink API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: transcript link link qualifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtTranscriptLinkLinkQualifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: video bitrate.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtVideoBitrate API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: video bitrate mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtVideoBitrateMode API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: video display aspect ratio.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtVideoDisplayAspectRatio API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: video encoding profile.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtVideoEncodingProfile API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: video shot type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtVideoShotType API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: video shot type identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtVideoShotTypeIdentifier API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: video shot type name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtVideoShotTypeName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: video streams count.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtVideoStreamsCount API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: visual color.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtVisualColor API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: workflow tag.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtWorkflowTag API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: workflow tag vocabulary identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtWorkflowTagCvId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: workflow tag vocabulary term identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtWorkflowTagCvTermId API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: workflow tag vocabulary term name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtWorkflowTagCvTermName API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, extension: workflow tag vocabulary term refined about.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCExtWorkflowTagCvTermRefinedAbout API_AVAILABLE(macos(10.13.4), ios(11.3));
/// IPTC, contact: city.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContactInfoCity API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC, contact: country.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContactInfoCountry API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC, contact: address.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContactInfoAddress API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC, contact: postal code.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContactInfoPostalCode API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC, contact: state province.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContactInfoStateProvince API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC, contact: emails.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContactInfoEmails API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC, contact: phones.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContactInfoPhones API_AVAILABLE(macos(10.6), ios(4.0));
/// IPTC, contact: web URLs.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyIPTCContactInfoWebURLs API_AVAILABLE(macos(10.6), ios(4.0));
/// Photoshop: layer names.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageProperty8BIMLayerNames API_AVAILABLE(macos(10.4), ios(4.0));
/// Photoshop: version.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageProperty8BIMVersion API_AVAILABLE(macos(10.10), ios(8.0));
/// DNG: version.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGVersion API_AVAILABLE(macos(10.5), ios(4.0));
/// DNG: backward version.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBackwardVersion API_AVAILABLE(macos(10.5), ios(4.0));
/// DNG: unique camera model.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGUniqueCameraModel API_AVAILABLE(macos(10.5), ios(4.0));
/// DNG: localized camera model.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGLocalizedCameraModel API_AVAILABLE(macos(10.5), ios(4.0));
/// DNG: camera serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCameraSerialNumber API_AVAILABLE(macos(10.5), ios(4.0));
/// DNG: lens information.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGLensInfo API_AVAILABLE(macos(10.5), ios(4.0));
/// DNG: black level.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBlackLevel API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: white level.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGWhiteLevel API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: calibration illuminant 1.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCalibrationIlluminant1 API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: calibration illuminant 2.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCalibrationIlluminant2 API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: color matrix 1.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGColorMatrix1 API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: color matrix 2.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGColorMatrix2 API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: camera calibration 1.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCameraCalibration1 API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: camera calibration 2.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCameraCalibration2 API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: as shot neutral.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGAsShotNeutral API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: as shot white XY.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGAsShotWhiteXY API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: baseline exposure.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBaselineExposure API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: baseline noise.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBaselineNoise API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: baseline sharpness.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBaselineSharpness API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: private data.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGPrivateData API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: camera calibration signature.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCameraCalibrationSignature API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: profile calibration signature.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileCalibrationSignature API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: noise profile.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGNoiseProfile API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: warp rectilinear.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGWarpRectilinear API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: warp fisheye.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGWarpFisheye API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: fix vignette radial.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGFixVignetteRadial API_AVAILABLE(macos(10.12), ios(10.0));
/// DNG: active area.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGActiveArea API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: analog balance.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGAnalogBalance API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: anti alias strength.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGAntiAliasStrength API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: as shot ICC profile.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGAsShotICCProfile API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: as shot pre profile matrix.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGAsShotPreProfileMatrix API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: as shot profile name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGAsShotProfileName API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: baseline exposure offset.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBaselineExposureOffset API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: bayer green split.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBayerGreenSplit API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: best quality scale.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBestQualityScale API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: black level delta h.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBlackLevelDeltaH API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: black level delta v.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBlackLevelDeltaV API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: black level repeat dim.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGBlackLevelRepeatDim API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: CFA layout.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCFALayout API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: CFA plane color.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCFAPlaneColor API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: chroma blur radius.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGChromaBlurRadius API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: colorimetric reference.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGColorimetricReference API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: current ICC profile.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCurrentICCProfile API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: current pre profile matrix.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGCurrentPreProfileMatrix API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: default black render.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGDefaultBlackRender API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: default crop origin.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGDefaultCropOrigin API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: default crop size.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGDefaultCropSize API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: default scale.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGDefaultScale API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: default user crop.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGDefaultUserCrop API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: extra camera profiles.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGExtraCameraProfiles API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: forward matrix 1.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGForwardMatrix1 API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: forward matrix 2.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGForwardMatrix2 API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: linearization table.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGLinearizationTable API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: linear response limit.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGLinearResponseLimit API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: maker note safety.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGMakerNoteSafety API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: masked areas.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGMaskedAreas API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: new raw image digest.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGNewRawImageDigest API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: noise reduction applied.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGNoiseReductionApplied API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: opcode list 1.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGOpcodeList1 API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: opcode list 2.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGOpcodeList2 API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: opcode list 3.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGOpcodeList3 API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: original best quality final size.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGOriginalBestQualityFinalSize API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: original default crop size.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGOriginalDefaultCropSize API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: original default final size.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGOriginalDefaultFinalSize API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: original raw file data.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGOriginalRawFileData API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: original raw file digest.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGOriginalRawFileDigest API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: original raw file name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGOriginalRawFileName API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: preview application name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGPreviewApplicationName API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: preview application version.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGPreviewApplicationVersion API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: preview color space.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGPreviewColorSpace API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: preview date time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGPreviewDateTime API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: preview settings digest.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGPreviewSettingsDigest API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: preview settings name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGPreviewSettingsName API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile copyright.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileCopyright API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile embed policy.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileEmbedPolicy API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile hue saturation map data 1.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileHueSatMapData1 API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile hue saturation map data 2.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileHueSatMapData2 API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile hue saturation map dimensions.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileHueSatMapDims API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile hue saturation map encoding.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileHueSatMapEncoding API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile look table data.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileLookTableData API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile look table dimensions.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileLookTableDims API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile look table encoding.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileLookTableEncoding API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileName API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: profile tone curve.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGProfileToneCurve API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: raw data unique identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGRawDataUniqueID API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: raw image digest.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGRawImageDigest API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: raw to preview gain.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGRawToPreviewGain API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: reduction matrix 1.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGReductionMatrix1 API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: reduction matrix 2.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGReductionMatrix2 API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: row interleave factor.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGRowInterleaveFactor API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: shadow scale.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGShadowScale API_AVAILABLE(macos(10.14), ios(12.0));
/// DNG: sub tile block size.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyDNGSubTileBlockSize API_AVAILABLE(macos(10.14), ios(12.0));
/// CIFF: description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFDescription API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: firmware.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFFirmware API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: owner name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFOwnerName API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: image name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFImageName API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: image file name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFImageFileName API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: release method.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFReleaseMethod API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: release timing.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFReleaseTiming API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: record identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFRecordID API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: self timing time.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFSelfTimingTime API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: camera serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFCameraSerialNumber API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: image serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFImageSerialNumber API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: continuous drive.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFContinuousDrive API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: focus mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFFocusMode API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: metering mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFMeteringMode API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: shooting mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFShootingMode API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: lens model.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFLensModel API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: lens most MM.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFLensMaxMM API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: lens least MM.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFLensMinMM API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: white balance index.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFWhiteBalanceIndex API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: flash exposure comp.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFFlashExposureComp API_AVAILABLE(macos(10.5), ios(4.0));
/// CIFF: measured EV.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyCIFFMeasuredEV API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: ISO setting.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonISOSetting API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: color mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonColorMode API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: quality.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonQuality API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: white balance mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonWhiteBalanceMode API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: sharpen mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonSharpenMode API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: focus mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonFocusMode API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: flash setting.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonFlashSetting API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: ISO selection.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonISOSelection API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: flash exposure comp.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonFlashExposureComp API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: image adjustment.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonImageAdjustment API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: lens adapter.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonLensAdapter API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: lens type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonLensType API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: lens information.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonLensInfo API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: focus distance.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonFocusDistance API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: digital zoom.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonDigitalZoom API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: shooting mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonShootingMode API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: camera serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonCameraSerialNumber API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Nikon: shutter count.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerNikonShutterCount API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Canon: owner name.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerCanonOwnerName API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Canon: camera serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerCanonCameraSerialNumber API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Canon: image serial number.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerCanonImageSerialNumber API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Canon: flash exposure comp.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerCanonFlashExposureComp API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Canon: continuous drive.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerCanonContinuousDrive API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Canon: lens model.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerCanonLensModel API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Canon: firmware.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerCanonFirmware API_AVAILABLE(macos(10.5), ios(4.0));
/// Maker Canon: aspect ratio information.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyMakerCanonAspectRatioInfo API_AVAILABLE(macos(10.5), ios(4.0));
/// OpenEXR: compression.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyOpenEXRCompression API_AVAILABLE(macos(13.0), ios(16.1));
/// OpenEXR: aspect ratio.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyOpenEXRAspectRatio API_AVAILABLE(macos(10.9), ios(11.3));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(closed))) CGImagePropertyOrientation : uint32_t;
/// Where the first row and the first column of an image belong.
typedef enum CGImagePropertyOrientation CGImagePropertyOrientation;

enum CGImagePropertyOrientation : uint32_t {
    /// The pixels are as they are to be shown.
    kCGImagePropertyOrientationUp = 1,
    /// Left and right are changed.
    kCGImagePropertyOrientationUpMirrored,
    /// The image stands on its head.
    kCGImagePropertyOrientationDown,
    /// Top and bottom are changed.
    kCGImagePropertyOrientationDownMirrored,
    /// Rows are columns.
    kCGImagePropertyOrientationLeftMirrored,
    /// The image has to be turned a quarter clockwise.
    kCGImagePropertyOrientationRight,
    /// Rows are columns, both from the other end.
    kCGImagePropertyOrientationRightMirrored,
    /// The image has to be turned a quarter counterclockwise.
    kCGImagePropertyOrientationLeft
};
#else
/// Where the first row and the first column of an image belong.
typedef uint32_t CGImagePropertyOrientation;

enum {
    /// The pixels are as they are to be shown.
    kCGImagePropertyOrientationUp = 1,
    /// Left and right are changed.
    kCGImagePropertyOrientationUpMirrored,
    /// The image stands on its head.
    kCGImagePropertyOrientationDown,
    /// Top and bottom are changed.
    kCGImagePropertyOrientationDownMirrored,
    /// Rows are columns.
    kCGImagePropertyOrientationLeftMirrored,
    /// The image has to be turned a quarter clockwise.
    kCGImagePropertyOrientationRight,
    /// Rows are columns, both from the other end.
    kCGImagePropertyOrientationRightMirrored,
    /// The image has to be turned a quarter counterclockwise.
    kCGImagePropertyOrientationLeft
};
#endif
/// TGA: compression.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyTGACompression API_AVAILABLE(macos(11.0), ios(14.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(closed))) CGImagePropertyTGACompression : uint32_t;
/// How a TGA file is packed.
typedef enum CGImagePropertyTGACompression CGImagePropertyTGACompression;

enum CGImagePropertyTGACompression : uint32_t {
    /// Not at all.
    kCGImageTGACompressionNone = 0,
    /// Runs of one color are written once.
    kCGImageTGACompressionRLE
};
#else
/// How a TGA file is packed.
typedef uint32_t CGImagePropertyTGACompression;

enum {
    /// Not at all.
    kCGImageTGACompressionNone = 0,
    /// Runs of one color are written once.
    kCGImageTGACompressionRLE
};
#endif
/// PNG: compression filter.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGCompressionFilter API_AVAILABLE(macos(10.11), ios(9.0));

#define IMAGEIO_PNG_NO_FILTERS 0x00
#define IMAGEIO_PNG_FILTER_NONE 0x08
#define IMAGEIO_PNG_FILTER_SUB 0x10
#define IMAGEIO_PNG_FILTER_UP 0x20
#define IMAGEIO_PNG_FILTER_AVG 0x40
#define IMAGEIO_PNG_FILTER_PAETH 0x80
#define IMAGEIO_PNG_ALL_FILTERS (IMAGEIO_PNG_FILTER_NONE | IMAGEIO_PNG_FILTER_SUB | IMAGEIO_PNG_FILTER_UP | IMAGEIO_PNG_FILTER_AVG | IMAGEIO_PNG_FILTER_PAETH)

/// PNG: transparency.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPNGTransparency API_AVAILABLE(macos(10.13), ios(11.0));
/// A kind of data beside an image: how far away things are.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypeDepth API_AVAILABLE(macos(10.13), ios(11.0));
/// A kind of data beside an image: how far things shift between two eyes.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypeDisparity API_AVAILABLE(macos(10.13), ios(11.0));
/// A kind of data beside an image: portrait effects matte.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypePortraitEffectsMatte API_AVAILABLE(macos(10.14), ios(12.0));
/// A kind of data beside an image: semantic segmentation skin matte.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypeSemanticSegmentationSkinMatte API_AVAILABLE(macos(10.15), ios(13.0));
/// A kind of data beside an image: semantic segmentation hair matte.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypeSemanticSegmentationHairMatte API_AVAILABLE(macos(10.15), ios(13.0));
/// A kind of data beside an image: semantic segmentation teeth matte.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypeSemanticSegmentationTeethMatte API_AVAILABLE(macos(10.15), ios(13.0));
/// A kind of data beside an image: semantic segmentation glasses matte.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypeSemanticSegmentationGlassesMatte API_AVAILABLE(macos(11.0), ios(14.1));
/// A kind of data beside an image: semantic segmentation sky matte.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypeSemanticSegmentationSkyMatte API_AVAILABLE(macos(11.0), ios(14.1));
/// A kind of data beside an image: HDR gain map.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypeHDRGainMap API_AVAILABLE(macos(11.0), ios(14.1));
/// A kind of data beside an image: ISO gain map.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataTypeISOGainMap API_AVAILABLE(macos(15.0), ios(18));
/// About data beside an image: information data.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataInfoData API_AVAILABLE(macos(10.13), ios(11.0));
/// About data beside an image: information data description.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataInfoDataDescription API_AVAILABLE(macos(10.13), ios(11.0));
/// About data beside an image: information metadata.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataInfoMetadata API_AVAILABLE(macos(10.13), ios(11.0));
/// About data beside an image: information color space.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageAuxiliaryDataInfoColorSpace API_AVAILABLE(macos(15.0), ios(18.0));
/// A property: image count.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyImageCount API_AVAILABLE(macos(10.13), ios(11.0));
/// A property: width.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyWidth API_AVAILABLE(macos(10.13), ios(11.0));
/// A property: height.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyHeight API_AVAILABLE(macos(10.13), ios(11.0));
/// A property: bytes per row.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyBytesPerRow API_AVAILABLE(macos(10.13), ios(11.0));
/// The name of the color space.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyNamedColorSpace API_AVAILABLE(macos(10.13), ios(11.0));
/// A property: pixel format.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPixelFormat API_AVAILABLE(macos(10.13), ios(11.0));
/// A property: images.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyImages API_AVAILABLE(macos(10.13), ios(11.0));
/// A property: thumbnail images.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyThumbnailImages API_AVAILABLE(macos(10.13), ios(11.0));
/// A property: auxiliary data.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyAuxiliaryData API_AVAILABLE(macos(10.13), ios(11.0));
/// A property: auxiliary data type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyAuxiliaryDataType API_AVAILABLE(macos(10.13), ios(11.0));
/// A property: image index.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyImageIndex API_AVAILABLE(macos(12.0), ios(15.0));
/// The groups of images that belong together, such as those for two eyes.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroups API_AVAILABLE(macos(12.0), ios(15.0));
/// A group of images: index.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupIndex API_AVAILABLE(macos(12.0), ios(15.0));
/// A group of images: type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupType API_AVAILABLE(macos(12.0), ios(15.0));
/// A group of images: type as stereo pair.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupTypeStereoPair API_AVAILABLE(macos(12.0), ios(15.0));
/// A group of images: type alternate.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupTypeAlternate API_AVAILABLE(macos(12.0), ios(15.0));
/// Groups of images: the alternate ones.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImagesAlternate API_AVAILABLE(macos(12.0), ios(15.0));
/// An image of a group: index left.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageIndexLeft API_AVAILABLE(macos(12.0), ios(15.0));
/// An image of a group: index right.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageIndexRight API_AVAILABLE(macos(12.0), ios(15.0));
/// An image of a group: index monoscopic.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageIndexMonoscopic API_AVAILABLE(macos(15.0), ios(18.0));
/// An image of a group: is left image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageIsLeftImage API_AVAILABLE(macos(12.0), ios(15.0));
/// An image of a group: is right image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageIsRightImage API_AVAILABLE(macos(12.0), ios(15.0));
/// An image of a group: is monoscopic image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageIsMonoscopicImage API_AVAILABLE(macos(15.0), ios(18.0));
/// An image of a group: is alternate image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageIsAlternateImage API_AVAILABLE(macos(12.0), ios(15.0));
/// An image of a group: baseline.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageBaseline API_AVAILABLE(macos(13.0), ios(16.0));
/// An image of a group: disparity adjustment.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageDisparityAdjustment API_AVAILABLE(macos(13.0), ios(16.0));
/// An image of a group: stereo aggressors.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupImageStereoAggressors API_AVAILABLE(macos(15.0), ios(18.0));
/// Of cameras and pairs of images: stereo aggressors type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOStereoAggressors_Type API_AVAILABLE(macos(15.0), ios(18.0));
/// Of cameras and pairs of images: stereo aggressors sub type URI.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOStereoAggressors_SubTypeURI API_AVAILABLE(macos(15.0), ios(18.0));
/// Of cameras and pairs of images: stereo aggressors severity.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOStereoAggressors_Severity API_AVAILABLE(macos(15.0), ios(18.0));
/// A group of images: monoscopic image location.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyGroupMonoscopicImageLocation API_AVAILABLE(macos(15.0), ios(18.0));
/// Of cameras and pairs of images: monoscopic image location unspecified.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOMonoscopicImageLocation_Unspecified API_AVAILABLE(macos(15.0), ios(18.0));
/// Of cameras and pairs of images: monoscopic image location left.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOMonoscopicImageLocation_Left API_AVAILABLE(macos(15.0), ios(18.0));
/// Of cameras and pairs of images: monoscopic image location right.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOMonoscopicImageLocation_Right API_AVAILABLE(macos(15.0), ios(18.0));
/// Of cameras and pairs of images: monoscopic image location center.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOMonoscopicImageLocation_Center API_AVAILABLE(macos(15.0), ios(18.0));
/// Of cameras and pairs of images: camera extrinsics.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOMetadata_CameraExtrinsicsKey API_AVAILABLE(macos(13.0), ios(16.0));
/// Of cameras and pairs of images: camera extrinsics coordinate system identifier.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOCameraExtrinsics_CoordinateSystemID API_AVAILABLE(macos(13.0), ios(16.0));
/// Of cameras and pairs of images: camera extrinsics position.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOCameraExtrinsics_Position API_AVAILABLE(macos(13.0), ios(16.0));
/// Of cameras and pairs of images: camera extrinsics rotation.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOCameraExtrinsics_Rotation API_AVAILABLE(macos(13.0), ios(16.0));
/// Of cameras and pairs of images: camera model.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOMetadata_CameraModelKey API_AVAILABLE(macos(13.0), ios(16.0));
/// Of cameras and pairs of images: camera model model type.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOCameraModel_ModelType API_AVAILABLE(macos(13.0), ios(16.0));
/// Of cameras and pairs of images: camera model type simplified pinhole.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOCameraModelType_SimplifiedPinhole API_AVAILABLE(macos(13.0), ios(16.0));
/// Of cameras and pairs of images: camera model type generic pinhole.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOCameraModelType_GenericPinhole API_AVAILABLE(macos(13.0), ios(16.0));
/// Of cameras and pairs of images: camera model intrinsics.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kIIOCameraModel_Intrinsics API_AVAILABLE(macos(13.0), ios(16.0));
/// For providers of tiles: preferred tile width.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageProviderPreferredTileWidth API_AVAILABLE(macos(26.0), ios(26.0));
/// For providers of tiles: preferred tile height.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageProviderPreferredTileHeight API_AVAILABLE(macos(26.0), ios(26.0));

#ifdef __cplusplus
}
#endif
