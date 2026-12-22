#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <DiscRecording/DRCoreBurn.h>
#import <DiscRecording/DRDevice.h>
#import <DiscRecording/DRTrack.h>
#import <AvailabilityMacros.h>

@interface DRBurn : NSObject {
@private
    void *_ref;
}
+ (DRBurn *)burnForDevice:(DRDevice *)device;
- (id)initWithDevice:(DRDevice *)device;
- (void)writeLayout:(id)layout;
- (NSDictionary *)status;
- (void)abort;
- (NSDictionary *)properties;
- (void)setProperties:(NSDictionary *)properties;
- (DRDevice *)device;
@end

@interface DRBurn(PropertyConvenienceMethods)
- (float)requestedBurnSpeed;
- (void)setRequestedBurnSpeed:(float)speed;
- (BOOL)appendable;
- (void)setAppendable:(BOOL)appendable;
- (BOOL)verifyDisc;
- (void)setVerifyDisc:(BOOL)verify;
- (NSString *)completionAction;
- (void)setCompletionAction:(NSString *)action;
@end

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const DRBurnRequestedSpeedKey API_AVAILABLE(macos(10.2));
extern NSString *const DRBurnAppendableKey API_AVAILABLE(macos(10.2));
extern NSString *const DRBurnOverwriteDiscKey API_AVAILABLE(macos(10.3));
extern NSString *const DRBurnVerifyDiscKey API_AVAILABLE(macos(10.2));
extern NSString *const DRBurnCompletionActionKey API_AVAILABLE(macos(10.2));
extern NSString *const DRBurnUnderrunProtectionKey API_AVAILABLE(macos(10.2));
extern NSString *const DRBurnTestingKey API_AVAILABLE(macos(10.2));
extern NSString *const DRSynchronousBehaviorKey API_AVAILABLE(macos(10.2));
extern NSString *const DRBurnFailureActionKey API_AVAILABLE(macos(10.3));
extern NSString *const DRMediaCatalogNumberKey API_AVAILABLE(macos(10.3));
extern NSString *const DRBurnDoubleLayerL0DataZoneBlocksKey API_AVAILABLE(macos(10.4));
extern NSString *const DRBurnStrategyKey API_AVAILABLE(macos(10.3));
extern NSString *const DRBurnStrategyIsRequiredKey API_AVAILABLE(macos(10.3));
extern NSString *const DRCDTextKey API_AVAILABLE(macos(10.4));
extern NSString *const DRBurnCompletionActionEject API_AVAILABLE(macos(10.2));
extern NSString *const DRBurnCompletionActionMount API_AVAILABLE(macos(10.2));
extern NSString *const DRBurnFailureActionEject API_AVAILABLE(macos(10.3));
extern NSString *const DRBurnFailureActionNone API_AVAILABLE(macos(10.3));
extern NSString *const DRBurnStrategyCDTAO API_AVAILABLE(macos(10.3));
extern NSString *const DRBurnStrategyCDSAO API_AVAILABLE(macos(10.3));
extern NSString *const DRBurnStrategyDVDDAO API_AVAILABLE(macos(10.3));
extern NSString *const DRBurnStrategyBDDAO API_AVAILABLE(macos(10.5));
extern NSString *const DRBurnStatusChangedNotification API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
