#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGGeometry.h>
#include <stddef.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFPropertyList.h>
#include <CoreGraphics/CGDataProvider.h>
#include <CoreFoundation/CFString.h>

/// A description of how color component values are interpreted.
typedef struct CF_BRIDGED_TYPE(id) CGColorSpace *CGColorSpaceRef;

/// Controls how out-of-gamut colors are mapped when matching color spaces.
typedef CF_ENUM(int32_t, CGColorRenderingIntent) {
    kCGRenderingIntentDefault CF_SWIFT_NAME(defaultIntent),
    kCGRenderingIntentAbsoluteColorimetric CF_SWIFT_NAME(absoluteColorimetric),
    kCGRenderingIntentRelativeColorimetric CF_SWIFT_NAME(relativeColorimetric),
    kCGRenderingIntentPerceptual CF_SWIFT_NAME(perceptual),
    kCGRenderingIntentSaturation CF_SWIFT_NAME(saturation)
};

/// Identifies a color space's coordinate model.
typedef CF_ENUM(int32_t, CGColorSpaceModel) {
    kCGColorSpaceModelUnknown = -1,
    kCGColorSpaceModelMonochrome = 0,
    kCGColorSpaceModelRGB CF_SWIFT_NAME(rgb) = 1,
    kCGColorSpaceModelCMYK CF_SWIFT_NAME(cmyk) = 2,
    kCGColorSpaceModelLab = 3,
    kCGColorSpaceModelDeviceN = 4,
    kCGColorSpaceModelIndexed = 5,
    kCGColorSpaceModelPattern = 6,
    kCGColorSpaceModelXYZ = 7
};

typedef const struct CF_BRIDGED_TYPE(id) ColorSyncProfile *ColorSyncProfileRef;

CF_IMPLICIT_BRIDGING_ENABLED

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceGenericGray
  API_AVAILABLE(macos(10.4), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceGenericRGB
  API_AVAILABLE(macos(10.4), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceGenericCMYK
    CF_SWIFT_NAME(CGColorSpace.genericCMYK) API_AVAILABLE(macos(10.4), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceDisplayP3
    CF_SWIFT_NAME(CGColorSpace.displayP3) API_AVAILABLE(macos(10.11.2), ios(9.3));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceGenericRGBLinear
    CF_SWIFT_NAME(CGColorSpace.genericRGBLinear) API_AVAILABLE(macos(10.5), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceAdobeRGB1998
    CF_SWIFT_NAME(CGColorSpace.adobeRGB1998) API_AVAILABLE(macos(10.5), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceSRGB
    CF_SWIFT_NAME(CGColorSpace.sRGB) API_AVAILABLE(macos(10.5), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceGenericGrayGamma2_2
    CF_SWIFT_NAME(CGColorSpace.genericGrayGamma2_2) API_AVAILABLE(macos(10.6), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceGenericXYZ
    CF_SWIFT_NAME(CGColorSpace.genericXYZ) API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceGenericLab
    CF_SWIFT_NAME(CGColorSpace.genericLab) API_AVAILABLE(macos(10.13), ios(11.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceACESCGLinear
    CF_SWIFT_NAME(CGColorSpace.acescgLinear) API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_709
    CF_SWIFT_NAME(CGColorSpace.itur_709) API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_709_PQ
    CF_SWIFT_NAME(CGColorSpace.itur_709_PQ) API_AVAILABLE(macos(12.0), ios(15.1));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_709_HLG
    CF_SWIFT_NAME(CGColorSpace.itur_709_HLG) API_AVAILABLE(macos(12.0), ios(15.1));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_2020
    CF_SWIFT_NAME(CGColorSpace.itur_2020) API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_2020_sRGBGamma
    CF_SWIFT_NAME(CGColorSpace.itur_2020_sRGBGamma) API_AVAILABLE(macos(12.0), ios(15.1));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceROMMRGB
    CF_SWIFT_NAME(CGColorSpace.rommrgb) API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceDCIP3
    CF_SWIFT_NAME(CGColorSpace.dcip3) API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceLinearITUR_2020
    CF_SWIFT_NAME(CGColorSpace.linearITUR_2020) API_AVAILABLE(macos(12.0), ios(15.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceExtendedITUR_2020
    CF_SWIFT_NAME(CGColorSpace.extendedITUR_2020) API_AVAILABLE(macos(11.0), ios(14.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceExtendedLinearITUR_2020
    CF_SWIFT_NAME(CGColorSpace.extendedLinearITUR_2020) API_AVAILABLE(macos(10.14.3), ios(12.3));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceLinearDisplayP3
    CF_SWIFT_NAME(CGColorSpace.linearDisplayP3) API_AVAILABLE(macos(12.0), ios(15.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceExtendedDisplayP3
    CF_SWIFT_NAME(CGColorSpace.extendedDisplayP3) API_AVAILABLE(macos(11.0), ios(14.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceExtendedLinearDisplayP3
    CF_SWIFT_NAME(CGColorSpace.extendedLinearDisplayP3) API_AVAILABLE(macos(10.14.3), ios(12.3));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_2100_PQ
    CF_SWIFT_NAME(CGColorSpace.itur_2100_PQ) API_AVAILABLE(macos(11.0), ios(14.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_2100_HLG
    CF_SWIFT_NAME(CGColorSpace.itur_2100_HLG) API_AVAILABLE(macos(11.0), ios(14.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceDisplayP3_PQ
    CF_SWIFT_NAME(CGColorSpace.displayP3_PQ) API_AVAILABLE(macos(10.15.4), ios(13.4));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceDisplayP3_HLG
    CF_SWIFT_NAME(CGColorSpace.displayP3_HLG) API_AVAILABLE(macos(10.14.6), ios(12.6));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_2020_PQ
    CF_SWIFT_NAME(CGColorSpace.itur_2020_PQ) API_DEPRECATED("No longer supported", macos(10.15.4,11.0), ios(13.4,14.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_2020_HLG
    CF_SWIFT_NAME(CGColorSpace.itur_2020_HLG) API_DEPRECATED("No longer supported", macos(10.15.6,11.0), ios(12.6,14.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceDisplayP3_PQ_EOTF
    CF_SWIFT_NAME(CGColorSpace.displayP3_PQ_EOTF) API_DEPRECATED("No longer supported", macos(10.14.6,10.15.4), ios(12.6,13.4));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceITUR_2020_PQ_EOTF
    CF_SWIFT_NAME(CGColorSpace.itur_2020_PQ_EOTF) API_DEPRECATED("No longer supported", macos(10.14.6,10.15.4), ios(12.6,13.4));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceExtendedSRGB
    CF_SWIFT_NAME(CGColorSpace.extendedSRGB) API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceLinearSRGB
    CF_SWIFT_NAME(CGColorSpace.linearSRGB) API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceExtendedLinearSRGB
    CF_SWIFT_NAME(CGColorSpace.extendedLinearSRGB) API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceExtendedGray
    CF_SWIFT_NAME(CGColorSpace.extendedGray) API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceLinearGray
    CF_SWIFT_NAME(CGColorSpace.linearGray) API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceExtendedLinearGray
    CF_SWIFT_NAME(CGColorSpace.extendedLinearGray) API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceCoreMedia709
    CF_SWIFT_NAME(CGColorSpace.coreMedia709) API_AVAILABLE(macos(15.0), ios(18.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nonnull CGColorSpaceCreateDeviceGray(void)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nonnull CGColorSpaceCreateDeviceRGB(void)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nonnull CGColorSpaceCreateDeviceCMYK(void)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreateCalibratedGray(const CGFloat
  whitePoint[_Nonnull 3], const CGFloat blackPoint[_Nullable 3], CGFloat gamma)
    CF_SWIFT_NAME(CGColorSpace.init(calibratedGrayWhitePoint:blackPoint:gamma:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreateCalibratedRGB(const CGFloat
  whitePoint[_Nonnull 3], const CGFloat blackPoint[_Nullable 3],
  const CGFloat gamma[_Nullable 3], const CGFloat matrix[_Nullable 9])
    CF_SWIFT_NAME(CGColorSpace.init(calibratedRGBWhitePoint:blackPoint:gamma:matrix:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreateLab(const CGFloat whitePoint[_Nonnull 3],
  const CGFloat blackPoint[_Nullable 3], const CGFloat range[_Nullable 4])
    CF_SWIFT_NAME(CGColorSpace.init(labWhitePoint:blackPoint:range:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreateWithICCData(CFTypeRef _Nonnull data)
    CF_SWIFT_NAME(CGColorSpace.init(iccData:)) API_AVAILABLE(macos(10.12), ios(10.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreateICCBased(size_t nComponents,
  const CGFloat * _Nullable range, CGDataProviderRef _Nonnull profile,
  CGColorSpaceRef _Nullable alternate)
    CF_SWIFT_NAME(CGColorSpace.init(iccBasedNComponents:range:profile:alternate:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreateIndexed(CGColorSpaceRef _Nonnull baseSpace,
  size_t lastIndex, const unsigned char * _Nonnull colorTable)
    CF_SWIFT_NAME(CGColorSpace.init(indexedBaseSpace:last:colorTable:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreatePattern(CGColorSpaceRef _Nullable baseSpace)
    CF_SWIFT_NAME(CGColorSpace.init(patternBaseSpace:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Public name of the corresponding color space.
CG_EXTERN const CFStringRef _Nonnull kCGColorSpaceExtendedRange;

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreateWithColorSyncProfile(ColorSyncProfileRef _Nullable, CFDictionaryRef _Nullable options)
API_AVAILABLE(macos(12.0), ios(15.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreateWithName(CFStringRef _Nonnull name)
    CF_SWIFT_NAME(CGColorSpace.init(name:)) API_AVAILABLE(macos(10.2), ios(2.0));

/// Retains a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceRetain(CGColorSpaceRef _Nullable space)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));

/// Releases a color-space reference.
CG_EXTERN void CGColorSpaceRelease(CGColorSpaceRef _Nullable CF_RELEASES_ARGUMENT space)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));

/// Queries a property of the color space.
CG_EXTERN CFStringRef _Nullable CGColorSpaceGetName(CGColorSpaceRef _Nullable space)
  CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(10.13), ios(11.0));

/// Copies the requested color-space value.
CG_EXTERN CFStringRef _Nullable CGColorSpaceCopyName(CGColorSpaceRef _Nullable space)
    CF_SWIFT_NAME(getter:CGColorSpace.name(self:)) API_AVAILABLE(macos(10.6), ios(10.0));

/// Returns the color space type identifier.
CG_EXTERN CFTypeID CGColorSpaceGetTypeID(void)
    CF_SWIFT_NAME(getter:CGColorSpace.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));

/// Queries a property of the color space.
CG_EXTERN size_t CGColorSpaceGetNumberOfComponents(CGColorSpaceRef _Nullable space)
    CF_SWIFT_NAME(getter:CGColorSpace.numberOfComponents(self:)) API_AVAILABLE(macos(10.0), ios(2.0));

/// Queries a property of the color space.
CG_EXTERN CGColorSpaceModel CGColorSpaceGetModel(CGColorSpaceRef _Nullable space)
    CF_SWIFT_NAME(getter:CGColorSpace.model(self:)) API_AVAILABLE(macos(10.5), ios(2.0));

/// Queries a property of the color space.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceGetBaseColorSpace(CGColorSpaceRef _Nullable space)
    CF_SWIFT_NAME(getter:CGColorSpace.baseColorSpace(self:)) API_AVAILABLE(macos(10.5), ios(2.0));

/// Copies the requested color-space value.
CG_EXTERN CGColorSpaceRef _Nonnull CGColorSpaceCopyBaseColorSpace(CGColorSpaceRef _Nonnull space)
API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Queries a property of the color space.
CG_EXTERN size_t CGColorSpaceGetColorTableCount(CGColorSpaceRef _Nullable space)
    CF_SWIFT_NAME(getter:CGColorSpace.__colorTableCount(self:)) API_AVAILABLE(macos(10.5), ios(2.0));

/// Queries a property of the color space.
CG_EXTERN void CGColorSpaceGetColorTable(CGColorSpaceRef _Nullable space,
  uint8_t * _Nullable table)
    CF_SWIFT_NAME(CGColorSpace.__unsafeGetColorTable(self:_:)) API_AVAILABLE(macos(10.5), ios(2.0));

/// Copies the requested color-space value.
CG_EXTERN CFDataRef _Nullable CGColorSpaceCopyICCData(CGColorSpaceRef _Nullable space)
    CF_SWIFT_NAME(CGColorSpace.copyICCData(self:)) API_AVAILABLE(macos(10.12), ios(10.0));

/// Queries a property of the color space.
CG_EXTERN bool CGColorSpaceIsWideGamutRGB( _Nonnull CGColorSpaceRef)
    CF_SWIFT_NAME(getter:CGColorSpace.isWideGamutRGB(self:)) API_AVAILABLE(macos(10.12), ios(10.0));

/// Queries a property of the color space.
CG_EXTERN bool CGColorSpaceIsHDR( _Nonnull CGColorSpaceRef)
    CF_SWIFT_NAME(CGColorSpace.isHDR(self:)) API_AVAILABLE(macos(10.15), ios(13.0));

/// Queries a property of the color space.
CG_EXTERN bool CGColorSpaceUsesITUR_2100TF( _Nonnull CGColorSpaceRef)
API_AVAILABLE(macos(11.0), ios(14.0));

/// Queries a property of the color space.
CG_EXTERN bool CGColorSpaceIsPQBased(CGColorSpaceRef _Nonnull s)
API_AVAILABLE(macos(12.0), ios(15.0));

/// Queries a property of the color space.
CG_EXTERN bool CGColorSpaceIsHLGBased(CGColorSpaceRef _Nonnull s)
API_AVAILABLE(macos(12.0), ios(15.0));

/// Queries a property of the color space.
CG_EXTERN bool CGColorSpaceSupportsOutput(CGColorSpaceRef _Nullable space)
    CF_SWIFT_NAME(getter:CGColorSpace.supportsOutput(self:)) API_AVAILABLE(macos(10.12), ios(10.0));

/// Copies the requested color-space value.
CG_EXTERN CFPropertyListRef _Nullable
CGColorSpaceCopyPropertyList(CGColorSpaceRef _Nonnull space)
    CF_SWIFT_NAME(CGColorSpace.copyPropertyList(self:)) API_AVAILABLE(macos(10.12), ios(10.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable
CGColorSpaceCreateWithPropertyList(CFPropertyListRef _Nonnull plist)
    CF_SWIFT_NAME(CGColorSpace.init(propertyListPlist:)) API_AVAILABLE(macos(10.12), ios(10.0));

/// Queries a property of the color space.
CG_EXTERN bool CGColorSpaceUsesExtendedRange(CGColorSpaceRef _Nonnull space)
API_AVAILABLE(macos(10.12), ios(10.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef  _Nullable CGColorSpaceCreateLinearized(CGColorSpaceRef _Nonnull space)
API_AVAILABLE(macos(11.0), ios(14.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef  _Nullable CGColorSpaceCreateExtended(CGColorSpaceRef _Nonnull space)
API_AVAILABLE(macos(11.0), ios(14.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef  _Nullable CGColorSpaceCreateExtendedLinearized(CGColorSpaceRef _Nonnull space)
API_AVAILABLE(macos(11.0), ios(14.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nonnull CGColorSpaceCreateCopyWithStandardRange(CGColorSpaceRef _Nonnull space)
API_AVAILABLE(macos(13.0), ios(16.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable CGColorSpaceCreateWithICCProfile(CFDataRef _Nonnull data)
    CF_SWIFT_NAME(CGColorSpace.init(iccProfileData:)) API_DEPRECATED("No longer supported", macos(10.5,10.13), ios(2.0,11.0));

/// Copies the requested color-space value.
CG_EXTERN CFDataRef _Nullable CGColorSpaceCopyICCProfile(CGColorSpaceRef _Nullable space)
    CF_SWIFT_NAME(getter:CGColorSpace.iccData(self:)) API_DEPRECATED("No longer supported", macos(10.5,10.13), ios(2.0,11.0));

/// Creates a color-space reference.
CG_EXTERN CGColorSpaceRef _Nullable
  CGColorSpaceCreateWithPlatformColorSpace(const void * _Nonnull ref)
    CF_SWIFT_NAME(CGColorSpace.init(platformColorSpaceRef:)) API_DEPRECATED("No longer supported", macos(10.0,12.0), ios(9.0,15.0));

CF_IMPLICIT_BRIDGING_DISABLED
