#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSContext : NSObject
@property (readonly) NSInteger realUserID;
@property (readonly) NSInteger effectiveUserID;
@property (readonly) NSInteger realGroupID;
@property (readonly) NSInteger effectiveGroupID;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
