// The constants SafetyKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <SafetyKit/SafetyKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSErrorDomain SAErrorDomain = @"SAErrorDomain";
