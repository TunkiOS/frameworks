#import <CoreLocation/CoreLocation.h>

// Placemarks' members that use Contacts' classes, and the initializer frameworks built on this one use.

extern __attribute__((visibility("hidden"))) void CLPlacemarkFill(CLPlacemark *placemark, CLLocation *location, NSDictionary *address,
                                                                   CLRegion *region, NSArray *areas, NSTimeZone *timeZone);
extern __attribute__((visibility("hidden"))) NSObject *CLPlacemarkPostalAddress(CLPlacemark *placemark);

@implementation CLPlacemark (ContactsAdditions)

- (CNPostalAddress *)postalAddress { return (id)CLPlacemarkPostalAddress(self); }

@end

/// What is asked of the region around a map item.
@protocol CLMapItemRegion
@property (nonatomic, readonly) BOOL hasNorthLat, hasSouthLat, hasEastLng, hasWestLng;
@property (nonatomic, readonly) double northLat, southLat, eastLng, westLng;
@end

/// What is asked of a map item.
@protocol CLMapItem
@property (nonatomic, readonly, getter=isValid) BOOL valid;
@property (nonatomic, readonly) CLLocationCoordinate2D coordinate;
@property (nonatomic, readonly) NSDictionary *addressDictionary;
@property (nonatomic, readonly) NSArray<NSString *> *areasOfInterest;
@property (nonatomic, readonly) NSTimeZone *timezone;
@property (nonatomic, readonly) id<CLMapItemRegion> geoFenceMapRegion;
@end

/// The circle in the middle of a map item's region that reaches its southwest corner.
static CLRegion *CLCircleOfMapItemRegion(id<CLMapItemRegion> box) {
    if (!box.hasNorthLat || !box.hasSouthLat || !box.hasEastLng || !box.hasWestLng) return nil;
    // A region whose east is less than its west crosses the 180th meridian.
    double east = box.eastLng < box.westLng ? box.eastLng + 360 : box.eastLng, longitude = (box.westLng + east) / 2;
    CLLocationCoordinate2D center = {(box.northLat + box.southLat) / 2, longitude > 180 ? longitude - 360 : longitude};
    CLLocation *middle = [[CLLocation alloc] initWithLatitude:center.latitude longitude:center.longitude];
    CLLocationDistance radius = [middle distanceFromLocation:[[CLLocation alloc] initWithLatitude:box.southLat longitude:box.westLng]];
    return [[CLCircularRegion alloc] initWithCenter:center radius:radius
                                         identifier:[NSString stringWithFormat:@"<%+.8f,%+.8f> radius %.2f", center.latitude, center.longitude, radius]];
}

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
    if (self) CLPlacemarkFill(self, location, addressDictionary, region, areasOfInterest, nil);
    return self;
}

/// The placemark of a map item of GeoServices.
// QUIRK: there is none for no item, for one that isn't valid, or for one whose coordinate isn't. The location has an accuracy of
// 100 meters, and the region is a circle named for its center and radius, or none if the item's has no edges. No header declares
// it. Observed on macOS 27.0.1 with the items of MapKit's MKMapItem; the public test pins it.
+ (instancetype)placemarkWithGEOMapItem:(id<CLMapItem>)item {
    if (!item.valid || !CLLocationCoordinate2DIsValid(item.coordinate)) return nil;
    CLLocation *location = [[CLLocation alloc] initWithCoordinate:item.coordinate altitude:0 horizontalAccuracy:100 verticalAccuracy:-1
                                                        timestamp:NSDate.date];
    // The headers keep programs from calling -init.
    CLPlacemark *placemark = [(NSObject *)[self alloc] init];
    CLPlacemarkFill(placemark, location, item.addressDictionary, CLCircleOfMapItemRegion(item.geoFenceMapRegion), item.areasOfInterest, item.timezone);
    return placemark;
}

@end
