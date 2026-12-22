#pragma once
#include <os/availability.h>
#import <SensorKit/SRAbsoluteTime.h>
#import <SensorKit/SRDevice.h>
#import <SensorKit/SRSensors.h>
#import <SensorKit/SRFetchRequest.h>
#import <SensorKit/SRFetchResult.h>
#import <SensorKit/SRAuthorization.h>
#import <Foundation/Foundation.h>

@class SRSensorReader;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@protocol SRSensorReaderDelegate <NSObject>
@optional
- (BOOL)sensorReader:(nonnull SRSensorReader *)reader fetchingRequest:(nonnull SRFetchRequest *)fetchRequest didFetchResult:(nonnull SRFetchResult *)result;
- (void)sensorReader:(nonnull SRSensorReader *)reader didCompleteFetch:(nonnull SRFetchRequest *)fetchRequest;
- (void)sensorReader:(nonnull SRSensorReader *)reader fetchingRequest:(nonnull SRFetchRequest *)fetchRequest failedWithError:(nonnull NSError *)error;
- (void)sensorReader:(nonnull SRSensorReader *)reader didChangeAuthorizationStatus:(SRAuthorizationStatus)authorizationStatus;
- (void)sensorReaderWillStartRecording:(nonnull SRSensorReader *)reader;
- (void)sensorReader:(nonnull SRSensorReader *)reader startRecordingFailedWithError:(nonnull NSError *)error;
- (void)sensorReaderDidStopRecording:(nonnull SRSensorReader *)reader;
- (void)sensorReader:(nonnull SRSensorReader *)reader stopRecordingFailedWithError:(nonnull NSError *)error;
- (void)sensorReader:(nonnull SRSensorReader *)reader didFetchDevices:(nonnull NSArray<SRDevice *> *)devices;
- (void)sensorReader:(nonnull SRSensorReader *)reader fetchDevicesDidFailWithError:(nonnull NSError *)error;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos)
@interface SRSensorReader : NSObject
- (nonnull instancetype)initWithSensor:(nonnull SRSensor)sensor;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)startRecording;
- (void)stopRecording;
- (void)fetchDevices;
- (void)fetch:(nonnull SRFetchRequest *)request;
@property (readonly) SRAuthorizationStatus authorizationStatus;
@property (readonly, copy) SRSensor _Nonnull sensor;
@property (weak) id<SRSensorReaderDelegate> _Nullable delegate;
+ (void)requestAuthorizationForSensors:(nonnull NSSet<SRSensor> *)sensors completion:(nonnull void (^)(NSError * _Nullable))completion;
@end

#ifdef __cplusplus
}
#endif
