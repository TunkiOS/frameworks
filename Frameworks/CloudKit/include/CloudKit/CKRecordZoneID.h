#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What tells a zone from others.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecordZoneID : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes the identifier of someone's zone.
- (nonnull instancetype)initWithZoneName:(nonnull NSString *)zoneName ownerName:(nonnull NSString *)ownerName __attribute__((objc_designated_initializer));
/// The name.
@property (readonly, copy, nonatomic) NSString * _Nonnull zoneName;
/// Whose zone it is.
@property (readonly, copy, nonatomic) NSString * _Nonnull ownerName;
@end

#ifdef __cplusplus
}
#endif
