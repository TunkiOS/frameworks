#pragma once
#import <Foundation/NSObject.h>

#ifdef __OBJC__
#pragma clang assume_nonnull begin
@interface NSNull : NSObject <NSCopying, NSSecureCoding>
+ (NSNull *)null __attribute__((swift_name("null()")));
@end
#pragma clang assume_nonnull end
#endif
