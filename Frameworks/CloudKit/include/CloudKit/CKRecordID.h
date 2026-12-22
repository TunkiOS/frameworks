#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKRecordZoneID;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKRecordID : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithRecordName:(nonnull NSString *)recordName;
- (nonnull instancetype)initWithRecordName:(nonnull NSString *)recordName zoneID:(nonnull CKRecordZoneID *)zoneID __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSString * _Nonnull recordName;
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
@end

#ifdef __cplusplus
}
#endif
