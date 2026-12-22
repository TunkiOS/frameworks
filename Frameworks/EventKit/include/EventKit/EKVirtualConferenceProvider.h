#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <EventKit/EKVirtualConferenceDescriptor.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0))
@interface EKVirtualConferenceProvider : NSObject <NSExtensionRequestHandling>
- (void)fetchAvailableRoomTypesWithCompletionHandler:(nonnull void (^)(NSArray<EKVirtualConferenceRoomTypeDescriptor *> * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)fetchVirtualConferenceForIdentifier:(nonnull EKVirtualConferenceRoomTypeIdentifier)identifier completionHandler:(nonnull void (^)(EKVirtualConferenceDescriptor * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
