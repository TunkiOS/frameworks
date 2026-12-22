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

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macCatalyst, macos, tvos)
@protocol CMWaterSubmersionManagerDelegate <NSObject>
@optional
- (void)manager:(nonnull CMWaterSubmersionManager *)manager didUpdateEvent:(nonnull CMWaterSubmersionEvent *)event;
- (void)manager:(nonnull CMWaterSubmersionManager *)manager didUpdateMeasurement:(nonnull CMWaterSubmersionMeasurement *)measurement;
- (void)manager:(nonnull CMWaterSubmersionManager *)manager didUpdateTemperature:(nonnull CMWaterTemperature *)measurement;
- (void)manager:(nonnull CMWaterSubmersionManager *)manager errorOccurred:(nonnull NSError *)error;
@end

__attribute__((visibility("default"))) API_AVAILABLE(watchos(9.0), ios(16.0)) API_UNAVAILABLE(macos, tvos, macCatalyst)
@interface CMWaterSubmersionManager : NSObject
@property (nonatomic, weak, nullable) id<CMWaterSubmersionManagerDelegate> delegate;
@property (readonly, nonatomic, class) BOOL waterSubmersionAvailable;
@property (readonly, nonatomic, class) CMAuthorizationStatus authorizationStatus;
@property (readonly, nonatomic, nullable) NSMeasurement<NSUnitLength *> *maximumDepth;
@end

#ifdef __cplusplus
}
#endif
