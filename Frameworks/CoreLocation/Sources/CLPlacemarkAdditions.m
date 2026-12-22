#import <CoreLocation/CoreLocation.h>

// Placemarks' members that use Contacts' classes, and the initializer frameworks built on this one use.

extern __attribute__((visibility("hidden"))) void CLPlacemarkFill(CLPlacemark *placemark, CLLocation *location, NSDictionary *address,
                                                                   CLRegion *region, NSArray *areas);
extern __attribute__((visibility("hidden"))) NSObject *CLPlacemarkPostalAddress(CLPlacemark *placemark);

@implementation CLPlacemark (ContactsAdditions)

- (CNPostalAddress *)postalAddress { return (id)CLPlacemarkPostalAddress(self); }

@end

@interface CLPlacemark (Making)
- (instancetype)initWithLocation:(CLLocation *)location addressDictionary:(NSDictionary *)addressDictionary region:(CLRegion *)region
                 areasOfInterest:(NSArray *)areasOfInterest;
@end

@implementation CLPlacemark (Making)

// Not in the headers: MapKit's placemarks are made with it.
- (instancetype)initWithLocation:(CLLocation *)location addressDictionary:(NSDictionary *)addressDictionary region:(CLRegion *)region
                 areasOfInterest:(NSArray *)areasOfInterest {
    // The headers keep programs from calling -init.
    self = [(NSObject *)self init];
    if (self) CLPlacemarkFill(self, location, addressDictionary, region, areasOfInterest);
    return self;
}

@end
