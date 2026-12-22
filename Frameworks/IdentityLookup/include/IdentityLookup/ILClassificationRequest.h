#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILClassificationRequest : NSObject <NSSecureCoding>
@end

#ifdef __cplusplus
}
#endif
