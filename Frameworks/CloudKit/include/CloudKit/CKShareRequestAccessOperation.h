#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDatabaseOperation.h>

@class CKShare;

#ifdef __cplusplus
extern "C" {
#endif

/// Asks to join shares.
API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface CKShareRequestAccessOperation : CKOperation
/// Not for programs.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Makes an operation for some links.
- (nonnull instancetype)initWithShareURLs:(nonnull NSArray<NSURL *> *)shareURLs __attribute__((swift_name("init(shareURLs:)")));
/// The links.
@property (copy, nonatomic, nullable) NSArray<NSURL *> *shareURLs;
/// Called for each link, with an error if that failed.
@property (copy, nonatomic, nullable) void (^perShareAccessRequestCompletionBlock)(NSURL * _Nonnull __strong, NSError * _Nullable) __attribute__((swift_private));
/// Called at the end.
@property (copy, nonatomic, nullable) void (^shareRequestAccessCompletionBlock)(NSError * _Nullable) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
