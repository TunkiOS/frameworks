// The constants Speech exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <Speech/Speech.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const NSErrorDomain _Nonnull SFSpeechErrorDomain = @"SFSpeechErrorDomain";
