#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecordZoneID : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithZoneName:(nonnull NSString *)zoneName ownerName:(nonnull NSString *)ownerName __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSString * _Nonnull zoneName;
@property (readonly, copy, nonatomic) NSString * _Nonnull ownerName;
@end

#ifdef __cplusplus
}
#endif
