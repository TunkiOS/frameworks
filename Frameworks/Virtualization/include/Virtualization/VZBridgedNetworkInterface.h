#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZBridgedNetworkInterface : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, class) NSArray<VZBridgedNetworkInterface *> * _Nonnull networkInterfaces;
@property (readonly, copy) NSString * _Nonnull identifier;
@property (readonly, copy, nullable) NSString *localizedDisplayName;
@end

#ifdef __cplusplus
}
#endif
