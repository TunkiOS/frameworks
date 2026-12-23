#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKRecord;
@class CKRecordID;
@class CKAsset;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CKReferenceAction : NSUInteger;
typedef enum CKReferenceAction CKReferenceAction;

/// What happens to a record if the one it refers to is deleted.
enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKReferenceAction : NSUInteger {
    /// Nothing.
    CKReferenceActionNone = 0,
    /// It is deleted too.
    CKReferenceActionDeleteSelf = 1
};

/// A field that refers to another record.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKReference : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes a reference to the record with an identifier.
- (nonnull instancetype)initWithRecordID:(nonnull CKRecordID *)recordID action:(CKReferenceAction)action __attribute__((objc_designated_initializer));
/// Makes a reference to a record.
- (nonnull instancetype)initWithRecord:(nonnull CKRecord *)record action:(CKReferenceAction)action;
/// What happens if that is deleted.
@property (readonly, assign, nonatomic) CKReferenceAction referenceAction;
/// The record it refers to.
@property (readonly, copy, nonatomic) CKRecordID * _Nonnull recordID;
@end

#ifdef __cplusplus
}
#endif
