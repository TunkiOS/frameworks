// Placeholder bodies for what ImageCaptureCore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ImageCaptureCore/ImageCaptureCore.h>

// The frameworks the headers build on.
#if TARGET_OS_OSX
__asm__(".linker_option \"-framework\", \"Cocoa\"");
#endif
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ImageCaptureCore: %s is not implemented\n", name);
    abort();
}


// Only the Mac has scanners.
#if TARGET_OS_OSX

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

#endif
