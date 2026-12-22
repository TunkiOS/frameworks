#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NearbyInteraction/NIExport.h>
#import <simd/simd.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NIDLTDOACoordinatesType : NSInteger;
typedef enum NIDLTDOACoordinatesType NIDLTDOACoordinatesType API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos, macCatalyst);

enum NIDLTDOACoordinatesType : NSInteger {
    NIDLTDOACoordinatesTypeGeodetic = 0,
    NIDLTDOACoordinatesTypeRelative = 1
};
enum __attribute__((enum_extensibility(open))) NIDLTDOAMeasurementType : NSInteger;
typedef enum NIDLTDOAMeasurementType NIDLTDOAMeasurementType API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos, macCatalyst);

enum NIDLTDOAMeasurementType : NSInteger {
    NIDLTDOAMeasurementTypePoll = 0,
    NIDLTDOAMeasurementTypeResponse = 1,
    NIDLTDOAMeasurementTypeFinal = 2
};

__attribute__((swift_name("NIDLTDOAMeasurement.FloorElevation"))) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos, macCatalyst) __attribute__((visibility("default")))
@interface NIDLTDOAMeasurementFloorElevation : NSObject <NSCopying>
@property (readonly, assign, nonatomic) NSInteger floorNumber;
@property (readonly, assign, nonatomic) double height;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos, macCatalyst) __attribute__((visibility("default")))
@interface NIDLTDOAMeasurement : NSObject <NSCopying, NSSecureCoding>
@property (readonly, assign, nonatomic) NSUInteger address;
@property (readonly, assign, nonatomic) NSUInteger clusterInitiatorAddress API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@property (readonly, assign, nonatomic) NIDLTDOAMeasurementType measurementType;
@property (readonly, assign, nonatomic) double transmitTime;
@property (readonly, assign, nonatomic) uint64_t rawTransmitTime API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@property (readonly, assign, nonatomic) double receiveTime;
@property (readonly, assign, nonatomic) uint64_t rawReceiveTime API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@property (readonly, assign, nonatomic) double signalStrength;
@property (readonly, assign, nonatomic) double carrierFrequencyOffset;
@property (readonly, nonatomic, strong, nullable) NSNumber *responderClockFrequencyOffset __attribute__((swift_private)) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
@property (readonly, assign, nonatomic) NIDLTDOACoordinatesType coordinatesType;
@property (readonly, assign, nonatomic) simd_double3 coordinates;
@property (readonly, copy, nonatomic, nullable) NIDLTDOAMeasurementFloorElevation *floorElevation API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
