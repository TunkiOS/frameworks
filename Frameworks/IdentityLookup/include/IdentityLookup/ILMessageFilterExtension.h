#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IdentityLookup/ILBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILMessageFilterExtension : NSObject
@end

#ifdef __cplusplus
}
#endif
