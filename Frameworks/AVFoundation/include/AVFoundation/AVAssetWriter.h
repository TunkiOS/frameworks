#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVMediaSelectionGroup.h>
#import <AVFoundation/AVAssetSegmentReport.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMBase.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMSampleBuffer.h>
#import <UniformTypeIdentifiers/UTType.h>

@class AVAssetWriterInput;
@class AVMetadataItem;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAssetWriterStatus : NSInteger;
typedef enum AVAssetWriterStatus AVAssetWriterStatus;

enum AVAssetWriterStatus : NSInteger {
    AVAssetWriterStatusUnknown = 0,
    AVAssetWriterStatusWriting = 1,
    AVAssetWriterStatusCompleted = 2,
    AVAssetWriterStatusFailed = 3,
    AVAssetWriterStatusCancelled = 4
};
@class AVAssetWriterInternal;

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriter : NSObject {
@private
    AVAssetWriterInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable instancetype)assetWriterWithURL:(nonnull NSURL *)outputURL fileType:(nonnull AVFileType)outputFileType error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithURL:(nonnull NSURL *)outputURL fileType:(nonnull AVFileType)outputFileType error:(NSError * _Nullable * _Nullable)outError __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithContentType:(nonnull UTType *)outputContentType __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy, nonatomic) NSURL * _Nonnull outputURL;
@property (readonly, copy, nonatomic) AVFileType _Nonnull outputFileType;
@property (readonly, nonatomic) NSArray<AVMediaType> * _Nonnull availableMediaTypes;
@property (readonly) AVAssetWriterStatus status;
@property (readonly, nullable) NSError *error;
@property (copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata;
@property (nonatomic) BOOL shouldOptimizeForNetworkUse;
@property (copy, nonatomic, nullable) NSURL *directoryForTemporaryFiles API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSArray<AVAssetWriterInput *> * _Nonnull inputs;
- (BOOL)canApplyOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings forMediaType:(nonnull AVMediaType)mediaType;
- (BOOL)canAddInput:(nonnull AVAssetWriterInput *)input;
- (void)addInput:(nonnull AVAssetWriterInput *)input API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)startWriting API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)startSessionAtSourceTime:(CMTime)startTime;
- (void)endSessionAtSourceTime:(CMTime)endTime;
- (void)cancelWriting;
- (BOOL)finishWriting API_DEPRECATED("No longer supported.", macos(10.7, 10.9), ios(4.1, 6.0), tvos(9.0, 9.0)) API_UNAVAILABLE(watchos, visionos);
- (void)finishWritingWithCompletionHandler:(nonnull void (^)(void))handler API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriter(AVAssetWriterFileTypeSpecificProperties)
@property (nonatomic) CMTime movieFragmentInterval;
@property (nonatomic) CMTime initialMovieFragmentInterval API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) NSInteger initialMovieFragmentSequenceNumber API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL producesCombinableFragments API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CMTime overallDurationHint;
@property (nonatomic) CMTimeScale movieTimeScale API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetWriterInputGroup;

API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriter(AVAssetWriterInputGroups)
- (BOOL)canAddInputGroup:(nonnull AVAssetWriterInputGroup *)inputGroup API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)addInputGroup:(nonnull AVAssetWriterInputGroup *)inputGroup API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSArray<AVAssetWriterInputGroup *> *inputGroups API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetWriterInputGroupInternal;

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInputGroup : AVMediaSelectionGroup {
@private
    AVAssetWriterInputGroupInternal *_internal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)assetWriterInputGroupWithInputs:(nonnull NSArray<AVAssetWriterInput *> *)inputs defaultInput:(nullable AVAssetWriterInput *)defaultInput;
- (nonnull instancetype)initWithInputs:(nonnull NSArray<AVAssetWriterInput *> *)inputs defaultInput:(nullable AVAssetWriterInput *)defaultInput __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSArray<AVAssetWriterInput *> * _Nonnull inputs;
@property (readonly, nonatomic, nullable) AVAssetWriterInput *defaultInput;
@end

@protocol AVAssetWriterDelegate;

API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriter(AVAssetWriterSegmentation)
@property (nonatomic) CMTime preferredOutputSegmentInterval API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CMTime initialSegmentStartTime API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) AVFileTypeProfile outputFileTypeProfile API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (weak, nullable) id<AVAssetWriterDelegate> delegate API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)flushSegment API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVAssetWriterDelegate <NSObject>
@optional
- (void)assetWriter:(nonnull AVAssetWriter *)writer didOutputSegmentData:(nonnull NSData *)segmentData segmentType:(AVAssetSegmentType)segmentType segmentReport:(nullable AVAssetSegmentReport *)segmentReport;
- (void)assetWriter:(nonnull AVAssetWriter *)writer didOutputSegmentData:(nonnull NSData *)segmentData segmentType:(AVAssetSegmentType)segmentType;
@end

@interface AVAssetWriter(AVAssetWriterProVideoStorage)
@property (readonly, getter=isProVideoStorageSupported, nonatomic) BOOL proVideoStorageSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) BOOL usesProVideoStorage API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
