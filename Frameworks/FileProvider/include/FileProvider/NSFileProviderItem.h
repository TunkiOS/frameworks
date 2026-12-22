#pragma once
#include <os/availability.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <Foundation/Foundation.h>

@class UTType;
typedef NSString *NSFileProviderItemIdentifier API_AVAILABLE(ios(8.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

extern const NSFileProviderItemIdentifier NSFileProviderRootContainerItemIdentifier __attribute__((swift_name("NSFileProviderItemIdentifier.rootContainer"))) API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos);
extern const NSFileProviderItemIdentifier NSFileProviderWorkingSetContainerItemIdentifier __attribute__((swift_name("NSFileProviderItemIdentifier.workingSet"))) API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos);
extern const NSFileProviderItemIdentifier NSFileProviderTrashContainerItemIdentifier __attribute__((swift_name("NSFileProviderItemIdentifier.trashContainer"))) API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);

API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst)
@interface NSFileProviderItemVersion : NSObject
@property (readonly, class, nonnull) NSData *beforeFirstSyncComponent API_AVAILABLE(ios(16.0), macos(12.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
- (nonnull instancetype)initWithContentVersion:(nonnull NSData *)contentVersion metadataVersion:(nonnull NSData *)metadataVersion;
@property (readonly, nonatomic) NSData * _Nonnull contentVersion;
@property (readonly, nonatomic) NSData * _Nonnull metadataVersion;
@end

extern const unsigned long long NSFileProviderFavoriteRankUnranked API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos);
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderItemCapabilities : NSUInteger;
typedef enum NSFileProviderItemCapabilities NSFileProviderItemCapabilities API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos);

enum NSFileProviderItemCapabilities : NSUInteger {
    NSFileProviderItemCapabilitiesAllowsReading = 1 << 0,
    NSFileProviderItemCapabilitiesAllowsWriting = 1 << 1,
    NSFileProviderItemCapabilitiesAllowsReparenting = 1 << 2,
    NSFileProviderItemCapabilitiesAllowsRenaming = 1 << 3,
    NSFileProviderItemCapabilitiesAllowsTrashing = 1 << 4,
    NSFileProviderItemCapabilitiesAllowsDeleting = 1 << 5,
    NSFileProviderItemCapabilitiesAllowsEvicting API_DEPRECATED("No longer supported.", macos(11.0, 13.0)) = 1 << 6,
    NSFileProviderItemCapabilitiesAllowsExcludingFromSync API_AVAILABLE(macos(11.3)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) = 1 << 7,
    NSFileProviderItemCapabilitiesAllowsAddingSubItems = NSFileProviderItemCapabilitiesAllowsWriting,
    NSFileProviderItemCapabilitiesAllowsContentEnumerating = NSFileProviderItemCapabilitiesAllowsReading,
    NSFileProviderItemCapabilitiesAllowsAll API_DEPRECATED("No longer supported.", ios(11.0, 15.0), macos(11.0, 12.0)) = NSFileProviderItemCapabilitiesAllowsReading | NSFileProviderItemCapabilitiesAllowsWriting | NSFileProviderItemCapabilitiesAllowsReparenting | NSFileProviderItemCapabilitiesAllowsRenaming | NSFileProviderItemCapabilitiesAllowsTrashing | NSFileProviderItemCapabilitiesAllowsDeleting
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderItemFields : NSUInteger;
typedef enum NSFileProviderItemFields NSFileProviderItemFields;

enum API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) NSFileProviderItemFields : NSUInteger {
    NSFileProviderItemContents = 1 << 0,
    NSFileProviderItemFilename = 1 << 1,
    NSFileProviderItemParentItemIdentifier = 1 << 2,
    NSFileProviderItemLastUsedDate = 1 << 3,
    NSFileProviderItemTagData = 1 << 4,
    NSFileProviderItemFavoriteRank = 1 << 5,
    NSFileProviderItemCreationDate = 1 << 6,
    NSFileProviderItemContentModificationDate = 1 << 7,
    NSFileProviderItemFileSystemFlags = 1 << 8,
    NSFileProviderItemExtendedAttributes = 1 << 9,
    NSFileProviderItemTypeAndCreator API_AVAILABLE(macos(12.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = 1 << 10
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderFileSystemFlags : NSUInteger;
typedef enum NSFileProviderFileSystemFlags NSFileProviderFileSystemFlags API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);

enum NSFileProviderFileSystemFlags : NSUInteger {
    NSFileProviderFileSystemUserExecutable = 1 << 0,
    NSFileProviderFileSystemUserReadable = 1 << 1,
    NSFileProviderFileSystemUserWritable = 1 << 2,
    NSFileProviderFileSystemHidden = 1 << 3,
    NSFileProviderFileSystemPathExtensionHidden = 1 << 4
};

struct NSFileProviderTypeAndCreator {
    OSType type;
    OSType creator;
};
typedef struct NSFileProviderTypeAndCreator NSFileProviderTypeAndCreator API_AVAILABLE(macos(12.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
enum __attribute__((enum_extensibility(open))) NSFileProviderContentPolicy : NSInteger;
typedef enum NSFileProviderContentPolicy NSFileProviderContentPolicy API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);

enum NSFileProviderContentPolicy : NSInteger {
    NSFileProviderContentPolicyInherited API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst),
    NSFileProviderContentPolicyDownloadLazily API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst),
    NSFileProviderContentPolicyDownloadLazilyAndEvictOnRemoteUpdate API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst),
    NSFileProviderContentPolicyDownloadEagerlyAndKeepDownloaded API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst)
};
enum __attribute__((enum_extensibility(open))) NSFileProviderNamespacePolicy : NSInteger;
typedef enum NSFileProviderNamespacePolicy NSFileProviderNamespacePolicy API_AVAILABLE(macos(27), ios(27)) API_UNAVAILABLE(watchos, tvos, macCatalyst);

enum NSFileProviderNamespacePolicy : NSInteger {
    NSFileProviderNamespacePolicyInherited API_AVAILABLE(macos(27), ios(27)) API_UNAVAILABLE(watchos, tvos, macCatalyst),
    NSFileProviderNamespacePolicyMaterializeLazily API_AVAILABLE(macos(27), ios(27)) API_UNAVAILABLE(watchos, tvos, macCatalyst),
    NSFileProviderNamespacePolicyMaterializeEagerly API_AVAILABLE(macos(27), ios(27)) API_UNAVAILABLE(watchos, tvos, macCatalyst)
};

API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderItem <NSObject>
@property (readonly, copy, nonatomic) NSFileProviderItemIdentifier _Nonnull itemIdentifier;
@property (readonly, copy, nonatomic) NSFileProviderItemIdentifier _Nonnull parentItemIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull filename;
@optional
@property (readonly, copy, nonatomic) UTType * _Nonnull contentType API_AVAILABLE(ios(14.0), macos(11.0));
@property (readonly, copy, nonatomic) NSString *typeIdentifier API_DEPRECATED("No longer supported.", ios(11.0, 15.0)) API_UNAVAILABLE(macos);
@property (readonly, nonatomic) NSFileProviderTypeAndCreator typeAndCreator API_AVAILABLE(ios(16.0), macos(12.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (readonly, nonatomic) NSFileProviderItemCapabilities capabilities;
@property (readonly, nonatomic) NSFileProviderFileSystemFlags fileSystemFlags API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (readonly, copy, nonatomic, nullable) NSNumber *documentSize;
@property (readonly, copy, nonatomic, nullable) NSNumber *childItemCount;
@property (readonly, copy, nonatomic, nullable) NSDate *creationDate;
@property (readonly, copy, nonatomic, nullable) NSDate *contentModificationDate;
@property (readonly, nonatomic, strong) NSDictionary<NSString *,NSData *> * _Nonnull extendedAttributes API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (readonly, copy, nonatomic, nullable) NSDate *lastUsedDate;
@property (readonly, copy, nonatomic, nullable) NSData *tagData;
@property (readonly, copy, nonatomic, nullable) NSNumber *favoriteRank API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos);
@property (readonly, getter=isTrashed, nonatomic) BOOL trashed API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos);
@property (readonly, getter=isUploaded, nonatomic) BOOL uploaded;
@property (readonly, getter=isUploading, nonatomic) BOOL uploading;
@property (readonly, copy, nonatomic, nullable) NSError *uploadingError;
@property (readonly, getter=isDownloaded, nonatomic) BOOL downloaded;
@property (readonly, getter=isDownloading, nonatomic) BOOL downloading;
@property (readonly, copy, nonatomic, nullable) NSError *downloadingError;
@property (readonly, getter=isMostRecentVersionDownloaded, nonatomic) BOOL mostRecentVersionDownloaded;
@property (readonly, getter=isShared, nonatomic) BOOL shared;
@property (readonly, getter=isSharedByCurrentUser, nonatomic) BOOL sharedByCurrentUser;
@property (readonly, nonatomic, strong, nullable) NSPersonNameComponents *ownerNameComponents;
@property (readonly, nonatomic, strong, nullable) NSPersonNameComponents *mostRecentEditorNameComponents;
@property (readonly, nonatomic, strong, nullable) NSData *versionIdentifier API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nonatomic, strong) NSFileProviderItemVersion * _Nonnull itemVersion API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (readonly, copy, nonatomic, nullable) NSString *symlinkTargetPath API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (readonly, nonatomic, strong, nullable) NSDictionary *userInfo;
@property (readonly, nonatomic) NSFileProviderContentPolicy contentPolicy API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (readonly, nonatomic) NSFileProviderNamespacePolicy namespacePolicy API_AVAILABLE(ios(27.0), macos(27.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@end

typedef id<NSFileProviderItem> NSFileProviderItem API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos);

#ifdef __cplusplus
}
#endif
