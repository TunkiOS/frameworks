#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The image of a button.
API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0))
@interface UNNotificationActionIcon : NSObject <NSCopying, NSSecureCoding>
/// An image of the program's bundle, drawn in one color.
+ (nonnull instancetype)iconWithTemplateImageName:(nonnull NSString *)templateImageName;
/// One of the system's symbols.
+ (nonnull instancetype)iconWithSystemImageName:(nonnull NSString *)systemImageName;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
