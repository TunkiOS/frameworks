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

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@protocol MKGeoJSONObject <NSObject>
@end

API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
@interface MKGeoJSONDecoder : NSObject
- (NSArray<id<MKGeoJSONObject>> * _Nullable)geoJSONObjectsWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)errorPtr __attribute__((swift_name("decode(_:)")));
@end

API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
@interface MKGeoJSONFeature : NSObject <MKGeoJSONObject>
@property (readonly, nonatomic, nullable) NSString *identifier;
@property (readonly, nonatomic, nullable) NSData *properties;
@property (readonly, nonatomic) NSArray<__kindof MKShape<MKGeoJSONObject> *> * _Nonnull geometry;
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKPointAnnotation(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKMultiPoint(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKMultiPolyline(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKMultiPolygon(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKPolyline(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface MKPolygon(MKGeoJSONSerialization) <MKGeoJSONObject>
@end

#ifdef __cplusplus
}
#endif
