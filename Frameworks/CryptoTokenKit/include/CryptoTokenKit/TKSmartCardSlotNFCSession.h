#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macCatalyst(26.0), visionos(26.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface TKSmartCardSlotNFCSession : NSObject
@property (readonly, copy, nonatomic, nullable) NSString *slotName;
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)updateWithMessage:(nonnull NSString *)message error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("update(message:)")));
- (void)endSession;
@end

#ifdef __cplusplus
}
#endif
