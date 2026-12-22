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

__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncGenericGrayProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncGenericGrayGamma22Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncGenericRGBProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncGenericCMYKProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncDisplayP3Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSRGBProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncAdobeRGB1998Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncGenericLabProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncGenericXYZProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncACESCGLinearProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncDCIP3Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncITUR709Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncITUR2020Profile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncROMMRGBProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncWebSafeColorsProfile API_AVAILABLE(macos(13.0), ios(16.1));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfileHeader API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfileClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfileColorSpace API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfilePCS API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfileURL API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfileDescription API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfileMD5Digest API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfileIsValid API_AVAILABLE(macos(13.0), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigAToB0Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigAToB1Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigAToB2Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigBToA0Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigBToA1Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigBToA2Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigCmykData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigGrayData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigLabData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigRgbData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigXYZData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigAbstractClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigBlueTRCTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigBlueColorantTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigMediaBlackPointTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigCopyrightTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigProfileDescriptionTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigDeviceModelDescTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigDeviceMfgDescTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigGreenTRCTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigGreenColorantTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigGamutTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigGrayTRCTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigLinkClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigDisplayClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigNamedColor2Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigNamedColorClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigPreview0Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigPreview1Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigPreview2Tag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigOutputClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigProfileSequenceDescTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigRedTRCTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigRedColorantTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigInputClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigColorSpaceClass API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigTechnologyTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigViewingConditionsTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigViewingCondDescTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncSigMediaWhitePointTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef kColorSyncProfileComputerDomain API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncProfileUserDomain API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#define COLORSYNC_PROFILE_INSTALL_ENTITLEMENT "com.apple.developer.ColorSync.profile.install"

__attribute__((visibility("default"))) extern CFTypeID ColorSyncProfileGetTypeID(void) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreate(CFDataRef _Nonnull data, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithURL(CFURLRef _Nonnull url, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncDoNotSubstituteProfiles API_AVAILABLE(macos(26.1), ios(26.1));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithURLAndOptions(CFURLRef _Nonnull url, CFDictionaryRef _Nullable options, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(26.1), ios(26.1));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithName(CFStringRef _Nonnull name) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithDisplayID(uint32_t displayID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateDeviceProfile(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull deviceID, CFTypeRef _Nonnull profileID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern ColorSyncMutableProfileRef _Nullable ColorSyncProfileCreateMutable(void) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncMutableProfileRef _Nullable ColorSyncProfileCreateMutableCopy(ColorSyncProfileRef _Nonnull prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateLink(CFArrayRef _Nonnull profileInfo, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileVerify(ColorSyncProfileRef _Nonnull prof, CFErrorRef _Nullable * _Nullable errors, CFErrorRef _Nullable * _Nullable warnings) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileIsWideGamut(ColorSyncProfileRef _Nonnull) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileIsMatrixBased(ColorSyncProfileRef _Nonnull) API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileIsPQBased(ColorSyncProfileRef _Nonnull) API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileIsHLGBased(ColorSyncProfileRef _Nonnull) API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern float ColorSyncProfileEstimateGammaWithDisplayID(const int32_t displayID, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncProfileGetDisplayTransferFormulaFromVCGT(ColorSyncProfileRef _Nonnull profile, float * _Nonnull redMin, float * _Nonnull redMax, float * _Nonnull redGamma, float * _Nonnull greenMin, float * _Nonnull greenMax, float * _Nonnull greenGamma, float * _Nonnull blueMin, float * _Nonnull blueMax, float * _Nonnull blueGamma) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFDataRef _Nullable ColorSyncProfileCreateDisplayTransferTablesFromVCGT(ColorSyncProfileRef _Nonnull profile, size_t * _Nonnull nSamplesPerChannel) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern float ColorSyncProfileEstimateGamma(ColorSyncProfileRef _Nonnull prof, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(26.1));

#define COLORSYNC_MD5_LENGTH 16

typedef struct {
    uint8_t digest[16];
} ColorSyncMD5;
__attribute__((visibility("default"))) extern ColorSyncMD5 ColorSyncProfileGetMD5(ColorSyncProfileRef _Nonnull prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFDataRef _Nonnull ColorSyncProfileCopyData(ColorSyncProfileRef _Nonnull prof, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFURLRef _Nonnull ColorSyncProfileGetURL(ColorSyncProfileRef _Nonnull prof, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFDataRef _Nonnull ColorSyncProfileCopyHeader(ColorSyncProfileRef _Nonnull prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern void ColorSyncProfileSetHeader(ColorSyncMutableProfileRef _Nonnull prof, CFDataRef _Nonnull header) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable ColorSyncProfileCopyDescriptionString(ColorSyncProfileRef _Nonnull prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFArrayRef _Nullable ColorSyncProfileCopyTagSignatures(ColorSyncProfileRef _Nonnull prof) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern bool ColorSyncProfileContainsTag(ColorSyncProfileRef _Nonnull prof, CFStringRef _Nonnull signature) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFDataRef _Nullable ColorSyncProfileCopyTag(ColorSyncProfileRef _Nonnull prof, CFStringRef _Nonnull signature) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern void ColorSyncProfileSetTag(ColorSyncMutableProfileRef _Nonnull prof, CFStringRef _Nonnull signature, CFDataRef _Nonnull data) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern void ColorSyncProfileRemoveTag(ColorSyncMutableProfileRef _Nonnull prof, CFStringRef _Nonnull signature) API_AVAILABLE(macos(10.4), ios(16.0));
typedef bool (*ColorSyncProfileIterateCallback)(CFDictionaryRef _Nonnull, void * _Nonnull);
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfileCacheSeed;
__attribute__((visibility("default"))) extern void ColorSyncIterateInstalledProfiles(ColorSyncProfileIterateCallback _Nullable callBack, uint32_t * _Nullable seed, void * _Nullable userInfo, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef kColorSyncWaitForCacheReply API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern void ColorSyncIterateInstalledProfilesWithOptions(ColorSyncProfileIterateCallback _Nullable callBack, uint32_t * _Nullable seed, void * _Nullable userInfo, CFDictionaryRef _Nullable options, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncProfileInstall(ColorSyncProfileRef _Nonnull profile, CFStringRef _Nonnull domain, CFStringRef _Nonnull subpath, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncProfileUninstall(ColorSyncProfileRef _Nonnull profile, CFErrorRef _Nullable * _Nullable error) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
