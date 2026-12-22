// Placeholder bodies for what FSKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <FSKit/FSKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "FSKit: %s is not implemented\n", name);
    abort();
}

NSError * _Nonnull fs_errorForCocoaError(int errorCode) { Stop(__func__); }
NSError * _Nonnull fs_errorForMachError(int errorCode) { Stop(__func__); }
NSError * fs_errorForPOSIXError(int argument0) { Stop(__func__); }

@implementation FSActivateResult
- (instancetype _Nullable)initWithRootItem:(nonnull FSItem *)rootItem { Stop(__func__); }
@end

@implementation FSBlockDeviceResource
- (NSString *)BSDName { Stop(__func__); }
- (BOOL)isWritable { Stop(__func__); }
- (uint64_t)blockSize { Stop(__func__); }
- (uint64_t)blockCount { Stop(__func__); }
- (uint64_t)physicalBlockSize { Stop(__func__); }
- (void)readInto:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length completionHandler:(nonnull void (^)(size_t, NSError * _Nullable))completionHandler { Stop(__func__); }
- (size_t)readInto:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)writeFrom:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length completionHandler:(nonnull void (^)(size_t, NSError * _Nullable))completionHandler { Stop(__func__); }
- (size_t)writeFrom:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)metadataReadInto:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)metadataWriteFrom:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)delayedMetadataWriteFrom:(nonnull void *)buffer startingAt:(off_t)offset length:(size_t)length error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)metadataFlushWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)asynchronousMetadataFlushWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)metadataClear:(nonnull NSArray<FSMetadataRange *> *)rangesToClear withDelayedWrites:(BOOL)withDelayedWrites error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)metadataPurge:(nonnull NSArray<FSMetadataRange *> *)rangesToPurge error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation FSBlockmapResult
- (instancetype _Nullable)initWithFreeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end

@implementation FSCheckAccessResult
- (instancetype _Nullable)initWithAccessAllowed:(BOOL)accessAllowed { Stop(__func__); }
@end

@implementation FSClient
+ (FSClient *)sharedInstance { Stop(__func__); }
- (void)fetchInstalledExtensionsWithCompletionHandler:(nonnull void (^)(NSArray<FSModuleIdentity *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)mountSingleVolumeForResource:(nonnull FSResource *)resource bundleID:(nonnull NSString *)bundleID options:(nonnull NSArray<NSString *> *)options completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)openFileSystemExtensionsSettings { Stop(__func__); }
@end

@implementation FSCompleteIOResult
- (instancetype _Nullable)initWithAttributes:(nonnull FSItemAttributes *)attributes { Stop(__func__); }
@end

@implementation FSContainerIdentifier
- (FSVolumeIdentifier *)volumeIdentifier { Stop(__func__); }
@end

@implementation FSContainerStatus
- (FSContainerState)state { Stop(__func__); }
- (NSError *)status { Stop(__func__); }
+ (FSContainerStatus *)active { Stop(__func__); }
+ (nonnull instancetype)activeWithStatus:(nonnull NSError *)errorStatus { Stop(__func__); }
+ (nonnull instancetype)blockedWithStatus:(nonnull NSError *)errorStatus { Stop(__func__); }
+ (nonnull instancetype)notReadyWithStatus:(nonnull NSError *)errorStatus { Stop(__func__); }
+ (FSContainerStatus *)ready { Stop(__func__); }
+ (nonnull instancetype)readyWithStatus:(nonnull NSError *)errorStatus { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation FSContext
- (NSInteger)realUserID { Stop(__func__); }
- (NSInteger)effectiveUserID { Stop(__func__); }
- (NSInteger)realGroupID { Stop(__func__); }
- (NSInteger)effectiveGroupID { Stop(__func__); }
@end

@implementation FSCreateFileKOIOResult
@end

@implementation FSCreateItemResult
- (instancetype _Nullable)initWithNewItem:(nonnull FSItem *)newItem newItemName:(nonnull FSFileName *)newItemName newItemAttributes:(nonnull FSItemAttributes *)newItemAttributes directoryAttributes:(nonnull FSItemAttributes *)directoryAttributes freeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end

@implementation FSCreateLinkResult
- (instancetype _Nullable)initWithLinkName:(nonnull FSFileName *)linkName linkAttributes:(nonnull FSItemAttributes *)linkAttributes directoryAttributes:(nonnull FSItemAttributes *)directoryAttributes freeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end

@implementation FSCreateSymlinkResult
@end

@implementation FSDeactivateItemResult
- (instancetype _Nullable)initWithFreeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end

@implementation FSDirectoryEntryPacker
- (BOOL)packEntryWithName:(nonnull FSFileName *)name itemType:(FSItemType)itemType itemID:(FSItemID)itemID nextCookie:(FSDirectoryCookie)nextCookie attributes:(FSItemAttributes * _Nullable)attributes { Stop(__func__); }
@end

@implementation FSEntityIdentifier
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid { Stop(__func__); }
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid qualifier:(uint64_t)qualifier { Stop(__func__); }
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid data:(nonnull NSData *)qualifierData { Stop(__func__); }
- (nullable instancetype)initWithUUID:(nonnull NSUUID *)uuid qualifierData:(nonnull NSData *)qualifierData { Stop(__func__); }
- (NSUUID *)uuid { Stop(__func__); }
- (void)setUuid:(NSUUID *)value { Stop(__func__); }
- (NSData *)qualifier { Stop(__func__); }
- (void)setQualifier:(NSData *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation FSEnumerateDirectoryResult
- (instancetype _Nullable)initWithVerifier:(FSDirectoryVerifier)currentVerifier { Stop(__func__); }
@end

@implementation FSExtentPacker
- (BOOL)packExtentWithResource:(nonnull FSBlockDeviceResource *)resource type:(FSExtentType)type logicalOffset:(off_t)logicalOffset physicalOffset:(off_t)physicalOffset length:(size_t)length { Stop(__func__); }
@end

@implementation FSFileName
- (NSData *)data { Stop(__func__); }
- (NSString *)string { Stop(__func__); }
- (NSString *)debugDescription { Stop(__func__); }
- (nonnull instancetype)initWithCString:(nonnull const char *)name { Stop(__func__); }
- (nonnull instancetype)initWithBytes:(nonnull const char *)bytes length:(NSUInteger)length { Stop(__func__); }
- (nonnull instancetype)initWithData:(nonnull NSData *)name { Stop(__func__); }
- (nonnull instancetype)initWithString:(nonnull NSString *)name { Stop(__func__); }
+ (nonnull instancetype)nameWithCString:(nonnull const char *)name { Stop(__func__); }
+ (nonnull instancetype)nameWithBytes:(nonnull const char *)bytes length:(NSUInteger)length { Stop(__func__); }
+ (nonnull instancetype)nameWithData:(nonnull NSData *)name { Stop(__func__); }
+ (nonnull instancetype)nameWithString:(nonnull NSString *)name { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation FSFreeSpace
- (nonnull instancetype)init { Stop(__func__); }
- (void)populateWithBytes:(uint64_t)freeSpaceBytes { Stop(__func__); }
+ (FSFreeSpace *)noUpdate { Stop(__func__); }
@end

@implementation FSGenericURLResource
- (NSURL *)url { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url { Stop(__func__); }
@end

@implementation FSGetAttributesResult
- (instancetype _Nullable)initWithAttributes:(nonnull FSItemAttributes *)attributes { Stop(__func__); }
@end

@implementation FSGetXattrResult
- (instancetype _Nullable)initWithXattrValue:(nonnull NSData *)value { Stop(__func__); }
@end

@implementation FSItem
- (BOOL)tryReclaimWithBlock:(nonnull void (^)(void))reclaimBlock { Stop(__func__); }
@end

@implementation FSItemAttributes
- (void)invalidateAllProperties { Stop(__func__); }
- (uint32_t)uid { Stop(__func__); }
- (void)setUid:(uint32_t)value { Stop(__func__); }
- (uint32_t)gid { Stop(__func__); }
- (void)setGid:(uint32_t)value { Stop(__func__); }
- (uint32_t)mode { Stop(__func__); }
- (void)setMode:(uint32_t)value { Stop(__func__); }
- (FSItemType)type { Stop(__func__); }
- (void)setType:(FSItemType)value { Stop(__func__); }
- (uint32_t)linkCount { Stop(__func__); }
- (void)setLinkCount:(uint32_t)value { Stop(__func__); }
- (uint32_t)flags { Stop(__func__); }
- (void)setFlags:(uint32_t)value { Stop(__func__); }
- (uint64_t)size { Stop(__func__); }
- (void)setSize:(uint64_t)value { Stop(__func__); }
- (uint64_t)allocSize { Stop(__func__); }
- (void)setAllocSize:(uint64_t)value { Stop(__func__); }
- (FSItemID)fileID { Stop(__func__); }
- (void)setFileID:(FSItemID)value { Stop(__func__); }
- (FSItemID)parentID { Stop(__func__); }
- (void)setParentID:(FSItemID)value { Stop(__func__); }
- (BOOL)supportsLimitedXAttrs { Stop(__func__); }
- (void)setSupportsLimitedXAttrs:(BOOL)value { Stop(__func__); }
- (BOOL)inhibitKernelOffloadedIO { Stop(__func__); }
- (void)setInhibitKernelOffloadedIO:(BOOL)value { Stop(__func__); }
- (struct timespec)modifyTime { Stop(__func__); }
- (void)setModifyTime:(struct timespec)value { Stop(__func__); }
- (struct timespec)addedTime { Stop(__func__); }
- (void)setAddedTime:(struct timespec)value { Stop(__func__); }
- (struct timespec)changeTime { Stop(__func__); }
- (void)setChangeTime:(struct timespec)value { Stop(__func__); }
- (struct timespec)accessTime { Stop(__func__); }
- (void)setAccessTime:(struct timespec)value { Stop(__func__); }
- (struct timespec)birthTime { Stop(__func__); }
- (void)setBirthTime:(struct timespec)value { Stop(__func__); }
- (struct timespec)backupTime { Stop(__func__); }
- (void)setBackupTime:(struct timespec)value { Stop(__func__); }
- (BOOL)isValid:(FSItemAttribute)attribute { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation FSItemGetAttributesRequest
- (FSItemAttribute)wantedAttributes { Stop(__func__); }
- (void)setWantedAttributes:(FSItemAttribute)value { Stop(__func__); }
- (BOOL)isAttributeWanted:(FSItemAttribute)attribute { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation FSItemSetAttributesRequest
- (FSItemAttribute)consumedAttributes { Stop(__func__); }
- (void)setConsumedAttributes:(FSItemAttribute)value { Stop(__func__); }
- (BOOL)wasAttributeConsumed:(FSItemAttribute)attribute { Stop(__func__); }
@end

@implementation FSListXattrsResult
- (instancetype _Nullable)initWithXattrNames:(nonnull NSArray<FSFileName *> *)xattrNames { Stop(__func__); }
@end

@implementation FSLookupItemKOIOResult
@end

@implementation FSLookupItemResult
- (instancetype _Nullable)initWithFoundItem:(nonnull FSItem *)foundItem itemName:(nonnull FSFileName *)itemName itemAttributes:(nonnull FSItemAttributes *)itemAttributes { Stop(__func__); }
@end

@implementation FSMetadataRange
- (off_t)startOffset { Stop(__func__); }
- (uint64_t)segmentLength { Stop(__func__); }
- (uint64_t)segmentCount { Stop(__func__); }
- (nonnull instancetype)initWithOffset:(off_t)startOffset segmentLength:(uint64_t)segmentLength segmentCount:(uint64_t)segmentCount { Stop(__func__); }
+ (nonnull instancetype)rangeWithOffset:(off_t)startOffset segmentLength:(uint64_t)segmentLength segmentCount:(uint64_t)segmentCount { Stop(__func__); }
@end

@implementation FSModuleIdentity
- (NSString *)bundleIdentifier { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
@end

@implementation FSMutableFileDataBuffer
- (NSUInteger)length { Stop(__func__); }
- (nonnull void *)mutableBytes { Stop(__func__); }
@end

@implementation FSOpenItemResult
- (nonnull instancetype)initWithGrantedCoherency:(FSKernelCacheCoherencyType)grantedCoherency { Stop(__func__); }
@end

@implementation FSPathURLResource
- (NSURL *)url { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL writable:(BOOL)writable { Stop(__func__); }
- (BOOL)isWritable { Stop(__func__); }
@end

@implementation FSPreallocateKOIOResult
@end

@implementation FSPreallocateResult
- (instancetype _Nullable)initWithBytesAllocated:(size_t)bytesAllocated itemAttributes:(nonnull FSItemAttributes *)attributes freeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end

@implementation FSProbeResult
- (FSMatchResult)result { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (FSContainerIdentifier *)containerID { Stop(__func__); }
+ (FSProbeResult *)notRecognizedProbeResult { Stop(__func__); }
+ (nonnull instancetype)recognizedProbeResultWithName:(nonnull NSString *)name containerID:(nonnull FSContainerIdentifier *)containerID { Stop(__func__); }
+ (FSProbeResult *)usableButLimitedProbeResult { Stop(__func__); }
+ (nonnull instancetype)usableButLimitedProbeResultWithName:(nonnull NSString *)name containerID:(nonnull FSContainerIdentifier *)containerID { Stop(__func__); }
+ (nonnull instancetype)usableProbeResultWithName:(nonnull NSString *)name containerID:(nonnull FSContainerIdentifier *)containerID { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation FSReadFileResult
- (instancetype _Nullable)initWithBytesRead:(size_t)actuallyRead itemAttributes:(nonnull FSItemAttributes *)attributes { Stop(__func__); }
@end

@implementation FSReadSymlinkResult
- (instancetype _Nullable)initWithContents:(nonnull FSFileName *)contents symlinkAttributes:(nonnull FSItemAttributes *)attributes { Stop(__func__); }
@end

@implementation FSRemoveItemResult
- (instancetype _Nullable)initWithItemAttributes:(nonnull FSItemAttributes *)itemAttributes directoryAttributes:(nonnull FSItemAttributes *)directoryAttributes freeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end

@implementation FSRenameItemResult
- (instancetype _Nullable)initWithNewName:(nonnull FSFileName *)newName renamedItemAttributes:(nonnull FSItemAttributes *)renamedItemAttributes sourceDirectoryAttributes:(nonnull FSItemAttributes *)sourceDirectoryAttributes destinationDirectoryAttributes:(nonnull FSItemAttributes *)destinationDirectoryAttributes overItemAttributes:(FSItemAttributes * _Nullable)overItemAttributes freeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end

@implementation FSResource
- (BOOL)isRevoked { Stop(__func__); }
- (nonnull instancetype)makeProxy { Stop(__func__); }
- (void)revoke { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation FSSeekRegionResult
- (nonnull instancetype)initWithReturnedOffset:(off_t)returnedOffset { Stop(__func__); }
@end

@implementation FSSetAttributesResult
- (instancetype _Nullable)initWithAttributes:(nonnull FSItemAttributes *)attributes freeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end

@implementation FSSetXattrResult
- (instancetype _Nullable)initWithFreeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end

@implementation FSStatFSResult
- (NSInteger)blockSize { Stop(__func__); }
- (void)setBlockSize:(NSInteger)value { Stop(__func__); }
- (NSInteger)ioSize { Stop(__func__); }
- (void)setIoSize:(NSInteger)value { Stop(__func__); }
- (uint64_t)totalBlocks { Stop(__func__); }
- (void)setTotalBlocks:(uint64_t)value { Stop(__func__); }
- (uint64_t)availableBlocks { Stop(__func__); }
- (void)setAvailableBlocks:(uint64_t)value { Stop(__func__); }
- (uint64_t)freeBlocks { Stop(__func__); }
- (void)setFreeBlocks:(uint64_t)value { Stop(__func__); }
- (uint64_t)usedBlocks { Stop(__func__); }
- (void)setUsedBlocks:(uint64_t)value { Stop(__func__); }
- (uint64_t)totalBytes { Stop(__func__); }
- (void)setTotalBytes:(uint64_t)value { Stop(__func__); }
- (uint64_t)availableBytes { Stop(__func__); }
- (void)setAvailableBytes:(uint64_t)value { Stop(__func__); }
- (uint64_t)freeBytes { Stop(__func__); }
- (void)setFreeBytes:(uint64_t)value { Stop(__func__); }
- (uint64_t)usedBytes { Stop(__func__); }
- (void)setUsedBytes:(uint64_t)value { Stop(__func__); }
- (uint64_t)totalFiles { Stop(__func__); }
- (void)setTotalFiles:(uint64_t)value { Stop(__func__); }
- (uint64_t)freeFiles { Stop(__func__); }
- (void)setFreeFiles:(uint64_t)value { Stop(__func__); }
- (NSInteger)fileSystemSubType { Stop(__func__); }
- (void)setFileSystemSubType:(NSInteger)value { Stop(__func__); }
- (NSString *)fileSystemTypeName { Stop(__func__); }
- (nonnull instancetype)initWithFileSystemTypeName:(nonnull NSString *)fileSystemTypeName { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation FSTask
- (void)logMessage:(nonnull NSString *)str { Stop(__func__); }
- (void)didCompleteWithError:(NSError * _Nullable)error { Stop(__func__); }
- (NSError * _Nullable (^)(void))cancellationHandler { Stop(__func__); }
- (void)setCancellationHandler:(NSError * _Nullable (^)(void))value { Stop(__func__); }
@end

@implementation FSTaskOptions
- (NSArray<NSString *> *)taskOptions { Stop(__func__); }
- (NSURL * _Nullable)urlForOption:(nonnull NSString *)option { Stop(__func__); }
@end

@implementation FSUnaryFileSystem
- (FSContainerStatus *)containerStatus { Stop(__func__); }
- (void)setContainerStatus:(FSContainerStatus *)value { Stop(__func__); }
- (void)wipeResource:(nonnull FSBlockDeviceResource *)resource completionHandler:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation FSUpgradeItemResult
- (nonnull instancetype)initWithGrantedCoherency:(FSKernelCacheCoherencyType)grantedCoherency { Stop(__func__); }
@end

@implementation FSVolume
- (FSVolumeIdentifier *)volumeID { Stop(__func__); }
- (FSFileName *)name { Stop(__func__); }
- (void)setName:(FSFileName *)value { Stop(__func__); }
- (nonnull instancetype)initWithVolumeID:(nonnull FSVolumeIdentifier *)volumeID volumeName:(nonnull FSFileName *)volumeName { Stop(__func__); }
- (NSError * _Nullable)setCacheStateForItem:(nonnull FSItem *)item cacheMode:(FSDataCacheMode)cacheMode coherencyType:(FSKernelCacheCoherencyType)coherencyType coherencyAction:(FSKernelCacheCoherencyAction)action { Stop(__func__); }
@end

@implementation FSVolumeHandlerResult
+ (FSItemGetAttributesRequest *)requestedAttributes { Stop(__func__); }
@end

@implementation FSVolumeIdentifier
@end

@implementation FSVolumeRenameResult
- (instancetype _Nullable)initWithNewName:(nonnull FSFileName *)newName { Stop(__func__); }
@end

@implementation FSVolumeSupportedCapabilities
- (BOOL)supportsPersistentObjectIDs { Stop(__func__); }
- (void)setSupportsPersistentObjectIDs:(BOOL)value { Stop(__func__); }
- (BOOL)supportsSymbolicLinks { Stop(__func__); }
- (void)setSupportsSymbolicLinks:(BOOL)value { Stop(__func__); }
- (BOOL)supportsHardLinks { Stop(__func__); }
- (void)setSupportsHardLinks:(BOOL)value { Stop(__func__); }
- (BOOL)supportsJournal { Stop(__func__); }
- (void)setSupportsJournal:(BOOL)value { Stop(__func__); }
- (BOOL)supportsActiveJournal { Stop(__func__); }
- (void)setSupportsActiveJournal:(BOOL)value { Stop(__func__); }
- (BOOL)doesNotSupportRootTimes { Stop(__func__); }
- (void)setDoesNotSupportRootTimes:(BOOL)value { Stop(__func__); }
- (BOOL)supportsSparseFiles { Stop(__func__); }
- (void)setSupportsSparseFiles:(BOOL)value { Stop(__func__); }
- (BOOL)supportsZeroRuns { Stop(__func__); }
- (void)setSupportsZeroRuns:(BOOL)value { Stop(__func__); }
- (BOOL)supportsFastStatFS { Stop(__func__); }
- (void)setSupportsFastStatFS:(BOOL)value { Stop(__func__); }
- (BOOL)supports2TBFiles { Stop(__func__); }
- (void)setSupports2TBFiles:(BOOL)value { Stop(__func__); }
- (BOOL)supportsOpenDenyModes { Stop(__func__); }
- (void)setSupportsOpenDenyModes:(BOOL)value { Stop(__func__); }
- (BOOL)supportsHiddenFiles { Stop(__func__); }
- (void)setSupportsHiddenFiles:(BOOL)value { Stop(__func__); }
- (BOOL)doesNotSupportVolumeSizes { Stop(__func__); }
- (void)setDoesNotSupportVolumeSizes:(BOOL)value { Stop(__func__); }
- (BOOL)supports64BitObjectIDs { Stop(__func__); }
- (void)setSupports64BitObjectIDs:(BOOL)value { Stop(__func__); }
- (BOOL)supportsDocumentID { Stop(__func__); }
- (void)setSupportsDocumentID:(BOOL)value { Stop(__func__); }
- (BOOL)doesNotSupportImmutableFiles { Stop(__func__); }
- (void)setDoesNotSupportImmutableFiles:(BOOL)value { Stop(__func__); }
- (BOOL)doesNotSupportSettingFilePermissions { Stop(__func__); }
- (void)setDoesNotSupportSettingFilePermissions:(BOOL)value { Stop(__func__); }
- (BOOL)supportsSharedSpace { Stop(__func__); }
- (void)setSupportsSharedSpace:(BOOL)value { Stop(__func__); }
- (BOOL)supportsVolumeGroups { Stop(__func__); }
- (void)setSupportsVolumeGroups:(BOOL)value { Stop(__func__); }
- (FSVolumeCaseFormat)caseFormat { Stop(__func__); }
- (void)setCaseFormat:(FSVolumeCaseFormat)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation FSWriteFileResult
- (instancetype _Nullable)initWithBytesWritten:(size_t)actuallyWritten itemAttributes:(nonnull FSItemAttributes *)attributes freeSpace:(FSFreeSpace * _Nullable)freeSpace { Stop(__func__); }
@end
