#pragma once
#include <os/availability.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXSetGroupCallAction : CXCallAction
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID callUUIDToGroupWith:(nullable NSUUID *)callUUIDToGroupWith __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSUUID *callUUIDToGroupWith;
@end

#ifdef __cplusplus
}
#endif
