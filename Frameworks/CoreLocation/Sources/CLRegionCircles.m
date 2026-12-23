#import <CoreLocation/CoreLocation.h>

// The circle of a region, which iOS 4 had on every region. Swift can't see those members on iOS, so they are here,
// over CLRegion.swift.

#define HIDDEN __attribute__((visibility("hidden")))
extern HIDDEN CLLocationCoordinate2D CLRegionDetailsCenter(CLRegion *region);
extern HIDDEN double CLRegionDetailsRadius(CLRegion *region);
extern HIDDEN BOOL CLRegionDetailsContain(CLRegion *region, CLLocationCoordinate2D coordinate);

@implementation CLRegion (Circle)

- (instancetype)initCircularRegionWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius identifier:(NSString *)identifier {
    return (id)[[CLCircularRegion alloc] initWithCenter:center radius:radius identifier:identifier];
}

- (CLLocationCoordinate2D)center { return CLRegionDetailsCenter(self); }
- (CLLocationDistance)radius { return CLRegionDetailsRadius(self); }
- (BOOL)containsCoordinate:(CLLocationCoordinate2D)coordinate { return CLRegionDetailsContain(self, coordinate); }

@end

@implementation CLCircularRegion (Circle)

- (CLLocationCoordinate2D)center { return CLRegionDetailsCenter(self); }
- (CLLocationDistance)radius { return CLRegionDetailsRadius(self); }
- (BOOL)containsCoordinate:(CLLocationCoordinate2D)coordinate { return CLRegionDetailsContain(self, coordinate); }

@end

@implementation CLBeaconRegion (Advertising)

// The data a device would advertise to be the region's beacon. macOS 27 has none to give, and neither is there any here.
- (NSMutableDictionary<NSString *, id> *)peripheralDataWithMeasuredPower:(NSNumber *)measuredPower {
    id none = nil;
    return none;
}

@end
