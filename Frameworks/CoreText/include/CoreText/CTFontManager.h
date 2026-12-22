/// CTFontManager: the fonts there are, and registering more.
#ifndef __CTFONTMANAGER__
#define __CTFONTMANAGER__
#include <CoreText/CTFontDescriptor.h>
#include <CoreText/CTFontManagerErrors.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// The PostScript names of the fonts there are.
CT_EXPORT CFArrayRef CTFontManagerCopyAvailablePostScriptNames(void)
    CT_AVAILABLE(macos(10.6), ios(10.0), watchos(3.0), tvos(10.0));

/// The family names of the fonts there are.
CT_EXPORT CFArrayRef CTFontManagerCopyAvailableFontFamilyNames(void)
    CT_AVAILABLE(macos(10.6), ios(10.0), watchos(3.0), tvos(10.0));

/// The files of the fonts there are.
CT_EXPORT CFArrayRef CTFontManagerCopyAvailableFontURLs(void)
    CT_AVAILABLE(macos(10.6)) CT_UNAVAILABLE(ios, watchos, tvos);

/// Orders two family names as a font menu does.
CT_EXPORT CFComparisonResult CTFontManagerCompareFontFamilyNames(const void *family1, const void *family2, void *_Nullable context)
    CT_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, watchos, tvos);

/// Descriptors of the fonts in a file.
CT_EXPORT CFArrayRef _Nullable CTFontManagerCreateFontDescriptorsFromURL(CFURLRef fileURL)
    CT_AVAILABLE(macos(10.6), ios(7.0), watchos(2.0), tvos(9.0));

/// A descriptor of the first font in data.
CT_EXPORT CTFontDescriptorRef _Nullable CTFontManagerCreateFontDescriptorFromData(CFDataRef data)
    CT_AVAILABLE(macos(10.7), ios(7.0), watchos(2.0), tvos(9.0));

/// Descriptors of the fonts in data.
CT_EXPORT CFArrayRef CTFontManagerCreateFontDescriptorsFromData(CFDataRef data)
    CT_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));

/// Values for font manager scope.
typedef CF_ENUM(uint32_t, CTFontManagerScope) {
    /// Font manager scope none.
    kCTFontManagerScopeNone = 0,
    /// Font manager scope process.
    kCTFontManagerScopeProcess = 1,
    /// Font manager scope persistent.
    kCTFontManagerScopePersistent CT_ENUM_AVAILABLE(macos(10.6), ios(13.0), watchos(6.0), tvos(13.0)) = 2,
    /// Font manager scope session.
    kCTFontManagerScopeSession CT_ENUM_AVAILABLE(macos(10.6)) CT_ENUM_UNAVAILABLE(ios, watchos, tvos) = 3,
    /// Font manager scope user.
    kCTFontManagerScopeUser CT_ENUM_AVAILABLE(macos(10.6), ios(13.0), watchos(6.0), tvos(13.0)) = 2
};

/// The descriptor attribute for font registration user info.
CT_EXPORT const CFStringRef kCTFontRegistrationUserInfoAttribute
    CT_AVAILABLE(ios(13.0)) API_UNAVAILABLE(macos, watchos, tvos);

/// Makes a file's fonts available in a scope.
CT_EXPORT bool CTFontManagerRegisterFontsForURL(CFURLRef fontURL, CTFontManagerScope scope, CFErrorRef *error)
    CT_AVAILABLE(macos(10.6), ios(4.1), watchos(2.0), tvos(9.0));

/// Takes back a file's registration.
CT_EXPORT bool CTFontManagerUnregisterFontsForURL(CFURLRef fontURL, CTFontManagerScope scope, CFErrorRef *error)
    CT_AVAILABLE(macos(10.6), ios(4.1), watchos(2.0), tvos(9.0));

/// Makes a Core Graphics font available to the process.
CT_EXPORT bool CTFontManagerRegisterGraphicsFont(CGFontRef font, CFErrorRef *error)
    CT_DEPRECATED("Use CTFontManagerCreateFontDescriptorsFromData or CTFontManagerRegisterFontsForURL", macos(10.8, 15), ios(4.1, 18), watchos(2, 11), tvos(9, 18));

/// Takes back a Core Graphics font's registration.
CT_EXPORT bool CTFontManagerUnregisterGraphicsFont(CGFontRef font, CFErrorRef *error)
    CT_DEPRECATED("Use the API corresponding to the one used to register the font", macos(10.8, 15), ios(4.1, 18), watchos(2, 11), tvos(9, 18));

/// Makes several files' fonts available, with an array of errors for those that failed.
CT_EXPORT bool CTFontManagerRegisterFontsForURLs(CFArrayRef fontURLs, CTFontManagerScope scope, CFArrayRef _Nullable *_Nullable errors)
    CT_DEPRECATED_WITH_REPLACEMENT("CTFontManagerRegisterFontURLs", macos(10.6, 10.15), ios(4.1, 13.0), watchos(2.0, 6.0), tvos(9.0, 13.0));

/// Takes back several files' registrations.
CT_EXPORT bool CTFontManagerUnregisterFontsForURLs(CFArrayRef fontURLs, CTFontManagerScope scope, CFArrayRef _Nullable *_Nullable errors)
    CT_DEPRECATED_WITH_REPLACEMENT("CTFontManagerUnregisterFontURLs", macos(10.6, 10.15), ios(4.1, 13.0), watchos(2.0, 6.0), tvos(9.0, 13.0));

#if defined(__BLOCKS__)
/// Makes several files' fonts available, telling a block of errors as it goes.
CT_EXPORT void CTFontManagerRegisterFontURLs(CFArrayRef fontURLs, CTFontManagerScope scope, bool enabled, bool (^ _Nullable registrationHandler)(CFArrayRef errors, bool done))
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// Takes back several files' registrations, telling a block of errors as it goes.
CT_EXPORT void CTFontManagerUnregisterFontURLs(CFArrayRef fontURLs, CTFontManagerScope scope, bool (^ _Nullable registrationHandler)(CFArrayRef errors, bool done))
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// Makes the fonts of descriptors available, telling a block of errors as it goes.
CT_EXPORT void CTFontManagerRegisterFontDescriptors(CFArrayRef fontDescriptors, CTFontManagerScope scope, bool enabled, bool (^ _Nullable registrationHandler)(CFArrayRef errors, bool done))
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// Takes back the registration of descriptors' fonts, telling a block of errors as it goes.
CT_EXPORT void CTFontManagerUnregisterFontDescriptors(CFArrayRef fontDescriptors, CTFontManagerScope scope, bool (^ _Nullable registrationHandler)(CFArrayRef errors, bool done))
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// Makes fonts from a bundle's asset catalog available.
CT_EXPORT void CTFontManagerRegisterFontsWithAssetNames(CFArrayRef fontAssetNames, CFBundleRef _Nullable bundle, CTFontManagerScope scope, bool enabled, bool (^ _Nullable registrationHandler)(CFArrayRef errors, bool done))
    CT_AVAILABLE(ios(13.0)) API_UNAVAILABLE(macos, watchos, tvos);
#endif

/// Turns the fonts of descriptors on or off.
CT_EXPORT void CTFontManagerEnableFontDescriptors(CFArrayRef descriptors, bool enable)
    CT_AVAILABLE(macos(10.6)) CT_UNAVAILABLE(ios, watchos, tvos);

/// The scope a file's fonts are registered in.
CT_EXPORT CTFontManagerScope CTFontManagerGetScopeForURL(CFURLRef fontURL)
    CT_AVAILABLE(macos(10.6)) CT_UNAVAILABLE(ios, watchos, tvos);

/// Descriptors of the fonts the app registered in a scope.
CT_EXPORT CFArrayRef CTFontManagerCopyRegisteredFontDescriptors(CTFontManagerScope scope, bool enabled)
    CT_AVAILABLE(ios(13.0)) API_UNAVAILABLE(macos, watchos, tvos);

#if defined(__BLOCKS__)
/// Asks for fonts by descriptor and passes on those that weren't found.
CT_EXPORT void CTFontManagerRequestFonts(CFArrayRef fontDescriptors, void (^completionHandler)(CFArrayRef unresolvedFontDescriptors))
    CT_AVAILABLE(ios(13.0)) API_UNAVAILABLE(macos, watchos, tvos);
#endif

/// Whether a file is a font that can be used.
CT_EXPORT bool CTFontManagerIsSupportedFont(CFURLRef fontURL)
    CT_AVAILABLE(macos(10.6)) CT_UNAVAILABLE(ios, watchos, tvos);

#if defined(__BLOCKS__)
/// A run loop source that answers other processes' requests for fonts.
CT_EXPORT CFRunLoopSourceRef _Nullable CTFontManagerCreateFontRequestRunLoopSource(CFIndex sourceOrder, CFArrayRef (^createMatchesCallback)(CFDictionaryRef requestAttributes, pid_t requestingProcess))
    CT_DEPRECATED("This functionality will be removed in a future release", macos(10.6, 11.0)) CT_UNAVAILABLE(ios, watchos, tvos);
#endif

/// Font manager bundle identifier.
CT_EXPORT const CFStringRef kCTFontManagerBundleIdentifier
    CT_AVAILABLE(macos(10.6)) CT_UNAVAILABLE(ios, watchos, tvos);

/// Values for font manager auto activation setting.
typedef CF_ENUM(uint32_t, CTFontManagerAutoActivationSetting) {
    /// Font manager auto activation default.
    kCTFontManagerAutoActivationDefault = 0,
    /// Font manager auto activation disabled.
    kCTFontManagerAutoActivationDisabled = 1,
    /// Font manager auto activation enabled.
    kCTFontManagerAutoActivationEnabled = 2,
    /// Font manager auto activation prompt user.
    kCTFontManagerAutoActivationPromptUser CT_ENUM_DEPRECATED("Deprecated", macos(10.6, 10.13)) CT_ENUM_UNAVAILABLE(ios, watchos, tvos) = 3
};

/// Sets whether missing fonts are activated for an application.
CT_EXPORT void CTFontManagerSetAutoActivationSetting(CFStringRef _Nullable bundleIdentifier, CTFontManagerAutoActivationSetting setting)
    CT_AVAILABLE(macos(10.6)) CT_UNAVAILABLE(ios, watchos, tvos);

/// Whether missing fonts are activated for an application.
CT_EXPORT CTFontManagerAutoActivationSetting CTFontManagerGetAutoActivationSetting(CFStringRef _Nullable bundleIdentifier)
    CT_AVAILABLE(macos(10.6)) CT_UNAVAILABLE(ios, watchos, tvos);

/// Posted when: font manager registered fonts changed.
CT_EXPORT const CFStringRef kCTFontManagerRegisteredFontsChangedNotification
    CT_AVAILABLE(macos(10.6), ios(7.0), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
