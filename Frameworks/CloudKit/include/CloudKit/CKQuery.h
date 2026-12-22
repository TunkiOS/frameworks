#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKRecord.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Which records to find.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKQuery : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Reads one from an archive.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Makes a query for records of a type.
- (nonnull instancetype)initWithRecordType:(nonnull CKRecordType)recordType predicate:(nonnull NSPredicate *)predicate __attribute__((objc_designated_initializer));
/// The type.
@property (readonly, copy) CKRecordType _Nonnull recordType;
/// What must be true of them.
@property (readonly, copy) NSPredicate * _Nonnull predicate;
/// The order of the results.
@property (copy, nullable) NSArray<NSSortDescriptor *> *sortDescriptors;
@end

#ifdef __cplusplus
}
#endif
