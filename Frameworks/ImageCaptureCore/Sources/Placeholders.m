// Placeholder bodies for what ImageCaptureCore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ImageCaptureCore/ImageCaptureCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ImageCaptureCore: %s is not implemented\n", name);
    abort();
}


@implementation ICCameraDevice
- (NSUInteger)contentCatalogPercentCompleted { Stop(__func__); }
- (NSArray<ICCameraItem *> *)contents { Stop(__func__); }
- (NSArray<ICCameraItem *> *)mediaFiles { Stop(__func__); }
- (BOOL)isEjectable { Stop(__func__); }
- (BOOL)isLocked { Stop(__func__); }
- (BOOL)isAccessRestrictedAppleDevice { Stop(__func__); }
- (BOOL)iCloudPhotosEnabled { Stop(__func__); }
- (NSString *)mountPoint { Stop(__func__); }
- (ICMediaPresentation)mediaPresentation { Stop(__func__); }
- (void)setMediaPresentation:(ICMediaPresentation)value { Stop(__func__); }
- (nullable NSArray<NSString *> *)filesOfType:(nonnull NSString *)fileUTType { Stop(__func__); }
- (void)requestReadDataFromFile:(nonnull ICCameraFile *)file atOffset:(off_t)offset length:(off_t)length readDelegate:(nonnull id)readDelegate didReadDataSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo { Stop(__func__); }
- (void)requestDownloadFile:(nonnull ICCameraFile *)file options:(nonnull NSDictionary<ICDownloadOption,id> *)options downloadDelegate:(nonnull id<ICCameraDeviceDownloadDelegate>)downloadDelegate didDownloadSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo { Stop(__func__); }
- (void)cancelDownload { Stop(__func__); }
- (void)requestDeleteFiles:(nonnull NSArray<ICCameraItem *> *)files { Stop(__func__); }
- (nullable NSProgress *)requestDeleteFiles:(nonnull NSArray<ICCameraItem *> *)files deleteFailed:(nonnull void (^)(NSDictionary<ICDeleteError,ICCameraItem *> * _Nonnull))deleteFailed completion:(nonnull void (^)(NSDictionary<ICDeleteResult,NSArray<ICCameraItem *> *> * _Nonnull __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)cancelDelete { Stop(__func__); }
- (void)requestSyncClock { Stop(__func__); }
- (NSTimeInterval)timeOffset { Stop(__func__); }
- (BOOL)batteryLevelAvailable { Stop(__func__); }
- (NSUInteger)batteryLevel { Stop(__func__); }
- (void)requestUploadFile:(nonnull NSURL *)fileURL options:(nonnull NSDictionary<ICUploadOption,id> *)options uploadDelegate:(nonnull id)uploadDelegate didUploadSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo { Stop(__func__); }
- (BOOL)tetheredCaptureEnabled { Stop(__func__); }
- (void)requestTakePicture { Stop(__func__); }
- (void)requestEnableTethering { Stop(__func__); }
- (void)requestDisableTethering { Stop(__func__); }
- (void (^)(NSData * _Nonnull))ptpEventHandler { Stop(__func__); }
- (void)setPtpEventHandler:(void (^)(NSData * _Nonnull))value { Stop(__func__); }
- (void)requestSendPTPCommand:(nonnull NSData *)command outData:(NSData * _Nullable)data sendCommandDelegate:(nonnull id)sendCommandDelegate didSendCommandSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo { Stop(__func__); }
- (void)requestSendPTPCommand:(nonnull NSData *)ptpCommand outData:(NSData * _Nullable)ptpData completion:(nonnull void (^)(NSData * _Nonnull __strong, NSData * _Nonnull __strong, NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation ICCameraFile
- (NSInteger)width { Stop(__func__); }
- (NSInteger)height { Stop(__func__); }
- (NSString *)originalFilename { Stop(__func__); }
- (NSString *)createdFilename { Stop(__func__); }
- (off_t)fileSize { Stop(__func__); }
- (ICEXIFOrientationType)orientation { Stop(__func__); }
- (void)setOrientation:(ICEXIFOrientationType)value { Stop(__func__); }
- (double)duration { Stop(__func__); }
- (BOOL)highFramerate { Stop(__func__); }
- (BOOL)timeLapse { Stop(__func__); }
- (BOOL)firstPicked { Stop(__func__); }
- (NSString *)originatingAssetID { Stop(__func__); }
- (NSString *)groupUUID { Stop(__func__); }
- (NSString *)gpsString { Stop(__func__); }
- (NSString *)relatedUUID { Stop(__func__); }
- (NSString *)burstUUID { Stop(__func__); }
- (BOOL)burstFavorite { Stop(__func__); }
- (BOOL)burstPicked { Stop(__func__); }
- (NSArray<ICCameraItem *> *)sidecarFiles { Stop(__func__); }
- (ICCameraFile *)pairedRawImage { Stop(__func__); }
- (NSDate *)fileCreationDate { Stop(__func__); }
- (NSDate *)fileModificationDate { Stop(__func__); }
- (NSDate *)exifCreationDate { Stop(__func__); }
- (NSDate *)exifModificationDate { Stop(__func__); }
- (NSString *)fingerprint { Stop(__func__); }
+ (NSString * _Nullable)fingerprintForFileAtURL:(nonnull NSURL *)url { Stop(__func__); }
- (void)requestThumbnailDataWithOptions:(NSDictionary<ICCameraItemThumbnailOption,id> * _Nullable)options completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)requestMetadataDictionaryWithOptions:(NSDictionary<ICCameraItemMetadataOption,id> * _Nullable)options completion:(nonnull void (^)(NSDictionary * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (NSProgress * _Nullable)requestDownloadWithOptions:(NSDictionary<ICDownloadOption,id> * _Nullable)options completion:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)requestReadDataAtOffset:(off_t)offset length:(off_t)length completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)requestSecurityScopedURLWithCompletion:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)requestFingerprintWithCompletion:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation ICCameraFolder
- (NSArray<ICCameraItem *> *)contents { Stop(__func__); }
@end

@implementation ICCameraItem
- (ICCameraDevice *)device { Stop(__func__); }
- (ICCameraFolder *)parentFolder { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)UTI { Stop(__func__); }
- (NSString *)fileSystemPath { Stop(__func__); }
- (BOOL)isLocked { Stop(__func__); }
- (BOOL)isRaw { Stop(__func__); }
- (BOOL)isInTemporaryStore { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (NSDate *)modificationDate { Stop(__func__); }
- (CGImageRef)thumbnail { Stop(__func__); }
- (NSDictionary *)metadata { Stop(__func__); }
- (NSMutableDictionary *)userData { Stop(__func__); }
- (unsigned int)ptpObjectHandle { Stop(__func__); }
- (BOOL)wasAddedAfterContentCatalogCompleted { Stop(__func__); }
- (void)requestThumbnail { Stop(__func__); }
- (void)requestMetadata { Stop(__func__); }
- (void)flushThumbnailCache { Stop(__func__); }
- (void)flushMetadataCache { Stop(__func__); }
- (CGImageRef)thumbnailIfAvailable { Stop(__func__); }
- (CGImageRef)largeThumbnailIfAvailable { Stop(__func__); }
- (NSDictionary<NSString *,id> *)metadataIfAvailable { Stop(__func__); }
@end

@implementation ICDevice
- (id<ICDeviceDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<ICDeviceDelegate>)value { Stop(__func__); }
- (ICDeviceType)type { Stop(__func__); }
- (NSArray<NSString *> *)capabilities { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)productKind { Stop(__func__); }
- (CGImageRef)icon { Stop(__func__); }
- (NSString *)systemSymbolName { Stop(__func__); }
- (NSString *)transportType { Stop(__func__); }
- (NSString *)UUIDString { Stop(__func__); }
- (NSString *)locationDescription { Stop(__func__); }
- (BOOL)hasOpenSession { Stop(__func__); }
- (NSMutableDictionary *)userData { Stop(__func__); }
- (NSString *)modulePath { Stop(__func__); }
- (NSString *)moduleVersion { Stop(__func__); }
- (NSString *)serialNumberString { Stop(__func__); }
- (int)usbLocationID { Stop(__func__); }
- (int)usbProductID { Stop(__func__); }
- (int)usbVendorID { Stop(__func__); }
- (void)requestOpenSession { Stop(__func__); }
- (void)requestCloseSession { Stop(__func__); }
- (void)requestEject { Stop(__func__); }
- (void)requestOpenSessionWithOptions:(NSDictionary<ICSessionOptions,id> * _Nullable)options completion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
- (void)requestCloseSessionWithOptions:(NSDictionary<ICSessionOptions,id> * _Nullable)options completion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
- (void)requestEjectWithCompletion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
- (NSString *)autolaunchApplicationPath { Stop(__func__); }
- (void)setAutolaunchApplicationPath:(NSString *)value { Stop(__func__); }
- (BOOL)isRemote { Stop(__func__); }
- (NSString *)persistentIDString { Stop(__func__); }
- (void)requestSendMessage:(unsigned int)messageCode outData:(nonnull NSData *)data maxReturnedDataSize:(unsigned int)maxReturnedDataSize sendMessageDelegate:(nonnull id)sendMessageDelegate didSendMessageSelector:(nonnull SEL)selector contextInfo:(void * _Nullable)contextInfo { Stop(__func__); }
- (void)requestEjectOrDisconnect { Stop(__func__); }
- (void)requestYield { Stop(__func__); }
- (int)moduleExecutableArchitecture { Stop(__func__); }
@end

@implementation ICDeviceBrowser
- (id<ICDeviceBrowserDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<ICDeviceBrowserDelegate>)value { Stop(__func__); }
- (BOOL)isBrowsing { Stop(__func__); }
- (ICDeviceTypeMask)browsedDeviceTypeMask { Stop(__func__); }
- (void)setBrowsedDeviceTypeMask:(ICDeviceTypeMask)value { Stop(__func__); }
- (NSArray<ICDevice *> *)devices { Stop(__func__); }
- (ICDevice *)preferredDevice { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (void)start { Stop(__func__); }
- (void)stop { Stop(__func__); }
@end

@implementation ICScannerBandData
- (NSUInteger)fullImageWidth { Stop(__func__); }
- (NSUInteger)fullImageHeight { Stop(__func__); }
- (NSUInteger)bitsPerPixel { Stop(__func__); }
- (NSUInteger)bitsPerComponent { Stop(__func__); }
- (NSUInteger)numComponents { Stop(__func__); }
- (BOOL)isBigEndian { Stop(__func__); }
- (ICScannerPixelDataType)pixelDataType { Stop(__func__); }
- (NSString *)colorSyncProfilePath { Stop(__func__); }
- (NSUInteger)bytesPerRow { Stop(__func__); }
- (NSUInteger)dataStartRow { Stop(__func__); }
- (NSUInteger)dataNumRows { Stop(__func__); }
- (NSUInteger)dataSize { Stop(__func__); }
- (NSData *)dataBuffer { Stop(__func__); }
@end

@implementation ICScannerDevice
- (NSArray<NSNumber *> *)availableFunctionalUnitTypes { Stop(__func__); }
- (ICScannerFunctionalUnit *)selectedFunctionalUnit { Stop(__func__); }
- (ICScannerTransferMode)transferMode { Stop(__func__); }
- (void)setTransferMode:(ICScannerTransferMode)value { Stop(__func__); }
- (UInt32)maxMemoryBandSize { Stop(__func__); }
- (void)setMaxMemoryBandSize:(UInt32)value { Stop(__func__); }
- (NSURL *)downloadsDirectory { Stop(__func__); }
- (void)setDownloadsDirectory:(NSURL *)value { Stop(__func__); }
- (NSString *)documentName { Stop(__func__); }
- (void)setDocumentName:(NSString *)value { Stop(__func__); }
- (NSString *)documentUTI { Stop(__func__); }
- (void)setDocumentUTI:(NSString *)value { Stop(__func__); }
- (NSString *)defaultUsername { Stop(__func__); }
- (void)setDefaultUsername:(NSString *)value { Stop(__func__); }
- (void)requestOpenSessionWithCredentials:(nonnull NSString *)username password:(nonnull NSString *)password { Stop(__func__); }
- (void)requestSelectFunctionalUnit:(ICScannerFunctionalUnitType)type { Stop(__func__); }
- (void)requestOverviewScan { Stop(__func__); }
- (void)requestScan { Stop(__func__); }
- (void)cancelScan { Stop(__func__); }
@end

@implementation ICScannerFeature
- (ICScannerFeatureType)type { Stop(__func__); }
- (NSString *)internalName { Stop(__func__); }
- (NSString *)humanReadableName { Stop(__func__); }
- (NSString *)tooltip { Stop(__func__); }
@end

@implementation ICScannerFeatureBoolean
- (BOOL)value { Stop(__func__); }
- (void)setValue:(BOOL)value { Stop(__func__); }
@end

@implementation ICScannerFeatureEnumeration
- (id)currentValue { Stop(__func__); }
- (void)setCurrentValue:(id)value { Stop(__func__); }
- (id)defaultValue { Stop(__func__); }
- (NSArray<NSNumber *> *)values { Stop(__func__); }
- (NSArray<NSString *> *)menuItemLabels { Stop(__func__); }
- (NSArray<NSString *> *)menuItemLabelsTooltips { Stop(__func__); }
@end

@implementation ICScannerFeatureRange
- (CGFloat)currentValue { Stop(__func__); }
- (void)setCurrentValue:(CGFloat)value { Stop(__func__); }
- (CGFloat)defaultValue { Stop(__func__); }
- (CGFloat)minValue { Stop(__func__); }
- (CGFloat)maxValue { Stop(__func__); }
- (CGFloat)stepSize { Stop(__func__); }
@end

@implementation ICScannerFeatureTemplate
- (NSArray<NSMutableArray *> *)targets { Stop(__func__); }
@end

@implementation ICScannerFunctionalUnit
- (ICScannerFunctionalUnitType)type { Stop(__func__); }
- (ICScannerPixelDataType)pixelDataType { Stop(__func__); }
- (void)setPixelDataType:(ICScannerPixelDataType)value { Stop(__func__); }
- (NSIndexSet *)supportedBitDepths { Stop(__func__); }
- (ICScannerBitDepth)bitDepth { Stop(__func__); }
- (void)setBitDepth:(ICScannerBitDepth)value { Stop(__func__); }
- (NSIndexSet *)supportedMeasurementUnits { Stop(__func__); }
- (ICScannerMeasurementUnit)measurementUnit { Stop(__func__); }
- (void)setMeasurementUnit:(ICScannerMeasurementUnit)value { Stop(__func__); }
- (NSIndexSet *)supportedResolutions { Stop(__func__); }
- (NSIndexSet *)preferredResolutions { Stop(__func__); }
- (NSUInteger)resolution { Stop(__func__); }
- (void)setResolution:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)nativeXResolution { Stop(__func__); }
- (NSUInteger)nativeYResolution { Stop(__func__); }
- (NSIndexSet *)supportedScaleFactors { Stop(__func__); }
- (NSIndexSet *)preferredScaleFactors { Stop(__func__); }
- (NSUInteger)scaleFactor { Stop(__func__); }
- (void)setScaleFactor:(NSUInteger)value { Stop(__func__); }
- (NSArray<ICScannerFeatureTemplate *> *)templates { Stop(__func__); }
- (NSArray<ICScannerFeature *> *)vendorFeatures { Stop(__func__); }
- (NSSize)physicalSize { Stop(__func__); }
- (NSRect)scanArea { Stop(__func__); }
- (void)setScanArea:(NSRect)value { Stop(__func__); }
- (ICEXIFOrientationType)scanAreaOrientation { Stop(__func__); }
- (void)setScanAreaOrientation:(ICEXIFOrientationType)value { Stop(__func__); }
- (BOOL)acceptsThresholdForBlackAndWhiteScanning { Stop(__func__); }
- (BOOL)usesThresholdForBlackAndWhiteScanning { Stop(__func__); }
- (void)setUsesThresholdForBlackAndWhiteScanning:(BOOL)value { Stop(__func__); }
- (unsigned char)defaultThresholdForBlackAndWhiteScanning { Stop(__func__); }
- (unsigned char)thresholdForBlackAndWhiteScanning { Stop(__func__); }
- (void)setThresholdForBlackAndWhiteScanning:(unsigned char)value { Stop(__func__); }
- (ICScannerFunctionalUnitState)state { Stop(__func__); }
- (BOOL)scanInProgress { Stop(__func__); }
- (CGFloat)scanProgressPercentDone { Stop(__func__); }
- (BOOL)canPerformOverviewScan { Stop(__func__); }
- (BOOL)overviewScanInProgress { Stop(__func__); }
- (CGImageRef)overviewImage { Stop(__func__); }
- (NSUInteger)overviewResolution { Stop(__func__); }
- (void)setOverviewResolution:(NSUInteger)value { Stop(__func__); }
@end

@implementation ICScannerFunctionalUnitDocumentFeeder
- (NSIndexSet *)supportedDocumentTypes { Stop(__func__); }
- (ICScannerDocumentType)documentType { Stop(__func__); }
- (void)setDocumentType:(ICScannerDocumentType)value { Stop(__func__); }
- (NSSize)documentSize { Stop(__func__); }
- (BOOL)supportsDuplexScanning { Stop(__func__); }
- (BOOL)duplexScanningEnabled { Stop(__func__); }
- (void)setDuplexScanningEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)documentLoaded { Stop(__func__); }
- (ICEXIFOrientationType)oddPageOrientation { Stop(__func__); }
- (void)setOddPageOrientation:(ICEXIFOrientationType)value { Stop(__func__); }
- (ICEXIFOrientationType)evenPageOrientation { Stop(__func__); }
- (void)setEvenPageOrientation:(ICEXIFOrientationType)value { Stop(__func__); }
- (BOOL)reverseFeederPageOrder { Stop(__func__); }
@end

@implementation ICScannerFunctionalUnitFlatbed
- (NSIndexSet *)supportedDocumentTypes { Stop(__func__); }
- (ICScannerDocumentType)documentType { Stop(__func__); }
- (void)setDocumentType:(ICScannerDocumentType)value { Stop(__func__); }
- (NSSize)documentSize { Stop(__func__); }
@end

@implementation ICScannerFunctionalUnitNegativeTransparency
- (NSIndexSet *)supportedDocumentTypes { Stop(__func__); }
- (ICScannerDocumentType)documentType { Stop(__func__); }
- (void)setDocumentType:(ICScannerDocumentType)value { Stop(__func__); }
- (NSSize)documentSize { Stop(__func__); }
@end

@implementation ICScannerFunctionalUnitPositiveTransparency
- (NSIndexSet *)supportedDocumentTypes { Stop(__func__); }
- (ICScannerDocumentType)documentType { Stop(__func__); }
- (void)setDocumentType:(ICScannerDocumentType)value { Stop(__func__); }
- (NSSize)documentSize { Stop(__func__); }
@end
