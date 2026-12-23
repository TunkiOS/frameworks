#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDatabaseOperation.h>

@class CKShare;
@class CKShareMetadata;

#ifdef __cplusplus
extern "C" {
#endif

/// Joins records that others share with the user.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKAcceptSharesOperation : CKOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation that joins some shares.
- (nonnull instancetype)initWithShareMetadatas:(nonnull NSArray<CKShareMetadata *> *)shareMetadatas;
/// What is known of the shares.
@property (copy, nonatomic, nullable) NSArray<CKShareMetadata *> *shareMetadatas;
/// Called for each share, with the share or an error.
@property (copy, nonatomic, nullable) void (^perShareCompletionBlock)(CKShareMetadata * _Nonnull __strong, CKShare * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// Called at the end.
@property (copy, nonatomic, nullable) void (^acceptSharesCompletionBlock)(NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
