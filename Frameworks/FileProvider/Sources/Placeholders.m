// Placeholder bodies for what FileProvider declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <FileProvider/FileProvider.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "FileProvider: %s is not implemented\n", name);
    abort();
}


@implementation NSFileProviderDomain
- (nonnull instancetype)initWithIdentifier:(nonnull NSFileProviderDomainIdentifier)identifier displayName:(nonnull NSString *)displayName { Stop(__func__); }
- (nonnull instancetype)initWithDisplayName:(nonnull NSString *)displayName userInfo:(nonnull NSDictionary *)userInfo volumeURL:(nullable NSURL *)volumeURL { Stop(__func__); }
- (NSFileProviderDomainIdentifier)identifier { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (BOOL)isDisconnected { Stop(__func__); }
- (BOOL)userEnabled { Stop(__func__); }
- (BOOL)isHidden { Stop(__func__); }
- (void)setHidden:(BOOL)value { Stop(__func__); }
- (BOOL)isReplicated { Stop(__func__); }
- (NSFileProviderDomainTestingModes)testingModes { Stop(__func__); }
- (void)setTestingModes:(NSFileProviderDomainTestingModes)value { Stop(__func__); }
- (NSData *)backingStoreIdentity { Stop(__func__); }
- (BOOL)supportsSyncingTrash { Stop(__func__); }
- (void)setSupportsSyncingTrash:(BOOL)value { Stop(__func__); }
- (NSUUID *)volumeUUID { Stop(__func__); }
- (NSDictionary *)userInfo { Stop(__func__); }
- (void)setUserInfo:(NSDictionary *)value { Stop(__func__); }
- (NSFileProviderKnownFolders)replicatedKnownFolders { Stop(__func__); }
- (NSFileProviderKnownFolders)supportedKnownFolders { Stop(__func__); }
- (void)setSupportedKnownFolders:(NSFileProviderKnownFolders)value { Stop(__func__); }
- (BOOL)supportsStringSearchRequest { Stop(__func__); }
- (void)setSupportsStringSearchRequest:(BOOL)value { Stop(__func__); }
@end

@implementation NSFileProviderDomainVersion
- (nonnull NSFileProviderDomainVersion *)next { Stop(__func__); }
- (NSComparisonResult)compare:(nonnull NSFileProviderDomainVersion *)otherVersion { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NSFileProviderItemVersion
+ (NSData *)beforeFirstSyncComponent { Stop(__func__); }
- (nonnull instancetype)initWithContentVersion:(nonnull NSData *)contentVersion metadataVersion:(nonnull NSData *)metadataVersion { Stop(__func__); }
- (NSData *)contentVersion { Stop(__func__); }
- (NSData *)metadataVersion { Stop(__func__); }
@end

@implementation NSFileProviderKnownFolderLocation
- (nonnull instancetype)initWithParentItemIdentifier:(nonnull NSFileProviderItemIdentifier)parentItemIdentifier filename:(nonnull NSString *)filename { Stop(__func__); }
- (nonnull instancetype)initWithExistingItemIdentifier:(nonnull NSFileProviderItemIdentifier)existingItemIdentifier { Stop(__func__); }
@end

@implementation NSFileProviderKnownFolderLocations
- (BOOL)shouldCreateBinaryCompatibilitySymlink { Stop(__func__); }
- (void)setShouldCreateBinaryCompatibilitySymlink:(BOOL)value { Stop(__func__); }
- (NSFileProviderKnownFolderLocation *)desktopLocation { Stop(__func__); }
- (void)setDesktopLocation:(NSFileProviderKnownFolderLocation *)value { Stop(__func__); }
- (NSFileProviderKnownFolderLocation *)documentsLocation { Stop(__func__); }
- (void)setDocumentsLocation:(NSFileProviderKnownFolderLocation *)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation NSFileProviderManager
+ (nullable instancetype)managerForDomain:(nonnull NSFileProviderDomain *)domain { Stop(__func__); }
- (void)signalEnumeratorForContainerItemIdentifier:(nonnull NSFileProviderItemIdentifier)containerItemIdentifier completionHandler:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
- (void)getUserVisibleURLForItemIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)getIdentifierForUserVisibleFileAtURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSFileProviderItemIdentifier _Nullable __strong, NSFileProviderDomainIdentifier _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)registerURLSessionTask:(nonnull NSURLSessionTask *)task forItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)identifier completionHandler:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
- (nullable NSURL *)temporaryDirectoryURLWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (void)addDomain:(nonnull NSFileProviderDomain *)domain completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)removeDomain:(nonnull NSFileProviderDomain *)domain completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)removeDomain:(nonnull NSFileProviderDomain *)domain mode:(NSFileProviderDomainRemovalMode)mode completionHandler:(nonnull void (^)(NSURL * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)getDomainsWithCompletionHandler:(nonnull void (^)(NSArray<NSFileProviderDomain *> * _Nonnull __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)removeAllDomainsWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)signalErrorResolved:(nonnull NSError *)error completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSProgress *)globalProgressForKind:(nonnull NSProgressFileOperationKind)kind { Stop(__func__); }
- (void)claimKnownFolders:(nonnull NSFileProviderKnownFolderLocations *)knownFolders localizedReason:(nonnull NSString *)localizedReason completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)releaseKnownFolders:(NSFileProviderKnownFolders)knownFolders localizedReason:(nonnull NSString *)localizedReason completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull id<NSFileProviderEnumerator>)enumeratorForMaterializedItems { Stop(__func__); }
- (nonnull id<NSFileProviderPendingSetEnumerator>)enumeratorForPendingItems { Stop(__func__); }
+ (void)importDomain:(nonnull NSFileProviderDomain *)domain fromDirectoryAtURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)reimportItemsBelowItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)requestModificationOfFields:(NSFileProviderItemFields)fields forItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier options:(NSFileProviderModifyItemOptions)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)evictItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)waitForChangesOnItemsBelowItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)waitForStabilizationWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)disconnectWithReason:(nonnull NSString *)localizedReason options:(NSFileProviderManagerDisconnectionOptions)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)reconnectWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)requestDownloadForItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier requestedRange:(NSRange)rangeToMaterialize completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nullable NSURL *)stateDirectoryURLWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (BOOL)checkDomainsCanBeStored:(nonnull BOOL *)eligible onVolumeAtURL:(nonnull NSURL *)url unsupportedReason:(NSFileProviderVolumeUnsupportedReason * _Nullable)unsupportedReason error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)requestDiagnosticCollectionForItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier errorReason:(nonnull NSError *)errorReason completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getServiceWithName:(nonnull NSFileProviderServiceName)serviceName itemIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSFileProviderService * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nullable NSArray<id<NSFileProviderTestingOperation>> *)listAvailableTestingOperationsWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSDictionary<id<NSFileProviderTestingOperation>,NSError *> *)runTestingOperations:(nonnull NSArray<id<NSFileProviderTestingOperation>> *)operations error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation NSFileProviderRequest
- (BOOL)isSystemRequest { Stop(__func__); }
- (BOOL)isFileViewerRequest { Stop(__func__); }
- (NSURL *)requestingExecutable { Stop(__func__); }
- (NSFileProviderDomainVersion *)domainVersion { Stop(__func__); }
@end

@implementation NSFileProviderStringSearchRequest
- (NSString *)query { Stop(__func__); }
- (NSInteger)desiredNumberOfResults { Stop(__func__); }
@end

@implementation NSError (FileProviderPlaceholders)
+ (nonnull instancetype)fileProviderErrorForCollisionWithItem:(nonnull NSFileProviderItem)existingItem { Stop(__func__); }
+ (nonnull instancetype)fileProviderErrorForNonExistentItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier { Stop(__func__); }
+ (nonnull instancetype)fileProviderErrorForRejectedDeletionOfItem:(nonnull NSFileProviderItem)updatedVersion { Stop(__func__); }
@end
