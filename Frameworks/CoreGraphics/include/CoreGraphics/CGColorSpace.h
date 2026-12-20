#pragma once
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
    kCGRenderingIntentDefault,
    kCGRenderingIntentAbsoluteColorimetric,
    kCGRenderingIntentRelativeColorimetric,
    kCGRenderingIntentPerceptual,
    kCGRenderingIntentSaturation
};

/// Identifies a color space's coordinate model.
typedef CF_ENUM(int32_t, CGColorSpaceModel) {
    kCGColorSpaceModelUnknown = -1,
    kCGColorSpaceModelMonochrome = 0,
    kCGColorSpaceModelRGB = 1,
    kCGColorSpaceModelCMYK = 2,
    kCGColorSpaceModelLab = 3,
    kCGColorSpaceModelDeviceN = 4,
    kCGColorSpaceModelIndexed = 5,
    kCGColorSpaceModelPattern = 6,
    kCGColorSpaceModelXYZ = 7
};

typedef const struct CF_BRIDGED_TYPE(id) ColorSyncProfile *ColorSyncProfileRef;

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceGenericGray
  API_AVAILABLE(macos(10.4), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceGenericRGB
  API_AVAILABLE(macos(10.4), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceGenericCMYK
  API_AVAILABLE(macos(10.4), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceDisplayP3
  API_AVAILABLE(macos(10.11.2), ios(9.3));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceGenericRGBLinear
  API_AVAILABLE(macos(10.5), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceAdobeRGB1998
  API_AVAILABLE(macos(10.5), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceSRGB
  API_AVAILABLE(macos(10.5), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceGenericGrayGamma2_2
  API_AVAILABLE(macos(10.6), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceGenericXYZ
  API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceGenericLab
API_AVAILABLE(macos(10.13), ios(11.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceACESCGLinear
API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_709
API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_709_PQ
API_AVAILABLE(macos(12.0), ios(15.1));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_709_HLG
API_AVAILABLE(macos(12.0), ios(15.1));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_2020
API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_2020_sRGBGamma
API_AVAILABLE(macos(12.0), ios(15.1));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceROMMRGB
API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceDCIP3
API_AVAILABLE(macos(10.11), ios(9.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceLinearITUR_2020
API_AVAILABLE(macos(12.0), ios(15.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceExtendedITUR_2020
API_AVAILABLE(macos(11.0), ios(14.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceExtendedLinearITUR_2020
API_AVAILABLE(macos(10.14.3), ios(12.3));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceLinearDisplayP3
API_AVAILABLE(macos(12.0), ios(15.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceExtendedDisplayP3
API_AVAILABLE(macos(11.0), ios(14.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceExtendedLinearDisplayP3
API_AVAILABLE(macos(10.14.3), ios(12.3));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_2100_PQ
API_AVAILABLE(macos(11.0), ios(14.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_2100_HLG
API_AVAILABLE(macos(11.0), ios(14.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceDisplayP3_PQ
API_AVAILABLE(macos(10.15.4), ios(13.4));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceDisplayP3_HLG
API_AVAILABLE(macos(10.14.6), ios(12.6));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_2020_PQ
API_DEPRECATED("No longer supported", macos(10.15.4,11.0), ios(13.4,14.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_2020_HLG
API_DEPRECATED("No longer supported", macos(10.15.6,11.0), ios(12.6,14.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceDisplayP3_PQ_EOTF
API_DEPRECATED("No longer supported", macos(10.14.6,10.15.4), ios(12.6,13.4));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceITUR_2020_PQ_EOTF
API_DEPRECATED("No longer supported", macos(10.14.6,10.15.4), ios(12.6,13.4));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceExtendedSRGB
API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceLinearSRGB
API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceExtendedLinearSRGB
API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceExtendedGray
API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceLinearGray
API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceExtendedLinearGray
API_AVAILABLE(macos(10.12), ios(10.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceCoreMedia709
API_AVAILABLE(macos(15.0), ios(18.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateDeviceGray(void)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateDeviceRGB(void)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateDeviceCMYK(void)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateCalibratedGray(const CGFloat
  whitePoint[_Nonnull 3], const CGFloat blackPoint[_Nullable 3], CGFloat gamma)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateCalibratedRGB(const CGFloat
  whitePoint[_Nonnull 3], const CGFloat blackPoint[_Nullable 3],
  const CGFloat gamma[_Nullable 3], const CGFloat matrix[_Nullable 9])
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateLab(const CGFloat whitePoint[_Nonnull 3],
  const CGFloat blackPoint[_Nullable 3], const CGFloat range[_Nullable 4])
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateWithICCData(CFTypeRef _Nullable data)
  API_AVAILABLE(macos(10.12), ios(10.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateICCBased(size_t nComponents,
  const CGFloat * _Nullable range, CGDataProviderRef _Nullable profile,
  CGColorSpaceRef _Nullable alternate)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateIndexed(CGColorSpaceRef _Nullable baseSpace,
  size_t lastIndex, const unsigned char * _Nullable colorTable)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreatePattern(CGColorSpaceRef _Nullable baseSpace)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Public name of the corresponding color space.
extern const CFStringRef kCGColorSpaceExtendedRange;

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateWithColorSyncProfile(ColorSyncProfileRef _Nullable, CFDictionaryRef _Nullable options)
API_AVAILABLE(macos(12.0), ios(15.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateWithName(CFStringRef _Nullable name)
  API_AVAILABLE(macos(10.2), ios(2.0));

/// Retains a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceRetain(CGColorSpaceRef _Nullable space)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Releases a color-space reference.
extern void CGColorSpaceRelease(CGColorSpaceRef _Nullable CF_RELEASES_ARGUMENT space)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Queries a property of the color space.
extern CFStringRef _Nullable CGColorSpaceGetName(CGColorSpaceRef _Nullable space)
  API_AVAILABLE(macos(10.13), ios(11.0));

/// Copies the requested color-space value.
extern CFStringRef _Nullable CGColorSpaceCopyName(CGColorSpaceRef _Nullable space)
  API_AVAILABLE(macos(10.6), ios(10.0));

/// Returns the color space type identifier.
extern CFTypeID CGColorSpaceGetTypeID(void)
  API_AVAILABLE(macos(10.2), ios(2.0));

/// Queries a property of the color space.
extern size_t CGColorSpaceGetNumberOfComponents(CGColorSpaceRef _Nullable space)
  API_AVAILABLE(macos(10.0), ios(2.0));

/// Queries a property of the color space.
extern CGColorSpaceModel CGColorSpaceGetModel(CGColorSpaceRef _Nullable space)
  API_AVAILABLE(macos(10.5), ios(2.0));

/// Queries a property of the color space.
extern CGColorSpaceRef _Nullable CGColorSpaceGetBaseColorSpace(CGColorSpaceRef _Nullable space)
  API_AVAILABLE(macos(10.5), ios(2.0));

/// Copies the requested color-space value.
extern CGColorSpaceRef CGColorSpaceCopyBaseColorSpace(CGColorSpaceRef space)
API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));

/// Queries a property of the color space.
extern size_t CGColorSpaceGetColorTableCount(CGColorSpaceRef _Nullable space)
  API_AVAILABLE(macos(10.5), ios(2.0));

/// Queries a property of the color space.
extern void CGColorSpaceGetColorTable(CGColorSpaceRef _Nullable space,
  uint8_t * _Nullable table) API_AVAILABLE(macos(10.5), ios(2.0));

/// Copies the requested color-space value.
extern CFDataRef _Nullable CGColorSpaceCopyICCData(CGColorSpaceRef _Nullable space)
API_AVAILABLE(macos(10.12), ios(10.0));

/// Queries a property of the color space.
extern bool CGColorSpaceIsWideGamutRGB(CGColorSpaceRef)
API_AVAILABLE(macos(10.12), ios(10.0));

/// Queries a property of the color space.
extern bool CGColorSpaceIsHDR(CGColorSpaceRef)
API_AVAILABLE(macos(10.15), ios(13.0));

/// Queries a property of the color space.
extern bool CGColorSpaceUsesITUR_2100TF(CGColorSpaceRef)
API_AVAILABLE(macos(11.0), ios(14.0));

/// Queries a property of the color space.
extern bool CGColorSpaceIsPQBased(CGColorSpaceRef s)
API_AVAILABLE(macos(12.0), ios(15.0));

/// Queries a property of the color space.
extern bool CGColorSpaceIsHLGBased(CGColorSpaceRef s)
API_AVAILABLE(macos(12.0), ios(15.0));

/// Queries a property of the color space.
extern bool CGColorSpaceSupportsOutput(CGColorSpaceRef _Nullable space)
API_AVAILABLE(macos(10.12), ios(10.0));

/// Copies the requested color-space value.
extern CFPropertyListRef _Nullable
CGColorSpaceCopyPropertyList(CGColorSpaceRef space)
API_AVAILABLE(macos(10.12), ios(10.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable
CGColorSpaceCreateWithPropertyList(CFPropertyListRef plist)
API_AVAILABLE(macos(10.12), ios(10.0));

/// Queries a property of the color space.
extern bool CGColorSpaceUsesExtendedRange(CGColorSpaceRef _Nullable space)
API_AVAILABLE(macos(10.12), ios(10.0));

/// Creates a color-space reference.
extern CGColorSpaceRef  _Nullable CGColorSpaceCreateLinearized(CGColorSpaceRef _Nullable space)
API_AVAILABLE(macos(11.0), ios(14.0));

/// Creates a color-space reference.
extern CGColorSpaceRef  _Nullable CGColorSpaceCreateExtended(CGColorSpaceRef _Nullable space)
API_AVAILABLE(macos(11.0), ios(14.0));

/// Creates a color-space reference.
extern CGColorSpaceRef  _Nullable CGColorSpaceCreateExtendedLinearized(CGColorSpaceRef _Nullable space)
API_AVAILABLE(macos(11.0), ios(14.0));

/// Creates a color-space reference.
extern CGColorSpaceRef CGColorSpaceCreateCopyWithStandardRange(CGColorSpaceRef _Nullable space)
API_AVAILABLE(macos(13.0), ios(16.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable CGColorSpaceCreateWithICCProfile(CFDataRef _Nullable data)
  API_DEPRECATED("No longer supported", macos(10.5,10.13), ios(2.0,11.0));

/// Copies the requested color-space value.
extern CFDataRef _Nullable CGColorSpaceCopyICCProfile(CGColorSpaceRef _Nullable space)
  API_DEPRECATED("No longer supported", macos(10.5,10.13), ios(2.0,11.0));

/// Creates a color-space reference.
extern CGColorSpaceRef _Nullable
  CGColorSpaceCreateWithPlatformColorSpace(const void * _Nullable ref)
  API_DEPRECATED("No longer supported", macos(10.0,12.0), ios(9.0,15.0));
