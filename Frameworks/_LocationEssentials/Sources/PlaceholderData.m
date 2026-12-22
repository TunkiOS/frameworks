// The constants _LocationEssentials exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <_LocationEssentials/CLEssentialsAvailability.h>
#import <_LocationEssentials/CLLocationEssentials.h>
#import <_LocationEssentials/LocationEssentials.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

const CLLocationDistance CLLocationDistanceMax = 1.7976931348623157e+308;
const NSTimeInterval CLTimeIntervalMax = 1.7976931348623157e+308;
const CLLocationDistance kCLDistanceFilterNone = -1;
const CLLocationAccuracy kCLLocationAccuracyBest = -1;
const CLLocationAccuracy kCLLocationAccuracyBestForNavigation = -2;
const CLLocationAccuracy kCLLocationAccuracyHundredMeters = 100;
const CLLocationAccuracy kCLLocationAccuracyKilometer = 1000;
const CLLocationAccuracy kCLLocationAccuracyNearestTenMeters = 10;
const CLLocationAccuracy kCLLocationAccuracyReduced = 6380000;
const CLLocationAccuracy kCLLocationAccuracyThreeKilometers = 3000;
const CLLocationCoordinate2D kCLLocationCoordinate2DInvalid = {-180, -180};
