// The constants CoreMotion exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <CoreMotion/CoreMotion.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"_LocationEssentials\"");

NSString *const _Nonnull CMErrorDomain = @"CMErrorDomain";
