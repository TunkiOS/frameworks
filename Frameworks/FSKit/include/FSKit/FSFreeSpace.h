#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSFreeSpace : NSObject
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (void)populateWithBytes:(uint64_t)freeSpaceBytes __attribute__((swift_name("populate(bytes:)")));
@property (readonly, class) FSFreeSpace * _Nonnull noUpdate;
@end

#ifdef __cplusplus
}
#endif
