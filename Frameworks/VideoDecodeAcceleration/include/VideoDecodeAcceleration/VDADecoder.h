#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>
#include <AvailabilityMacros.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kVDADecoderNoErr = 0,
    kVDADecoderHardwareNotSupportedErr = -12470,
    kVDADecoderFormatNotSupportedErr = -12471,
    kVDADecoderConfigurationError = -12472,
    kVDADecoderDecoderFailedErr = -12473,
    kVDADecoderParamErr = -12474,
    kVDADecoderAllocationFailedErr = -12475
};
struct OpaqueVDADecoder;
typedef struct OpaqueVDADecoder *VDADecoder;
typedef void (*VDADecoderOutputCallback)(void *, CFDictionaryRef, OSStatus, uint32_t, CVImageBufferRef);
extern const CFStringRef kVDADecoderConfiguration_Height;
extern const CFStringRef kVDADecoderConfiguration_Width;
extern const CFStringRef kVDADecoderConfiguration_SourceFormat;
extern const CFStringRef kVDADecoderConfiguration_avcCData;
OSStatus VDADecoderCreate(CFDictionaryRef decoderConfiguration, CFDictionaryRef destinationImageBufferAttributes, VDADecoderOutputCallback *outputCallback, void *decoderOutputCallbackRefcon, VDADecoder *decoderOut) API_DEPRECATED("No longer supported.", macos(10.0, 10.11));

enum {
    kVDADecoderDecodeFlags_DontEmitFrame = 1 << 0
};
OSStatus VDADecoderDecode(VDADecoder decoder, uint32_t decodeFlags, CFTypeRef compressedBuffer, CFDictionaryRef frameInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.11));

enum {
    kVDADecoderFlush_EmitFrames = 1 << 0
};
OSStatus VDADecoderFlush(VDADecoder decoder, uint32_t flushFlags) API_DEPRECATED("No longer supported.", macos(10.0, 10.11));
OSStatus VDADecoderDestroy(VDADecoder decoder) API_DEPRECATED("No longer supported.", macos(10.0, 10.11));

#ifdef __cplusplus
}
#endif
