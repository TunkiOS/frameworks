#pragma once
#include <os/availability.h>
#import <CloudKit/CKDatabaseOperation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How far a program knows the server's changes.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKServerChangeToken : NSObject <NSCopying, NSSecureCoding>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
