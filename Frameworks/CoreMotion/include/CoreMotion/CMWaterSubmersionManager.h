#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>
#import <CoreMotion/CMWaterSubmersionData.h>

@class CMWaterSubmersionManager;

#ifdef __cplusplus
extern "C" {
#endif

/// Is told of dives.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macCatalyst, macos, tvos)
@protocol CMWaterSubmersionManagerDelegate <NSObject>
@optional
/// The device went into water or came out.
- (void)manager:(nonnull CMWaterSubmersionManager *)manager didUpdateEvent:(nonnull CMWaterSubmersionEvent *)event;
/// There is a new depth.
- (void)manager:(nonnull CMWaterSubmersionManager *)manager didUpdateMeasurement:(nonnull CMWaterSubmersionMeasurement *)measurement;
/// There is a new temperature.
- (void)manager:(nonnull CMWaterSubmersionManager *)manager didUpdateTemperature:(nonnull CMWaterTemperature *)measurement;
/// Something can't be measured.
- (void)manager:(nonnull CMWaterSubmersionManager *)manager errorOccurred:(nonnull NSError *)error;
@end

/// Measures dives.
__attribute__((visibility("default"))) API_AVAILABLE(watchos(9.0), ios(16.0)) API_UNAVAILABLE(macos, tvos, macCatalyst)
@interface CMWaterSubmersionManager : NSObject
/// Is told of dives.
@property (nonatomic, weak, nullable) id<CMWaterSubmersionManagerDelegate> delegate;
/// Whether this device can.
@property (readonly, nonatomic, class) BOOL waterSubmersionAvailable;
/// Whether the user lets the program have this data.
@property (readonly, nonatomic, class) CMAuthorizationStatus authorizationStatus;
/// How deep it can be measured, or nil if this device can't.
@property (readonly, nonatomic, nullable) NSMeasurement<NSUnitLength *> *maximumDepth;
@end

#ifdef __cplusplus
}
#endif
