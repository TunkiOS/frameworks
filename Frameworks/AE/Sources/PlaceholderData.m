// The constants AE exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <AE/AE.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

const CFStringRef kAERemoteProcessNameKey = CFSTR("name");
const CFStringRef kAERemoteProcessProcessIDKey = CFSTR("pid");
const CFStringRef kAERemoteProcessURLKey = CFSTR("url");
const CFStringRef kAERemoteProcessUserIDKey = CFSTR("uid");
