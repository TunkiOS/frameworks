// The constants VideoDecodeAcceleration exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <VideoDecodeAcceleration/VDADecoder.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");

const CFStringRef kVDADecoderConfiguration_Height = CFSTR("height");
const CFStringRef kVDADecoderConfiguration_SourceFormat = CFSTR("format");
const CFStringRef kVDADecoderConfiguration_Width = CFSTR("width");
const CFStringRef kVDADecoderConfiguration_avcCData = CFSTR("avcC");
