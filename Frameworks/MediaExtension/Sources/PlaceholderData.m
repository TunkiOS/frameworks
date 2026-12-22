// The constants MediaExtension exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <MediaExtension/MediaExtension.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"VideoToolbox\"");

const NSNotificationName MERAWProcessorReadyForMoreMediaDataDidChangeNotification = @"MERAWProcessorReadyForMoreMediaDataDidChangeNotification";
const NSNotificationName MERAWProcessorValuesDidChangeNotification = @"MERAWProcessorValuesDidChangeNotification";
const NSNotificationName MEVideoDecoderReadyForMoreMediaDataDidChangeNotification = @"MEVideoDecoderReadyForMoreMediaDataDidChangeNotification";
const NSErrorDomain MediaExtensionErrorDomain = @"MediaExtensionErrorDomain";
