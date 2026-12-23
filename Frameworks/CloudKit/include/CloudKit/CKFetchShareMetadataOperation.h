#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>
#import <CloudKit/CKRecord.h>

@class CKShareMetadata;
@class CKFetchShareMetadataOptions;

#ifdef __cplusplus
extern "C" {
#endif

/// Finds what links share.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0))
@interface CKFetchShareMetadataOperation : CKOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation for some links.
- (nonnull instancetype)initWithShareURLs:(nonnull NSArray<NSURL *> *)shareURLs;
/// The links.
@property (copy, nonatomic, nullable) NSArray<NSURL *> *shareURLs;
/// Whether to fetch the shared record too.
@property (assign, nonatomic) BOOL shouldFetchRootRecord;
/// The fields of the shared record to fetch, or nil for all.
@property (copy, nonatomic, nullable) NSArray<CKRecordFieldKey> *rootRecordDesiredKeys;
/// Called for each link, with what it shares or an error.
@property (copy, nonatomic, nullable) void (^perShareMetadataBlock)(NSURL * _Nonnull __strong, CKShareMetadata * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// Called at the end.
@property (copy, nonatomic, nullable) void (^fetchShareMetadataCompletionBlock)(NSError * _Nullable) API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@end

#ifdef __cplusplus
}
#endif
