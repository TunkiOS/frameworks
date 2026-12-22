#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableIndexDescription : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic, nullable) NSFileProtectionType protectionClass;
@end

#ifdef __cplusplus
}
#endif
