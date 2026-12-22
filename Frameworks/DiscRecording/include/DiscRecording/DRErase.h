#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <DiscRecording/DRCoreErase.h>
#import <DiscRecording/DRDevice.h>
#import <AvailabilityMacros.h>

@interface DRErase : NSObject {
@private
    void *_ref;
}
+ (DRErase *)eraseForDevice:(DRDevice *)device;
- (id)initWithDevice:(DRDevice *)device;
- (void)start;
- (NSDictionary *)status;
- (NSDictionary *)properties;
- (void)setProperties:(NSDictionary *)properties;
- (DRDevice *)device;
@end

@interface DRErase(PropertyConvenienceMethods)
- (NSString *)eraseType;
- (void)setEraseType:(NSString *)type;
@end

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const DREraseTypeKey API_AVAILABLE(macos(10.2));
extern NSString *const DREraseTypeQuick API_AVAILABLE(macos(10.2));
extern NSString *const DREraseTypeComplete API_AVAILABLE(macos(10.2));
extern NSString *const DREraseStatusChangedNotification API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
