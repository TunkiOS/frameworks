#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreMedia/CMSampleBuffer.h>
#import <CoreMedia/CMFormatDescription.h>
#import <CoreMedia/CMTimeRange.h>

@class MEFileInfo;
@class METrackInfo;
@class MEHEVCDependencyInfo;
@class MESampleCursorChunk;
@class MESampleLocation;
@class MEEstimatedSampleLocation;
@class MEByteSource;
@protocol METrackReader;
@protocol MESampleCursor;
@protocol MEFormatReader;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MEFileInfoFragmentsStatus : NSInteger;
typedef enum MEFileInfoFragmentsStatus MEFileInfoFragmentsStatus;

enum __attribute__((swift_name("MEFileInfo.FragmentsStatus"))) API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) MEFileInfoFragmentsStatus : NSInteger {
    MEFileInfoCouldNotContainFragments = 0,
    MEFileInfoContainsFragments = 1,
    MEFileInfoCouldContainButDoesNotContainFragments = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MEFormatReaderParseAdditionalFragmentsStatus : NSUInteger;
typedef enum MEFormatReaderParseAdditionalFragmentsStatus MEFormatReaderParseAdditionalFragmentsStatus;

enum API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) MEFormatReaderParseAdditionalFragmentsStatus : NSUInteger {
    MEFormatReaderParseAdditionalFragmentsStatusSizeIncreased = 1 << 0,
    MEFormatReaderParseAdditionalFragmentsStatusFragmentAdded = 1 << 1,
    MEFormatReaderParseAdditionalFragmentsStatusFragmentsComplete = 1 << 2
};

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MEFormatReaderInstantiationOptions : NSObject <NSCopying>
@property (readonly, nonatomic) BOOL allowIncrementalFragmentParsing;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol MEFormatReaderExtension <NSObject>
- (nonnull instancetype)init;
- (id<MEFormatReader> _Nullable)formatReaderWithByteSource:(nonnull MEByteSource *)primaryByteSource options:(MEFormatReaderInstantiationOptions * _Nullable)options error:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol MEFormatReader <NSObject>
- (void)loadFileInfoWithCompletionHandler:(nonnull void (^)(MEFileInfo * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("fileInfo()")));
- (void)loadMetadataWithCompletionHandler:(nonnull void (^)(NSArray<AVMetadataItem *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("metadata()")));
- (void)loadTrackReadersWithCompletionHandler:(nonnull void (^)(NSArray<id<METrackReader>> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("trackReaders()")));
@optional
- (void)parseAdditionalFragmentsWithCompletionHandler:(nonnull void (^)(MEFormatReaderParseAdditionalFragmentsStatus, NSError * _Nullable))completionHandler __attribute__((swift_async_name("parseAdditionalFragments()")));
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MEFileInfo : NSObject <NSCopying>
@property (nonatomic) CMTime duration;
@property (nonatomic) MEFileInfoFragmentsStatus fragmentsStatus;
@property (copy, nonatomic, nullable) NSString *sidecarFileName API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (copy, nonatomic) NSArray<NSString *> *constituentFileNames API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol METrackReader <NSObject>
- (void)loadTrackInfoWithCompletionHandler:(nonnull void (^)(METrackInfo * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("trackInfo()")));
- (void)generateSampleCursorAtPresentationTimeStamp:(CMTime)presentationTimeStamp completionHandler:(nonnull void (^)(id<MESampleCursor> _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("sampleCursor(atPresentationTimeStamp:)")));
- (void)generateSampleCursorAtFirstSampleInDecodeOrderWithCompletionHandler:(nonnull void (^)(id<MESampleCursor> _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("sampleCursorAtFirstSampleInDecodeOrder()")));
- (void)generateSampleCursorAtLastSampleInDecodeOrderWithCompletionHandler:(nonnull void (^)(id<MESampleCursor> _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("sampleCursorAtLastSampleInDecodeOrder()")));
@optional
- (void)loadUneditedDurationWithCompletionHandler:(nonnull void (^)(CMTime, NSError * _Nullable))completionHandler __attribute__((swift_async_name("uneditedDuration()")));
- (void)loadTotalSampleDataLengthWithCompletionHandler:(nonnull void (^)(int64_t, NSError * _Nullable))completionHandler __attribute__((swift_async_name("totalSampleDataLength()")));
- (void)loadEstimatedDataRateWithCompletionHandler:(nonnull void (^)(Float32, NSError * _Nullable))completionHandler __attribute__((swift_async_name("estimatedDataRate()")));
- (void)loadMetadataWithCompletionHandler:(nonnull void (^)(NSArray<AVMetadataItem *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("metadata()")));
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface METrackInfo : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithMediaType:(CMMediaType)mediaType trackID:(CMPersistentTrackID)trackID formatDescriptions:(nonnull NSArray *)formatDescriptions __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly, nonatomic) CMMediaType mediaType;
@property (readonly, nonatomic) CMPersistentTrackID trackID;
@property (getter=isEnabled, nonatomic) BOOL enabled;
@property (readonly, copy, nonatomic) NSArray *formatDescriptions __attribute__((swift_private));
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface METrackInfo(OptionalProperties)
@property (nonatomic) CMTimeScale naturalTimescale;
@property (copy, nonatomic, nullable) NSArray<NSValue *> *trackEdits __attribute__((swift_private));
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface METrackInfo(LanguageTagOptionalProperties)
@property (copy, nonatomic, nullable) NSString *extendedLanguageTag;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface METrackInfo(VideoSpecificOptionalProperties)
@property (nonatomic) CGSize naturalSize;
@property (nonatomic) CGAffineTransform preferredTransform;
@property (nonatomic) Float32 nominalFrameRate;
@property (nonatomic) BOOL requiresFrameReordering;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol MESampleCursor <NSObject, NSCopying>
@property (readonly, nonatomic) CMTime presentationTimeStamp;
@property (readonly, nonatomic) CMTime decodeTimeStamp;
@property (readonly, nonatomic) CMTime currentSampleDuration;
@property (readonly, nonatomic, nullable) CMFormatDescriptionRef currentSampleFormatDescription;
- (void)stepInDecodeOrderByCount:(int64_t)stepCount completionHandler:(nonnull void (^)(int64_t, NSError * _Nullable))completionHandler __attribute__((swift_name("stepInDecodeOrder(by:completionHandler:)")));
- (void)stepInPresentationOrderByCount:(int64_t)stepCount completionHandler:(nonnull void (^)(int64_t, NSError * _Nullable))completionHandler __attribute__((swift_name("stepInPresentationOrder(by:completionHandler:)")));
- (void)stepByDecodeTime:(CMTime)deltaDecodeTime completionHandler:(nonnull void (^)(CMTime, BOOL, NSError * _Nullable))completionHandler __attribute__((swift_name("stepByDecodeTime(_:completionHandler:)")));
- (void)stepByPresentationTime:(CMTime)deltaPresentationTime completionHandler:(nonnull void (^)(CMTime, BOOL, NSError * _Nullable))completionHandler __attribute__((swift_name("stepByPresentationTime(_:completionHandler:)")));
@optional
@property (readonly, nonatomic) AVSampleCursorSyncInfo syncInfo;
@property (readonly, nonatomic) AVSampleCursorDependencyInfo dependencyInfo;
@property (readonly, copy, nonatomic) MEHEVCDependencyInfo * _Nonnull hevcDependencyInfo;
@property (readonly, nonatomic) CMTime decodeTimeOfLastSampleReachableByForwardSteppingThatIsAlreadyLoadedByByteSource;
- (BOOL)samplesWithEarlierDTSsMayHaveLaterPTSsThanCursor:(nonnull id<MESampleCursor>)cursor __attribute__((swift_name("samplesWithEarlierDTSsMayHaveLaterPTSs(than:)")));
- (BOOL)samplesWithLaterDTSsMayHaveEarlierPTSsThanCursor:(nonnull id<MESampleCursor>)cursor __attribute__((swift_name("samplesWithLaterDTSsMayHaveEarlierPTSs(than:)")));
- (MESampleCursorChunk * _Nullable)chunkDetailsReturningError:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("chunkDetails()")));
- (MESampleLocation * _Nullable)sampleLocationReturningError:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("sampleLocation()")));
- (MEEstimatedSampleLocation * _Nullable)estimatedSampleLocationReturningError:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("estimatedSampleLocation()")));
- (BOOL)refineSampleLocation:(AVSampleCursorStorageRange)estimatedSampleLocation refinementData:(nonnull const uint8_t *)refinementData refinementDataLength:(size_t)refinementDataLength refinedLocation:(AVSampleCursorStorageRange * _Nonnull)refinedLocationOut error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("refineSampleLocation(_:refinementData:refinementDataLength:refinedLocation:)")));
- (void)loadSampleBufferContainingSamplesToEndCursor:(nullable id<MESampleCursor>)endSampleCursor completionHandler:(nonnull void (^)(CMSampleBufferRef _Nullable, NSError * _Nullable))completionHandler __attribute__((swift_name("loadSampleBufferContainingSamples(to:completionHandler:)")));
- (void)loadPostDecodeProcessingMetadataWithCompletionHandler:(nonnull void (^)(NSDictionary<NSString *,id> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("postDecodeProcessingMetadata()")));
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MESampleCursorChunk : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithByteSource:(nonnull MEByteSource *)byteSource chunkStorageRange:(AVSampleCursorStorageRange)chunkStorageRange chunkInfo:(AVSampleCursorChunkInfo)chunkInfo sampleIndexWithinChunk:(CFIndex)sampleIndexWithinChunk __attribute__((objc_designated_initializer));
@property (readonly, retain, nonatomic) MEByteSource * _Nonnull byteSource;
@property (readonly, nonatomic) AVSampleCursorStorageRange chunkStorageRange;
@property (readonly, nonatomic) AVSampleCursorChunkInfo chunkInfo;
@property (readonly, nonatomic) CFIndex sampleIndexWithinChunk;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MESampleLocation : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithByteSource:(nonnull MEByteSource *)byteSource sampleLocation:(AVSampleCursorStorageRange)sampleLocation __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVSampleCursorStorageRange sampleLocation;
@property (readonly, retain, nonatomic) MEByteSource * _Nonnull byteSource;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MEEstimatedSampleLocation : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithByteSource:(nonnull MEByteSource *)byteSource estimatedSampleLocation:(AVSampleCursorStorageRange)estimatedSampleLocation refinementDataLocation:(AVSampleCursorStorageRange)refinementDataLocation __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) AVSampleCursorStorageRange estimatedSampleLocation;
@property (readonly, nonatomic) AVSampleCursorStorageRange refinementDataLocation;
@property (readonly, retain, nonatomic) MEByteSource * _Nonnull byteSource;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MEHEVCDependencyInfo : NSObject <NSCopying>
@property (getter=hasTemporalSubLayerAccess, nonatomic) BOOL temporalSubLayerAccess;
@property (getter=hasStepwiseTemporalSubLayerAccess, nonatomic) BOOL stepwiseTemporalSubLayerAccess;
@property (nonatomic) int16_t syncSampleNALUnitType;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MEHEVCDependencyInfo(HEVCTemporalLevelInfo)
@property (nonatomic) int16_t temporalLevel;
@property (nonatomic) int16_t profileSpace;
@property (nonatomic) int16_t tierFlag;
@property (nonatomic) int16_t profileIndex;
@property (copy, nonatomic, nullable) NSData *profileCompatibilityFlags;
@property (copy, nonatomic, nullable) NSData *constraintIndicatorFlags;
@property (nonatomic) int16_t levelIndex;
@end

API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface MEByteSource : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSString * _Nonnull fileName;
@property (readonly, nonatomic, nullable) UTType *contentType;
@property (readonly, nonatomic) int64_t fileLength;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull relatedFileNamesInSameDirectory;
- (void)readDataOfLength:(size_t)length fromOffset:(int64_t)offset toDestination:(nonnull void *)dest completionHandler:(nonnull void (^)(size_t, NSError * _Nullable))completionHandler NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (void)readDataOfLength:(size_t)length fromOffset:(int64_t)offset completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("read(length:from:completionHandler:)")));
- (BOOL)readDataOfLength:(size_t)length fromOffset:(int64_t)offset toDestination:(nonnull void *)dest bytesRead:(nonnull size_t *)bytesReadOut error:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (int64_t)availableLengthAtOffset:(int64_t)offset __attribute__((swift_name("availableLength(at:)")));
- (MEByteSource * _Nullable)byteSourceForRelatedFileName:(nonnull NSString *)fileName error:(NSError * _Nullable * _Nullable)errorOut __attribute__((swift_name("byteSourceForRelatedFileName(_:)")));
@end

#ifdef __cplusplus
}
#endif
