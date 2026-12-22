#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>
#import <FSKit/FSEntityIdentifier.h>
#import <FSKit/FSItem.h>
#import <FSKit/FSContainer.h>
#import <FSKit/FSFileName.h>
#import <FSKit/FSResource.h>
#import <FSKit/FSMutableFileDataBuffer.h>
#import <FSKit/FSVolumeHandlerResult.h>
#import <FSKit/FSContext.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) FSDataCacheMode : NSInteger;
typedef enum FSDataCacheMode FSDataCacheMode;
enum FSDataCacheMode : NSInteger;
typedef enum FSKernelCacheCoherencyType FSKernelCacheCoherencyType;
enum FSKernelCacheCoherencyType : NSInteger;
enum __attribute__((enum_extensibility(open))) FSKernelCacheCoherencyAction : NSInteger;
typedef enum FSKernelCacheCoherencyAction FSKernelCacheCoherencyAction;
enum FSKernelCacheCoherencyAction : NSInteger;
typedef uint64_t FSDirectoryCookie API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_wrapper(struct)));
API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((visibility("default"))) extern const FSDirectoryCookie FSDirectoryCookieInitial;
typedef uint64_t FSDirectoryVerifier API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_wrapper(struct)));
API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((visibility("default"))) extern const FSDirectoryVerifier FSDirectoryVerifierInitial;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSDeactivateOptions : NSInteger;
typedef enum FSDeactivateOptions FSDeactivateOptions API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum FSDeactivateOptions : NSInteger {
    FSDeactivateOptionsForce = 1 << 0
};
enum __attribute__((enum_extensibility(open))) FSSyncFlags : NSInteger;
typedef enum FSSyncFlags FSSyncFlags API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum FSSyncFlags : NSInteger {
    FSSyncFlagsWait = 1,
    FSSyncFlagsNoWait = 2,
    FSSyncFlagsDWait = 4
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSMountOptions : NSUInteger;
typedef enum FSMountOptions FSMountOptions API_AVAILABLE(macos(26.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.MountOptions"))) FSMountOptions : NSUInteger {
    FSMountOptionsReadOnly = 1 << 0
};

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("FSVolume.Identifier")))
@interface FSVolumeIdentifier : FSEntityIdentifier
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSDirectoryEntryPacker : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)packEntryWithName:(nonnull FSFileName *)name itemType:(FSItemType)itemType itemID:(FSItemID)itemID nextCookie:(FSDirectoryCookie)nextCookie attributes:(FSItemAttributes * _Nullable)attributes __attribute__((swift_name("packEntry(name:itemType:itemID:nextCookie:attributes:)"))) API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@end

enum __attribute__((enum_extensibility(open))) FSVolumeCaseFormat : NSInteger;
typedef enum FSVolumeCaseFormat FSVolumeCaseFormat API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.CaseFormat"))) FSVolumeCaseFormat : NSInteger {
    FSVolumeCaseFormatSensitive = 0,
    FSVolumeCaseFormatInsensitive = 1,
    FSVolumeCaseFormatInsensitiveCasePreserving = 2
};

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("FSVolume.SupportedCapabilities")))
@interface FSVolumeSupportedCapabilities : NSObject <NSSecureCoding>
@property (nonatomic) BOOL supportsPersistentObjectIDs;
@property (nonatomic) BOOL supportsSymbolicLinks;
@property (nonatomic) BOOL supportsHardLinks;
@property (nonatomic) BOOL supportsJournal;
@property (nonatomic) BOOL supportsActiveJournal;
@property (nonatomic) BOOL doesNotSupportRootTimes;
@property (nonatomic) BOOL supportsSparseFiles;
@property (nonatomic) BOOL supportsZeroRuns;
@property (nonatomic) BOOL supportsFastStatFS;
@property (nonatomic) BOOL supports2TBFiles;
@property (nonatomic) BOOL supportsOpenDenyModes;
@property (nonatomic) BOOL supportsHiddenFiles;
@property (nonatomic) BOOL doesNotSupportVolumeSizes;
@property (nonatomic) BOOL supports64BitObjectIDs;
@property (nonatomic) BOOL supportsDocumentID;
@property (nonatomic) BOOL doesNotSupportImmutableFiles;
@property (nonatomic) BOOL doesNotSupportSettingFilePermissions;
@property (nonatomic) BOOL supportsSharedSpace;
@property (nonatomic) BOOL supportsVolumeGroups;
@property (nonatomic) FSVolumeCaseFormat caseFormat;
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSVolume : NSObject
@property (readonly, strong) FSVolumeIdentifier * _Nonnull volumeID;
@property (copy) FSFileName * _Nonnull name;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithVolumeID:(nonnull FSVolumeIdentifier *)volumeID volumeName:(nonnull FSFileName *)volumeName __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumePathConfOperations <NSObject>
@property (readonly) NSInteger maximumLinkCount;
@property (readonly) NSInteger maximumNameLength;
@property (readonly) BOOL restrictsOwnershipChanges;
@property (readonly) BOOL truncatesLongNames;
@optional
@property (readonly) NSInteger maximumXattrSize;
@property (readonly) NSInteger maximumXattrSizeInBits;
@property (readonly) uint64_t maximumFileSize;
@property (readonly) NSInteger maximumFileSizeInBits;
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSStatFSResult : NSObject <NSSecureCoding>
@property NSInteger blockSize;
@property NSInteger ioSize;
@property uint64_t totalBlocks;
@property uint64_t availableBlocks;
@property uint64_t freeBlocks;
@property uint64_t usedBlocks;
@property uint64_t totalBytes;
@property uint64_t availableBytes;
@property uint64_t freeBytes;
@property uint64_t usedBytes;
@property uint64_t totalFiles;
@property uint64_t freeFiles;
@property NSInteger fileSystemSubType;
@property (readonly, copy) NSString * _Nonnull fileSystemTypeName;
- (nonnull instancetype)initWithFileSystemTypeName:(nonnull NSString *)fileSystemTypeName;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeCommonOperations
@property (readonly, nonatomic) FSVolumeSupportedCapabilities * _Nonnull supportedVolumeCapabilities;
@property (readonly, nonatomic) FSStatFSResult * _Nonnull volumeStatistics;
@optional
@property (readonly) BOOL enableOpenUnlinkEmulation API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly) FSMountOptions requestedMountOptions API_AVAILABLE(macos(26.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@required
- (void)mountWithOptions:(nonnull FSTaskOptions *)options replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("mount(options:replyHandler:)")));
- (void)unmountWithReplyHandler:(nonnull void (^)(void))reply __attribute__((swift_name("unmount(replyHandler:)")));
- (void)synchronizeWithFlags:(FSSyncFlags)flags replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("synchronize(flags:replyHandler:)")));
- (void)reclaimItem:(nonnull FSItem *)item replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("reclaimItem(_:replyHandler:)")));
@end

API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeOperations <NSObject, FSVolumeCommonOperations, FSVolumePathConfOperations>
- (void)activateWithOptions:(nonnull FSTaskOptions *)options replyHandler:(nonnull void (^)(FSItem * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("activate(options:replyHandler:)")));
- (void)deactivateWithOptions:(FSDeactivateOptions)options replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("deactivate(options:replyHandler:)")));
- (void)lookupItemNamed:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory replyHandler:(nonnull void (^)(FSItem * _Nullable __strong, FSFileName * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("lookupItem(named:inDirectory:replyHandler:)")));
- (void)createItemNamed:(nonnull FSFileName *)name type:(FSItemType)type inDirectory:(nonnull FSItem *)directory attributes:(nonnull FSItemSetAttributesRequest *)newAttributes replyHandler:(nonnull void (^)(FSItem * _Nullable __strong, FSFileName * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("createItem(named:type:inDirectory:attributes:replyHandler:)")));
- (void)createSymbolicLinkNamed:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory attributes:(nonnull FSItemSetAttributesRequest *)newAttributes linkContents:(nonnull FSFileName *)contents replyHandler:(nonnull void (^)(FSItem * _Nullable __strong, FSFileName * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("createSymbolicLink(named:inDirectory:attributes:linkContents:replyHandler:)")));
- (void)createLinkToItem:(nonnull FSItem *)item named:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory replyHandler:(nonnull void (^)(FSFileName * _Nullable __strong, NSError * _Nullable))reply;
- (void)renameItem:(nonnull FSItem *)item inDirectory:(nonnull FSItem *)sourceDirectory named:(nonnull FSFileName *)sourceName toNewName:(nonnull FSFileName *)destinationName inDirectory:(nonnull FSItem *)destinationDirectory overItem:(FSItem * _Nullable)overItem replyHandler:(nonnull void (^)(FSFileName * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("renameItem(_:inDirectory:named:to:inDirectory:overItem:replyHandler:)")));
- (void)removeItem:(nonnull FSItem *)item named:(nonnull FSFileName *)name fromDirectory:(nonnull FSItem *)directory replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("removeItem(_:named:fromDirectory:replyHandler:)")));
- (void)getAttributes:(nonnull FSItemGetAttributesRequest *)desiredAttributes ofItem:(nonnull FSItem *)item replyHandler:(nonnull void (^)(FSItemAttributes * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("getAttributes(_:of:replyHandler:)"))) __attribute__((swift_async_name("attributes(_:of:)")));
- (void)setAttributes:(nonnull FSItemSetAttributesRequest *)newAttributes onItem:(nonnull FSItem *)item replyHandler:(nonnull void (^)(FSItemAttributes * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("setAttributes(_:on:replyHandler:)")));
- (void)enumerateDirectory:(nonnull FSItem *)directory startingAtCookie:(FSDirectoryCookie)cookie verifier:(FSDirectoryVerifier)verifier providingAttributes:(FSItemGetAttributesRequest * _Nullable)attributes usingPacker:(nonnull FSDirectoryEntryPacker *)packer replyHandler:(nonnull void (^)(FSDirectoryVerifier, NSError * _Nullable))reply __attribute__((swift_name("enumerateDirectory(_:startingAt:verifier:attributes:packer:replyHandler:)")));
- (void)readSymbolicLink:(nonnull FSItem *)item replyHandler:(nonnull void (^)(FSFileName * _Nullable __strong, NSError * _Nullable))reply;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSRenameFlags : NSUInteger;
typedef enum FSRenameFlags FSRenameFlags API_AVAILABLE(macos(27.3)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.RenameFlags"))) FSRenameFlags : NSUInteger {
    FSRenameFlagsNone = 0,
    FSRenameFlagsSwap = 2,
    FSRenameFlagsExclusive = 4
};

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeHandler <NSObject, FSVolumeCommonOperations, FSVolumePathConfOperations>
@property (readonly, nonatomic) FSVolumeSupportedCapabilities * _Nonnull supportedVolumeCapabilities;
@property (readonly, nonatomic) FSStatFSResult * _Nonnull volumeStatistics;
- (void)activateVolumeWithOptions:(nonnull FSTaskOptions *)options replyHandler:(nonnull void (^)(FSActivateResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("activateVolume(options:replyHandler:)")));
- (void)deactivateVolumeWithOptions:(FSDeactivateOptions)options replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("deactivateVolume(options:replyHandler:)")));
- (void)mountWithOptions:(nonnull FSTaskOptions *)options replyHandler:(nonnull void (^)(NSError * _Nullable))reply;
- (void)unmountWithReplyHandler:(nonnull void (^)(void))reply;
- (void)synchronizeWithFlags:(FSSyncFlags)flags replyHandler:(nonnull void (^)(NSError * _Nullable))reply;
- (void)lookupItemNamed:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSLookupItemResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("lookupItem(named:in:context:replyHandler:)")));
- (void)reclaimItem:(nonnull FSItem *)item replyHandler:(nonnull void (^)(NSError * _Nullable))reply;
- (void)createItemNamed:(nonnull FSFileName *)name type:(FSItemType)type inDirectory:(nonnull FSItem *)directory attributes:(nonnull FSItemSetAttributesRequest *)newAttributes context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSCreateItemResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("createItem(named:type:in:attributes:context:replyHandler:)")));
- (void)createSymbolicLinkNamed:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory attributes:(nonnull FSItemSetAttributesRequest *)newAttributes linkContents:(nonnull FSFileName *)contents context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSCreateSymlinkResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("createSymbolicLink(named:in:attributes:linkContents:context:replyHandler:)")));
- (void)createLinkToItem:(nonnull FSItem *)item named:(nonnull FSFileName *)name inDirectory:(nonnull FSItem *)directory context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSCreateLinkResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("createLink(to:named:in:context:replyHandler:)")));
- (void)renameItem:(nonnull FSItem *)item inDirectory:(nonnull FSItem *)sourceDirectory named:(nonnull FSFileName *)sourceName toNewName:(nonnull FSFileName *)destinationName inDirectory:(nonnull FSItem *)destinationDirectory overItem:(FSItem * _Nullable)overItem context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSRenameItemResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("renameItem(_:inDirectory:named:to:inDirectory:overItem:context:replyHandler:)")));
@optional
@property (readonly) FSRenameFlags supportedRenameFlags API_AVAILABLE(macos(27.3)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (void)renameItem:(nonnull FSItem *)item inDirectory:(nonnull FSItem *)sourceDirectory named:(nonnull FSFileName *)sourceName toNewName:(nonnull FSFileName *)destinationName inDirectory:(nonnull FSItem *)destinationDirectory overItem:(FSItem * _Nullable)overItem flags:(FSRenameFlags)flags context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSRenameItemResult * _Nullable __strong, NSError * _Nullable))reply API_AVAILABLE(macos(27.3)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("renameItem(_:inDirectory:named:to:inDirectory:overItem:flags:context:replyHandler:)")));
@required
- (void)removeItem:(nonnull FSItem *)item named:(nonnull FSFileName *)name fromDirectory:(nonnull FSItem *)directory context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSRemoveItemResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("removeItem(_:named:from:context:replyHandler:)")));
- (void)getAttributes:(nonnull FSItemGetAttributesRequest *)desiredAttributes ofItem:(nonnull FSItem *)item context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSGetAttributesResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("getAttributes(_:of:context:replyHandler:)"))) __attribute__((swift_async_name("attributes(_:of:context:)")));
- (void)setAttributes:(nonnull FSItemSetAttributesRequest *)newAttributes onItem:(nonnull FSItem *)item context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSSetAttributesResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("setAttributes(_:on:context:replyHandler:)")));
- (void)enumerateDirectory:(nonnull FSItem *)directory startingAtCookie:(FSDirectoryCookie)cookie verifier:(FSDirectoryVerifier)verifier providingAttributes:(FSItemGetAttributesRequest * _Nullable)attributes usingPacker:(nonnull FSDirectoryEntryPacker *)packer context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSEnumerateDirectoryResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("enumerateDirectory(_:startingAt:verifier:attributes:packer:context:replyHandler:)")));
- (void)readSymbolicLink:(nonnull FSItem *)item context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSReadSymlinkResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("readSymbolicLink(_:context:replyHandler:)")));
@end

enum __attribute__((enum_extensibility(open))) FSSetXattrPolicy : NSUInteger;
typedef enum FSSetXattrPolicy FSSetXattrPolicy API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.SetXattrPolicy"))) FSSetXattrPolicy : NSUInteger {
    FSSetXattrPolicyAlwaysSet = 0,
    FSSetXattrPolicyMustCreate = 1,
    FSSetXattrPolicyMustReplace = 2,
    FSSetXattrPolicyDelete = 3
};

API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeXattrOperations <NSObject>
@optional
@property BOOL xattrOperationsInhibited;
- (nonnull NSArray<FSFileName *> *)supportedXattrNamesForItem:(nonnull FSItem *)item;
@required
- (void)getXattrNamed:(nonnull FSFileName *)name ofItem:(nonnull FSItem *)item replyHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("getXattr(named:of:replyHandler:)"))) __attribute__((swift_async_name("xattr(named:of:)")));
- (void)setXattrNamed:(nonnull FSFileName *)name toData:(NSData * _Nullable)value onItem:(nonnull FSItem *)item policy:(FSSetXattrPolicy)policy replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("setXattr(named:to:on:policy:replyHandler:)")));
- (void)listXattrsOfItem:(nonnull FSItem *)item replyHandler:(nonnull void (^)(NSArray<FSFileName *> * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_async_name("xattrs(of:)")));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeXattrHandler <NSObject>
@optional
@property (readonly) BOOL xattrOperationsInhibited;
- (nonnull NSArray<FSFileName *> *)supportedXattrNamesForItem:(nonnull FSItem *)item;
@required
- (void)getXattrNamed:(nonnull FSFileName *)name ofItem:(nonnull FSItem *)item context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSGetXattrResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("getXattr(named:of:context:replyHandler:)"))) __attribute__((swift_async_name("xattr(named:of:context:)")));
- (void)setXattrNamed:(nonnull FSFileName *)name toData:(NSData * _Nullable)value onItem:(nonnull FSItem *)item policy:(FSSetXattrPolicy)policy context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSSetXattrResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("setXattr(named:to:on:policy:context:replyHandler:)")));
- (void)listXattrsOfItem:(nonnull FSItem *)item context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSListXattrsResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_async_name("xattrs(of:context:)")));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSVolumeOpenModes : NSUInteger;
typedef enum FSVolumeOpenModes FSVolumeOpenModes API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.OpenModes"))) FSVolumeOpenModes : NSUInteger {
    FSVolumeOpenModesRead = 1,
    FSVolumeOpenModesWrite = 2
};

API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeOpenCloseOperations <NSObject>
@optional
@property (getter=isOpenCloseInhibited) BOOL openCloseInhibited;
@required
- (void)openItem:(nonnull FSItem *)item withModes:(FSVolumeOpenModes)modes replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("openItem(_:modes:replyHandler:)")));
- (void)closeItem:(nonnull FSItem *)item keepingModes:(FSVolumeOpenModes)modes replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("closeItem(_:modes:replyHandler:)")));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeOpenCloseHandler <NSObject>
@optional
@property (readonly, getter=isOpenCloseInhibited) BOOL openCloseInhibited;
@required
- (void)openItem:(nonnull FSItem *)item withModes:(FSVolumeOpenModes)modes context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("openItem(_:modes:context:replyHandler:)")));
- (void)closeItem:(nonnull FSItem *)item keepingModes:(FSVolumeOpenModes)modes context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("closeItem(_:modes:context:replyHandler:)")));
@end

API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeReadWriteOperations <NSObject>
- (void)readFromFile:(nonnull FSItem *)item offset:(off_t)offset length:(size_t)length intoBuffer:(nonnull FSMutableFileDataBuffer *)buffer replyHandler:(nonnull void (^)(size_t, NSError * _Nullable))reply __attribute__((swift_name("read(from:at:length:into:replyHandler:)")));
- (void)writeContents:(nonnull NSData *)contents toFile:(nonnull FSItem *)item atOffset:(off_t)offset replyHandler:(nonnull void (^)(size_t, NSError * _Nullable))reply __attribute__((swift_name("write(contents:to:at:replyHandler:)")));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeReadWriteHandler <NSObject>
- (void)readFromFile:(nonnull FSItem *)item offset:(off_t)offset length:(size_t)length intoBuffer:(nonnull FSMutableFileDataBuffer *)buffer replyHandler:(nonnull void (^)(FSReadFileResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("read(from:at:length:into:replyHandler:)")));
- (void)writeContents:(nonnull NSData *)contents toFile:(nonnull FSItem *)item atOffset:(off_t)offset replyHandler:(nonnull void (^)(FSWriteFileResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("write(contents:to:at:replyHandler:)")));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSAccessMask : NSUInteger;
typedef enum FSAccessMask FSAccessMask API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.AccessMask"))) FSAccessMask : NSUInteger {
    FSAccessReadData = (1 << 1),
    FSAccessListDirectory = FSAccessReadData,
    FSAccessWriteData = (1 << 2),
    FSAccessAddFile = FSAccessWriteData,
    FSAccessExecute = (1 << 3),
    FSAccessSearch = FSAccessExecute,
    FSAccessDelete = (1 << 4),
    FSAccessAppendData = (1 << 5),
    FSAccessAddSubdirectory = FSAccessAppendData,
    FSAccessDeleteChild = (1 << 6),
    FSAccessReadAttributes = (1 << 7),
    FSAccessWriteAttributes = (1 << 8),
    FSAccessReadXattr = (1 << 9),
    FSAccessWriteXattr = (1 << 10),
    FSAccessReadSecurity = (1 << 11),
    FSAccessWriteSecurity = (1 << 12),
    FSAccessTakeOwnership = (1 << 13)
};

API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeAccessCheckOperations <NSObject>
@optional
@property (getter=isAccessCheckInhibited) BOOL accessCheckInhibited;
@required
- (void)checkAccessToItem:(nonnull FSItem *)theItem requestedAccess:(FSAccessMask)access replyHandler:(nonnull void (^)(BOOL, NSError * _Nullable))reply;
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeAccessCheckHandler <NSObject>
@optional
@property (readonly, getter=isAccessCheckInhibited) BOOL accessCheckInhibited;
@required
- (void)checkAccessToItem:(nonnull FSItem *)theItem requestedAccess:(FSAccessMask)access context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSCheckAccessResult * _Nullable __strong, NSError * _Nullable))reply;
@end

API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeRenameOperations <NSObject>
@optional
@property (getter=isVolumeRenameInhibited) BOOL volumeRenameInhibited;
@required
- (void)setVolumeName:(nonnull FSFileName *)name replyHandler:(nonnull void (^)(FSFileName * _Nullable __strong, NSError * _Nullable))reply;
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeRenameHandler <NSObject>
@optional
@property (readonly, getter=isVolumeRenameInhibited) BOOL volumeRenameInhibited;
@required
- (void)setVolumeName:(nonnull FSFileName *)name context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSVolumeRenameResult * _Nullable __strong, NSError * _Nullable))reply;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSPreallocateFlags : NSUInteger;
typedef enum FSPreallocateFlags FSPreallocateFlags API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.PreallocateFlags"))) FSPreallocateFlags : NSUInteger {
    FSPreallocateFlagsContiguous = 2,
    FSPreallocateFlagsAll = 4,
    FSPreallocateFlagsPersist = 8,
    FSPreallocateFlagsFromEOF = 16
};

API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumePreallocateOperations <NSObject>
@optional
@property (getter=isPreallocateInhibited) BOOL preallocateInhibited;
@required
- (void)preallocateSpaceForItem:(nonnull FSItem *)item atOffset:(off_t)offset length:(size_t)length flags:(FSPreallocateFlags)flags replyHandler:(nonnull void (^)(size_t, NSError * _Nullable))reply __attribute__((swift_name("preallocateSpace(for:at:length:flags:replyHandler:)")));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumePreallocateHandler <NSObject>
@optional
@property (readonly, getter=isPreallocateInhibited) BOOL preallocateInhibited;
@required
- (void)preallocateSpaceForItem:(nonnull FSItem *)item atOffset:(off_t)offset length:(size_t)length flags:(FSPreallocateFlags)flags context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSPreallocateResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("preallocateSpace(for:at:length:flags:context:replyHandler:)")));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) FSItemDeactivationOptions : NSUInteger;
typedef enum FSItemDeactivationOptions FSItemDeactivationOptions API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.ItemDeactivationOptions"))) FSItemDeactivationOptions : NSUInteger {
    FSItemDeactivationNever = 0,
    FSItemDeactivationAlways = (9223372036854775807L * 2UL + 1UL),
    FSItemDeactivationForRemovedItems = (1 << 0),
    FSItemDeactivationForPreallocatedItems = (1 << 1)
};

API_DEPRECATED("No longer supported.", macos(15.4, 27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeItemDeactivation <NSObject>
@property (readonly) FSItemDeactivationOptions itemDeactivationPolicy;
- (void)deactivateItem:(nonnull FSItem *)item replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("deactivateItem(_:replyHandler:)")));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeItemDeactivationHandler <NSObject>
@property (readonly) FSItemDeactivationOptions itemDeactivationPolicy;
- (void)deactivateItem:(nonnull FSItem *)item context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSDeactivateItemResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("deactivateItem(_:context:replyHandler:)")));
@end

enum __attribute__((enum_extensibility(open))) FSSeekRegion : NSUInteger;
typedef enum FSSeekRegion FSSeekRegion API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);

enum __attribute__((swift_name("FSVolume.SeekRegion"))) FSSeekRegion : NSUInteger {
    FSSeekRegionHole = 1,
    FSSeekRegionData = 2
};

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSVolumeSeekRegionHandler <NSObject>
@optional
@property (readonly, getter=isSeekRegionInhibited) BOOL seekRegionInhibited;
@required
- (void)seekWithinItem:(nonnull FSItem *)item fromOffset:(off_t)offset region:(FSSeekRegion)region context:(nonnull FSContext *)context replyHandler:(nonnull void (^)(FSSeekRegionResult * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("seek(within:from:region:context:replyHandler:)")));
@end

API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface FSVolume(DataCacheHandler)
- (NSError * _Nullable)setCacheStateForItem:(nonnull FSItem *)item cacheMode:(FSDataCacheMode)cacheMode coherencyType:(FSKernelCacheCoherencyType)coherencyType coherencyAction:(FSKernelCacheCoherencyAction)action __attribute__((swift_name("setCacheState(for:cacheMode:coherencyType:action:)"))) API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
