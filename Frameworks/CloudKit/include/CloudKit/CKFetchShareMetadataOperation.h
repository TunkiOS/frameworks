#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>
#import <CloudKit/CKRecord.h>

@class CKShareMetadata;
@class CKFetchShareMetadataOptions;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKFetchShareMetadataOperation : CKOperation
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithShareURLs:(nonnull NSArray<NSURL *> *)shareURLs;
@property (copy, nonatomic, nullable) NSArray<NSURL *> *shareURLs;
@property (assign, nonatomic) BOOL shouldFetchRootRecord;
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *rootRecordDesiredKeys;
@property (copy, nonatomic, nullable) void (^perShareMetadataBlock)(NSURL * _Nonnull __strong, CKShareMetadata * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@property (copy, nonatomic, nullable) void (^fetchShareMetadataCompletionBlock)(NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
