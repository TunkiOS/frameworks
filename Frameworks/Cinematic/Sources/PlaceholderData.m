// The constants Cinematic exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <Cinematic/Cinematic.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

const NSErrorDomain CNCinematicErrorDomain = @"CNCinematicErrorDomain";
