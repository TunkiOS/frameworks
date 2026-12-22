#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDatabaseOperation.h>

@class CKShare;
@class CKShareMetadata;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKAcceptSharesOperation : CKOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithShareMetadatas:(nonnull NSArray<CKShareMetadata *> *)shareMetadatas;
@property (copy, nonatomic, nullable) NSArray<CKShareMetadata *> *shareMetadatas;
@property (copy, nonatomic, nullable) void (^perShareCompletionBlock)(CKShareMetadata * _Nonnull __strong, CKShare * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@property (copy, nonatomic, nullable) void (^acceptSharesCompletionBlock)(NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
