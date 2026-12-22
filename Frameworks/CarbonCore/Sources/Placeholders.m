// Placeholder bodies for what CarbonCore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CarbonCore/CarbonCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"DiskArbitration\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CarbonCore: %s is not implemented\n", name);
    abort();
}

Duration AbsoluteDeltaToDuration(AbsoluteTime leftAbsoluteTime, AbsoluteTime rightAbsoluteTime) { Stop(__func__); }
Nanoseconds AbsoluteDeltaToNanoseconds(AbsoluteTime leftAbsoluteTime, AbsoluteTime rightAbsoluteTime) { Stop(__func__); }
Duration AbsoluteToDuration(AbsoluteTime absoluteTime) { Stop(__func__); }
Nanoseconds AbsoluteToNanoseconds(AbsoluteTime absoluteTime) { Stop(__func__); }
AbsoluteTime AddAbsoluteToAbsolute(AbsoluteTime absoluteTime1, AbsoluteTime absoluteTime2) { Stop(__func__); }
SInt32 AddAtomic(SInt32 amount, SInt32 *address) { Stop(__func__); }
SInt16 AddAtomic16(SInt32 amount, SInt16 *address) { Stop(__func__); }
SInt8 AddAtomic8(SInt32 amount, SInt8 *address) { Stop(__func__); }
OSErr AddCollectionItem(Collection c, CollectionTag tag, SInt32 id, SInt32 itemSize, const void *itemData) { Stop(__func__); }
OSErr AddCollectionItemHdl(Collection aCollection, CollectionTag tag, SInt32 id, Handle itemData) { Stop(__func__); }
AbsoluteTime AddDurationToAbsolute(Duration duration, AbsoluteTime absoluteTime) { Stop(__func__); }
OSErr AddFolderDescriptor(FolderType foldType, FolderDescFlags flags, FolderClass foldClass, FolderLocation foldLocation, OSType badgeSignature, OSType badgeType, ConstStrFileNameParam name, Boolean replaceFlag) { Stop(__func__); }
AbsoluteTime AddNanosecondsToAbsolute(Nanoseconds nanoseconds, AbsoluteTime absoluteTime) { Stop(__func__); }
void AddResource(Handle theData, ResType theType, ResID theID, ConstStr255Param name) { Stop(__func__); }
long BitAnd(long value1, long value2) { Stop(__func__); }
UInt32 BitAndAtomic(UInt32 mask, UInt32 *address) { Stop(__func__); }
UInt16 BitAndAtomic16(UInt32 mask, UInt16 *address) { Stop(__func__); }
UInt8 BitAndAtomic8(UInt32 mask, UInt8 *address) { Stop(__func__); }
void BitClr(void *bytePtr, long bitNum) { Stop(__func__); }
long BitNot(long value) { Stop(__func__); }
long BitOr(long value1, long value2) { Stop(__func__); }
UInt32 BitOrAtomic(UInt32 mask, UInt32 *address) { Stop(__func__); }
UInt16 BitOrAtomic16(UInt32 mask, UInt16 *address) { Stop(__func__); }
UInt8 BitOrAtomic8(UInt32 mask, UInt8 *address) { Stop(__func__); }
void BitSet(void *bytePtr, long bitNum) { Stop(__func__); }
long BitShift(long value, short count) { Stop(__func__); }
Boolean BitTst(const void *bytePtr, long bitNum) { Stop(__func__); }
long BitXor(long value1, long value2) { Stop(__func__); }
UInt32 BitXorAtomic(UInt32 mask, UInt32 *address) { Stop(__func__); }
UInt16 BitXorAtomic16(UInt32 mask, UInt16 *address) { Stop(__func__); }
UInt8 BitXorAtomic8(UInt32 mask, UInt8 *address) { Stop(__func__); }
Boolean CSBackupIsItemExcluded(CFURLRef item, Boolean *excludeByPath) { Stop(__func__); }
OSStatus CSBackupSetItemExcluded(CFURLRef item, Boolean exclude, Boolean excludeByPath) { Stop(__func__); }
CFStringRef CSCopyMachineName(void) { Stop(__func__); }
CFStringRef CSCopyUserName(Boolean useShortName) { Stop(__func__); }
void CSDiskSpaceCancelRecovery(CFUUIDRef operationUUID) { Stop(__func__); }
UInt64 CSDiskSpaceGetRecoveryEstimate(CFURLRef volumeURL) { Stop(__func__); }
void CSDiskSpaceStartRecovery(CFURLRef volumeURL, UInt64 bytesNeeded, CSDiskSpaceRecoveryOptions options, CFUUIDRef *outOperationUUID, dispatch_queue_t callbackQueue, CSDiskSpaceRecoveryCallback callback) { Stop(__func__); }
CSComponentsThreadMode CSGetComponentsThreadMode(void) { Stop(__func__); }
void CSSetComponentsThreadMode(CSComponentsThreadMode mode) { Stop(__func__); }
ComponentResult CallComponentCanDo(ComponentInstance ci, SInt16 ftnNumber) { Stop(__func__); }
ComponentResult CallComponentClose(ComponentInstance ci, ComponentInstance self) { Stop(__func__); }
ComponentResult CallComponentDispatch(ComponentParameters *cp) { Stop(__func__); }
ComponentResult CallComponentFunction(ComponentParameters *params, ComponentFunctionUPP func) { Stop(__func__); }
ComponentResult CallComponentFunctionWithStorage(Handle storage, ComponentParameters *params, ComponentFunctionUPP func) { Stop(__func__); }
ComponentResult CallComponentFunctionWithStorageProcInfo(Handle storage, ComponentParameters *params, ProcPtr func, ProcInfoType funcProcInfo) { Stop(__func__); }
ComponentResult CallComponentGetMPWorkFunction(ComponentInstance ci, ComponentMPWorkFunctionUPP *workFunction, void **refCon) { Stop(__func__); }
ComponentResult CallComponentGetPublicResource(ComponentInstance ci, OSType resourceType, SInt16 resourceID, Handle *resource) { Stop(__func__); }
ComponentResult CallComponentOpen(ComponentInstance ci, ComponentInstance self) { Stop(__func__); }
ComponentResult CallComponentRegister(ComponentInstance ci) { Stop(__func__); }
ComponentResult CallComponentTarget(ComponentInstance ci, ComponentInstance target) { Stop(__func__); }
ComponentResult CallComponentUnregister(ComponentInstance ci) { Stop(__func__); }
ComponentResult CallComponentVersion(ComponentInstance ci) { Stop(__func__); }
Component CaptureComponent(Component capturedComponent, Component capturingComponent) { Stop(__func__); }
OSStatus ChangeTextToUnicodeInfo(TextToUnicodeInfo ioTextToUnicodeInfo, ConstUnicodeMappingPtr iUnicodeMapping) { Stop(__func__); }
OSStatus ChangeUnicodeToTextInfo(UnicodeToTextInfo ioUnicodeToTextInfo, ConstUnicodeMappingPtr iUnicodeMapping) { Stop(__func__); }
void ChangedResource(Handle theResource) { Stop(__func__); }
Collection CloneCollection(Collection c) { Stop(__func__); }
OSErr CloseComponent(ComponentInstance aComponentInstance) { Stop(__func__); }
OSErr CloseComponentResFile(ResFileRefNum refnum) { Stop(__func__); }
void CloseResFile(ResFileRefNum refNum) { Stop(__func__); }
Boolean CollectionTagExists(Collection c, CollectionTag tag) { Stop(__func__); }
Boolean CompareAndSwap(UInt32 oldValue, UInt32 newValue, UInt32 *address) { Stop(__func__); }
OSStatus ConvertFromPStringToUnicode(TextToUnicodeInfo iTextToUnicodeInfo, ConstStr255Param iPascalStr, ByteCount iOutputBufLen, ByteCount *oUnicodeLen, UniChar oUnicodeStr[]) { Stop(__func__); }
OSStatus ConvertFromTextToUnicode(TextToUnicodeInfo iTextToUnicodeInfo, ByteCount iSourceLen, ConstLogicalAddress iSourceStr, OptionBits iControlFlags, ItemCount iOffsetCount, const ByteOffset iOffsetArray[], ItemCount *oOffsetCount, ByteOffset oOffsetArray[], ByteCount iOutputBufLen, ByteCount *oSourceRead, ByteCount *oUnicodeLen, UniChar oUnicodeStr[]) { Stop(__func__); }
OSStatus ConvertFromUnicodeToPString(UnicodeToTextInfo iUnicodeToTextInfo, ByteCount iUnicodeLen, const UniChar iUnicodeStr[], Str255 oPascalStr) { Stop(__func__); }
OSStatus ConvertFromUnicodeToScriptCodeRun(UnicodeToTextRunInfo iUnicodeToTextInfo, ByteCount iUnicodeLen, const UniChar iUnicodeStr[], OptionBits iControlFlags, ItemCount iOffsetCount, const ByteOffset iOffsetArray[], ItemCount *oOffsetCount, ByteOffset oOffsetArray[], ByteCount iOutputBufLen, ByteCount *oInputRead, ByteCount *oOutputLen, LogicalAddress oOutputStr, ItemCount iScriptRunBufLen, ItemCount *oScriptRunOutLen, ScriptCodeRun oScriptCodeRuns[]) { Stop(__func__); }
OSStatus ConvertFromUnicodeToText(UnicodeToTextInfo iUnicodeToTextInfo, ByteCount iUnicodeLen, const UniChar iUnicodeStr[], OptionBits iControlFlags, ItemCount iOffsetCount, const ByteOffset iOffsetArray[], ItemCount *oOffsetCount, ByteOffset oOffsetArray[], ByteCount iOutputBufLen, ByteCount *oInputRead, ByteCount *oOutputLen, LogicalAddress oOutputStr) { Stop(__func__); }
OSStatus ConvertFromUnicodeToTextRun(UnicodeToTextRunInfo iUnicodeToTextInfo, ByteCount iUnicodeLen, const UniChar iUnicodeStr[], OptionBits iControlFlags, ItemCount iOffsetCount, const ByteOffset iOffsetArray[], ItemCount *oOffsetCount, ByteOffset oOffsetArray[], ByteCount iOutputBufLen, ByteCount *oInputRead, ByteCount *oOutputLen, LogicalAddress oOutputStr, ItemCount iEncodingRunBufLen, ItemCount *oEncodingRunOutLen, TextEncodingRun oEncodingRuns[]) { Stop(__func__); }
Collection CopyCollection(Collection srcCollection, Collection dstCollection) { Stop(__func__); }
OSStatus CoreEndianFlipData(OSType dataDomain, OSType dataType, SInt16 id, void *data, ByteCount dataLen, Boolean currentlyNative) { Stop(__func__); }
OSStatus CoreEndianGetFlipper(OSType dataDomain, OSType dataType, CoreEndianFlipProc *proc, void **refcon) { Stop(__func__); }
OSStatus CoreEndianInstallFlipper(OSType dataDomain, OSType dataType, CoreEndianFlipProc proc, void *refcon) { Stop(__func__); }
ResourceCount Count1Resources(ResType theType) { Stop(__func__); }
ResourceCount Count1Types(void) { Stop(__func__); }
SInt32 CountCollectionItems(Collection c) { Stop(__func__); }
SInt32 CountCollectionOwners(Collection c) { Stop(__func__); }
SInt32 CountCollectionTags(Collection c) { Stop(__func__); }
long CountComponentInstances(Component aComponent) { Stop(__func__); }
long CountComponents(ComponentDescription *looking) { Stop(__func__); }
ResourceCount CountResources(ResType theType) { Stop(__func__); }
SInt32 CountTaggedCollectionItems(Collection c, CollectionTag tag) { Stop(__func__); }
ResourceCount CountTypes(void) { Stop(__func__); }
OSStatus CountUnicodeMappings(OptionBits iFilter, ConstUnicodeMappingPtr iFindMapping, ItemCount *oActualCount) { Stop(__func__); }
TextEncoding CreateTextEncoding(TextEncodingBase encodingBase, TextEncodingVariant encodingVariant, TextEncodingFormat encodingFormat) { Stop(__func__); }
OSStatus CreateTextToUnicodeInfo(ConstUnicodeMappingPtr iUnicodeMapping, TextToUnicodeInfo *oTextToUnicodeInfo) { Stop(__func__); }
OSStatus CreateTextToUnicodeInfoByEncoding(TextEncoding iEncoding, TextToUnicodeInfo *oTextToUnicodeInfo) { Stop(__func__); }
OSErr CreateThreadPool(ThreadStyle threadStyle, SInt16 numToCreate, Size stackSize) { Stop(__func__); }
OSStatus CreateUnicodeToTextInfo(ConstUnicodeMappingPtr iUnicodeMapping, UnicodeToTextInfo *oUnicodeToTextInfo) { Stop(__func__); }
OSStatus CreateUnicodeToTextInfoByEncoding(TextEncoding iEncoding, UnicodeToTextInfo *oUnicodeToTextInfo) { Stop(__func__); }
OSStatus CreateUnicodeToTextRunInfo(ItemCount iNumberOfMappings, const UnicodeMapping iUnicodeMappings[], UnicodeToTextRunInfo *oUnicodeToTextInfo) { Stop(__func__); }
OSStatus CreateUnicodeToTextRunInfoByEncoding(ItemCount iNumberOfEncodings, const TextEncoding iEncodings[], UnicodeToTextRunInfo *oUnicodeToTextInfo) { Stop(__func__); }
OSStatus CreateUnicodeToTextRunInfoByScriptCode(ItemCount iNumberOfScriptCodes, const ScriptCode iScripts[], UnicodeToTextRunInfo *oUnicodeToTextInfo) { Stop(__func__); }
ResFileRefNum CurResFile(void) { Stop(__func__); }
void DebugAssert(OSType componentSignature, UInt32 options, const char *assertionString, const char *exceptionLabelString, const char *errorString, const char *fileName, long lineNumber, void *value) { Stop(__func__); }
SInt32 DecrementAtomic(SInt32 *address) { Stop(__func__); }
SInt16 DecrementAtomic16(SInt16 *address) { Stop(__func__); }
SInt8 DecrementAtomic8(SInt8 *address) { Stop(__func__); }
void Delay(unsigned long numTicks, unsigned long *finalTicks) { Stop(__func__); }
ComponentResult DelegateComponentCall(ComponentParameters *originalParams, ComponentInstance ci) { Stop(__func__); }
OSErr DeleteGestaltValue(OSType selector) { Stop(__func__); }
OSErr Dequeue(QElemPtr qElement, QHdrPtr qHeader) { Stop(__func__); }
void DetachResource(Handle theResource) { Stop(__func__); }
OSErr DetachResourceFile(ResFileRefNum refNum) { Stop(__func__); }
OSErr DetermineIfPathIsEnclosedByFolder(FSVolumeRefNum domainOrVRefNum, OSType folderType, const UInt8 *utf8Path, Boolean pathIsRealPath, Boolean *outResult) { Stop(__func__); }
void DisposeCollection(Collection c) { Stop(__func__); }
void DisposeCollectionExceptionUPP(CollectionExceptionUPP userUPP) { Stop(__func__); }
void DisposeCollectionFlattenUPP(CollectionFlattenUPP userUPP) { Stop(__func__); }
void DisposeComponentFunctionUPP(ComponentFunctionUPP userUPP) { Stop(__func__); }
void DisposeComponentMPWorkFunctionUPP(ComponentMPWorkFunctionUPP userUPP) { Stop(__func__); }
void DisposeComponentRoutineUPP(ComponentRoutineUPP userUPP) { Stop(__func__); }
void DisposeDebugAssertOutputHandlerUPP(DebugAssertOutputHandlerUPP userUPP) { Stop(__func__); }
OSStatus DisposeDebugComponent(OSType componentSignature) { Stop(__func__); }
void DisposeDebugComponentCallbackUPP(DebugComponentCallbackUPP userUPP) { Stop(__func__); }
void DisposeDebuggerDisposeThreadUPP(DebuggerDisposeThreadUPP userUPP) { Stop(__func__); }
void DisposeDebuggerNewThreadUPP(DebuggerNewThreadUPP userUPP) { Stop(__func__); }
void DisposeDebuggerThreadSchedulerUPP(DebuggerThreadSchedulerUPP userUPP) { Stop(__func__); }
void DisposeDeferredTaskUPP(DeferredTaskUPP userUPP) { Stop(__func__); }
void DisposeExceptionHandlerUPP(ExceptionHandlerUPP userUPP) { Stop(__func__); }
void DisposeFNSubscriptionUPP(FNSubscriptionUPP userUPP) { Stop(__func__); }
void DisposeFSVolumeEjectUPP(FSVolumeEjectUPP userUPP) { Stop(__func__); }
void DisposeFSVolumeMountUPP(FSVolumeMountUPP userUPP) { Stop(__func__); }
void DisposeFSVolumeUnmountUPP(FSVolumeUnmountUPP userUPP) { Stop(__func__); }
void DisposeFolderManagerNotificationUPP(FolderManagerNotificationUPP userUPP) { Stop(__func__); }
void DisposeGetMissingComponentResourceUPP(GetMissingComponentResourceUPP userUPP) { Stop(__func__); }
void DisposeHandle(Handle h) { Stop(__func__); }
void DisposeIOCompletionUPP(IOCompletionUPP userUPP) { Stop(__func__); }
void DisposeIndexToUCStringUPP(IndexToUCStringUPP userUPP) { Stop(__func__); }
void DisposePtr(Ptr p) { Stop(__func__); }
void DisposeResErrUPP(ResErrUPP userUPP) { Stop(__func__); }
void DisposeSelectorFunctionUPP(SelectorFunctionUPP userUPP) { Stop(__func__); }
OSStatus DisposeTextToUnicodeInfo(TextToUnicodeInfo *ioTextToUnicodeInfo) { Stop(__func__); }
OSErr DisposeThread(ThreadID threadToDump, void *threadResult, Boolean recycleThread) { Stop(__func__); }
void DisposeThreadEntryUPP(ThreadEntryUPP userUPP) { Stop(__func__); }
void DisposeThreadSchedulerUPP(ThreadSchedulerUPP userUPP) { Stop(__func__); }
void DisposeThreadSwitchUPP(ThreadSwitchUPP userUPP) { Stop(__func__); }
void DisposeThreadTerminationUPP(ThreadTerminationUPP userUPP) { Stop(__func__); }
void DisposeTimerUPP(TimerUPP userUPP) { Stop(__func__); }
void DisposeUnicodeToTextFallbackUPP(UnicodeToTextFallbackUPP userUPP) { Stop(__func__); }
OSStatus DisposeUnicodeToTextInfo(UnicodeToTextInfo *ioUnicodeToTextInfo) { Stop(__func__); }
OSStatus DisposeUnicodeToTextRunInfo(UnicodeToTextRunInfo *ioUnicodeToTextRunInfo) { Stop(__func__); }
AbsoluteTime DurationToAbsolute(Duration duration) { Stop(__func__); }
Nanoseconds DurationToNanoseconds(Duration theDuration) { Stop(__func__); }
void EmptyCollection(Collection c) { Stop(__func__); }
void EmptyHandle(Handle h) { Stop(__func__); }
void Enqueue(QElemPtr qElement, QHdrPtr qHeader) { Stop(__func__); }
OSStatus FNGetDirectoryForSubscription(FNSubscriptionRef subscription, FSRef *ref) { Stop(__func__); }
OSStatus FNNotify(const FSRef *ref, FNMessage message, OptionBits flags) { Stop(__func__); }
OSStatus FNNotifyAll(FNMessage message, OptionBits flags) { Stop(__func__); }
OSStatus FNNotifyByPath(const UInt8 *path, FNMessage message, OptionBits flags) { Stop(__func__); }
OSStatus FNSubscribe(const FSRef *directoryRef, FNSubscriptionUPP callback, void *refcon, OptionBits flags, FNSubscriptionRef *subscription) { Stop(__func__); }
OSStatus FNSubscribeByPath(const UInt8 *directoryPath, FNSubscriptionUPP callback, void *refcon, OptionBits flags, FNSubscriptionRef *subscription) { Stop(__func__); }
OSStatus FNUnsubscribe(FNSubscriptionRef subscription) { Stop(__func__); }
OSErr FSAllocateFork(FSIORefNum forkRefNum, FSAllocationFlags flags, UInt16 positionMode, SInt64 positionOffset, UInt64 requestCount, UInt64 *actualCount) { Stop(__func__); }
OSStatus FSCancelVolumeOperation(FSVolumeOperation volumeOp) { Stop(__func__); }
OSErr FSCatalogSearch(FSIterator iterator, const FSSearchParams *searchCriteria, ItemCount maximumObjects, ItemCount *actualObjects, Boolean *containerChanged, FSCatalogInfoBitmap whichInfo, FSCatalogInfo *catalogInfos, FSRef *refs, FSSpecPtr specs, HFSUniStr255 *names) { Stop(__func__); }
OSErr FSCloseFork(FSIORefNum forkRefNum) { Stop(__func__); }
OSErr FSCloseIterator(FSIterator iterator) { Stop(__func__); }
OSErr FSCompareFSRefs(const FSRef *ref1, const FSRef *ref2) { Stop(__func__); }
OSStatus FSCopyAliasInfo(AliasHandle inAlias, HFSUniStr255 *targetName, HFSUniStr255 *volumeName, CFStringRef *pathString, FSAliasInfoBitmap *whichInfo, FSAliasInfo *info) { Stop(__func__); }
OSStatus FSCopyDADiskForVolume(FSVolumeRefNum vRefNum, DADiskRef *disk) { Stop(__func__); }
OSStatus FSCopyDiskIDForVolume(FSVolumeRefNum vRefNum, CFStringRef *diskID) { Stop(__func__); }
OSStatus FSCopyObjectAsync(FSFileOperationRef fileOp, const FSRef *source, const FSRef *destDir, CFStringRef destName, OptionBits flags, FSFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) { Stop(__func__); }
OSStatus FSCopyObjectSync(const FSRef *source, const FSRef *destDir, CFStringRef destName, FSRef *target, OptionBits options) { Stop(__func__); }
OSStatus FSCopyURLForVolume(FSVolumeRefNum vRefNum, CFURLRef *url) { Stop(__func__); }
OSErr FSCreateDirectoryUnicode(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, FSRef *newRef, FSSpecPtr newSpec, UInt32 *newDirID) { Stop(__func__); }
OSStatus FSCreateFileAndOpenForkUnicode(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, UniCharCount forkNameLength, const UniChar *forkName, SInt8 permissions, FSIORefNum *forkRefNum, FSRef *newRef) { Stop(__func__); }
OSErr FSCreateFileUnicode(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, FSRef *newRef, FSSpecPtr newSpec) { Stop(__func__); }
OSErr FSCreateFork(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName) { Stop(__func__); }
void FSCreateResFile(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, FSRef *newRef, FSSpecPtr newSpec) { Stop(__func__); }
OSErr FSCreateResourceFile(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo, UniCharCount forkNameLength, const UniChar *forkName, FSRef *newRef, FSSpecPtr newSpec) { Stop(__func__); }
OSErr FSCreateResourceFork(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName, UInt32 flags) { Stop(__func__); }
CFStringRef FSCreateStringFromHFSUniStr(CFAllocatorRef alloc, const HFSUniStr255 *uniStr) { Stop(__func__); }
OSStatus FSCreateVolumeOperation(FSVolumeOperation *volumeOp) { Stop(__func__); }
OSErr FSDeleteFork(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName) { Stop(__func__); }
OSErr FSDeleteObject(const FSRef *ref) { Stop(__func__); }
OSErr FSDetermineIfRefIsEnclosedByFolder(FSVolumeRefNum domainOrVRefNum, OSType folderType, const FSRef *inRef, Boolean *outResult) { Stop(__func__); }
OSStatus FSDisposeVolumeOperation(FSVolumeOperation volumeOp) { Stop(__func__); }
OSStatus FSEjectVolumeAsync(FSVolumeRefNum vRefNum, OptionBits flags, FSVolumeOperation volumeOp, void *clientData, FSVolumeEjectUPP callback, CFRunLoopRef runloop, CFStringRef runloopMode) { Stop(__func__); }
OSStatus FSEjectVolumeSync(FSVolumeRefNum vRefNum, OptionBits flags, pid_t *dissenter) { Stop(__func__); }
OSErr FSExchangeObjects(const FSRef *ref, const FSRef *destRef) { Stop(__func__); }
OSStatus FSFileOperationCancel(FSFileOperationRef fileOp) { Stop(__func__); }
OSStatus FSFileOperationCopyStatus(FSFileOperationRef fileOp, FSRef *currentItem, FSFileOperationStage *stage, OSStatus *error, CFDictionaryRef *statusDictionary, void **info) { Stop(__func__); }
FSFileOperationRef FSFileOperationCreate(CFAllocatorRef alloc) { Stop(__func__); }
CFTypeID FSFileOperationGetTypeID(void) { Stop(__func__); }
OSStatus FSFileOperationScheduleWithRunLoop(FSFileOperationRef fileOp, CFRunLoopRef runLoop, CFStringRef runLoopMode) { Stop(__func__); }
OSStatus FSFileOperationUnscheduleFromRunLoop(FSFileOperationRef fileOp, CFRunLoopRef runLoop, CFStringRef runLoopMode) { Stop(__func__); }
OSStatus FSFileSecurityCopyAccessControlList(FSFileSecurityRef fileSec, acl_t *accessControlList) { Stop(__func__); }
FSFileSecurityRef FSFileSecurityCreate(CFAllocatorRef alloc) { Stop(__func__); }
FSFileSecurityRef FSFileSecurityCreateWithFSPermissionInfo(CFAllocatorRef alloc, const FSPermissionInfo *permissions) { Stop(__func__); }
OSStatus FSFileSecurityGetGroup(FSFileSecurityRef fileSec, UInt32 *group) { Stop(__func__); }
OSStatus FSFileSecurityGetGroupUUID(FSFileSecurityRef fileSec, CFUUIDBytes *group) { Stop(__func__); }
OSStatus FSFileSecurityGetMode(FSFileSecurityRef fileSec, UInt16 *mode) { Stop(__func__); }
OSStatus FSFileSecurityGetOwner(FSFileSecurityRef fileSec, UInt32 *owner) { Stop(__func__); }
OSStatus FSFileSecurityGetOwnerUUID(FSFileSecurityRef fileSec, CFUUIDBytes *owner) { Stop(__func__); }
CFTypeID FSFileSecurityGetTypeID(void) { Stop(__func__); }
FSFileSecurityRef FSFileSecurityRefCreateCopy(CFAllocatorRef alloc, FSFileSecurityRef fileSec) { Stop(__func__); }
OSStatus FSFileSecuritySetAccessControlList(FSFileSecurityRef fileSec, acl_t accessControlList) { Stop(__func__); }
OSStatus FSFileSecuritySetGroup(FSFileSecurityRef fileSec, UInt32 group) { Stop(__func__); }
OSStatus FSFileSecuritySetGroupUUID(FSFileSecurityRef fileSec, const CFUUIDBytes *group) { Stop(__func__); }
OSStatus FSFileSecuritySetMode(FSFileSecurityRef fileSec, UInt16 mode) { Stop(__func__); }
OSStatus FSFileSecuritySetOwner(FSFileSecurityRef fileSec, UInt32 owner) { Stop(__func__); }
OSStatus FSFileSecuritySetOwnerUUID(FSFileSecurityRef fileSec, const CFUUIDBytes *owner) { Stop(__func__); }
OSErr FSFindFolder(FSVolumeRefNum vRefNum, OSType folderType, Boolean createFolder, FSRef *foundRef) { Stop(__func__); }
OSErr FSFlushFork(FSIORefNum forkRefNum) { Stop(__func__); }
OSStatus FSFlushVolume(FSVolumeRefNum vRefNum) { Stop(__func__); }
OSErr FSFollowFinderAlias(FSRef *fromFile, AliasHandle alias, Boolean logon, FSRef *target, Boolean *wasChanged) { Stop(__func__); }
OSStatus FSGetAsyncEjectStatus(FSVolumeOperation volumeOp, FSEjectStatus *status, OSStatus *volumeOpStatus, FSVolumeRefNum *volumeRefNum, pid_t *dissenter, void **clientData) { Stop(__func__); }
OSStatus FSGetAsyncMountStatus(FSVolumeOperation volumeOp, FSMountStatus *status, OSStatus *volumeOpStatus, FSVolumeRefNum *mountedVolumeRefNum, void **clientData) { Stop(__func__); }
OSStatus FSGetAsyncUnmountStatus(FSVolumeOperation volumeOp, FSUnmountStatus *status, OSStatus *volumeOpStatus, FSVolumeRefNum *volumeRefNum, pid_t *dissenter, void **clientData) { Stop(__func__); }
OSErr FSGetCatalogInfo(const FSRef *ref, FSCatalogInfoBitmap whichInfo, FSCatalogInfo *catalogInfo, HFSUniStr255 *outName, FSSpecPtr fsSpec, FSRef *parentRef) { Stop(__func__); }
OSErr FSGetCatalogInfoBulk(FSIterator iterator, ItemCount maximumObjects, ItemCount *actualObjects, Boolean *containerChanged, FSCatalogInfoBitmap whichInfo, FSCatalogInfo *catalogInfos, FSRef *refs, FSSpecPtr specs, HFSUniStr255 *names) { Stop(__func__); }
OSErr FSGetDataForkName(HFSUniStr255 *dataForkName) { Stop(__func__); }
OSErr FSGetForkCBInfo(FSIORefNum desiredRefNum, FSVolumeRefNum volume, short *iterator, FSIORefNum *actualRefNum, FSForkInfo *forkInfo, FSRef *ref, HFSUniStr255 *outForkName) { Stop(__func__); }
OSErr FSGetForkPosition(FSIORefNum forkRefNum, SInt64 *position) { Stop(__func__); }
OSErr FSGetForkSize(FSIORefNum forkRefNum, SInt64 *forkSize) { Stop(__func__); }
OSStatus FSGetHFSUniStrFromString(CFStringRef theString, HFSUniStr255 *uniStr) { Stop(__func__); }
OSErr FSGetResourceForkName(HFSUniStr255 *resourceForkName) { Stop(__func__); }
OSStatus FSGetTemporaryDirectoryForReplaceObject(const FSRef *originalObject, FSRef *temporaryDirectory, OptionBits flags) { Stop(__func__); }
OSStatus FSGetVolumeForDADisk(DADiskRef disk, FSVolumeRefNum *vRefNum) { Stop(__func__); }
OSStatus FSGetVolumeForDiskID(CFStringRef diskID, FSVolumeRefNum *vRefNum) { Stop(__func__); }
OSErr FSGetVolumeInfo(FSVolumeRefNum volume, ItemCount volumeIndex, FSVolumeRefNum *actualVolume, FSVolumeInfoBitmap whichInfo, FSVolumeInfo *info, HFSUniStr255 *volumeName, FSRef *rootDirectory) { Stop(__func__); }
OSStatus FSGetVolumeMountInfo(FSVolumeRefNum volume, BytePtr buffer, ByteCount bufferSize, ByteCount *actualSize) { Stop(__func__); }
OSStatus FSGetVolumeMountInfoSize(FSVolumeRefNum volume, ByteCount *size) { Stop(__func__); }
OSStatus FSGetVolumeParms(FSVolumeRefNum volume, GetVolParmsInfoBuffer *buffer, ByteCount bufferSize) { Stop(__func__); }
OSErr FSIsAliasFile(const FSRef *fileRef, Boolean *aliasFileFlag, Boolean *folderFlag) { Stop(__func__); }
Boolean FSIsFSRefValid(const FSRef *ref) { Stop(__func__); }
OSErr FSIterateForks(const FSRef *ref, CatPositionRec *forkIterator, HFSUniStr255 *forkName, SInt64 *forkSize, UInt64 *forkPhysicalSize) { Stop(__func__); }
OSStatus FSLockRange(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset, UInt64 requestCount, UInt64 *rangeStart) { Stop(__func__); }
OSErr FSMakeFSRefUnicode(const FSRef *parentRef, UniCharCount nameLength, const UniChar *name, TextEncoding textEncodingHint, FSRef *newRef) { Stop(__func__); }
OSStatus FSMatchAliasBulk(const FSRef *fromFile, unsigned long rulesMask, AliasHandle inAlias, short *aliasCount, FSRef *aliasList, Boolean *needsUpdate, FSAliasFilterProcPtr aliasFilter, void *yourDataPtr) { Stop(__func__); }
OSStatus FSMountLocalVolumeAsync(CFStringRef diskID, CFURLRef mountDir, FSVolumeOperation volumeOp, void *clientData, OptionBits flags, FSVolumeMountUPP callback, CFRunLoopRef runloop, CFStringRef runloopMode) { Stop(__func__); }
OSStatus FSMountLocalVolumeSync(CFStringRef diskID, CFURLRef mountDir, FSVolumeRefNum *mountedVolumeRefNum, OptionBits flags) { Stop(__func__); }
OSStatus FSMountServerVolumeAsync(CFURLRef url, CFURLRef mountDir, CFStringRef user, CFStringRef password, FSVolumeOperation volumeOp, void *clientData, OptionBits flags, FSVolumeMountUPP callback, CFRunLoopRef runloop, CFStringRef runloopMode) { Stop(__func__); }
OSStatus FSMountServerVolumeSync(CFURLRef url, CFURLRef mountDir, CFStringRef user, CFStringRef password, FSVolumeRefNum *mountedVolumeRefNum, OptionBits flags) { Stop(__func__); }
OSErr FSMoveObject(const FSRef *ref, const FSRef *destDirectory, FSRef *newRef) { Stop(__func__); }
OSStatus FSMoveObjectAsync(FSFileOperationRef fileOp, const FSRef *source, const FSRef *destDir, CFStringRef destName, OptionBits flags, FSFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) { Stop(__func__); }
OSStatus FSMoveObjectSync(const FSRef *source, const FSRef *destDir, CFStringRef destName, FSRef *target, OptionBits options) { Stop(__func__); }
OSStatus FSMoveObjectToTrashAsync(FSFileOperationRef fileOp, const FSRef *source, OptionBits flags, FSFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) { Stop(__func__); }
OSStatus FSMoveObjectToTrashSync(const FSRef *source, FSRef *target, OptionBits options) { Stop(__func__); }
OSErr FSNewAlias(const FSRef *fromFile, const FSRef *target, AliasHandle *inAlias) { Stop(__func__); }
OSStatus FSNewAliasFromPath(const char *fromFilePath, const char *targetPath, OptionBits flags, AliasHandle *inAlias, Boolean *isDirectory) { Stop(__func__); }
OSErr FSNewAliasMinimal(const FSRef *target, AliasHandle *inAlias) { Stop(__func__); }
OSErr FSNewAliasMinimalUnicode(const FSRef *targetParentRef, UniCharCount targetNameLength, const UniChar *targetName, AliasHandle *inAlias, Boolean *isDirectory) { Stop(__func__); }
OSErr FSNewAliasUnicode(const FSRef *fromFile, const FSRef *targetParentRef, UniCharCount targetNameLength, const UniChar *targetName, AliasHandle *inAlias, Boolean *isDirectory) { Stop(__func__); }
OSErr FSOpenFork(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName, SInt8 permissions, FSIORefNum *forkRefNum) { Stop(__func__); }
OSErr FSOpenIterator(const FSRef *container, FSIteratorFlags iteratorFlags, FSIterator *iterator) { Stop(__func__); }
OSErr FSOpenOrphanResFile(const FSRef *ref, SignedByte permission, ResFileRefNum *refNum) { Stop(__func__); }
ResFileRefNum FSOpenResFile(const FSRef *ref, SInt8 permission) { Stop(__func__); }
OSErr FSOpenResourceFile(const FSRef *ref, UniCharCount forkNameLength, const UniChar *forkName, SInt8 permissions, ResFileRefNum *refNum) { Stop(__func__); }
OSStatus FSPathCopyObjectAsync(FSFileOperationRef fileOp, const char *sourcePath, const char *destDirPath, CFStringRef destName, OptionBits flags, FSPathFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) { Stop(__func__); }
OSStatus FSPathCopyObjectSync(const char *sourcePath, const char *destDirPath, CFStringRef destName, char **targetPath, OptionBits options) { Stop(__func__); }
OSStatus FSPathFileOperationCopyStatus(FSFileOperationRef fileOp, char **currentItem, FSFileOperationStage *stage, OSStatus *error, CFDictionaryRef *statusDictionary, void **info) { Stop(__func__); }
OSStatus FSPathGetTemporaryDirectoryForReplaceObject(const char *originalObjectPath, char *temporaryDirectoryPath, UInt32 maxPathSize, OptionBits flags) { Stop(__func__); }
OSStatus FSPathMakeRef(const UInt8 *path, FSRef *ref, Boolean *isDirectory) { Stop(__func__); }
OSStatus FSPathMakeRefWithOptions(const UInt8 *path, OptionBits options, FSRef *ref, Boolean *isDirectory) { Stop(__func__); }
OSStatus FSPathMoveObjectAsync(FSFileOperationRef fileOp, const char *sourcePath, const char *destDirPath, CFStringRef destName, OptionBits flags, FSPathFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) { Stop(__func__); }
OSStatus FSPathMoveObjectSync(const char *sourcePath, const char *destDirPath, CFStringRef destName, char **targetPath, OptionBits options) { Stop(__func__); }
OSStatus FSPathMoveObjectToTrashAsync(FSFileOperationRef fileOp, const char *sourcePath, OptionBits flags, FSPathFileOperationStatusProcPtr callback, CFTimeInterval statusChangeInterval, FSFileOperationClientContext *clientContext) { Stop(__func__); }
OSStatus FSPathMoveObjectToTrashSync(const char *sourcePath, char **targetPath, OptionBits options) { Stop(__func__); }
OSStatus FSPathReplaceObject(const char *originalObjectPath, const char *replacementObjectPath, CFStringRef newName, CFStringRef temporaryName, const char *temporaryDirectoryPath, OptionBits flags) { Stop(__func__); }
OSErr FSReadFork(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset, ByteCount requestCount, void *buffer, ByteCount *actualCount) { Stop(__func__); }
OSStatus FSRefMakePath(const FSRef *ref, UInt8 *path, UInt32 pathBufferSize) { Stop(__func__); }
OSErr FSRenameUnicode(const FSRef *ref, UniCharCount nameLength, const UniChar *name, TextEncoding textEncodingHint, FSRef *newRef) { Stop(__func__); }
OSStatus FSReplaceObject(const FSRef *originalObject, const FSRef *replacementObject, CFStringRef newName, CFStringRef temporaryName, const FSRef *temporaryDirectory, OptionBits flags, FSRef *resultObject) { Stop(__func__); }
OSErr FSResolveAlias(const FSRef *fromFile, AliasHandle alias, FSRef *target, Boolean *wasChanged) { Stop(__func__); }
OSErr FSResolveAliasFile(FSRef *theRef, Boolean resolveAliasChains, Boolean *targetIsFolder, Boolean *wasAliased) { Stop(__func__); }
OSErr FSResolveAliasFileWithMountFlags(FSRef *theRef, Boolean resolveAliasChains, Boolean *targetIsFolder, Boolean *wasAliased, unsigned long mountFlags) { Stop(__func__); }
OSErr FSResolveAliasWithMountFlags(const FSRef *fromFile, AliasHandle inAlias, FSRef *target, Boolean *wasChanged, unsigned long mountFlags) { Stop(__func__); }
OSStatus FSResolveNodeID(FSVolumeRefNum volume, UInt32 nodeID, FSRefPtr newRef) { Stop(__func__); }
Boolean FSResourceFileAlreadyOpen(const FSRef *resourceFileRef, Boolean *inChain, ResFileRefNum *refNum) { Stop(__func__); }
OSErr FSSetCatalogInfo(const FSRef *ref, FSCatalogInfoBitmap whichInfo, const FSCatalogInfo *catalogInfo) { Stop(__func__); }
OSErr FSSetForkPosition(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset) { Stop(__func__); }
OSErr FSSetForkSize(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset) { Stop(__func__); }
OSErr FSSetVolumeInfo(FSVolumeRefNum volume, FSVolumeInfoBitmap whichInfo, const FSVolumeInfo *info) { Stop(__func__); }
OSErr FSUnlinkObject(const FSRef *ref) { Stop(__func__); }
OSStatus FSUnlockRange(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset, UInt64 requestCount, UInt64 *rangeStart) { Stop(__func__); }
OSStatus FSUnmountVolumeAsync(FSVolumeRefNum vRefNum, OptionBits flags, FSVolumeOperation volumeOp, void *clientData, FSVolumeUnmountUPP callback, CFRunLoopRef runloop, CFStringRef runloopMode) { Stop(__func__); }
OSStatus FSUnmountVolumeSync(FSVolumeRefNum vRefNum, OptionBits flags, pid_t *dissenter) { Stop(__func__); }
OSErr FSUpdateAlias(const FSRef *fromFile, const FSRef *target, AliasHandle alias, Boolean *wasChanged) { Stop(__func__); }
OSStatus FSVolumeMount(BytePtr buffer, FSVolumeRefNum *mountedVolume) { Stop(__func__); }
OSErr FSWriteFork(FSIORefNum forkRefNum, UInt16 positionMode, SInt64 positionOffset, ByteCount requestCount, const void *buffer, ByteCount *actualCount) { Stop(__func__); }
OSErr FindFolder(FSVolumeRefNum vRefNum, OSType folderType, Boolean createFolder, FSVolumeRefNum *foundVRefNum, SInt32 *foundDirID) { Stop(__func__); }
Component FindNextComponent(Component aComponent, ComponentDescription *looking) { Stop(__func__); }
Fract Fix2Frac(Fixed x) { Stop(__func__); }
SInt32 Fix2Long(Fixed x) { Stop(__func__); }
double Fix2X(Fixed x) { Stop(__func__); }
Fixed FixATan2(SInt32 x, SInt32 y) { Stop(__func__); }
Fixed FixDiv(Fixed x, Fixed y) { Stop(__func__); }
Fixed FixMul(Fixed a, Fixed b) { Stop(__func__); }
Fixed FixRatio(short numer, short denom) { Stop(__func__); }
short FixRound(Fixed x) { Stop(__func__); }
OSErr FlattenCollection(Collection c, CollectionFlattenUPP flattenProc, void *refCon) { Stop(__func__); }
OSErr FlattenCollectionToHdl(Collection aCollection, Handle flattened) { Stop(__func__); }
OSErr FlattenPartialCollection(Collection c, CollectionFlattenUPP flattenProc, void *refCon, SInt32 whichAttributes, SInt32 matchingAttributes) { Stop(__func__); }
Fixed Frac2Fix(Fract x) { Stop(__func__); }
double Frac2X(Fract x) { Stop(__func__); }
Fract FracCos(Fixed x) { Stop(__func__); }
Fract FracDiv(Fract x, Fract y) { Stop(__func__); }
Fract FracMul(Fract x, Fract y) { Stop(__func__); }
Fract FracSin(Fixed x) { Stop(__func__); }
Fract FracSqrt(Fract x) { Stop(__func__); }
OSErr Gestalt(OSType selector, SInt32 *response) { Stop(__func__); }
Handle Get1IndResource(ResType theType, ResourceIndex itemIndex) { Stop(__func__); }
void Get1IndType(ResType *theType, ResourceIndex itemIndex) { Stop(__func__); }
Handle Get1NamedResource(ResType theType, ConstStr255Param name) { Stop(__func__); }
Handle Get1Resource(ResType theType, ResID theID) { Stop(__func__); }
Size GetAliasSize(AliasHandle alias) { Stop(__func__); }
Size GetAliasSizeFromPtr(const AliasRecord *alias) { Stop(__func__); }
OSType GetAliasUserType(AliasHandle alias) { Stop(__func__); }
OSType GetAliasUserTypeFromPtr(const AliasRecord *alias) { Stop(__func__); }
SInt32 GetCollectionDefaultAttributes(Collection c) { Stop(__func__); }
CollectionExceptionUPP GetCollectionExceptionProc(Collection c) { Stop(__func__); }
OSErr GetCollectionItem(Collection c, CollectionTag tag, SInt32 id, SInt32 *itemSize, void *itemData) { Stop(__func__); }
OSErr GetCollectionItemHdl(Collection aCollection, CollectionTag tag, SInt32 id, Handle itemData) { Stop(__func__); }
OSErr GetCollectionItemInfo(Collection c, CollectionTag tag, SInt32 id, SInt32 *itemIndex, SInt32 *itemSize, SInt32 *attributes) { Stop(__func__); }
ItemCount GetCollectionRetainCount(Collection c) { Stop(__func__); }
OSErr GetComponentIndString(Component aComponent, Str255 theString, SInt16 strListID, SInt16 index) { Stop(__func__); }
OSErr GetComponentInfo(Component aComponent, ComponentDescription *cd, Handle componentName, Handle componentInfo, Handle componentIcon) { Stop(__func__); }
OSErr GetComponentInstanceError(ComponentInstance aComponentInstance) { Stop(__func__); }
Handle GetComponentInstanceStorage(ComponentInstance aComponentInstance) { Stop(__func__); }
SInt32 GetComponentListModSeed(void) { Stop(__func__); }
OSErr GetComponentPublicIndString(Component aComponent, Str255 theString, SInt16 strListID, SInt16 index) { Stop(__func__); }
OSErr GetComponentPublicResource(Component aComponent, OSType resourceType, SInt16 resourceID, Handle *theResource) { Stop(__func__); }
OSErr GetComponentPublicResourceList(OSType resourceType, SInt16 resourceID, SInt32 flags, ComponentDescription *cd, GetMissingComponentResourceUPP missingProc, void *refCon, void *atomContainerPtr) { Stop(__func__); }
long GetComponentRefcon(Component aComponent) { Stop(__func__); }
OSErr GetComponentResource(Component aComponent, OSType resType, SInt16 resID, Handle *theResource) { Stop(__func__); }
SInt32 GetComponentTypeModSeed(OSType componentType) { Stop(__func__); }
OSErr GetCurrentThread(ThreadID *currentThreadID) { Stop(__func__); }
OSStatus GetDebugComponentInfo(UInt32 itemIndex, OSType *componentSignature, Str255 componentName) { Stop(__func__); }
OSStatus GetDebugOptionInfo(UInt32 itemIndex, OSType componentSignature, SInt32 *optionSelectorNum, Str255 optionName, Boolean *optionSetting) { Stop(__func__); }
OSErr GetDefaultThreadStackSize(ThreadStyle threadStyle, Size *stackSize) { Stop(__func__); }
OSStatus GetFolderNameUnicode(FSVolumeRefNum vRefNum, OSType foldType, FSVolumeRefNum *foundVRefNum, HFSUniStr255 *name) { Stop(__func__); }
OSErr GetFolderTypes(UInt32 requestedTypeCount, UInt32 *totalTypeCount, FolderType *theTypes) { Stop(__func__); }
Size GetHandleSize(Handle h) { Stop(__func__); }
Handle GetIndResource(ResType theType, ResourceIndex itemIndex) { Stop(__func__); }
void GetIndType(ResType *theType, ResourceIndex itemIndex) { Stop(__func__); }
OSErr GetIndexedCollectionItem(Collection c, SInt32 itemIndex, SInt32 *itemSize, void *itemData) { Stop(__func__); }
OSErr GetIndexedCollectionItemHdl(Collection aCollection, SInt32 itemIndex, Handle itemData) { Stop(__func__); }
OSErr GetIndexedCollectionItemInfo(Collection c, SInt32 itemIndex, CollectionTag *tag, SInt32 *id, SInt32 *itemSize, SInt32 *attributes) { Stop(__func__); }
OSErr GetIndexedCollectionTag(Collection c, SInt32 tagIndex, CollectionTag *tag) { Stop(__func__); }
const char *GetMacOSStatusCommentString(OSStatus err) { Stop(__func__); }
const char *GetMacOSStatusErrorString(OSStatus err) { Stop(__func__); }
long GetMaxResourceSize(Handle theResource) { Stop(__func__); }
Handle GetNamedResource(ResType theType, ConstStr255Param name) { Stop(__func__); }
Collection GetNewCollection(SInt16 collectionID) { Stop(__func__); }
Handle GetNextFOND(Handle fondHandle) { Stop(__func__); }
OSErr GetNextResourceFile(ResFileRefNum curRefNum, ResFileRefNum *nextRefNum) { Stop(__func__); }
Size GetPtrSize(Ptr p) { Stop(__func__); }
ResAttributes GetResAttrs(Handle theResource) { Stop(__func__); }
ResFileAttributes GetResFileAttrs(ResFileRefNum refNum) { Stop(__func__); }
void GetResInfo(Handle theResource, ResID *theID, ResType *theType, Str255 name) { Stop(__func__); }
Handle GetResource(ResType theType, ResID theID) { Stop(__func__); }
long GetResourceSizeOnDisk(Handle theResource) { Stop(__func__); }
OSStatus GetScriptInfoFromTextEncoding(TextEncoding iEncoding, ScriptCode *oTextScriptID, LangCode *oTextLanguageID) { Stop(__func__); }
long GetScriptManagerVariable(short selector) { Stop(__func__); }
OSErr GetTaggedCollectionItem(Collection c, CollectionTag tag, SInt32 whichItem, SInt32 *itemSize, void *itemData) { Stop(__func__); }
OSErr GetTaggedCollectionItemInfo(Collection c, CollectionTag tag, SInt32 whichItem, SInt32 *id, SInt32 *itemIndex, SInt32 *itemSize, SInt32 *attributes) { Stop(__func__); }
TextEncodingBase GetTextEncodingBase(TextEncoding encoding) { Stop(__func__); }
TextEncodingFormat GetTextEncodingFormat(TextEncoding encoding) { Stop(__func__); }
OSStatus GetTextEncodingFromScriptInfo(ScriptCode iTextScriptID, LangCode iTextLanguageID, RegionCode iTextRegionID, TextEncoding *oEncoding) { Stop(__func__); }
OSStatus GetTextEncodingName(TextEncoding iEncoding, TextEncodingNameSelector iNamePartSelector, RegionCode iPreferredRegion, TextEncoding iPreferredEncoding, ByteCount iOutputBufLen, ByteCount *oNameLength, RegionCode *oActualRegion, TextEncoding *oActualEncoding, TextPtr oEncodingName) { Stop(__func__); }
TextEncodingVariant GetTextEncodingVariant(TextEncoding encoding) { Stop(__func__); }
OSErr GetThreadCurrentTaskRef(ThreadTaskRef *threadTRef) { Stop(__func__); }
OSErr GetThreadState(ThreadID threadToGet, ThreadState *threadState) { Stop(__func__); }
OSErr GetThreadStateGivenTaskRef(ThreadTaskRef threadTRef, ThreadID threadToGet, ThreadState *threadState) { Stop(__func__); }
OSErr GetTopResourceFile(ResFileRefNum *refNum) { Stop(__func__); }
void HClrRBit(Handle h) { Stop(__func__); }
SInt8 HGetState(Handle h) { Stop(__func__); }
void HLock(Handle h) { Stop(__func__); }
void HLockHi(Handle h) { Stop(__func__); }
void HSetRBit(Handle h) { Stop(__func__); }
void HSetState(Handle h, SInt8 flags) { Stop(__func__); }
void HUnlock(Handle h) { Stop(__func__); }
OSErr HandAndHand(Handle hand1, Handle hand2) { Stop(__func__); }
OSErr HandToHand(Handle *theHndl) { Stop(__func__); }
ResFileRefNum HomeResFile(Handle theResource) { Stop(__func__); }
OSErr IdentifyFolder(FSVolumeRefNum vRefNum, SInt32 dirID, FolderType *foldType) { Stop(__func__); }
SInt32 IncrementAtomic(SInt32 *address) { Stop(__func__); }
SInt16 IncrementAtomic16(SInt16 *address) { Stop(__func__); }
SInt8 IncrementAtomic8(SInt8 *address) { Stop(__func__); }
void InsTime(QElemPtr tmTaskPtr) { Stop(__func__); }
void InsXTime(QElemPtr tmTaskPtr) { Stop(__func__); }
OSErr InsertResourceFile(ResFileRefNum refNum, RsrcChainLocation where) { Stop(__func__); }
void InstallDebugAssertOutputHandler(DebugAssertOutputHandlerUPP handler) { Stop(__func__); }
ExceptionHandlerTPP InstallExceptionHandler(ExceptionHandlerTPP theHandler) { Stop(__func__); }
OSErr InstallTimeTask(QElemPtr tmTaskPtr) { Stop(__func__); }
OSErr InstallXTimeTask(QElemPtr tmTaskPtr) { Stop(__func__); }
OSErr InvalidateFolderDescriptorCache(FSVolumeRefNum vRefNum, SInt32 dirID) { Stop(__func__); }
OSErr InvokeCollectionExceptionUPP(Collection c, OSErr status, CollectionExceptionUPP userUPP) { Stop(__func__); }
OSErr InvokeCollectionFlattenUPP(SInt32 size, void *data, void *refCon, CollectionFlattenUPP userUPP) { Stop(__func__); }
ComponentResult InvokeComponentMPWorkFunctionUPP(void *globalRefCon, ComponentMPWorkFunctionHeaderRecordPtr header, ComponentMPWorkFunctionUPP userUPP) { Stop(__func__); }
ComponentResult InvokeComponentRoutineUPP(ComponentParameters *cp, Handle componentStorage, ComponentRoutineUPP userUPP) { Stop(__func__); }
void InvokeDebugAssertOutputHandlerUPP(OSType componentSignature, UInt32 options, const char *assertionString, const char *exceptionLabelString, const char *errorString, const char *fileName, long lineNumber, void *value, ConstStr255Param outputMsg, DebugAssertOutputHandlerUPP userUPP) { Stop(__func__); }
void InvokeDebugComponentCallbackUPP(SInt32 optionSelectorNum, UInt32 command, Boolean *optionSetting, DebugComponentCallbackUPP userUPP) { Stop(__func__); }
void InvokeDebuggerDisposeThreadUPP(ThreadID threadDeleted, DebuggerDisposeThreadUPP userUPP) { Stop(__func__); }
void InvokeDebuggerNewThreadUPP(ThreadID threadCreated, DebuggerNewThreadUPP userUPP) { Stop(__func__); }
ThreadID InvokeDebuggerThreadSchedulerUPP(SchedulerInfoRecPtr schedulerInfo, DebuggerThreadSchedulerUPP userUPP) { Stop(__func__); }
void InvokeDeferredTaskUPP(long dtParam, DeferredTaskUPP userUPP) { Stop(__func__); }
OSStatus InvokeExceptionHandlerUPP(ExceptionInformation *theException, ExceptionHandlerUPP userUPP) { Stop(__func__); }
void InvokeFNSubscriptionUPP(FNMessage message, OptionBits flags, void *refcon, FNSubscriptionRef subscription, FNSubscriptionUPP userUPP) { Stop(__func__); }
void InvokeFSVolumeEjectUPP(FSVolumeOperation volumeOp, void *clientData, OSStatus err, FSVolumeRefNum volumeRefNum, pid_t dissenter, FSVolumeEjectUPP userUPP) { Stop(__func__); }
void InvokeFSVolumeMountUPP(FSVolumeOperation volumeOp, void *clientData, OSStatus err, FSVolumeRefNum mountedVolumeRefNum, FSVolumeMountUPP userUPP) { Stop(__func__); }
void InvokeFSVolumeUnmountUPP(FSVolumeOperation volumeOp, void *clientData, OSStatus err, FSVolumeRefNum volumeRefNum, pid_t dissenter, FSVolumeUnmountUPP userUPP) { Stop(__func__); }
OSStatus InvokeFolderManagerNotificationUPP(OSType message, void *arg, void *userRefCon, FolderManagerNotificationUPP userUPP) { Stop(__func__); }
OSErr InvokeGetMissingComponentResourceUPP(Component c, OSType resType, SInt16 resID, void *refCon, Handle *resource, GetMissingComponentResourceUPP userUPP) { Stop(__func__); }
void InvokeIOCompletionUPP(ParmBlkPtr paramBlock, IOCompletionUPP userUPP) { Stop(__func__); }
Boolean InvokeIndexToUCStringUPP(UInt32 index, void *listDataPtr, void *refcon, CFStringRef *outString, UCTypeSelectOptions *tsOptions, IndexToUCStringUPP userUPP) { Stop(__func__); }
void InvokeResErrUPP(OSErr thErr, ResErrUPP userUPP) { Stop(__func__); }
OSErr InvokeSelectorFunctionUPP(OSType selector, SInt32 *response, SelectorFunctionUPP userUPP) { Stop(__func__); }
voidPtr InvokeThreadEntryUPP(void *threadParam, ThreadEntryUPP userUPP) { Stop(__func__); }
ThreadID InvokeThreadSchedulerUPP(SchedulerInfoRecPtr schedulerInfo, ThreadSchedulerUPP userUPP) { Stop(__func__); }
void InvokeThreadSwitchUPP(ThreadID threadBeingSwitched, void *switchProcParam, ThreadSwitchUPP userUPP) { Stop(__func__); }
void InvokeThreadTerminationUPP(ThreadID threadTerminated, void *terminationProcParam, ThreadTerminationUPP userUPP) { Stop(__func__); }
void InvokeTimerUPP(TMTaskPtr tmTaskPtr, TimerUPP userUPP) { Stop(__func__); }
OSStatus InvokeUnicodeToTextFallbackUPP(UniChar *iSrcUniStr, ByteCount iSrcUniStrLen, ByteCount *oSrcConvLen, TextPtr oDestStr, ByteCount iDestStrLen, ByteCount *oDestConvLen, LogicalAddress iInfoPtr, ConstUnicodeMappingPtr iUnicodeMappingPtr, UnicodeToTextFallbackUPP userUPP) { Stop(__func__); }
Boolean IsHandleValid(Handle h) { Stop(__func__); }
Boolean IsHeapValid(void) { Stop(__func__); }
Boolean IsMetric(void) { Stop(__func__); }
Boolean IsPointerValid(Ptr p) { Stop(__func__); }
SInt16 LMGetApFontID(void) { Stop(__func__); }
SInt16 LMGetBootDrive(void) { Stop(__func__); }
Ptr LMGetIntlSpec(void) { Stop(__func__); }
SInt16 LMGetMemErr(void) { Stop(__func__); }
SInt16 LMGetResErr(void) { Stop(__func__); }
UInt8 LMGetResLoad(void) { Stop(__func__); }
SInt16 LMGetSysFontSize(void) { Stop(__func__); }
SInt16 LMGetSysMap(void) { Stop(__func__); }
UInt8 LMGetTmpResLoad(void) { Stop(__func__); }
void LMSetApFontID(SInt16 value) { Stop(__func__); }
void LMSetBootDrive(SInt16 value) { Stop(__func__); }
void LMSetIntlSpec(Ptr value) { Stop(__func__); }
void LMSetMemErr(SInt16 value) { Stop(__func__); }
void LMSetResErr(SInt16 value) { Stop(__func__); }
void LMSetResLoad(UInt8 value) { Stop(__func__); }
void LMSetSysFontFam(SInt16 value) { Stop(__func__); }
void LMSetSysFontSize(SInt16 value) { Stop(__func__); }
void LMSetSysMap(SInt16 value) { Stop(__func__); }
void LMSetTmpResLoad(UInt8 value) { Stop(__func__); }
void LoadResource(Handle theResource) { Stop(__func__); }
OSStatus LocaleCountNames(LocaleRef locale, LocaleOperationVariant opVariant, LocaleNameMask nameMask, ItemCount *nameCount) { Stop(__func__); }
OSStatus LocaleGetIndName(LocaleRef locale, LocaleOperationVariant opVariant, LocaleNameMask nameMask, ItemCount nameIndex, UniCharCount maxNameLen, UniCharCount *actualNameLen, UniChar displayName[], LocaleRef *displayLocale) { Stop(__func__); }
OSStatus LocaleGetName(LocaleRef locale, LocaleOperationVariant opVariant, LocaleNameMask nameMask, LocaleRef displayLocale, UniCharCount maxNameLen, UniCharCount *actualNameLen, UniChar displayName[]) { Stop(__func__); }
OSStatus LocaleOperationCountLocales(LocaleOperationClass opClass, ItemCount *localeCount) { Stop(__func__); }
OSStatus LocaleOperationCountNames(LocaleOperationClass opClass, ItemCount *nameCount) { Stop(__func__); }
OSStatus LocaleOperationGetIndName(LocaleOperationClass opClass, ItemCount nameIndex, UniCharCount maxNameLen, UniCharCount *actualNameLen, UniChar displayName[], LocaleRef *displayLocale) { Stop(__func__); }
OSStatus LocaleOperationGetLocales(LocaleOperationClass opClass, ItemCount maxLocaleCount, ItemCount *actualLocaleCount, LocaleAndVariant localeVariantList[]) { Stop(__func__); }
OSStatus LocaleOperationGetName(LocaleOperationClass opClass, LocaleRef displayLocale, UniCharCount maxNameLen, UniCharCount *actualNameLen, UniChar displayName[]) { Stop(__func__); }
OSStatus LocaleRefFromLangOrRegionCode(LangCode lang, RegionCode region, LocaleRef *locale) { Stop(__func__); }
OSStatus LocaleRefFromLocaleString(const char localeString[], LocaleRef *locale) { Stop(__func__); }
OSStatus LocaleRefGetPartString(LocaleRef locale, LocalePartMask partMask, ByteCount maxStringLen, char partString[]) { Stop(__func__); }
OSStatus LocaleStringToLangAndRegionCodes(const char localeString[], LangCode *lang, RegionCode *region) { Stop(__func__); }
Fixed Long2Fix(SInt32 x) { Stop(__func__); }
LogicalAddress MPAllocate(ByteCount size) { Stop(__func__); }
LogicalAddress MPAllocateAligned(ByteCount size, UInt8 alignment, OptionBits options) { Stop(__func__); }
OSStatus MPAllocateTaskStorageIndex(TaskStorageIndex *taskIndex) { Stop(__func__); }
OSStatus MPArmTimer(MPTimerID timerID, AbsoluteTime *expirationTime, OptionBits options) { Stop(__func__); }
void MPBlockClear(LogicalAddress address, ByteCount size) { Stop(__func__); }
void MPBlockCopy(LogicalAddress source, LogicalAddress destination, ByteCount size) { Stop(__func__); }
OSStatus MPCancelTimer(MPTimerID timerID, AbsoluteTime *timeRemaining) { Stop(__func__); }
OSStatus MPCauseNotification(MPNotificationID notificationID) { Stop(__func__); }
OSStatus MPCreateCriticalRegion(MPCriticalRegionID *criticalRegion) { Stop(__func__); }
OSStatus MPCreateEvent(MPEventID *event) { Stop(__func__); }
OSStatus MPCreateNotification(MPNotificationID *notificationID) { Stop(__func__); }
OSStatus MPCreateQueue(MPQueueID *queue) { Stop(__func__); }
OSStatus MPCreateSemaphore(MPSemaphoreCount maximumValue, MPSemaphoreCount initialValue, MPSemaphoreID *semaphore) { Stop(__func__); }
OSStatus MPCreateTask(TaskProc entryPoint, void *parameter, ByteCount stackSize, MPQueueID notifyQueue, void *terminationParameter1, void *terminationParameter2, MPTaskOptions options, MPTaskID *task) { Stop(__func__); }
OSStatus MPCreateTimer(MPTimerID *timerID) { Stop(__func__); }
MPTaskID MPCurrentTaskID(void) { Stop(__func__); }
OSStatus MPDeallocateTaskStorageIndex(TaskStorageIndex taskIndex) { Stop(__func__); }
OSStatus MPDelayUntil(AbsoluteTime *expirationTime) { Stop(__func__); }
OSStatus MPDeleteCriticalRegion(MPCriticalRegionID criticalRegion) { Stop(__func__); }
OSStatus MPDeleteEvent(MPEventID event) { Stop(__func__); }
OSStatus MPDeleteNotification(MPNotificationID notificationID) { Stop(__func__); }
OSStatus MPDeleteQueue(MPQueueID queue) { Stop(__func__); }
OSStatus MPDeleteSemaphore(MPSemaphoreID semaphore) { Stop(__func__); }
OSStatus MPDeleteTimer(MPTimerID timerID) { Stop(__func__); }
OSStatus MPDisposeTaskException(MPTaskID task, OptionBits action) { Stop(__func__); }
OSStatus MPEnterCriticalRegion(MPCriticalRegionID criticalRegion, Duration timeout) { Stop(__func__); }
void MPExit(OSStatus status) { Stop(__func__); }
OSStatus MPExitCriticalRegion(MPCriticalRegionID criticalRegion) { Stop(__func__); }
OSStatus MPExtractTaskState(MPTaskID task, MPTaskStateKind kind, void *info) { Stop(__func__); }
void MPFree(LogicalAddress object) { Stop(__func__); }
ByteCount MPGetAllocatedBlockSize(LogicalAddress object) { Stop(__func__); }
OSStatus MPGetNextCpuID(MPCoherenceID owningCoherenceID, MPCpuID *cpuID) { Stop(__func__); }
OSStatus MPGetNextTaskID(MPProcessID owningProcessID, MPTaskID *taskID) { Stop(__func__); }
TaskStorageValue MPGetTaskStorageValue(TaskStorageIndex taskIndex) { Stop(__func__); }
OSStatus MPModifyNotification(MPNotificationID notificationID, MPOpaqueID anID, void *notifyParam1, void *notifyParam2, void *notifyParam3) { Stop(__func__); }
OSStatus MPModifyNotificationParameters(MPNotificationID notificationID, MPOpaqueIDClass kind, void *notifyParam1, void *notifyParam2, void *notifyParam3) { Stop(__func__); }
OSStatus MPNotifyQueue(MPQueueID queue, void *param1, void *param2, void *param3) { Stop(__func__); }
ItemCount MPProcessors(void) { Stop(__func__); }
ItemCount MPProcessorsScheduled(void) { Stop(__func__); }
OSStatus MPRegisterDebugger(MPQueueID queue, MPDebuggerLevel level) { Stop(__func__); }
void *MPRemoteCall(MPRemoteProcedure remoteProc, void *parameter, MPRemoteContext context) { Stop(__func__); }
void *MPRemoteCallCFM(MPRemoteProcedure remoteProc, void *parameter, MPRemoteContext context) { Stop(__func__); }
OSStatus MPSetEvent(MPEventID event, MPEventFlags flags) { Stop(__func__); }
OSStatus MPSetExceptionHandler(MPTaskID task, MPQueueID exceptionQ) { Stop(__func__); }
OSStatus MPSetQueueReserve(MPQueueID queue, ItemCount count) { Stop(__func__); }
OSStatus MPSetTaskState(MPTaskID task, MPTaskStateKind kind, void *info) { Stop(__func__); }
OSStatus MPSetTaskStorageValue(TaskStorageIndex taskIndex, TaskStorageValue value) { Stop(__func__); }
OSStatus MPSetTaskType(MPTaskID task, OSType taskType) { Stop(__func__); }
OSStatus MPSetTaskWeight(MPTaskID task, MPTaskWeight weight) { Stop(__func__); }
OSStatus MPSetTimerNotify(MPTimerID timerID, MPOpaqueID anID, void *notifyParam1, void *notifyParam2, void *notifyParam3) { Stop(__func__); }
OSStatus MPSignalSemaphore(MPSemaphoreID semaphore) { Stop(__func__); }
Boolean MPTaskIsPreemptive(MPTaskID taskID) { Stop(__func__); }
OSStatus MPTerminateTask(MPTaskID task, OSStatus terminationStatus) { Stop(__func__); }
OSStatus MPThrowException(MPTaskID task, MPExceptionKind kind) { Stop(__func__); }
OSStatus MPUnregisterDebugger(MPQueueID queue) { Stop(__func__); }
OSStatus MPWaitForEvent(MPEventID event, MPEventFlags *flags, Duration timeout) { Stop(__func__); }
OSStatus MPWaitOnQueue(MPQueueID queue, void **param1, void **param2, void **param3, Duration timeout) { Stop(__func__); }
OSStatus MPWaitOnSemaphore(MPSemaphoreID semaphore, Duration timeout) { Stop(__func__); }
void MPYield(void) { Stop(__func__); }
OSErr MemError(void) { Stop(__func__); }
void Microseconds(UnsignedWide *microTickCount) { Stop(__func__); }
long Munger(Handle h, long offset, const void *ptr1, long len1, const void *ptr2, long len2) { Stop(__func__); }
AbsoluteTime NanosecondsToAbsolute(Nanoseconds nanoseconds) { Stop(__func__); }
Duration NanosecondsToDuration(Nanoseconds theNanoseconds) { Stop(__func__); }
OSStatus NearestMacTextEncodings(TextEncoding generalEncoding, TextEncoding *bestMacEncoding, TextEncoding *alternateMacEncoding) { Stop(__func__); }
Collection NewCollection(void) { Stop(__func__); }
CollectionExceptionUPP NewCollectionExceptionUPP(CollectionExceptionProcPtr userRoutine) { Stop(__func__); }
CollectionFlattenUPP NewCollectionFlattenUPP(CollectionFlattenProcPtr userRoutine) { Stop(__func__); }
ComponentFunctionUPP NewComponentFunctionUPP(ProcPtr userRoutine, ProcInfoType procInfo) { Stop(__func__); }
ComponentMPWorkFunctionUPP NewComponentMPWorkFunctionUPP(ComponentMPWorkFunctionProcPtr userRoutine) { Stop(__func__); }
ComponentRoutineUPP NewComponentRoutineUPP(ComponentRoutineProcPtr userRoutine) { Stop(__func__); }
DebugAssertOutputHandlerUPP NewDebugAssertOutputHandlerUPP(DebugAssertOutputHandlerProcPtr userRoutine) { Stop(__func__); }
OSStatus NewDebugComponent(OSType componentSignature, ConstStr255Param componentName, DebugComponentCallbackUPP componentCallback) { Stop(__func__); }
DebugComponentCallbackUPP NewDebugComponentCallbackUPP(DebugComponentCallbackProcPtr userRoutine) { Stop(__func__); }
OSStatus NewDebugOption(OSType componentSignature, SInt32 optionSelectorNum, ConstStr255Param optionName) { Stop(__func__); }
DebuggerDisposeThreadUPP NewDebuggerDisposeThreadUPP(DebuggerDisposeThreadProcPtr userRoutine) { Stop(__func__); }
DebuggerNewThreadUPP NewDebuggerNewThreadUPP(DebuggerNewThreadProcPtr userRoutine) { Stop(__func__); }
DebuggerThreadSchedulerUPP NewDebuggerThreadSchedulerUPP(DebuggerThreadSchedulerProcPtr userRoutine) { Stop(__func__); }
DeferredTaskUPP NewDeferredTaskUPP(DeferredTaskProcPtr userRoutine) { Stop(__func__); }
Handle NewEmptyHandle(void) { Stop(__func__); }
ExceptionHandlerUPP NewExceptionHandlerUPP(ExceptionHandlerProcPtr userRoutine) { Stop(__func__); }
FNSubscriptionUPP NewFNSubscriptionUPP(FNSubscriptionProcPtr userRoutine) { Stop(__func__); }
FSVolumeEjectUPP NewFSVolumeEjectUPP(FSVolumeEjectProcPtr userRoutine) { Stop(__func__); }
FSVolumeMountUPP NewFSVolumeMountUPP(FSVolumeMountProcPtr userRoutine) { Stop(__func__); }
FSVolumeUnmountUPP NewFSVolumeUnmountUPP(FSVolumeUnmountProcPtr userRoutine) { Stop(__func__); }
FolderManagerNotificationUPP NewFolderManagerNotificationUPP(FolderManagerNotificationProcPtr userRoutine) { Stop(__func__); }
OSErr NewGestaltValue(OSType selector, SInt32 newValue) { Stop(__func__); }
GetMissingComponentResourceUPP NewGetMissingComponentResourceUPP(GetMissingComponentResourceProcPtr userRoutine) { Stop(__func__); }
Handle NewHandle(Size byteCount) { Stop(__func__); }
Handle NewHandleClear(Size byteCount) { Stop(__func__); }
IOCompletionUPP NewIOCompletionUPP(IOCompletionProcPtr userRoutine) { Stop(__func__); }
IndexToUCStringUPP NewIndexToUCStringUPP(IndexToUCStringProcPtr userRoutine) { Stop(__func__); }
Ptr NewPtr(Size byteCount) { Stop(__func__); }
Ptr NewPtrClear(Size byteCount) { Stop(__func__); }
ResErrUPP NewResErrUPP(ResErrProcPtr userRoutine) { Stop(__func__); }
SelectorFunctionUPP NewSelectorFunctionUPP(SelectorFunctionProcPtr userRoutine) { Stop(__func__); }
OSErr NewThread(ThreadStyle threadStyle, ThreadEntryTPP threadEntry, void *threadParam, Size stackSize, ThreadOptions options, void **threadResult, ThreadID *threadMade) { Stop(__func__); }
ThreadEntryUPP NewThreadEntryUPP(ThreadEntryProcPtr userRoutine) { Stop(__func__); }
ThreadSchedulerUPP NewThreadSchedulerUPP(ThreadSchedulerProcPtr userRoutine) { Stop(__func__); }
ThreadSwitchUPP NewThreadSwitchUPP(ThreadSwitchProcPtr userRoutine) { Stop(__func__); }
ThreadTerminationUPP NewThreadTerminationUPP(ThreadTerminationProcPtr userRoutine) { Stop(__func__); }
TimerUPP NewTimerUPP(TimerProcPtr userRoutine) { Stop(__func__); }
UnicodeToTextFallbackUPP NewUnicodeToTextFallbackUPP(UnicodeToTextFallbackProcPtr userRoutine) { Stop(__func__); }
OSErr OpenAComponent(Component aComponent, ComponentInstance *ci) { Stop(__func__); }
OSErr OpenAComponentResFile(Component aComponent, ResFileRefNum *resRef) { Stop(__func__); }
OSErr OpenADefaultComponent(OSType componentType, OSType componentSubType, ComponentInstance *ci) { Stop(__func__); }
ComponentInstance OpenComponent(Component aComponent) { Stop(__func__); }
ResFileRefNum OpenComponentResFile(Component aComponent) { Stop(__func__); }
ComponentInstance OpenDefaultComponent(OSType componentType, OSType componentSubType) { Stop(__func__); }
void PBAllocateForkAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBAllocateForkSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBCatalogSearchAsync(FSCatalogBulkParam *paramBlock) { Stop(__func__); }
OSErr PBCatalogSearchSync(FSCatalogBulkParam *paramBlock) { Stop(__func__); }
void PBCloseForkAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBCloseForkSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBCloseIteratorAsync(FSCatalogBulkParam *paramBlock) { Stop(__func__); }
OSErr PBCloseIteratorSync(FSCatalogBulkParam *paramBlock) { Stop(__func__); }
void PBCompareFSRefsAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBCompareFSRefsSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBCreateDirectoryUnicodeAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBCreateDirectoryUnicodeSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBCreateFileAndOpenForkUnicodeAsync(FSRefForkIOParamPtr paramBlock) { Stop(__func__); }
OSStatus PBCreateFileAndOpenForkUnicodeSync(FSRefForkIOParamPtr paramBlock) { Stop(__func__); }
void PBCreateFileUnicodeAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBCreateFileUnicodeSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBCreateForkAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBCreateForkSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBDeleteForkAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBDeleteForkSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBDeleteObjectAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBDeleteObjectSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBExchangeObjectsAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBExchangeObjectsSync(FSRefParam *paramBlock) { Stop(__func__); }
OSStatus PBFSCopyFileAsync(FSRefParamPtr paramBlock) { Stop(__func__); }
OSStatus PBFSCopyFileSync(FSRefParamPtr paramBlock) { Stop(__func__); }
OSStatus PBFSResolveNodeIDAsync(FSRefParamPtr paramBlock) { Stop(__func__); }
OSStatus PBFSResolveNodeIDSync(FSRefParamPtr paramBlock) { Stop(__func__); }
void PBFlushForkAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBFlushForkSync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSStatus PBFlushVolumeAsync(FSRefParamPtr paramBlock) { Stop(__func__); }
OSStatus PBFlushVolumeSync(FSRefParamPtr paramBlock) { Stop(__func__); }
void PBGetCatalogInfoAsync(FSRefParam *paramBlock) { Stop(__func__); }
void PBGetCatalogInfoBulkAsync(FSCatalogBulkParam *paramBlock) { Stop(__func__); }
OSErr PBGetCatalogInfoBulkSync(FSCatalogBulkParam *paramBlock) { Stop(__func__); }
OSErr PBGetCatalogInfoSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBGetForkCBInfoAsync(FSForkCBInfoParam *paramBlock) { Stop(__func__); }
OSErr PBGetForkCBInfoSync(FSForkCBInfoParam *paramBlock) { Stop(__func__); }
void PBGetForkPositionAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBGetForkPositionSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBGetForkSizeAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBGetForkSizeSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBGetVolumeInfoAsync(FSVolumeInfoParam *paramBlock) { Stop(__func__); }
OSErr PBGetVolumeInfoSync(FSVolumeInfoParam *paramBlock) { Stop(__func__); }
void PBIterateForksAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBIterateForksSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBMakeFSRefUnicodeAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBMakeFSRefUnicodeSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBMoveObjectAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBMoveObjectSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBOpenForkAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBOpenForkSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBOpenIteratorAsync(FSCatalogBulkParam *paramBlock) { Stop(__func__); }
OSErr PBOpenIteratorSync(FSCatalogBulkParam *paramBlock) { Stop(__func__); }
void PBReadForkAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBReadForkSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBRenameUnicodeAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBRenameUnicodeSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBSetCatalogInfoAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBSetCatalogInfoSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBSetForkPositionAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBSetForkPositionSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBSetForkSizeAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBSetForkSizeSync(FSForkIOParam *paramBlock) { Stop(__func__); }
void PBSetVolumeInfoAsync(FSVolumeInfoParam *paramBlock) { Stop(__func__); }
OSErr PBSetVolumeInfoSync(FSVolumeInfoParam *paramBlock) { Stop(__func__); }
void PBUnlinkObjectAsync(FSRefParam *paramBlock) { Stop(__func__); }
OSErr PBUnlinkObjectSync(FSRefParam *paramBlock) { Stop(__func__); }
void PBWriteForkAsync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSErr PBWriteForkSync(FSForkIOParam *paramBlock) { Stop(__func__); }
OSStatus PBXLockRangeAsync(FSRangeLockParamPtr paramBlock) { Stop(__func__); }
OSStatus PBXLockRangeSync(FSRangeLockParamPtr paramBlock) { Stop(__func__); }
OSStatus PBXUnlockRangeAsync(FSRangeLockParamPtr paramBlock) { Stop(__func__); }
OSStatus PBXUnlockRangeSync(FSRangeLockParamPtr paramBlock) { Stop(__func__); }
short PLpos(ConstStr255Param str1, ConstStr255Param searchStr) { Stop(__func__); }
StringPtr PLstrcat(StringPtr str, ConstStr255Param append) { Stop(__func__); }
Ptr PLstrchr(ConstStr255Param str1, short ch1) { Stop(__func__); }
short PLstrcmp(ConstStr255Param str1, ConstStr255Param str2) { Stop(__func__); }
StringPtr PLstrcpy(StringPtr dest, ConstStr255Param source) { Stop(__func__); }
short PLstrlen(ConstStr255Param str) { Stop(__func__); }
StringPtr PLstrncat(StringPtr str1, ConstStr255Param append, short num) { Stop(__func__); }
short PLstrncmp(ConstStr255Param str1, ConstStr255Param str2, short num) { Stop(__func__); }
StringPtr PLstrncpy(StringPtr dest, ConstStr255Param source, short num) { Stop(__func__); }
Ptr PLstrpbrk(ConstStr255Param str1, ConstStr255Param charSet) { Stop(__func__); }
Ptr PLstrrchr(ConstStr255Param str1, short ch1) { Stop(__func__); }
short PLstrspn(ConstStr255Param str1, ConstStr255Param charSet) { Stop(__func__); }
Ptr PLstrstr(ConstStr255Param str1, ConstStr255Param searchStr) { Stop(__func__); }
void PrimeTime(QElemPtr tmTaskPtr, long count) { Stop(__func__); }
OSErr PrimeTimeTask(QElemPtr tmTaskPtr, long count) { Stop(__func__); }
OSErr PtrAndHand(const void *ptr1, Handle hand2, long size) { Stop(__func__); }
OSErr PtrToHand(const void *srcPtr, Handle *dstHndl, long size) { Stop(__func__); }
OSErr PtrToXHand(const void *srcPtr, Handle dstHndl, long size) { Stop(__func__); }
void PurgeCollection(Collection c, SInt32 whichAttributes, SInt32 matchingAttributes) { Stop(__func__); }
void PurgeCollectionTag(Collection c, CollectionTag tag) { Stop(__func__); }
OSStatus QueryUnicodeMappings(OptionBits iFilter, ConstUnicodeMappingPtr iFindMapping, ItemCount iMaxCount, ItemCount *oActualCount, UnicodeMapping oReturnedMappings[]) { Stop(__func__); }
void ReadLocation(MachineLocation *loc) { Stop(__func__); }
void ReadPartialResource(Handle theResource, long offset, void *buffer, long count) { Stop(__func__); }
void ReallocateHandle(Handle h, Size byteCount) { Stop(__func__); }
Handle RecoverHandle(Ptr p) { Stop(__func__); }
Component RegisterComponent(ComponentDescription *cd, ComponentRoutineUPP componentEntryPoint, SInt16 global, Handle componentName, Handle componentInfo, Handle componentIcon) { Stop(__func__); }
OSErr RegisterComponentFileRef(const FSRef *ref, SInt16 global) { Stop(__func__); }
OSErr RegisterComponentFileRefEntries(const FSRef *ref, SInt16 global, const ComponentDescription *toRegister, UInt32 registerCount) { Stop(__func__); }
Component RegisterComponentResource(ComponentResourceHandle cr, SInt16 global) { Stop(__func__); }
SInt32 RegisterComponentResourceFile(SInt16 resRefNum, SInt16 global) { Stop(__func__); }
OSStatus ReleaseCollection(Collection c) { Stop(__func__); }
OSErr ReleaseFolder(FSVolumeRefNum vRefNum, OSType folderType) { Stop(__func__); }
void ReleaseResource(Handle theResource) { Stop(__func__); }
OSErr RemoveCollectionItem(Collection c, CollectionTag tag, SInt32 id) { Stop(__func__); }
OSErr RemoveFolderDescriptor(FolderType foldType) { Stop(__func__); }
OSErr RemoveIndexedCollectionItem(Collection c, SInt32 itemIndex) { Stop(__func__); }
void RemoveResource(Handle theResource) { Stop(__func__); }
OSErr RemoveTimeTask(QElemPtr tmTaskPtr) { Stop(__func__); }
OSErr ReplaceGestaltValue(OSType selector, SInt32 replacementValue) { Stop(__func__); }
OSErr ReplaceIndexedCollectionItem(Collection c, SInt32 itemIndex, SInt32 itemSize, const void *itemData) { Stop(__func__); }
OSErr ReplaceIndexedCollectionItemHdl(Collection aCollection, SInt32 itemIndex, Handle itemData) { Stop(__func__); }
OSErr ResError(void) { Stop(__func__); }
OSStatus ResetTextToUnicodeInfo(TextToUnicodeInfo ioTextToUnicodeInfo) { Stop(__func__); }
OSStatus ResetUnicodeToTextInfo(UnicodeToTextInfo ioUnicodeToTextInfo) { Stop(__func__); }
OSStatus ResetUnicodeToTextRunInfo(UnicodeToTextRunInfo ioUnicodeToTextRunInfo) { Stop(__func__); }
Component ResolveComponentAlias(Component aComponent) { Stop(__func__); }
TextEncoding ResolveDefaultTextEncoding(TextEncoding encoding) { Stop(__func__); }
OSStatus RetainCollection(Collection c) { Stop(__func__); }
OSStatus RevertTextEncodingToScriptInfo(TextEncoding iEncoding, ScriptCode *oTextScriptID, LangCode *oTextLanguageID, Str255 oTextFontname) { Stop(__func__); }
void RmvTime(QElemPtr tmTaskPtr) { Stop(__func__); }
SInt64 S64Absolute(SInt64 value) { Stop(__func__); }
void SetAliasUserType(AliasHandle alias, OSType userType) { Stop(__func__); }
void SetAliasUserTypeWithPtr(AliasPtr alias, OSType userType) { Stop(__func__); }
void SetCollectionDefaultAttributes(Collection c, SInt32 whichAttributes, SInt32 newAttributes) { Stop(__func__); }
void SetCollectionExceptionProc(Collection c, CollectionExceptionUPP exceptionProc) { Stop(__func__); }
OSErr SetCollectionItemInfo(Collection c, CollectionTag tag, SInt32 id, SInt32 whichAttributes, SInt32 newAttributes) { Stop(__func__); }
void SetComponentInstanceError(ComponentInstance aComponentInstance, OSErr theError) { Stop(__func__); }
void SetComponentInstanceStorage(ComponentInstance aComponentInstance, Handle theStorage) { Stop(__func__); }
void SetComponentRefcon(Component aComponent, long theRefcon) { Stop(__func__); }
OSStatus SetDebugOptionValue(OSType componentSignature, SInt32 optionSelectorNum, Boolean newOptionSetting) { Stop(__func__); }
OSErr SetDebuggerNotificationProcs(DebuggerNewThreadTPP notifyNewThread, DebuggerDisposeThreadTPP notifyDisposeThread, DebuggerThreadSchedulerTPP notifyThreadScheduler) { Stop(__func__); }
OSErr SetDefaultComponent(Component aComponent, SInt16 flags) { Stop(__func__); }
OSStatus SetFallbackUnicodeToText(UnicodeToTextInfo iUnicodeToTextInfo, UnicodeToTextFallbackUPP iFallback, OptionBits iControlFlags, LogicalAddress iInfoPtr) { Stop(__func__); }
OSStatus SetFallbackUnicodeToTextRun(UnicodeToTextRunInfo iUnicodeToTextRunInfo, UnicodeToTextFallbackUPP iFallback, OptionBits iControlFlags, LogicalAddress iInfoPtr) { Stop(__func__); }
OSErr SetGestaltValue(OSType selector, SInt32 newValue) { Stop(__func__); }
void SetHandleSize(Handle h, Size newSize) { Stop(__func__); }
OSErr SetIndexedCollectionItemInfo(Collection c, SInt32 itemIndex, SInt32 whichAttributes, SInt32 newAttributes) { Stop(__func__); }
void SetPtrSize(Ptr p, Size newSize) { Stop(__func__); }
void SetResAttrs(Handle theResource, ResAttributes attrs) { Stop(__func__); }
void SetResFileAttrs(ResFileRefNum refNum, ResFileAttributes attrs) { Stop(__func__); }
void SetResInfo(Handle theResource, ResID theID, ConstStr255Param name) { Stop(__func__); }
void SetResLoad(Boolean load) { Stop(__func__); }
void SetResPurge(Boolean install) { Stop(__func__); }
void SetResourceSize(Handle theResource, long newSize) { Stop(__func__); }
OSErr SetScriptManagerVariable(short selector, long param) { Stop(__func__); }
OSErr SetThreadReadyGivenTaskRef(ThreadTaskRef threadTRef, ThreadID threadToSet) { Stop(__func__); }
OSErr SetThreadScheduler(ThreadSchedulerTPP threadScheduler) { Stop(__func__); }
OSErr SetThreadState(ThreadID threadToSet, ThreadState newState, ThreadID suggestedThread) { Stop(__func__); }
OSErr SetThreadStateEndCritical(ThreadID threadToSet, ThreadState newState, ThreadID suggestedThread) { Stop(__func__); }
OSErr SetThreadSwitcher(ThreadID thread, ThreadSwitchTPP threadSwitcher, void *switchProcParam, Boolean inOrOut) { Stop(__func__); }
OSErr SetThreadTerminator(ThreadID thread, ThreadTerminationTPP threadTerminator, void *terminationProcParam) { Stop(__func__); }
AbsoluteTime SubAbsoluteFromAbsolute(AbsoluteTime leftAbsoluteTime, AbsoluteTime rightAbsoluteTime) { Stop(__func__); }
AbsoluteTime SubDurationFromAbsolute(Duration duration, AbsoluteTime absoluteTime) { Stop(__func__); }
AbsoluteTime SubNanosecondsFromAbsolute(Nanoseconds nanoseconds, AbsoluteTime absoluteTime) { Stop(__func__); }
void SysError(short errorCode) { Stop(__func__); }
OSStatus TECClearConverterContextInfo(TECObjectRef encodingConverter) { Stop(__func__); }
OSStatus TECClearSnifferContextInfo(TECSnifferObjectRef encodingSniffer) { Stop(__func__); }
OSStatus TECConvertText(TECObjectRef encodingConverter, ConstTextPtr inputBuffer, ByteCount inputBufferLength, ByteCount *actualInputLength, TextPtr outputBuffer, ByteCount outputBufferLength, ByteCount *actualOutputLength) { Stop(__func__); }
OSStatus TECConvertTextToMultipleEncodings(TECObjectRef encodingConverter, ConstTextPtr inputBuffer, ByteCount inputBufferLength, ByteCount *actualInputLength, TextPtr outputBuffer, ByteCount outputBufferLength, ByteCount *actualOutputLength, TextEncodingRun outEncodingsBuffer[], ItemCount maxOutEncodingRuns, ItemCount *actualOutEncodingRuns) { Stop(__func__); }
OSStatus TECCopyTextEncodingInternetNameAndMIB(TextEncoding textEncoding, TECInternetNameUsageMask usage, CFStringRef *encodingNamePtr, SInt32 *mibEnumPtr) { Stop(__func__); }
OSStatus TECCountAvailableSniffers(ItemCount *numberOfEncodings) { Stop(__func__); }
OSStatus TECCountAvailableTextEncodings(ItemCount *numberEncodings) { Stop(__func__); }
OSStatus TECCountDestinationTextEncodings(TextEncoding inputEncoding, ItemCount *numberOfEncodings) { Stop(__func__); }
OSStatus TECCountDirectTextEncodingConversions(ItemCount *numberOfEncodings) { Stop(__func__); }
OSStatus TECCountMailTextEncodings(RegionCode locale, ItemCount *numberEncodings) { Stop(__func__); }
OSStatus TECCountSubTextEncodings(TextEncoding inputEncoding, ItemCount *numberOfEncodings) { Stop(__func__); }
OSStatus TECCountWebTextEncodings(RegionCode locale, ItemCount *numberEncodings) { Stop(__func__); }
OSStatus TECCreateConverter(TECObjectRef *newEncodingConverter, TextEncoding inputEncoding, TextEncoding outputEncoding) { Stop(__func__); }
OSStatus TECCreateConverterFromPath(TECObjectRef *newEncodingConverter, const TextEncoding inPath[], ItemCount inEncodings) { Stop(__func__); }
OSStatus TECCreateOneToManyConverter(TECObjectRef *newEncodingConverter, TextEncoding inputEncoding, ItemCount numOutputEncodings, const TextEncoding outputEncodings[]) { Stop(__func__); }
OSStatus TECCreateSniffer(TECSnifferObjectRef *encodingSniffer, const TextEncoding testEncodings[], ItemCount numTextEncodings) { Stop(__func__); }
OSStatus TECDisposeConverter(TECObjectRef newEncodingConverter) { Stop(__func__); }
OSStatus TECDisposeSniffer(TECSnifferObjectRef encodingSniffer) { Stop(__func__); }
OSStatus TECFlushMultipleEncodings(TECObjectRef encodingConverter, TextPtr outputBuffer, ByteCount outputBufferLength, ByteCount *actualOutputLength, TextEncodingRun outEncodingsBuffer[], ItemCount maxOutEncodingRuns, ItemCount *actualOutEncodingRuns) { Stop(__func__); }
OSStatus TECFlushText(TECObjectRef encodingConverter, TextPtr outputBuffer, ByteCount outputBufferLength, ByteCount *actualOutputLength) { Stop(__func__); }
OSStatus TECGetAvailableSniffers(TextEncoding availableSniffers[], ItemCount maxAvailableSniffers, ItemCount *actualAvailableSniffers) { Stop(__func__); }
OSStatus TECGetAvailableTextEncodings(TextEncoding availableEncodings[], ItemCount maxAvailableEncodings, ItemCount *actualAvailableEncodings) { Stop(__func__); }
OSStatus TECGetDestinationTextEncodings(TextEncoding inputEncoding, TextEncoding destinationEncodings[], ItemCount maxDestinationEncodings, ItemCount *actualDestinationEncodings) { Stop(__func__); }
OSStatus TECGetDirectTextEncodingConversions(TECConversionInfo availableConversions[], ItemCount maxAvailableConversions, ItemCount *actualAvailableConversions) { Stop(__func__); }
OSStatus TECGetEncodingList(TECObjectRef encodingConverter, ItemCount *numEncodings, Handle *encodingList) { Stop(__func__); }
OSStatus TECGetInfo(TECInfoHandle *tecInfo) { Stop(__func__); }
OSStatus TECGetMailTextEncodings(RegionCode locale, TextEncoding availableEncodings[], ItemCount maxAvailableEncodings, ItemCount *actualAvailableEncodings) { Stop(__func__); }
OSStatus TECGetSubTextEncodings(TextEncoding inputEncoding, TextEncoding subEncodings[], ItemCount maxSubEncodings, ItemCount *actualSubEncodings) { Stop(__func__); }
OSStatus TECGetTextEncodingFromInternetName(TextEncoding *textEncoding, ConstStr255Param encodingName) { Stop(__func__); }
OSStatus TECGetTextEncodingFromInternetNameOrMIB(TextEncoding *textEncodingPtr, TECInternetNameUsageMask usage, CFStringRef encodingName, SInt32 mibEnum) { Stop(__func__); }
OSStatus TECGetTextEncodingInternetName(TextEncoding textEncoding, Str255 encodingName) { Stop(__func__); }
OSStatus TECGetWebTextEncodings(RegionCode locale, TextEncoding availableEncodings[], ItemCount maxAvailableEncodings, ItemCount *actualAvailableEncodings) { Stop(__func__); }
OSStatus TECSetBasicOptions(TECObjectRef encodingConverter, OptionBits controlFlags) { Stop(__func__); }
OSStatus TECSniffTextEncoding(TECSnifferObjectRef encodingSniffer, ConstTextPtr inputBuffer, ByteCount inputBufferLength, TextEncoding testEncodings[], ItemCount numTextEncodings, ItemCount numErrsArray[], ItemCount maxErrs, ItemCount numFeaturesArray[], ItemCount maxFeatures) { Stop(__func__); }
UInt32 TaskLevel(void) { Stop(__func__); }
Handle TempNewHandle(Size logicalSize, OSErr *resultCode) { Stop(__func__); }
Boolean TestAndClear(UInt32 bit, UInt8 *address) { Stop(__func__); }
Boolean TestAndSet(UInt32 bit, UInt8 *address) { Stop(__func__); }
OSErr ThreadBeginCritical(void) { Stop(__func__); }
OSErr ThreadCurrentStackSpace(ThreadID thread, ByteCount *freeStack) { Stop(__func__); }
OSErr ThreadEndCritical(void) { Stop(__func__); }
UInt32 TickCount(void) { Stop(__func__); }
OSStatus TruncateForTextToUnicode(ConstTextToUnicodeInfo iTextToUnicodeInfo, ByteCount iSourceLen, ConstLogicalAddress iSourceStr, ByteCount iMaxLen, ByteCount *oTruncatedLen) { Stop(__func__); }
OSStatus TruncateForUnicodeToText(ConstUnicodeToTextInfo iUnicodeToTextInfo, ByteCount iSourceLen, const UniChar iSourceStr[], OptionBits iControlFlags, ByteCount iMaxLen, ByteCount *oTruncatedLen) { Stop(__func__); }
SInt32 U64Compare(UInt64 left, UInt64 right) { Stop(__func__); }
OSStatus UCCompareCollationKeys(const UCCollationValue *key1Ptr, ItemCount key1Length, const UCCollationValue *key2Ptr, ItemCount key2Length, Boolean *equivalent, SInt32 *order) { Stop(__func__); }
OSStatus UCCompareText(CollatorRef collatorRef, const UniChar *text1Ptr, UniCharCount text1Length, const UniChar *text2Ptr, UniCharCount text2Length, Boolean *equivalent, SInt32 *order) { Stop(__func__); }
OSStatus UCCompareTextDefault(UCCollateOptions options, const UniChar *text1Ptr, UniCharCount text1Length, const UniChar *text2Ptr, UniCharCount text2Length, Boolean *equivalent, SInt32 *order) { Stop(__func__); }
OSStatus UCCompareTextNoLocale(UCCollateOptions options, const UniChar *text1Ptr, UniCharCount text1Length, const UniChar *text2Ptr, UniCharCount text2Length, Boolean *equivalent, SInt32 *order) { Stop(__func__); }
OSStatus UCConvertCFAbsoluteTimeToLongDateTime(CFAbsoluteTime iCFTime, LongDateTime *oLongDate) { Stop(__func__); }
OSStatus UCConvertCFAbsoluteTimeToSeconds(CFAbsoluteTime iCFTime, UInt32 *oSeconds) { Stop(__func__); }
OSStatus UCConvertCFAbsoluteTimeToUTCDateTime(CFAbsoluteTime iCFTime, UTCDateTime *oUTCDate) { Stop(__func__); }
OSStatus UCConvertLongDateTimeToCFAbsoluteTime(LongDateTime iLongTime, CFAbsoluteTime *oCFTime) { Stop(__func__); }
OSStatus UCConvertSecondsToCFAbsoluteTime(UInt32 iSeconds, CFAbsoluteTime *oCFTime) { Stop(__func__); }
OSStatus UCConvertUTCDateTimeToCFAbsoluteTime(const UTCDateTime *iUTCDate, CFAbsoluteTime *oCFTime) { Stop(__func__); }
OSStatus UCCreateCollator(LocaleRef locale, LocaleOperationVariant opVariant, UCCollateOptions options, CollatorRef *collatorRef) { Stop(__func__); }
OSStatus UCCreateTextBreakLocator(LocaleRef locale, LocaleOperationVariant opVariant, UCTextBreakType breakTypes, TextBreakLocatorRef *breakRef) { Stop(__func__); }
OSStatus UCDisposeCollator(CollatorRef *collatorRef) { Stop(__func__); }
OSStatus UCDisposeTextBreakLocator(TextBreakLocatorRef *breakRef) { Stop(__func__); }
OSStatus UCFindTextBreak(TextBreakLocatorRef breakRef, UCTextBreakType breakType, UCTextBreakOptions options, const UniChar *textPtr, UniCharCount textLength, UniCharArrayOffset startOffset, UniCharArrayOffset *breakOffset) { Stop(__func__); }
OSStatus UCGetCharProperty(const UniChar *charPtr, UniCharCount textLength, UCCharPropertyType propType, UCCharPropertyValue *propValue) { Stop(__func__); }
OSStatus UCGetCollationKey(CollatorRef collatorRef, const UniChar *textPtr, UniCharCount textLength, ItemCount maxKeySize, ItemCount *actualKeySize, UCCollationValue collationKey[]) { Stop(__func__); }
OSStatus UCKeyTranslate(const UCKeyboardLayout *keyLayoutPtr, UInt16 virtualKeyCode, UInt16 keyAction, UInt32 modifierKeyState, UInt32 keyboardType, OptionBits keyTranslateOptions, UInt32 *deadKeyState, UniCharCount maxStringLength, UniCharCount *actualStringLength, UniChar unicodeString[]) { Stop(__func__); }
OSStatus UCTypeSelectAddKeyToSelector(UCTypeSelectRef inRef, CFStringRef inText, double inEventTime, Boolean *updateFlag) { Stop(__func__); }
OSStatus UCTypeSelectCompare(UCTypeSelectRef ref, CFStringRef inText, UCTypeSelectCompareResult *result) { Stop(__func__); }
OSStatus UCTypeSelectCreateSelector(LocaleRef locale, LocaleOperationVariant opVariant, UCCollateOptions options, UCTypeSelectRef *newSelector) { Stop(__func__); }
OSStatus UCTypeSelectFindItem(UCTypeSelectRef ref, UInt32 listSize, void *listDataPtr, void *refcon, IndexToUCStringUPP userUPP, UInt32 *closestItem) { Stop(__func__); }
OSStatus UCTypeSelectFlushSelectorData(UCTypeSelectRef ref) { Stop(__func__); }
OSStatus UCTypeSelectReleaseSelector(UCTypeSelectRef *ref) { Stop(__func__); }
OSStatus UCTypeSelectWalkList(UCTypeSelectRef ref, CFStringRef currSelect, UCTSWalkDirection direction, UInt32 listSize, void *listDataPtr, void *refcon, IndexToUCStringUPP userUPP, UInt32 *closestItem) { Stop(__func__); }
Boolean UCTypeSelectWouldResetBuffer(UCTypeSelectRef inRef, CFStringRef inText, double inEventTime) { Stop(__func__); }
OSErr UncaptureComponent(Component aComponent) { Stop(__func__); }
OSErr UnflattenCollection(Collection c, CollectionFlattenUPP flattenProc, void *refCon) { Stop(__func__); }
OSErr UnflattenCollectionFromHdl(Collection aCollection, Handle flattened) { Stop(__func__); }
ResID Unique1ID(ResType theType) { Stop(__func__); }
ResID UniqueID(ResType theType) { Stop(__func__); }
OSErr UnregisterComponent(Component aComponent) { Stop(__func__); }
UnsignedFixed UnsignedFixedMulDiv(UnsignedFixed value, UnsignedFixed multiplier, UnsignedFixed divisor) { Stop(__func__); }
AbsoluteTime UpTime(void) { Stop(__func__); }
void UpdateResFile(ResFileRefNum refNum) { Stop(__func__); }
OSStatus UpgradeScriptInfoToTextEncoding(ScriptCode iTextScriptID, LangCode iTextLanguageID, RegionCode iRegionID, ConstStr255Param iTextFontname, TextEncoding *oEncoding) { Stop(__func__); }
void UseResFile(ResFileRefNum refNum) { Stop(__func__); }
wide *WideAdd(wide *target, const wide *source) { Stop(__func__); }
wide *WideBitShift(wide *target, SInt32 shift) { Stop(__func__); }
short WideCompare(const wide *target, const wide *source) { Stop(__func__); }
SInt32 WideDivide(const wide *dividend, SInt32 divisor, SInt32 *remainder) { Stop(__func__); }
wide *WideMultiply(SInt32 multiplicand, SInt32 multiplier, wide *target) { Stop(__func__); }
wide *WideNegate(wide *target) { Stop(__func__); }
wide *WideShift(wide *target, SInt32 shift) { Stop(__func__); }
UInt32 WideSquareRoot(const wide *source) { Stop(__func__); }
wide *WideSubtract(wide *target, const wide *source) { Stop(__func__); }
wide *WideWideDivide(wide *dividend, SInt32 divisor, SInt32 *remainder) { Stop(__func__); }
void WritePartialResource(Handle theResource, long offset, const void *buffer, long count) { Stop(__func__); }
void WriteResource(Handle theResource) { Stop(__func__); }
Fixed X2Fix(double x) { Stop(__func__); }
Fract X2Frac(double x) { Stop(__func__); }
OSErr YieldToAnyThread(void) { Stop(__func__); }
OSErr YieldToThread(ThreadID suggestedThread) { Stop(__func__); }
Boolean _MPIsFullyInitialized(void) { Stop(__func__); }
Boolean _MPLibraryIsCompatible(const char *versionCString, UInt32 major, UInt32 minor, UInt32 release, UInt32 revision) { Stop(__func__); }
void _MPLibraryVersion(const char **versionCString, UInt32 *major, UInt32 *minor, UInt32 *release, UInt32 *revision) { Stop(__func__); }
double annuity(double rate, double periods) { Stop(__func__); }
double compound(double rate, double periods) { Stop(__func__); }
float dec2f(const decimal *d) { Stop(__func__); }
long dec2l(const decimal *d) { Stop(__func__); }
double_t dec2num(const decimal *d) { Stop(__func__); }
long double dec2numl(const decimal *d) { Stop(__func__); }
short dec2s(const decimal *d) { Stop(__func__); }
void dec2str(const decform *f, const decimal *d, char *s) { Stop(__func__); }
void dtox80(const double *x, extended80 *x80) { Stop(__func__); }
void ldtox80(const long double *x, extended80 *x80) { Stop(__func__); }
void num2dec(const decform *f, double_t x, decimal *d) { Stop(__func__); }
void num2decl(const decform *f, long double x, decimal *d) { Stop(__func__); }
void numtostring(long theNum, char *theString) { Stop(__func__); }
double_t randomx(double_t *x) { Stop(__func__); }
relop relation(double_t x, double_t y) { Stop(__func__); }
relop relationl(long double x, long double y) { Stop(__func__); }
void str2dec(const char *s, short *ix, decimal *d, short *vp) { Stop(__func__); }
double x80tod(const extended80 *x80) { Stop(__func__); }
void x80told(const extended80 *x80, long double *x) { Stop(__func__); }
