#pragma once
#include <os/availability.h>
#include <ColorSync/ColorSyncBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) ColorSyncProfile;
typedef const struct ColorSyncProfile *ColorSyncProfileRef;
struct __attribute__((objc_bridge(id))) ColorSyncProfile;
typedef struct ColorSyncProfile *ColorSyncMutableProfileRef;

#define icVersion4Number 0x04000000L
#define icVersion4Point4Number 0x04400000L

__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncGenericGrayProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncGenericGrayGamma22Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncGenericRGBProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncGenericCMYKProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncDisplayP3Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSRGBProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncAdobeRGB1998Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncGenericLabProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncGenericXYZProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncACESCGLinearProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncDCIP3Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncITUR709Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncITUR2020Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncROMMRGBProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncWebSafeColorsProfile API_AVAILABLE(macos(13.0), ios(16.1));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfileHeader API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfileClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfileColorSpace API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfilePCS API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfileURL API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfileDescription API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfileMD5Digest API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfileIsValid API_AVAILABLE(macos(13.0), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigAToB0Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigAToB1Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigAToB2Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigBToA0Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigBToA1Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigBToA2Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigCmykData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigGrayData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigLabData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigRgbData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigXYZData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigAbstractClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigBlueTRCTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigBlueColorantTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigMediaBlackPointTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigCopyrightTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigProfileDescriptionTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigDeviceModelDescTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigDeviceMfgDescTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigGreenTRCTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigGreenColorantTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigGamutTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigGrayTRCTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigLinkClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigDisplayClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigNamedColor2Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigNamedColorClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigPreview0Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigPreview1Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigPreview2Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigOutputClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigProfileSequenceDescTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigRedTRCTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigRedColorantTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigInputClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigColorSpaceClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigTechnologyTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigViewingConditionsTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigViewingCondDescTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncSigMediaWhitePointTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef kColorSyncProfileComputerDomain API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncProfileUserDomain API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#define COLORSYNC_PROFILE_INSTALL_ENTITLEMENT "com.apple.developer.ColorSync.profile.install"

__attribute__((visibility("default"))) extern CFTypeID ColorSyncProfileGetTypeID(void) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreate(CFDataRef COLORSYNC_NONNULL data, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithURL(CFURLRef COLORSYNC_NONNULL url, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncDoNotSubstituteProfiles API_AVAILABLE(macos(26.1), ios(26.1));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithURLAndOptions(CFURLRef COLORSYNC_NONNULL url, CFDictionaryRef _Nullable options, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(26.1), ios(26.1));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithName(CFStringRef COLORSYNC_NONNULL name) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithDisplayID(uint32_t displayID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateDeviceProfile(CFStringRef COLORSYNC_NONNULL deviceClass, CFUUIDRef COLORSYNC_NONNULL deviceID, CFTypeRef COLORSYNC_NONNULL profileID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern ColorSyncMutableProfileRef _Nullable ColorSyncProfileCreateMutable(void) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncMutableProfileRef _Nullable ColorSyncProfileCreateMutableCopy(ColorSyncProfileRef COLORSYNC_NONNULL prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateLink(CFArrayRef COLORSYNC_NONNULL profileInfo, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileVerify(ColorSyncProfileRef COLORSYNC_NONNULL prof, CFErrorRef _Nullable * _Nullable errors, CFErrorRef _Nullable * _Nullable warnings) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileIsWideGamut(ColorSyncProfileRef COLORSYNC_NONNULL) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileIsMatrixBased(ColorSyncProfileRef COLORSYNC_NONNULL) API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileIsPQBased(ColorSyncProfileRef COLORSYNC_NONNULL) API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileIsHLGBased(ColorSyncProfileRef COLORSYNC_NONNULL) API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern float ColorSyncProfileEstimateGammaWithDisplayID(const int32_t displayID, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncProfileGetDisplayTransferFormulaFromVCGT(ColorSyncProfileRef COLORSYNC_NONNULL profile, float * COLORSYNC_NONNULL redMin, float * COLORSYNC_NONNULL redMax, float * COLORSYNC_NONNULL redGamma, float * COLORSYNC_NONNULL greenMin, float * COLORSYNC_NONNULL greenMax, float * COLORSYNC_NONNULL greenGamma, float * COLORSYNC_NONNULL blueMin, float * COLORSYNC_NONNULL blueMax, float * COLORSYNC_NONNULL blueGamma) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFDataRef _Nullable ColorSyncProfileCreateDisplayTransferTablesFromVCGT(ColorSyncProfileRef COLORSYNC_NONNULL profile, size_t * COLORSYNC_NONNULL nSamplesPerChannel) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern float ColorSyncProfileEstimateGamma(ColorSyncProfileRef COLORSYNC_NONNULL prof, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(26.1));

#define COLORSYNC_MD5_LENGTH 16

typedef struct {
    uint8_t digest[16];
} ColorSyncMD5;
__attribute__((visibility("default"))) extern ColorSyncMD5 ColorSyncProfileGetMD5(ColorSyncProfileRef COLORSYNC_NONNULL prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFDataRef COLORSYNC_NONNULL ColorSyncProfileCopyData(ColorSyncProfileRef COLORSYNC_NONNULL prof, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFURLRef COLORSYNC_NONNULL ColorSyncProfileGetURL(ColorSyncProfileRef COLORSYNC_NONNULL prof, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFDataRef COLORSYNC_NONNULL ColorSyncProfileCopyHeader(ColorSyncProfileRef COLORSYNC_NONNULL prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern void ColorSyncProfileSetHeader(ColorSyncMutableProfileRef COLORSYNC_NONNULL prof, CFDataRef COLORSYNC_NONNULL header) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable ColorSyncProfileCopyDescriptionString(ColorSyncProfileRef COLORSYNC_NONNULL prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFArrayRef _Nullable ColorSyncProfileCopyTagSignatures(ColorSyncProfileRef COLORSYNC_NONNULL prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileContainsTag(ColorSyncProfileRef COLORSYNC_NONNULL prof, CFStringRef COLORSYNC_NONNULL signature) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFDataRef _Nullable ColorSyncProfileCopyTag(ColorSyncProfileRef COLORSYNC_NONNULL prof, CFStringRef COLORSYNC_NONNULL signature) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern void ColorSyncProfileSetTag(ColorSyncMutableProfileRef COLORSYNC_NONNULL prof, CFStringRef COLORSYNC_NONNULL signature, CFDataRef COLORSYNC_NONNULL data) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern void ColorSyncProfileRemoveTag(ColorSyncMutableProfileRef COLORSYNC_NONNULL prof, CFStringRef COLORSYNC_NONNULL signature) API_AVAILABLE(macos(10.4), ios(16.0));
typedef bool (*ColorSyncProfileIterateCallback)(CFDictionaryRef COLORSYNC_NONNULL, void * COLORSYNC_NONNULL);
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfileCacheSeed;
__attribute__((visibility("default"))) extern void ColorSyncIterateInstalledProfiles(ColorSyncProfileIterateCallback _Nullable callBack, uint32_t * _Nullable seed, void * _Nullable userInfo, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef kColorSyncWaitForCacheReply API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern void ColorSyncIterateInstalledProfilesWithOptions(ColorSyncProfileIterateCallback _Nullable callBack, uint32_t * _Nullable seed, void * _Nullable userInfo, CFDictionaryRef _Nullable options, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncProfileInstall(ColorSyncProfileRef COLORSYNC_NONNULL profile, CFStringRef COLORSYNC_NONNULL domain, CFStringRef COLORSYNC_NONNULL subpath, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncProfileUninstall(ColorSyncProfileRef COLORSYNC_NONNULL profile, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
