#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SafetyKit/SABase.h>

@protocol SAEmergencyResponseDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SAEmergencyResponseManagerVoiceCallStatus : NSInteger;
typedef enum SAEmergencyResponseManagerVoiceCallStatus SAEmergencyResponseManagerVoiceCallStatus;

enum __attribute__((swift_name("SAEmergencyResponseManager.VoiceCallStatus"))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos) SAEmergencyResponseManagerVoiceCallStatus : NSInteger {
    SAEmergencyResponseManagerVoiceCallStatusDialing,
    SAEmergencyResponseManagerVoiceCallStatusActive,
    SAEmergencyResponseManagerVoiceCallStatusDisconnected,
    SAEmergencyResponseManagerVoiceCallStatusFailed
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos)
@interface SAEmergencyResponseManager : NSObject
@property (readwrite, nonatomic, weak) id<SAEmergencyResponseDelegate> _Nullable delegate;
- (void)dialVoiceCallToPhoneNumber:(nonnull NSString *)phoneNumber completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos)
@protocol SAEmergencyResponseDelegate <NSObject>
@optional
- (void)emergencyResponseManager:(nonnull SAEmergencyResponseManager *)emergencyResponseManager didUpdateVoiceCallStatus:(SAEmergencyResponseManagerVoiceCallStatus)voiceCallStatus __attribute__((swift_name("emergencyResponseManager(_:didUpdateVoiceCallStatus:)")));
@end

#ifdef __cplusplus
}
#endif
