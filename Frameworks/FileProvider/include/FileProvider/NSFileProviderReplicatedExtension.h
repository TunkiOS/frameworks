#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderItem.h>
#import <FileProvider/NSFileProviderExtension.h>
#import <FileProvider/NSFileProviderEnumerating.h>
#import <FileProvider/NSFileProviderService.h>
#import <FileProvider/NSFileProviderActions.h>
#import <FileProvider/NSFileProviderRequest.h>
#import <FileProvider/NSFileProviderModifyItemOptions.h>
#import <FileProvider/NSFileProviderDomain.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderCreateItemOptions : NSUInteger;
typedef enum NSFileProviderCreateItemOptions NSFileProviderCreateItemOptions;

enum API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) NSFileProviderCreateItemOptions : NSUInteger {
    NSFileProviderCreateItemMayAlreadyExist = 1 << 0,
    NSFileProviderCreateItemDeletionConflicted API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = 1 << 1
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderDeleteItemOptions : NSUInteger;
typedef enum NSFileProviderDeleteItemOptions NSFileProviderDeleteItemOptions;

enum API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) NSFileProviderDeleteItemOptions : NSUInteger {
    NSFileProviderDeleteItemRecursive = 1 << 0
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderMaterializationFlags : NSUInteger;
typedef enum NSFileProviderMaterializationFlags NSFileProviderMaterializationFlags;

enum API_AVAILABLE(macos(12.3)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) NSFileProviderMaterializationFlags : NSUInteger {
    NSFileProviderMaterializationFlagsKnownSparseRanges = (1 << 0)
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderFetchContentsOptions : NSUInteger;
typedef enum NSFileProviderFetchContentsOptions NSFileProviderFetchContentsOptions;

enum API_AVAILABLE(macos(12.3)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) NSFileProviderFetchContentsOptions : NSUInteger {
    NSFileProviderFetchContentsOptionsStrictVersioning = (1 << 0)
};

API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderEnumerating <NSObject>
- (nullable id<NSFileProviderEnumerator>)enumeratorForContainerItemIdentifier:(nonnull NSFileProviderItemIdentifier)containerItemIdentifier request:(nonnull NSFileProviderRequest *)request error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("enumerator(for:request:)")));
@end

API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderReplicatedExtension <NSObject, NSFileProviderEnumerating>
- (nonnull instancetype)initWithDomain:(nonnull NSFileProviderDomain *)domain;
- (void)invalidate;
- (nonnull NSProgress *)itemForIdentifier:(nonnull NSFileProviderItemIdentifier)identifier request:(nonnull NSFileProviderRequest *)request completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("item(for:request:completionHandler:)")));
- (nonnull NSProgress *)fetchContentsForItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier version:(nullable NSFileProviderItemVersion *)requestedVersion request:(nonnull NSFileProviderRequest *)request completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("fetchContents(for:version:request:completionHandler:)")));
- (nonnull NSProgress *)createItemBasedOnTemplate:(nonnull NSFileProviderItem)itemTemplate fields:(NSFileProviderItemFields)fields contents:(nullable NSURL *)url options:(NSFileProviderCreateItemOptions)options request:(nonnull NSFileProviderRequest *)request completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSFileProviderItemFields, BOOL, NSError * _Nullable))completionHandler __attribute__((swift_name("createItem(basedOn:fields:contents:options:request:completionHandler:)")));
- (nonnull NSProgress *)modifyItem:(nonnull NSFileProviderItem)item baseVersion:(nonnull NSFileProviderItemVersion *)version changedFields:(NSFileProviderItemFields)changedFields contents:(nullable NSURL *)newContents options:(NSFileProviderModifyItemOptions)options request:(nonnull NSFileProviderRequest *)request completionHandler:(nonnull void (^)(NSFileProviderItem _Nullable __strong, NSFileProviderItemFields, BOOL, NSError * _Nullable))completionHandler;
- (nonnull NSProgress *)deleteItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)identifier baseVersion:(nonnull NSFileProviderItemVersion *)version options:(NSFileProviderDeleteItemOptions)options request:(nonnull NSFileProviderRequest *)request completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("deleteItem(identifier:baseVersion:options:request:completionHandler:)")));
@optional
- (void)importDidFinishWithCompletionHandler:(nonnull void (^)(void))completionHandler;
- (void)materializedItemsDidChangeWithCompletionHandler:(nonnull void (^)(void))completionHandler;
- (void)pendingItemsDidChangeWithCompletionHandler:(nonnull void (^)(void))completionHandler API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderIncrementalContentFetching <NSObject>
- (nonnull NSProgress *)fetchContentsForItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier version:(nullable NSFileProviderItemVersion *)requestedVersion usingExistingContentsAtURL:(nonnull NSURL *)existingContents existingVersion:(nonnull NSFileProviderItemVersion *)existingVersion request:(nonnull NSFileProviderRequest *)request completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSFileProviderItem _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("fetchContents(for:version:usingExistingContentsAt:existingVersion:request:completionHandler:)")));
@end

API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderServicing <NSObject>
- (nonnull NSProgress *)supportedServiceSourcesForItemIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSArray<id<NSFileProviderServiceSource>> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("supportedServiceSources(for:completionHandler:)")));
@end

API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderThumbnailing <NSObject>
- (nonnull NSProgress *)fetchThumbnailsForItemIdentifiers:(nonnull NSArray<NSFileProviderItemIdentifier> *)itemIdentifiers requestedSize:(CGSize)size perThumbnailCompletionHandler:(nonnull void (^)(NSFileProviderItemIdentifier _Nonnull __strong, NSData * _Nullable __strong, NSError * _Nullable))perThumbnailCompletionHandler completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("fetchThumbnails(for:requestedSize:perThumbnailCompletionHandler:completionHandler:)")));
@end

API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderCustomAction <NSObject>
- (nonnull NSProgress *)performActionWithIdentifier:(nonnull NSFileProviderExtensionActionIdentifier)actionIdentifier onItemsWithIdentifiers:(nonnull NSArray<NSFileProviderItemIdentifier> *)itemIdentifiers completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("performAction(identifier:onItemsWithIdentifiers:completionHandler:)")));
@end

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol NSFileProviderUserInteractionSuppressing <NSObject>
- (void)setInteractionSuppressed:(BOOL)suppression forIdentifier:(nonnull NSString *)suppressionIdentifier;
- (BOOL)isInteractionSuppressedForIdentifier:(nonnull NSString *)suppressionIdentifier;
@end

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderDomainState <NSObject>
@property (readonly, nonatomic) NSFileProviderDomainVersion * _Nonnull domainVersion;
@property (readonly, nonatomic, strong, nonnull) NSDictionary *userInfo;
@end

API_AVAILABLE(macos(12.3)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol NSFileProviderPartialContentFetching <NSObject>
- (nonnull NSProgress *)fetchPartialContentsForItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier version:(nonnull NSFileProviderItemVersion *)requestedVersion request:(nonnull NSFileProviderRequest *)request minimalRange:(NSRange)requestedRange aligningTo:(NSUInteger)alignment options:(NSFileProviderFetchContentsOptions)options completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSFileProviderItem _Nullable __strong, NSRange, NSFileProviderMaterializationFlags, NSError * _Nullable))completionHandler __attribute__((swift_name("fetchPartialContents(for:version:request:minimalRange:aligningTo:options:completionHandler:)")));
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol NSFileProviderExternalVolumeHandling <NSObject>
- (void)shouldConnectExternalDomainWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
