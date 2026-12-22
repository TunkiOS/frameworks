#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CKOperationConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CKOperationGroupTransferSize : NSInteger;
typedef enum CKOperationGroupTransferSize CKOperationGroupTransferSize;

/// About how much data there is.
enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) CKOperationGroupTransferSize : NSInteger {
    /// It isn't known.
    CKOperationGroupTransferSizeUnknown,
    /// Less than a megabyte.
    CKOperationGroupTransferSizeKilobytes,
    /// Some megabytes.
    CKOperationGroupTransferSizeMegabytes,
    /// Tens of megabytes.
    CKOperationGroupTransferSizeTensOfMegabytes,
    /// Hundreds of megabytes.
    CKOperationGroupTransferSizeHundredsOfMegabytes,
    /// Some gigabytes.
    CKOperationGroupTransferSizeGigabytes,
    /// Tens of gigabytes.
    CKOperationGroupTransferSizeTensOfGigabytes,
    /// Hundreds of gigabytes.
    CKOperationGroupTransferSizeHundredsOfGigabytes
};

/// Operations that belong together.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface CKOperationGroup : NSObject <NSSecureCoding, NSCopying>
/// Makes a group.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// What tells the group from others.
@property (readonly, copy, nonatomic) NSString * _Nonnull operationGroupID;
/// How to do those that say nothing else.
@property (copy, null_resettable) CKOperationConfiguration *defaultConfiguration;
/// A name for people.
@property (copy, nullable) NSString *name;
/// How many things the user is working with.
@property (assign) NSUInteger quantity;
/// About how much will be sent.
@property (assign) CKOperationGroupTransferSize expectedSendSize;
/// About how much will be received.
@property (assign) CKOperationGroupTransferSize expectedReceiveSize;
@end

#ifdef __cplusplus
}
#endif
