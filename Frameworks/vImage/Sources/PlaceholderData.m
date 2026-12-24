// The constants vImage exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <vImage/vImage.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");

const CGFloat *kvImageDecodeArray_16Q12Format;
