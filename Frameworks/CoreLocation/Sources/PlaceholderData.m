// The constants CoreLocation exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <CoreLocation/CoreLocation.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"_LocationEssentials\"");

NSString *const _Nonnull kCLErrorDomain = @"kCLErrorDomain";
NSString *const kCLErrorUserInfoAlternateRegionKey = @"kCLErrorUserInfoAlternateRegionKey";
const CLLocationDegrees kCLHeadingFilterNone = -1;
