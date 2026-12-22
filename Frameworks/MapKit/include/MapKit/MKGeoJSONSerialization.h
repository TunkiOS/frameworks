#pragma once
#include <os/availability.h>
#import <MapKit/MapKit.h>
#import <MapKit/MKPointAnnotation.h>
#import <MapKit/MKMultiPoint.h>
#import <MapKit/MKMultiPolyline.h>
#import <MapKit/MKMultiPolygon.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something from GeoJSON.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@protocol MKGeoJSONObject <NSObject>
@end

/// Reads GeoJSON.
API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
@interface MKGeoJSONDecoder : NSObject
/// What is in the data, or nil if it isn't valid.
- (NSArray<id<MKGeoJSONObject>> * _Nullable)geoJSONObjectsWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)errorPtr __attribute__((swift_name("decode(_:)")));
@end

/// Shapes with something to say about them.
API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
@interface MKGeoJSONFeature : NSObject <MKGeoJSONObject>
/// What tells it from others.
@property (readonly, nonatomic, nullable) NSString *identifier;
/// What there is to say, as JSON.
@property (readonly, nonatomic, nullable) NSData *properties;
/// The shapes.
@property (readonly, nonatomic) NSArray<__kindof MKShape<MKGeoJSONObject> *> * _Nonnull geometry;
@end

/// A point can come from GeoJSON.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKPointAnnotation(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

/// A shape of several points can come from GeoJSON.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKMultiPoint(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

/// Several lines can come from GeoJSON.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKMultiPolyline(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

/// Several polygons can come from GeoJSON.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKMultiPolygon(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

/// A line can come from GeoJSON.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKPolyline(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

/// A polygon can come from GeoJSON.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKPolygon(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

#ifdef __cplusplus
}
#endif
