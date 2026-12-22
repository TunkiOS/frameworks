#pragma once
#include <os/availability.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderItem.h>
#import <FileProvider/NSFileProviderDomain.h>
#import <FileProvider/NSFileProviderEnumerating.h>
#import <FileProvider/NSFileProviderModifyItemOptions.h>

@class NSURLSessionTask;
@class NSFileProviderRequest;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NSFileProviderDomainRemovalMode : NSInteger;
typedef enum NSFileProviderDomainRemovalMode NSFileProviderDomainRemovalMode;

enum __attribute__((swift_name("NSFileProviderManager.DomainRemovalMode"))) API_AVAILABLE(macos(12.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) NSFileProviderDomainRemovalMode : NSInteger {
    NSFileProviderDomainRemovalModeRemoveAll API_AVAILABLE(macos(12.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = 0,
    NSFileProviderDomainRemovalModePreserveDirtyUserData API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) = 1,
    NSFileProviderDomainRemovalModePreserveDownloadedUserData API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) = 2
};

API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos)
@interface NSFileProviderManager : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, strong, class) NSFileProviderManager *defaultManager API_UNAVAILABLE(macos);
+ (nullable instancetype)managerForDomain:(nonnull NSFileProviderDomain *)domain;
- (void)signalEnumeratorForContainerItemIdentifier:(nonnull NSFileProviderItemIdentifier)containerItemIdentifier completionHandler:(nonnull void (^)(NSError * _Nullable))completion __attribute__((swift_name("signalEnumerator(for:completionHandler:)")));
- (void)getUserVisibleURLForItemIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) __attribute__((swift_name("getUserVisibleURL(for:completionHandler:)")));
+ (void)getIdentifierForUserVisibleFileAtURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSFileProviderItemIdentifier _Nullable __strong, NSFileProviderDomainIdentifier _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
- (void)registerURLSessionTask:(nonnull NSURLSessionTask *)task forItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)identifier completionHandler:(nonnull void (^)(NSError * _Nullable))completion;
@property (readonly, nonatomic) NSString * _Nonnull providerIdentifier API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos);
@property (readonly, nonatomic) NSURL * _Nonnull documentStorageURL API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos);
- (nullable NSURL *)temporaryDirectoryURLWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
+ (BOOL)writePlaceholderAtURL:(nonnull NSURL *)placeholderURL withMetadata:(nonnull NSFileProviderItem)metadata error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos);
+ (nonnull NSURL *)placeholderURLForURL:(nonnull NSURL *)url API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos);
+ (void)addDomain:(nonnull NSFileProviderDomain *)domain completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
+ (void)removeDomain:(nonnull NSFileProviderDomain *)domain completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
+ (void)removeDomain:(nonnull NSFileProviderDomain *)domain mode:(NSFileProviderDomainRemovalMode)mode completionHandler:(nonnull void (^)(NSURL * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
+ (void)getDomainsWithCompletionHandler:(nonnull void (^)(NSArray<NSFileProviderDomain *> * _Nonnull __strong, NSError * _Nullable))completionHandler;
+ (void)removeAllDomainsWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)signalErrorResolved:(nonnull NSError *)error completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
- (nonnull NSProgress *)globalProgressForKind:(nonnull NSProgressFileOperationKind)kind __attribute__((swift_name("globalProgress(for:)"))) API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

extern const NSNotificationName _Nonnull NSFileProviderMaterializedSetDidChange API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);

@interface NSFileProviderManager(MaterializedSet)
- (nonnull id<NSFileProviderEnumerator>)enumeratorForMaterializedItems API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

extern const NSNotificationName _Nonnull NSFileProviderPendingSetDidChange API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);

API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderPendingSetEnumerator <NSFileProviderEnumerator>
@property (readonly, nonatomic, nullable) NSFileProviderDomainVersion *domainVersion;
@property (readonly, nonatomic) NSTimeInterval refreshInterval;
@property (readonly, getter=isMaximumSizeReached, nonatomic) BOOL maximumSizeReached API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@end

@interface NSFileProviderManager(PendingSet)
- (nonnull id<NSFileProviderPendingSetEnumerator>)enumeratorForPendingItems API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

@interface NSFileProviderManager(Import)
+ (void)importDomain:(nonnull NSFileProviderDomain *)domain fromDirectoryAtURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
- (void)reimportItemsBelowItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("reimportItems(below:completionHandler:)"))) API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
- (void)requestModificationOfFields:(NSFileProviderItemFields)fields forItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier options:(NSFileProviderModifyItemOptions)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

@interface NSFileProviderManager(Eviction)
- (void)evictItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("evictItem(identifier:completionHandler:)"))) API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

@interface NSFileProviderManager(Barrier)
- (void)waitForChangesOnItemsBelowItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("waitForChanges(below:completionHandler:)"))) API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

@interface NSFileProviderManager(Stabilization)
- (void)waitForStabilizationWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderManagerDisconnectionOptions : NSUInteger;
typedef enum NSFileProviderManagerDisconnectionOptions NSFileProviderManagerDisconnectionOptions;

enum API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) __attribute__((swift_name("NSFileProviderManager.DisconnectionOptions"))) NSFileProviderManagerDisconnectionOptions : NSUInteger {
    NSFileProviderManagerDisconnectionOptionsTemporary = 1 << 0
};

@interface NSFileProviderManager(Disconnection)
- (void)disconnectWithReason:(nonnull NSString *)localizedReason options:(NSFileProviderManagerDisconnectionOptions)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) __attribute__((swift_name("disconnect(reason:options:completionHandler:)")));
- (void)reconnectWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst);
@end

@interface NSFileProviderManager(Materialize)
- (void)requestDownloadForItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier requestedRange:(NSRange)rangeToMaterialize completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_private)) API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst);
@end

@interface NSFileProviderManager(StateDirectory)
- (nullable NSURL *)stateDirectoryURLWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst);
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderVolumeUnsupportedReason : NSUInteger;
typedef enum NSFileProviderVolumeUnsupportedReason NSFileProviderVolumeUnsupportedReason;

enum API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) NSFileProviderVolumeUnsupportedReason : NSUInteger {
    NSFileProviderVolumeUnsupportedReasonNone = 0,
    NSFileProviderVolumeUnsupportedReasonUnknown = 1 << 0,
    NSFileProviderVolumeUnsupportedReasonNonAPFS = 1 << 1,
    NSFileProviderVolumeUnsupportedReasonNonEncrypted = 1 << 2,
    NSFileProviderVolumeUnsupportedReasonReadOnly = 1 << 3,
    NSFileProviderVolumeUnsupportedReasonNetwork = 1 << 4,
    NSFileProviderVolumeUnsupportedReasonQuarantined = 1 << 5
};

@interface NSFileProviderManager(ExternalDomain)
+ (BOOL)checkDomainsCanBeStored:(nonnull BOOL *)eligible onVolumeAtURL:(nonnull NSURL *)url unsupportedReason:(NSFileProviderVolumeUnsupportedReason * _Nullable)unsupportedReason error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private)) API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst);
@end

@interface NSFileProviderManager(Diagnostics)
- (void)requestDiagnosticCollectionForItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier errorReason:(nonnull NSError *)errorReason completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("requestDiagnosticCollection(for:errorReason:completionHandler:)"))) API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst);
@end

#ifdef __cplusplus
}
#endif
