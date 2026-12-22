#import <_LocationEssentials/LocationEssentials.h>

// iOS 2's name for the distance, which Swift can't see on iOS, so it is not in CLLocation.swift.
@implementation CLLocation (EarlierDistance)

- (CLLocationDistance)getDistanceFrom:(const CLLocation *)location {
    return [self distanceFromLocation:location];
}

@end
