/// CTFontManagerErrors: what registering a font can fail with.
#ifndef __CTFONTMANAGERERRORS__
#define __CTFONTMANAGERERRORS__
#include <CoreText/CTDefines.h>
#include <CoreFoundation/CoreFoundation.h>
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// The domain of font manager error.
CT_EXPORT const CFStringRef kCTFontManagerErrorDomain
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font manager error font UR ls.
CT_EXPORT const CFStringRef kCTFontManagerErrorFontURLsKey
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font manager error font descriptors.
CT_EXPORT const CFStringRef kCTFontManagerErrorFontDescriptorsKey
    CT_AVAILABLE(ios(13.0)) API_UNAVAILABLE(macos, watchos, tvos);

/// The key for font manager error font asset name.
CT_EXPORT const CFStringRef kCTFontManagerErrorFontAssetNameKey
    CT_AVAILABLE(ios(13.0)) API_UNAVAILABLE(macos, watchos, tvos);

/// Values for font manager error.
typedef CF_ENUM(CFIndex, CTFontManagerError) {
    /// Font manager error file not found.
    kCTFontManagerErrorFileNotFound = 101,
    /// Font manager error insufficient permissions.
    kCTFontManagerErrorInsufficientPermissions = 102,
    /// Font manager error unrecognized format.
    kCTFontManagerErrorUnrecognizedFormat = 103,
    /// Font manager error invalid font data.
    kCTFontManagerErrorInvalidFontData = 104,
    /// Font manager error already registered.
    kCTFontManagerErrorAlreadyRegistered = 105,
    /// Font manager error exceeded resource limit.
    kCTFontManagerErrorExceededResourceLimit = 106,
    /// Font manager error asset not found.
    kCTFontManagerErrorAssetNotFound = 107,
    /// Font manager error not registered.
    kCTFontManagerErrorNotRegistered = 201,
    /// Font manager error in use.
    kCTFontManagerErrorInUse = 202,
    /// Font manager error system required.
    kCTFontManagerErrorSystemRequired = 203,
    /// Font manager error registration failed.
    kCTFontManagerErrorRegistrationFailed = 301,
    /// Font manager error missing entitlement.
    kCTFontManagerErrorMissingEntitlement = 302,
    /// Font manager error insufficient info.
    kCTFontManagerErrorInsufficientInfo = 303,
    /// Font manager error cancelled by user.
    kCTFontManagerErrorCancelledByUser = 304,
    /// Font manager error duplicated name.
    kCTFontManagerErrorDuplicatedName = 305,
    /// Font manager error invalid file path.
    kCTFontManagerErrorInvalidFilePath = 306,
    /// Font manager error unsupported scope.
    kCTFontManagerErrorUnsupportedScope = 307
};
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
#endif
