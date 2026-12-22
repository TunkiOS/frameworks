#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKRecord.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKQuery : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType predicate:(nonnull NSPredicate *)predicate __attribute__((objc_designated_initializer));
@property (readonly, copy) CKRecordType _Nonnull recordType;
@property (readonly, copy) NSPredicate * _Nonnull predicate;
@property (copy, nullable) NSArray<NSSortDescriptor *> *sortDescriptors;
@end

#ifdef __cplusplus
}
#endif
