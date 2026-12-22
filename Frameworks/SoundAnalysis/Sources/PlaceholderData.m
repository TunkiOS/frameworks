// The constants SoundAnalysis exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <SoundAnalysis/SoundAnalysis.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFAudio\"");
__asm__(".linker_option \"-framework\", \"CoreML\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const SNClassifierIdentifier SNClassifierIdentifierVersion1 = @"com.apple.SoundAnalysis.classifier.v1";
NSString *const SNErrorDomain = @"com.apple.SoundAnalysis";
