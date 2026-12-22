// Placeholder bodies for what VideoDecodeAcceleration declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <VideoDecodeAcceleration/VDADecoder.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "VideoDecodeAcceleration: %s is not implemented\n", name);
    abort();
}

OSStatus VDADecoderCreate(CFDictionaryRef decoderConfiguration, CFDictionaryRef destinationImageBufferAttributes, VDADecoderOutputCallback *outputCallback, void *decoderOutputCallbackRefcon, VDADecoder *decoderOut) { Stop(__func__); }
OSStatus VDADecoderDecode(VDADecoder decoder, uint32_t decodeFlags, CFTypeRef compressedBuffer, CFDictionaryRef frameInfo) { Stop(__func__); }
OSStatus VDADecoderDestroy(VDADecoder decoder) { Stop(__func__); }
OSStatus VDADecoderFlush(VDADecoder decoder, uint32_t flushFlags) { Stop(__func__); }
