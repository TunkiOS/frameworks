#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0))
@interface UNNotificationActionIcon : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)iconWithTemplateImageName:(nonnull NSString *)templateImageName;
+ (nonnull instancetype)iconWithSystemImageName:(nonnull NSString *)systemImageName;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
