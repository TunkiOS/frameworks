// Placeholder bodies for what MediaExtension declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MediaExtension/MediaExtension.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"VideoToolbox\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MediaExtension: %s is not implemented\n", name);
    abort();
}


@implementation MEByteSource
- (NSString *)fileName { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
- (int64_t)fileLength { Stop(__func__); }
- (NSArray<NSString *> *)relatedFileNamesInSameDirectory { Stop(__func__); }
- (void)readDataOfLength:(size_t)length fromOffset:(int64_t)offset toDestination:(nonnull void *)dest completionHandler:(nonnull void (^)(size_t, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)readDataOfLength:(size_t)length fromOffset:(int64_t)offset completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)readDataOfLength:(size_t)length fromOffset:(int64_t)offset toDestination:(nonnull void *)dest bytesRead:(nonnull size_t *)bytesReadOut error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (int64_t)availableLengthAtOffset:(int64_t)offset { Stop(__func__); }
- (MEByteSource * _Nullable)byteSourceForRelatedFileName:(nonnull NSString *)fileName error:(NSError * _Nullable * _Nullable)errorOut { Stop(__func__); }
@end

@implementation MEDecodeFrameOptions
- (BOOL)doNotOutputFrame { Stop(__func__); }
- (void)setDoNotOutputFrame:(BOOL)value { Stop(__func__); }
- (BOOL)realTimePlayback { Stop(__func__); }
- (void)setRealTimePlayback:(BOOL)value { Stop(__func__); }
@end

@implementation MEEstimatedSampleLocation
- (nonnull instancetype)initWithByteSource:(nonnull MEByteSource *)byteSource estimatedSampleLocation:(AVSampleCursorStorageRange)estimatedSampleLocation refinementDataLocation:(AVSampleCursorStorageRange)refinementDataLocation { Stop(__func__); }
- (AVSampleCursorStorageRange)estimatedSampleLocation { Stop(__func__); }
- (AVSampleCursorStorageRange)refinementDataLocation { Stop(__func__); }
- (MEByteSource *)byteSource { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MEFileInfo
- (CMTime)duration { Stop(__func__); }
- (void)setDuration:(CMTime)value { Stop(__func__); }
- (MEFileInfoFragmentsStatus)fragmentsStatus { Stop(__func__); }
- (void)setFragmentsStatus:(MEFileInfoFragmentsStatus)value { Stop(__func__); }
- (NSString *)sidecarFileName { Stop(__func__); }
- (void)setSidecarFileName:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)constituentFileNames { Stop(__func__); }
- (void)setConstituentFileNames:(NSArray<NSString *> *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MEFormatReaderInstantiationOptions
- (BOOL)allowIncrementalFragmentParsing { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MEHEVCDependencyInfo
- (BOOL)hasTemporalSubLayerAccess { Stop(__func__); }
- (void)setTemporalSubLayerAccess:(BOOL)value { Stop(__func__); }
- (BOOL)hasStepwiseTemporalSubLayerAccess { Stop(__func__); }
- (void)setStepwiseTemporalSubLayerAccess:(BOOL)value { Stop(__func__); }
- (int16_t)syncSampleNALUnitType { Stop(__func__); }
- (void)setSyncSampleNALUnitType:(int16_t)value { Stop(__func__); }
- (int16_t)temporalLevel { Stop(__func__); }
- (void)setTemporalLevel:(int16_t)value { Stop(__func__); }
- (int16_t)profileSpace { Stop(__func__); }
- (void)setProfileSpace:(int16_t)value { Stop(__func__); }
- (int16_t)tierFlag { Stop(__func__); }
- (void)setTierFlag:(int16_t)value { Stop(__func__); }
- (int16_t)profileIndex { Stop(__func__); }
- (void)setProfileIndex:(int16_t)value { Stop(__func__); }
- (NSData *)profileCompatibilityFlags { Stop(__func__); }
- (void)setProfileCompatibilityFlags:(NSData *)value { Stop(__func__); }
- (NSData *)constraintIndicatorFlags { Stop(__func__); }
- (void)setConstraintIndicatorFlags:(NSData *)value { Stop(__func__); }
- (int16_t)levelIndex { Stop(__func__); }
- (void)setLevelIndex:(int16_t)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MERAWProcessingBooleanParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(BOOL)initialValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(BOOL)initialValue neutralValue:(BOOL)neutralValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(BOOL)initialValue cameraValue:(BOOL)cameraValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(BOOL)initialValue neutralValue:(BOOL)neutralValue cameraValue:(BOOL)cameraValue { Stop(__func__); }
- (BOOL)initialValue { Stop(__func__); }
- (BOOL)currentValue { Stop(__func__); }
- (void)setCurrentValue:(BOOL)value { Stop(__func__); }
- (BOOL)hasNeutralValue:(BOOL * _Nullable)outNeutralValue { Stop(__func__); }
- (BOOL)hasCameraValue:(BOOL * _Nullable)outCameraValue { Stop(__func__); }
@end

@implementation MERAWProcessingFloatParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(float)initialValue maximum:(float)maximum minimum:(float)minimum { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(float)initialValue maximum:(float)maximum minimum:(float)minimum neutralValue:(float)neutralValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(float)initialValue maximum:(float)maximum minimum:(float)minimum cameraValue:(float)cameraValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(float)initialValue maximum:(float)maximum minimum:(float)minimum neutralValue:(float)neutralValue cameraValue:(float)cameraValue { Stop(__func__); }
- (float)maximumValue { Stop(__func__); }
- (float)minimumValue { Stop(__func__); }
- (float)initialValue { Stop(__func__); }
- (float)currentValue { Stop(__func__); }
- (void)setCurrentValue:(float)value { Stop(__func__); }
- (BOOL)hasNeutralValue:(float * _Nullable)outNeutralValue { Stop(__func__); }
- (BOOL)hasCameraValue:(float * _Nullable)outCameraValue { Stop(__func__); }
@end

@implementation MERAWProcessingIntegerParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(NSInteger)initialValue maximum:(NSInteger)maximum minimum:(NSInteger)minimum { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(NSInteger)initialValue maximum:(NSInteger)maximum minimum:(NSInteger)minimum neutralValue:(NSInteger)neutralValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(NSInteger)initialValue maximum:(NSInteger)maximum minimum:(NSInteger)minimum cameraValue:(NSInteger)cameraValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description initialValue:(NSInteger)initialValue maximum:(NSInteger)maximum minimum:(NSInteger)minimum neutralValue:(NSInteger)neutralValue cameraValue:(NSInteger)cameraValue { Stop(__func__); }
- (NSInteger)maximumValue { Stop(__func__); }
- (NSInteger)minimumValue { Stop(__func__); }
- (NSInteger)initialValue { Stop(__func__); }
- (NSInteger)currentValue { Stop(__func__); }
- (void)setCurrentValue:(NSInteger)value { Stop(__func__); }
- (BOOL)hasNeutralValue:(NSInteger * _Nullable)outNeutralValue { Stop(__func__); }
- (BOOL)hasCameraValue:(NSInteger * _Nullable)outCameraValue { Stop(__func__); }
@end

@implementation MERAWProcessingListElementParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name description:(nonnull NSString *)description elementID:(NSInteger)elementID { Stop(__func__); }
- (NSInteger)listElementID { Stop(__func__); }
@end

@implementation MERAWProcessingListParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description list:(nonnull NSArray<MERAWProcessingListElementParameter *> *)listElements initialValue:(NSInteger)initialValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description list:(nonnull NSArray<MERAWProcessingListElementParameter *> *)listElements initialValue:(NSInteger)initialValue neutralValue:(NSInteger)neutralValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description list:(nonnull NSArray<MERAWProcessingListElementParameter *> *)listElements initialValue:(NSInteger)initialValue cameraValue:(NSInteger)cameraValue { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name key:(nonnull NSString *)key description:(nonnull NSString *)description list:(nonnull NSArray<MERAWProcessingListElementParameter *> *)listElements initialValue:(NSInteger)initialValue neutralValue:(NSInteger)neutralValue cameraValue:(NSInteger)cameraValue { Stop(__func__); }
- (NSArray<MERAWProcessingListElementParameter *> *)listElements { Stop(__func__); }
- (NSInteger)initialValue { Stop(__func__); }
- (NSInteger)currentValue { Stop(__func__); }
- (void)setCurrentValue:(NSInteger)value { Stop(__func__); }
- (BOOL)hasNeutralValue:(NSInteger * _Nullable)outNeutralValue { Stop(__func__); }
- (BOOL)hasCameraValue:(NSInteger * _Nullable)outCameraValue { Stop(__func__); }
@end

@implementation MERAWProcessingParameter
- (NSString *)name { Stop(__func__); }
- (NSString *)key { Stop(__func__); }
- (NSString *)longDescription { Stop(__func__); }
- (BOOL)enabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation MERAWProcessingSubGroupParameter
- (nonnull instancetype)initWithName:(nonnull NSString *)name description:(nonnull NSString *)description parameters:(nonnull NSArray<MERAWProcessingParameter *> *)parameters { Stop(__func__); }
- (NSArray<MERAWProcessingParameter *> *)subGroupParameters { Stop(__func__); }
@end

@implementation MERAWProcessorPixelBufferManager
- (NSDictionary<NSString *,id> *)pixelBufferAttributes { Stop(__func__); }
- (void)setPixelBufferAttributes:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (CVPixelBufferRef _Nullable)createPixelBufferAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation MESampleCursorChunk
- (nonnull instancetype)initWithByteSource:(nonnull MEByteSource *)byteSource chunkStorageRange:(AVSampleCursorStorageRange)chunkStorageRange chunkInfo:(AVSampleCursorChunkInfo)chunkInfo sampleIndexWithinChunk:(CFIndex)sampleIndexWithinChunk { Stop(__func__); }
- (MEByteSource *)byteSource { Stop(__func__); }
- (AVSampleCursorStorageRange)chunkStorageRange { Stop(__func__); }
- (AVSampleCursorChunkInfo)chunkInfo { Stop(__func__); }
- (CFIndex)sampleIndexWithinChunk { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MESampleLocation
- (nonnull instancetype)initWithByteSource:(nonnull MEByteSource *)byteSource sampleLocation:(AVSampleCursorStorageRange)sampleLocation { Stop(__func__); }
- (AVSampleCursorStorageRange)sampleLocation { Stop(__func__); }
- (MEByteSource *)byteSource { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation METrackInfo
- (nonnull instancetype)initWithMediaType:(CMMediaType)mediaType trackID:(CMPersistentTrackID)trackID formatDescriptions:(nonnull NSArray *)formatDescriptions { Stop(__func__); }
- (CMMediaType)mediaType { Stop(__func__); }
- (CMPersistentTrackID)trackID { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (NSArray *)formatDescriptions { Stop(__func__); }
- (CMTimeScale)naturalTimescale { Stop(__func__); }
- (void)setNaturalTimescale:(CMTimeScale)value { Stop(__func__); }
- (NSArray<NSValue *> *)trackEdits { Stop(__func__); }
- (void)setTrackEdits:(NSArray<NSValue *> *)value { Stop(__func__); }
- (NSString *)extendedLanguageTag { Stop(__func__); }
- (void)setExtendedLanguageTag:(NSString *)value { Stop(__func__); }
- (CGSize)naturalSize { Stop(__func__); }
- (void)setNaturalSize:(CGSize)value { Stop(__func__); }
- (CGAffineTransform)preferredTransform { Stop(__func__); }
- (void)setPreferredTransform:(CGAffineTransform)value { Stop(__func__); }
- (Float32)nominalFrameRate { Stop(__func__); }
- (void)setNominalFrameRate:(Float32)value { Stop(__func__); }
- (BOOL)requiresFrameReordering { Stop(__func__); }
- (void)setRequiresFrameReordering:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MEVideoDecoderPixelBufferManager
- (NSDictionary<NSString *,id> *)pixelBufferAttributes { Stop(__func__); }
- (void)setPixelBufferAttributes:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (CVPixelBufferRef _Nullable)createPixelBufferAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)registerCustomPixelFormat:(nonnull NSDictionary<NSString *,id> *)customPixelFormat { Stop(__func__); }
@end
