// The constants CoreLocation exports, with the values the system's library holds.
#import <CoreLocation/CoreLocation.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"_LocationEssentials\"");

NSString *const _Nonnull kCLErrorDomain = @"kCLErrorDomain";
NSString *const kCLErrorUserInfoAlternateRegionKey = @"kCLErrorUserInfoAlternateRegionKey";
const CLLocationDegrees kCLHeadingFilterNone = -1;

#include <TargetConditionals.h>

// The headers have this on iOS only.
#if TARGET_OS_IPHONE && !TARGET_OS_MACCATALYST
const NSErrorDomain CLLocationPushServiceErrorDomain = @"CLLocationPushServiceErrorDomain";
#endif
