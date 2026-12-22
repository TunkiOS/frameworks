#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItem.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const _Nonnull CSIndexErrorDomain API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
enum __attribute__((enum_extensibility(open))) CSIndexErrorCode : NSInteger;
typedef enum CSIndexErrorCode CSIndexErrorCode;

enum API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) CSIndexErrorCode : NSInteger {
    CSIndexErrorCodeUnknownError = -1,
    CSIndexErrorCodeIndexUnavailableError = -1000,
    CSIndexErrorCodeInvalidItemError = -1001,
    CSIndexErrorCodeInvalidClientStateError = -1002,
    CSIndexErrorCodeRemoteConnectionError = -1003,
    CSIndexErrorCodeQuotaExceeded = -1004,
    CSIndexErrorCodeIndexingUnsupported = -1005,
    CSIndexErrorCodeMismatchedClientState API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) = -1006
};
@protocol CSSearchableIndexDelegate;

API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableIndex : NSObject
@property (weak, nullable) id<CSSearchableIndexDelegate> indexDelegate;
@property (readonly, nonatomic) NSFileProtectionType _Nonnull protectionClass API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
+ (BOOL)isIndexingAvailable;
+ (nonnull instancetype)defaultSearchableIndex;
- (nonnull instancetype)initWithName:(nonnull NSString *)name;
- (nonnull instancetype)initWithName:(nonnull NSString *)name protectionClass:(nullable NSFileProtectionType)protectionClass;
- (void)indexSearchableItems:(nonnull NSArray<CSSearchableItem *> *)items completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (void)deleteSearchableItemsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (void)deleteSearchableItemsWithDomainIdentifiers:(nonnull NSArray<NSString *> *)domainIdentifiers completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (void)deleteAllSearchableItemsWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
@end

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableIndex(CSOptionalBatching)
- (void)beginIndexBatch;
- (void)endIndexBatchWithExpectedClientState:(nullable NSData *)expectedClientState newClientState:(nonnull NSData *)newClientState completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler __attribute__((swift_name("endIndexBatch(expectedClientState:newClientState:completionHandler:)"))) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
- (void)endIndexBatchWithClientState:(nonnull NSData *)clientState completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (void)fetchLastClientStateWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface CSSearchableIndex(CSExternalProvider)
- (void)fetchDataForBundleIdentifier:(nonnull NSString *)bundleIdentifier itemIdentifier:(nonnull NSString *)itemIdentifier contentType:(nonnull UTType *)contentType completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@protocol CSSearchableIndexDelegate <NSObject>
- (void)searchableIndex:(nonnull CSSearchableIndex *)searchableIndex reindexAllSearchableItemsWithAcknowledgementHandler:(nonnull void (^)(void))acknowledgementHandler;
- (void)searchableIndex:(nonnull CSSearchableIndex *)searchableIndex reindexSearchableItemsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers acknowledgementHandler:(nonnull void (^)(void))acknowledgementHandler;
@optional
- (void)searchableIndexDidThrottle:(nonnull CSSearchableIndex *)searchableIndex;
- (void)searchableIndexDidFinishThrottle:(nonnull CSSearchableIndex *)searchableIndex;
- (nullable NSData *)dataForSearchableIndex:(nonnull CSSearchableIndex *)searchableIndex itemIdentifier:(nonnull NSString *)itemIdentifier typeIdentifier:(nonnull NSString *)typeIdentifier error:(out NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.13), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
- (nullable NSURL *)fileURLForSearchableIndex:(nonnull CSSearchableIndex *)searchableIndex itemIdentifier:(nonnull NSString *)itemIdentifier typeIdentifier:(nonnull NSString *)typeIdentifier inPlace:(BOOL)inPlace error:(out NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.13), ios(11.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
- (void)searchableItemsForIdentifiers:(nonnull NSArray<NSString *> *)identifiers searchableItemsHandler:(nonnull void (^)(NSArray<CSSearchableItem *> * _Nonnull))searchableItemsHandler __attribute__((swift_async(not_swift_private, 2))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
- (void)searchableItemsForIdentifiers:(nonnull NSArray<NSString *> *)identifiers protectionClass:(nonnull NSFileProtectionType)protectionClass searchableItemsHandler:(nonnull void (^)(NSArray<CSSearchableItem *> * _Nonnull))searchableItemsHandler __attribute__((swift_async(not_swift_private, 3))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
- (void)searchableItemsDidUpdate:(nonnull NSArray<CSSearchableItem *> *)items API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
