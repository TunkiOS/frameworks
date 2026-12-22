// Placeholder bodies for what ColorSync declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ColorSync/ColorSync.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ColorSync: %s is not implemented\n", name);
    abort();
}

CFUUIDRef _Nonnull CGDisplayCreateUUIDFromDisplayID(uint32_t displayID) { Stop(__func__); }
uint32_t CGDisplayGetDisplayIDFromUUID(CFUUIDRef _Nonnull uuid) { Stop(__func__); }
uint32_t ColorSyncAPIVersion(void) { Stop(__func__); }
CFStringRef ColorSyncCMMCopyCMMIdentifier(ColorSyncCMMRef argument0) { Stop(__func__); }
CFStringRef ColorSyncCMMCopyLocalizedName(ColorSyncCMMRef argument0) { Stop(__func__); }
ColorSyncCMMRef _Nullable ColorSyncCMMCreate(CFBundleRef _Nonnull cmmBundle) { Stop(__func__); }
CFBundleRef ColorSyncCMMGetBundle(ColorSyncCMMRef argument0) { Stop(__func__); }
CFTypeID ColorSyncCMMGetTypeID(void) { Stop(__func__); }
CFTypeRef _Nonnull ColorSyncCreateCodeFragment(CFArrayRef _Nonnull profileSequence, CFDictionaryRef _Nonnull options) { Stop(__func__); }
CFDictionaryRef _Nullable ColorSyncDeviceCopyDeviceInfo(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull devID) { Stop(__func__); }
bool ColorSyncDeviceSetCustomProfiles(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull deviceID, CFDictionaryRef _Nonnull profileInfo) { Stop(__func__); }
void ColorSyncIterateDeviceProfiles(ColorSyncDeviceProfileIterateCallback _Nonnull callBack, void * _Nullable userInfo) { Stop(__func__); }
void ColorSyncIterateInstalledCMMs(ColorSyncCMMIterateCallback _Nonnull callBack, void * _Nullable userInfo) { Stop(__func__); }
void ColorSyncIterateInstalledProfiles(ColorSyncProfileIterateCallback _Nullable callBack, uint32_t * _Nullable seed, void * _Nullable userInfo, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
void ColorSyncIterateInstalledProfilesWithOptions(ColorSyncProfileIterateCallback _Nullable callBack, uint32_t * _Nullable seed, void * _Nullable userInfo, CFDictionaryRef _Nullable options, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
bool ColorSyncProfileContainsHeadroomAdaptiveGainCurve(ColorSyncProfileRef _Nonnull profile) { Stop(__func__); }
bool ColorSyncProfileContainsTag(ColorSyncProfileRef _Nonnull prof, CFStringRef _Nonnull signature) { Stop(__func__); }
CFDataRef _Nonnull ColorSyncProfileCopyData(ColorSyncProfileRef _Nonnull prof, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
CFStringRef _Nullable ColorSyncProfileCopyDescriptionString(ColorSyncProfileRef _Nonnull prof) { Stop(__func__); }
CFDataRef _Nonnull ColorSyncProfileCopyHeader(ColorSyncProfileRef _Nonnull prof) { Stop(__func__); }
CFDictionaryRef _Nullable ColorSyncProfileCopyHeadroomAdaptiveGainCurveInfoDictionary(ColorSyncProfileRef _Nonnull profile) { Stop(__func__); }
CFDataRef _Nullable ColorSyncProfileCopyHeadroomAdaptiveGainCurveMetadata(ColorSyncProfileRef _Nonnull profile) { Stop(__func__); }
CFDataRef _Nullable ColorSyncProfileCopyTag(ColorSyncProfileRef _Nonnull prof, CFStringRef _Nonnull signature) { Stop(__func__); }
CFArrayRef _Nullable ColorSyncProfileCopyTagSignatures(ColorSyncProfileRef _Nonnull prof) { Stop(__func__); }
ColorSyncProfileRef _Nullable ColorSyncProfileCreate(CFDataRef _Nonnull data, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
ColorSyncProfileRef _Nullable ColorSyncProfileCreateCopyWithHeadroomAdaptiveGainCurveInfoDictionary(ColorSyncProfileRef _Nonnull profile, CFDictionaryRef _Nonnull info) { Stop(__func__); }
ColorSyncProfileRef _Nullable ColorSyncProfileCreateCopyWithHeadroomAdaptiveGainCurveMetadata(ColorSyncProfileRef _Nonnull profile, CFDataRef _Nonnull data, CFDictionaryRef _Nullable options) { Stop(__func__); }
ColorSyncProfileRef _Nullable ColorSyncProfileCreateDeviceProfile(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull deviceID, CFTypeRef _Nonnull profileID) { Stop(__func__); }
CFDataRef _Nullable ColorSyncProfileCreateDisplayTransferTablesFromVCGT(ColorSyncProfileRef _Nonnull profile, size_t * _Nonnull nSamplesPerChannel) { Stop(__func__); }
ColorSyncProfileRef _Nullable ColorSyncProfileCreateLink(CFArrayRef _Nonnull profileInfo, CFDictionaryRef _Nullable options) { Stop(__func__); }
ColorSyncMutableProfileRef _Nullable ColorSyncProfileCreateMutable(void) { Stop(__func__); }
ColorSyncMutableProfileRef _Nullable ColorSyncProfileCreateMutableCopy(ColorSyncProfileRef _Nonnull prof) { Stop(__func__); }
ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithDisplayID(uint32_t displayID) { Stop(__func__); }
ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithName(CFStringRef _Nonnull name) { Stop(__func__); }
ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithURL(CFURLRef _Nonnull url, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
ColorSyncProfileRef _Nullable ColorSyncProfileCreateWithURLAndOptions(CFURLRef _Nonnull url, CFDictionaryRef _Nullable options, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
float ColorSyncProfileEstimateGamma(ColorSyncProfileRef _Nonnull prof, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
float ColorSyncProfileEstimateGammaWithDisplayID(const int32_t displayID, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
bool ColorSyncProfileGetDisplayTransferFormulaFromVCGT(ColorSyncProfileRef _Nonnull profile, float * _Nonnull redMin, float * _Nonnull redMax, float * _Nonnull redGamma, float * _Nonnull greenMin, float * _Nonnull greenMax, float * _Nonnull greenGamma, float * _Nonnull blueMin, float * _Nonnull blueMax, float * _Nonnull blueGamma) { Stop(__func__); }
ColorSyncMD5 ColorSyncProfileGetMD5(ColorSyncProfileRef _Nonnull prof) { Stop(__func__); }
CFTypeID ColorSyncProfileGetTypeID(void) { Stop(__func__); }
CFURLRef _Nonnull ColorSyncProfileGetURL(ColorSyncProfileRef _Nonnull prof, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
bool ColorSyncProfileInstall(ColorSyncProfileRef _Nonnull profile, CFStringRef _Nonnull domain, CFStringRef _Nonnull subpath, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
_Bool ColorSyncProfileIsHLGBased(ColorSyncProfileRef argument0) { Stop(__func__); }
_Bool ColorSyncProfileIsMatrixBased(ColorSyncProfileRef argument0) { Stop(__func__); }
_Bool ColorSyncProfileIsPQBased(ColorSyncProfileRef argument0) { Stop(__func__); }
_Bool ColorSyncProfileIsWideGamut(ColorSyncProfileRef argument0) { Stop(__func__); }
void ColorSyncProfileRemoveTag(ColorSyncMutableProfileRef _Nonnull prof, CFStringRef _Nonnull signature) { Stop(__func__); }
void ColorSyncProfileSetHeader(ColorSyncMutableProfileRef _Nonnull prof, CFDataRef _Nonnull header) { Stop(__func__); }
void ColorSyncProfileSetTag(ColorSyncMutableProfileRef _Nonnull prof, CFStringRef _Nonnull signature, CFDataRef _Nonnull data) { Stop(__func__); }
bool ColorSyncProfileUninstall(ColorSyncProfileRef _Nonnull profile, CFErrorRef _Nullable * _Nullable error) { Stop(__func__); }
bool ColorSyncProfileVerify(ColorSyncProfileRef _Nonnull prof, CFErrorRef _Nullable * _Nullable errors, CFErrorRef _Nullable * _Nullable warnings) { Stop(__func__); }
bool ColorSyncRegisterDevice(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull deviceID, CFDictionaryRef _Nonnull deviceInfo) { Stop(__func__); }
bool ColorSyncTransformConvert(ColorSyncTransformRef _Nonnull transform, size_t width, size_t height, void * _Nonnull dst, ColorSyncDataDepth dstDepth, ColorSyncDataLayout dstLayout, size_t dstBytesPerRow, const void * _Nonnull src, ColorSyncDataDepth srcDepth, ColorSyncDataLayout srcLayout, size_t srcBytesPerRow, CFDictionaryRef _Nullable options) { Stop(__func__); }
CFTypeRef _Nullable ColorSyncTransformCopyProperty(ColorSyncTransformRef _Nonnull transform, CFTypeRef _Nonnull key, CFDictionaryRef _Nullable options) { Stop(__func__); }
ColorSyncTransformRef _Nullable ColorSyncTransformCreate(CFArrayRef _Nullable profileSequence, CFDictionaryRef _Nullable options) { Stop(__func__); }
CFArrayRef _Nullable ColorSyncTransformGetProfileSequence(ColorSyncTransformRef _Nonnull transform) { Stop(__func__); }
CFTypeID ColorSyncTransformGetTypeID(void) { Stop(__func__); }
void ColorSyncTransformSetProperty(ColorSyncTransformRef _Nonnull transform, CFTypeRef _Nonnull key, CFTypeRef _Nullable property) { Stop(__func__); }
bool ColorSyncUnregisterDevice(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull deviceID) { Stop(__func__); }
