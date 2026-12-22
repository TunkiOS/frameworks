// Placeholder bodies for what DiscRecording declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <DiscRecording/DiscRecording.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "DiscRecording: %s is not implemented\n", name);
    abort();
}

DRAudioTrackRef DRAudioTrackCreate(const FSRef *audioFile) { Stop(__func__); }
DRAudioTrackRef DRAudioTrackCreateWithURL(CFURLRef audioFileURL) { Stop(__func__); }
void DRBurnAbort(DRBurnRef burn) { Stop(__func__); }
CFDictionaryRef DRBurnCopyStatus(DRBurnRef burn) { Stop(__func__); }
DRBurnRef DRBurnCreate(DRDeviceRef device) { Stop(__func__); }
DRDeviceRef DRBurnGetDevice(DRBurnRef burn) { Stop(__func__); }
CFDictionaryRef DRBurnGetProperties(DRBurnRef burn) { Stop(__func__); }
CFTypeID DRBurnGetTypeID(void) { Stop(__func__); }
void DRBurnSetProperties(DRBurnRef burn, CFDictionaryRef properties) { Stop(__func__); }
OSStatus DRBurnWriteLayout(DRBurnRef burn, CFTypeRef layout) { Stop(__func__); }
DRCDTextBlockRef DRCDTextBlockCreate(CFStringRef language, CFStringEncoding encoding) { Stop(__func__); }
CFArrayRef DRCDTextBlockCreateArrayFromPackList(CFDataRef packs) { Stop(__func__); }
UInt32 DRCDTextBlockFlatten(DRCDTextBlockRef block) { Stop(__func__); }
CFDictionaryRef DRCDTextBlockGetProperties(DRCDTextBlockRef block) { Stop(__func__); }
CFArrayRef DRCDTextBlockGetTrackDictionaries(DRCDTextBlockRef block) { Stop(__func__); }
CFTypeID DRCDTextBlockGetTypeID(void) { Stop(__func__); }
CFTypeRef DRCDTextBlockGetValue(DRCDTextBlockRef block, CFIndex trackIndex, CFStringRef key) { Stop(__func__); }
void DRCDTextBlockSetProperties(DRCDTextBlockRef block, CFDictionaryRef properties) { Stop(__func__); }
void DRCDTextBlockSetTrackDictionaries(DRCDTextBlockRef block, CFArrayRef array) { Stop(__func__); }
void DRCDTextBlockSetValue(DRCDTextBlockRef block, CFIndex trackIndex, CFStringRef key, CFTypeRef value) { Stop(__func__); }
CFArrayRef DRCopyDeviceArray(void) { Stop(__func__); }
CFStringRef DRCopyLocalizedStringForAdditionalSense(UInt8 ASC, UInt8 ASCQ) { Stop(__func__); }
CFStringRef DRCopyLocalizedStringForDiscRecordingError(OSStatus osError) { Stop(__func__); }
CFStringRef DRCopyLocalizedStringForSenseCode(UInt8 senseCode) { Stop(__func__); }
CFStringRef DRCopyLocalizedStringForValue(CFStringRef value) { Stop(__func__); }
OSStatus DRDeviceAcquireExclusiveAccess(DRDeviceRef device) { Stop(__func__); }
void DRDeviceAcquireMediaReservation(DRDeviceRef device) { Stop(__func__); }
OSStatus DRDeviceCloseTray(DRDeviceRef device) { Stop(__func__); }
DRDeviceRef DRDeviceCopyDeviceForBSDName(CFStringRef name) { Stop(__func__); }
DRDeviceRef DRDeviceCopyDeviceForIORegistryEntryPath(CFStringRef path) { Stop(__func__); }
CFDictionaryRef DRDeviceCopyInfo(DRDeviceRef device) { Stop(__func__); }
CFDictionaryRef DRDeviceCopyStatus(DRDeviceRef device) { Stop(__func__); }
OSStatus DRDeviceEjectMedia(DRDeviceRef device) { Stop(__func__); }
CFTypeID DRDeviceGetTypeID(void) { Stop(__func__); }
Boolean DRDeviceIsValid(DRDeviceRef device) { Stop(__func__); }
float DRDeviceKPSForXFactor(DRTypeRef deviceOrMediaType, float xfactor) { Stop(__func__); }
OSStatus DRDeviceOpenTray(DRDeviceRef device) { Stop(__func__); }
void DRDeviceReleaseExclusiveAccess(DRDeviceRef device) { Stop(__func__); }
void DRDeviceReleaseMediaReservation(DRDeviceRef device) { Stop(__func__); }
float DRDeviceXFactorForKPS(DRTypeRef deviceOrMediaType, float kps) { Stop(__func__); }
CFDictionaryRef DREraseCopyStatus(DREraseRef erase) { Stop(__func__); }
DREraseRef DREraseCreate(DRDeviceRef device) { Stop(__func__); }
DRDeviceRef DREraseGetDevice(DREraseRef erase) { Stop(__func__); }
CFDictionaryRef DREraseGetProperties(DREraseRef erase) { Stop(__func__); }
CFTypeID DREraseGetTypeID(void) { Stop(__func__); }
void DREraseSetProperties(DREraseRef erase, CFDictionaryRef properties) { Stop(__func__); }
OSStatus DREraseStart(DREraseRef erase) { Stop(__func__); }
CFStringRef DRFSObjectCopyBaseName(const DRFSObjectRef object) { Stop(__func__); }
CFDictionaryRef DRFSObjectCopyFilesystemProperties(const DRFSObjectRef object, CFStringRef fsKey, Boolean coalesce) { Stop(__func__); }
CFTypeRef DRFSObjectCopyFilesystemProperty(const DRFSObjectRef object, CFStringRef fsKey, CFStringRef propertyKey, Boolean coalesce) { Stop(__func__); }
CFStringRef DRFSObjectCopyMangledName(const DRFSObjectRef object, CFStringRef fsKey) { Stop(__func__); }
CFDictionaryRef DRFSObjectCopyMangledNames(const DRFSObjectRef object) { Stop(__func__); }
CFURLRef DRFSObjectCopyRealURL(const DRFSObjectRef object) { Stop(__func__); }
CFStringRef DRFSObjectCopySpecificName(const DRFSObjectRef object, CFStringRef fsKey) { Stop(__func__); }
CFDictionaryRef DRFSObjectCopySpecificNames(const DRFSObjectRef object) { Stop(__func__); }
DRFilesystemMask DRFSObjectGetFilesystemMask(const DRFSObjectRef object, DRFilesystemMask *explicitMask, DRFilesystemMask *effectiveMask) { Stop(__func__); }
DRFolderRef DRFSObjectGetParent(const DRFSObjectRef object) { Stop(__func__); }
void DRFSObjectGetRealFSRef(const DRFSObjectRef object, FSRef *fsRef) { Stop(__func__); }
Boolean DRFSObjectIsVirtual(const DRFSObjectRef object) { Stop(__func__); }
void DRFSObjectSetBaseName(DRFSObjectRef object, CFStringRef baseName) { Stop(__func__); }
void DRFSObjectSetFilesystemMask(DRFSObjectRef object, DRFilesystemMask newMask) { Stop(__func__); }
void DRFSObjectSetFilesystemProperties(DRFSObjectRef object, CFStringRef fsKey, CFDictionaryRef properties) { Stop(__func__); }
void DRFSObjectSetFilesystemProperty(DRFSObjectRef object, CFStringRef fsKey, CFStringRef propertyKey, CFTypeRef value) { Stop(__func__); }
void DRFSObjectSetSpecificName(DRFSObjectRef object, CFStringRef fsKey, CFStringRef specificName) { Stop(__func__); }
void DRFSObjectSetSpecificNames(DRFSObjectRef object, CFDictionaryRef specificNames) { Stop(__func__); }
DRFileRef DRFileCreateReal(const FSRef *fsRef) { Stop(__func__); }
DRFileRef DRFileCreateRealWithURL(const CFURLRef urlRef) { Stop(__func__); }
DRFileRef DRFileCreateVirtualLink(DRFSObjectRef original, DRLinkType linkType, CFStringRef fsKey) { Stop(__func__); }
DRFileRef DRFileCreateVirtualWithCallback(CFStringRef baseName, DRFileProc fileProc, void *fileProcRefCon) { Stop(__func__); }
DRFileRef DRFileCreateVirtualWithData(CFStringRef baseName, void *fileData, UInt32 fileDataLength) { Stop(__func__); }
CFTypeID DRFileGetTypeID(void) { Stop(__func__); }
DRFilesystemTrackRef DRFilesystemTrackCreate(DRFolderRef rootFolder) { Stop(__func__); }
UInt64 DRFilesystemTrackEstimateOverhead(UInt64 numBlocks, UInt32 blockSize, DRFilesystemMask fsMask) { Stop(__func__); }
void DRFolderAddChild(DRFolderRef parent, DRFSObjectRef newChild) { Stop(__func__); }
void DRFolderConvertRealToVirtual(DRFolderRef realFolder) { Stop(__func__); }
CFArrayRef DRFolderCopyChildren(const DRFolderRef folder) { Stop(__func__); }
UInt32 DRFolderCountChildren(const DRFolderRef folder) { Stop(__func__); }
DRFolderRef DRFolderCreateReal(const FSRef *fsRef) { Stop(__func__); }
DRFolderRef DRFolderCreateRealWithURL(const CFURLRef urlRef) { Stop(__func__); }
DRFolderRef DRFolderCreateVirtual(CFStringRef baseName) { Stop(__func__); }
CFTypeID DRFolderGetTypeID(void) { Stop(__func__); }
void DRFolderRemoveChild(DRFolderRef parent, DRFSObjectRef child) { Stop(__func__); }
void *DRGetRefCon(DRTypeRef ref) { Stop(__func__); }
NumVersion DRGetVersion(void) { Stop(__func__); }
void DRNotificationCenterAddObserver(DRNotificationCenterRef center, const void *observer, DRNotificationCallback callback, CFStringRef name, DRTypeRef object) { Stop(__func__); }
DRNotificationCenterRef DRNotificationCenterCreate(void) { Stop(__func__); }
CFRunLoopSourceRef DRNotificationCenterCreateRunLoopSource(DRNotificationCenterRef center) { Stop(__func__); }
CFTypeID DRNotificationCenterGetTypeID(void) { Stop(__func__); }
void DRNotificationCenterRemoveObserver(DRNotificationCenterRef center, const void *observer, CFStringRef name, DRTypeRef object) { Stop(__func__); }
void DRSetRefCon(DRTypeRef ref, void *refCon, const DRRefConCallbacks *callbacks) { Stop(__func__); }
DRTrackRef DRTrackCreate(CFDictionaryRef properties, DRTrackCallbackProc callback) { Stop(__func__); }
UInt64 DRTrackEstimateLength(DRTrackRef track) { Stop(__func__); }
CFDictionaryRef DRTrackGetProperties(DRTrackRef track) { Stop(__func__); }
CFTypeID DRTrackGetTypeID(void) { Stop(__func__); }
void DRTrackSetProperties(DRTrackRef track, CFDictionaryRef properties) { Stop(__func__); }
float DRTrackSpeedTest(DRTrackRef track, UInt32 howManyMilliseconds, UInt32 howManyBytes) { Stop(__func__); }

@implementation DRBurn
+ (DRBurn *)burnForDevice:(DRDevice *)device { Stop(__func__); }
- (id)initWithDevice:(DRDevice *)device { Stop(__func__); }
- (void)writeLayout:(id)layout { Stop(__func__); }
- (NSDictionary *)status { Stop(__func__); }
- (void)abort { Stop(__func__); }
- (NSDictionary *)properties { Stop(__func__); }
- (void)setProperties:(NSDictionary *)properties { Stop(__func__); }
- (DRDevice *)device { Stop(__func__); }
- (float)requestedBurnSpeed { Stop(__func__); }
- (void)setRequestedBurnSpeed:(float)speed { Stop(__func__); }
- (BOOL)appendable { Stop(__func__); }
- (void)setAppendable:(BOOL)appendable { Stop(__func__); }
- (BOOL)verifyDisc { Stop(__func__); }
- (void)setVerifyDisc:(BOOL)verify { Stop(__func__); }
- (NSString *)completionAction { Stop(__func__); }
- (void)setCompletionAction:(NSString *)action { Stop(__func__); }
+ (id)layoutForImageFile:(NSString *)path { Stop(__func__); }
@end

@implementation DRCDTextBlock
+ (NSArray *)arrayOfCDTextBlocksFromPacks:(NSData *)packs { Stop(__func__); }
+ (DRCDTextBlock *)cdTextBlockWithLanguage:(NSString *)lang encoding:(NSStringEncoding)enc { Stop(__func__); }
- (id)initWithLanguage:(NSString *)lang encoding:(NSStringEncoding)enc { Stop(__func__); }
- (NSDictionary *)properties { Stop(__func__); }
- (void)setProperties:(NSDictionary *)properties { Stop(__func__); }
- (NSArray *)trackDictionaries { Stop(__func__); }
- (void)setTrackDictionaries:(NSArray *)tracks { Stop(__func__); }
- (id)objectForKey:(NSString *)key ofTrack:(NSUInteger)trackIndex { Stop(__func__); }
- (void)setObject:(id)value forKey:(NSString *)key ofTrack:(NSUInteger)trackIndex { Stop(__func__); }
- (NSUInteger)flatten { Stop(__func__); }
- (NSString *)language { Stop(__func__); }
- (NSStringEncoding)encoding { Stop(__func__); }
@end

@implementation DRDevice
+ (NSArray *)devices { Stop(__func__); }
+ (DRDevice *)deviceForBSDName:(NSString *)bsdName { Stop(__func__); }
+ (DRDevice *)deviceForIORegistryEntryPath:(NSString *)path { Stop(__func__); }
- (BOOL)isValid { Stop(__func__); }
- (NSDictionary *)info { Stop(__func__); }
- (NSDictionary *)status { Stop(__func__); }
- (BOOL)openTray { Stop(__func__); }
- (BOOL)closeTray { Stop(__func__); }
- (BOOL)ejectMedia { Stop(__func__); }
- (BOOL)acquireExclusiveAccess { Stop(__func__); }
- (void)releaseExclusiveAccess { Stop(__func__); }
- (void)acquireMediaReservation { Stop(__func__); }
- (void)releaseMediaReservation { Stop(__func__); }
- (BOOL)isEqualToDevice:(DRDevice *)otherDevice { Stop(__func__); }
- (BOOL)writesCD { Stop(__func__); }
- (BOOL)writesDVD { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (NSString *)ioRegistryEntryPath { Stop(__func__); }
- (BOOL)mediaIsPresent { Stop(__func__); }
- (BOOL)mediaIsTransitioning { Stop(__func__); }
- (BOOL)mediaIsBusy { Stop(__func__); }
- (NSString *)mediaType { Stop(__func__); }
- (BOOL)mediaIsBlank { Stop(__func__); }
- (BOOL)mediaIsAppendable { Stop(__func__); }
- (BOOL)mediaIsOverwritable { Stop(__func__); }
- (BOOL)mediaIsErasable { Stop(__func__); }
- (BOOL)mediaIsReserved { Stop(__func__); }
- (DRMSF *)mediaSpaceOverwritable { Stop(__func__); }
- (DRMSF *)mediaSpaceUsed { Stop(__func__); }
- (DRMSF *)mediaSpaceFree { Stop(__func__); }
- (BOOL)trayIsOpen { Stop(__func__); }
- (NSString *)bsdName { Stop(__func__); }
@end

@implementation DRErase
+ (DRErase *)eraseForDevice:(DRDevice *)device { Stop(__func__); }
- (id)initWithDevice:(DRDevice *)device { Stop(__func__); }
- (void)start { Stop(__func__); }
- (NSDictionary *)status { Stop(__func__); }
- (NSDictionary *)properties { Stop(__func__); }
- (void)setProperties:(NSDictionary *)properties { Stop(__func__); }
- (DRDevice *)device { Stop(__func__); }
- (NSString *)eraseType { Stop(__func__); }
- (void)setEraseType:(NSString *)type { Stop(__func__); }
@end

@implementation DRFSObject
- (BOOL)isVirtual { Stop(__func__); }
- (NSString *)sourcePath { Stop(__func__); }
- (DRFolder *)parent { Stop(__func__); }
- (NSString *)baseName { Stop(__func__); }
- (void)setBaseName:(NSString *)baseName { Stop(__func__); }
- (NSString *)specificNameForFilesystem:(NSString *)filesystem { Stop(__func__); }
- (NSDictionary *)specificNames { Stop(__func__); }
- (void)setSpecificName:(NSString *)name forFilesystem:(NSString *)filesystem { Stop(__func__); }
- (void)setSpecificNames:(NSDictionary *)specificNames { Stop(__func__); }
- (NSString *)mangledNameForFilesystem:(NSString *)filesystem { Stop(__func__); }
- (NSDictionary *)mangledNames { Stop(__func__); }
- (id)propertyForKey:(NSString *)key inFilesystem:(NSString *)filesystem mergeWithOtherFilesystems:(BOOL)merge { Stop(__func__); }
- (NSDictionary *)propertiesForFilesystem:(NSString *)filesystem mergeWithOtherFilesystems:(BOOL)merge { Stop(__func__); }
- (void)setProperty:(id)property forKey:(NSString *)key inFilesystem:(NSString *)filesystem { Stop(__func__); }
- (void)setProperties:(NSDictionary *)properties inFilesystem:(NSString *)filesystem { Stop(__func__); }
- (DRFilesystemInclusionMask)explicitFilesystemMask { Stop(__func__); }
- (void)setExplicitFilesystemMask:(DRFilesystemInclusionMask)mask { Stop(__func__); }
- (DRFilesystemInclusionMask)effectiveFilesystemMask { Stop(__func__); }
@end

@implementation DRFile
+ (DRFile *)fileWithPath:(NSString *)path { Stop(__func__); }
- (id)initWithPath:(NSString *)path { Stop(__func__); }
+ (DRFile *)virtualFileWithName:(NSString *)name data:(NSData *)data { Stop(__func__); }
+ (DRFile *)virtualFileWithName:(NSString *)name dataProducer:(id)producer { Stop(__func__); }
- (id)initWithName:(NSString *)name data:(NSData *)data { Stop(__func__); }
- (id)initWithName:(NSString *)name dataProducer:(id)producer { Stop(__func__); }
+ (DRFile *)hardLinkPointingTo:(DRFile *)original inFilesystem:(NSString *)filesystem { Stop(__func__); }
+ (DRFile *)symLinkPointingTo:(DRFSObject *)original inFilesystem:(NSString *)filesystem { Stop(__func__); }
+ (DRFile *)finderAliasPointingTo:(DRFSObject *)original inFilesystem:(NSString *)filesystem { Stop(__func__); }
- (id)initWithLinkType:(NSString *)linkType pointingTo:(DRFSObject *)original inFilesystem:(NSString *)filesystem { Stop(__func__); }
@end

@implementation DRFolder
+ (DRFolder *)folderWithPath:(NSString *)path { Stop(__func__); }
- (id)initWithPath:(NSString *)path { Stop(__func__); }
+ (DRFolder *)virtualFolderWithName:(NSString *)name { Stop(__func__); }
- (id)initWithName:(NSString *)name { Stop(__func__); }
- (void)makeVirtual { Stop(__func__); }
- (void)addChild:(DRFSObject *)child { Stop(__func__); }
- (void)removeChild:(DRFSObject *)child { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (NSArray *)children { Stop(__func__); }
@end

@implementation DRMSF
+ (DRMSF *)msf { Stop(__func__); }
+ (DRMSF *)msfWithFrames:(UInt32)frames { Stop(__func__); }
+ (DRMSF *)msfWithString:(NSString *)string { Stop(__func__); }
- (id)initWithFrames:(UInt32)frames { Stop(__func__); }
- (id)initWithString:(NSString *)string { Stop(__func__); }
- (UInt32)minutes { Stop(__func__); }
- (UInt32)seconds { Stop(__func__); }
- (UInt32)frames { Stop(__func__); }
- (UInt32)sectors { Stop(__func__); }
- (DRMSF *)msfByAdding:(DRMSF *)msf { Stop(__func__); }
- (DRMSF *)msfBySubtracting:(DRMSF *)msf { Stop(__func__); }
- (NSString *)description { Stop(__func__); }
- (NSString *)descriptionWithFormat:(NSString *)format { Stop(__func__); }
- (BOOL)isEqualToMSF:(DRMSF *)otherDRMSF { Stop(__func__); }
@end

@implementation DRMSFFormatter
- (id)initWithFormat:(NSString *)format { Stop(__func__); }
- (NSString *)format { Stop(__func__); }
- (void)setFormat:(NSString *)format { Stop(__func__); }
@end

@implementation DRNotificationCenter
+ (DRNotificationCenter *)currentRunLoopCenter { Stop(__func__); }
- (void)addObserver:(id)observer selector:(SEL)aSelector name:(NSString *)notificationName object:(id)anObject { Stop(__func__); }
- (void)removeObserver:(id)observer name:(NSString *)aName object:(id)anObject { Stop(__func__); }
@end

@implementation DRTrack
- (id)initWithProducer:(id)producer { Stop(__func__); }
- (NSDictionary *)properties { Stop(__func__); }
- (void)setProperties:(NSDictionary *)properties { Stop(__func__); }
- (float)testProductionSpeedForInterval:(NSTimeInterval)interval { Stop(__func__); }
- (float)testProductionSpeedForLength:(uint32_t)length { Stop(__func__); }
- (uint64_t)estimateLength { Stop(__func__); }
- (DRMSF *)length { Stop(__func__); }
- (DRMSF *)preGap { Stop(__func__); }
- (void)setPreGap:(DRMSF *)preGap { Stop(__func__); }
+ (DRTrack *)trackForAudioOfLength:(DRMSF *)length producer:(id)producer { Stop(__func__); }
+ (DRTrack *)trackForAudioFile:(NSString *)path { Stop(__func__); }
+ (DRTrack *)trackForRootFolder:(DRFolder *)rootFolder { Stop(__func__); }
@end
