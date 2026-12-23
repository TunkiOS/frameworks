// CVPixelFormatDescription: what pixel formats are made of.
#import "Internal.h"

CFDictionaryRef CVPixelFormatDescriptionCreateWithPixelFormatType(CFAllocatorRef allocator, OSType code) {
    return CFBridgingRetain([CVXFormat formatForCode:code].details);
}

CFArrayRef CVPixelFormatDescriptionArrayCreateWithAllPixelFormatTypes(CFAllocatorRef allocator) { return CFBridgingRetain(CVXFormat.allCodes); }

void CVPixelFormatDescriptionRegisterDescriptionWithPixelFormatType(CFDictionaryRef description, OSType code) {
    if (description) [CVXFormat registerDescription:(__bridge NSDictionary *)description code:code];
}

CFStringRef CVPixelFormatTypeCopyFourCharCodeString(OSType code) { return CFBridgingRetain([CVXFormat textForCode:code]); }

// Nothing here can compress pictures in memory.
Boolean CVIsCompressedPixelFormatAvailable(OSType code) { return false; }
