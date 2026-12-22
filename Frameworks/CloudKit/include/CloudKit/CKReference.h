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

enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKReferenceAction : NSUInteger {
    CKReferenceActionNone = 0,
    CKReferenceActionDeleteSelf = 1
};

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKReference : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithRecordID:(nonnull CKRecordID *)recordID action:(CKReferenceAction)action __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRecord:(nonnull CKRecord *)record action:(CKReferenceAction)action;
@property (readonly, assign, nonatomic) CKReferenceAction referenceAction;
@property (readonly, copy, nonatomic) CKRecordID * _Nonnull recordID;
@end

#ifdef __cplusplus
}
#endif
