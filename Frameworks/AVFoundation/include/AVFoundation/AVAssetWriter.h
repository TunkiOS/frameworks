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

/// How far a writer is.
enum AVAssetWriterStatus : NSInteger {
    /// It wasn't started.
    AVAssetWriterStatusUnknown = 0,
    /// It takes samples.
    AVAssetWriterStatusWriting = 1,
    /// The file is there.
    AVAssetWriterStatusCompleted = 2,
    /// It went wrong.
    AVAssetWriterStatusFailed = 3,
    /// It was stopped.
    AVAssetWriterStatusCancelled = 4
};
@class AVAssetWriterInternal;

/// Writes samples into a new file.
API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriter : NSObject {
@private
    AVAssetWriterInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for a file, or nil with the reason.
+ (nullable instancetype)assetWriterWithURL:(nonnull NSURL *)outputURL fileType:(nonnull AVFileType)outputFileType error:(NSError * _Nullable * _Nullable)outError;
/// Makes one for a file, or nil with the reason.
- (nullable instancetype)initWithURL:(nonnull NSURL *)outputURL fileType:(nonnull AVFileType)outputFileType error:(NSError * _Nullable * _Nullable)outError __attribute__((objc_designated_initializer));
/// Makes one that gives its file to a delegate. That isn't offered here.
- (nonnull instancetype)initWithContentType:(nonnull UTType *)outputContentType __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Where the file is written.
@property (readonly, copy, nonatomic) NSURL * _Nonnull outputURL;
/// What kind of file is written.
@property (readonly, copy, nonatomic) AVFileType _Nonnull outputFileType;
/// The types of tracks that the file can have.
@property (readonly, nonatomic) NSArray<AVMediaType> * _Nonnull availableMediaTypes;
/// How far it is.
@property (readonly) AVAssetWriterStatus status;
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nullable) NSError *error;
/// What the file says about itself. Can only be set before the start.
@property (copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata;
/// Whether the file begins with its index, so that it can be played while it arrives.
@property (nonatomic) BOOL shouldOptimizeForNetworkUse;
/// The folder for files that are only needed while it works.
@property (copy, nonatomic, nullable) NSURL *directoryForTemporaryFiles API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Where samples go in.
@property (readonly, nonatomic) NSArray<AVAssetWriterInput *> * _Nonnull inputs;
/// Whether the file can have a track with some settings.
- (BOOL)canApplyOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings forMediaType:(nonnull AVMediaType)mediaType;
/// Whether an input fits.
- (BOOL)canAddInput:(nonnull AVAssetWriterInput *)input;
/// Adds an input. Only before the start.
- (void)addInput:(nonnull AVAssetWriterInput *)input API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Begins the file. NO if it can't, and the error says why.
- (BOOL)startWriting API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Says which time of the samples is the start of the file.
- (void)startSessionAtSourceTime:(CMTime)startTime;
/// Says at which time of the samples the file ends. What comes later is left out.
- (void)endSessionAtSourceTime:(CMTime)endTime;
/// Stops, and deletes the file.
- (void)cancelWriting;
/// Finishes the file. The caller waits for it.
- (BOOL)finishWriting API_DEPRECATED("No longer supported.", macos(10.7, 10.9), ios(4.1, 6.0), tvos(9.0, 9.0)) API_UNAVAILABLE(watchos, visionos);
/// Finishes the file, and calls back.
- (void)finishWritingWithCompletionHandler:(nonnull void (^)(void))handler API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// What only some kinds of files have.
API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriter(AVAssetWriterFileTypeSpecificProperties)
/// How often a movie file is brought up to date, so that it is of use if the program stops. Invalid is never.
@property (nonatomic) CMTime movieFragmentInterval;
/// When that happens for the first time.
@property (nonatomic) CMTime initialMovieFragmentInterval API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The number of the first fragment.
@property (nonatomic) NSInteger initialMovieFragmentSequenceNumber API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether fragments of several files fit together.
@property (nonatomic) BOOL producesCombinableFragments API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How long the file will be with all fragments.
@property (nonatomic) CMTime overallDurationHint;
/// The time scale of the movie as a whole. Zero chooses one.
@property (nonatomic) CMTimeScale movieTimeScale API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetWriterInputGroup;

/// Tracks that are alternatives.
API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriter(AVAssetWriterInputGroups)
/// Whether a group fits.
- (BOOL)canAddInputGroup:(nonnull AVAssetWriterInputGroup *)inputGroup API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Adds a group, whose inputs were added before.
- (void)addInputGroup:(nonnull AVAssetWriterInputGroup *)inputGroup API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The groups.
@property (readonly, nonatomic, nonnull) NSArray<AVAssetWriterInputGroup *> *inputGroups API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetWriterInputGroupInternal;

/// Inputs whose tracks are alternatives.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriterInputGroup : AVMediaSelectionGroup {
@private
    AVAssetWriterInputGroupInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for some inputs, and which of them is played at first.
+ (nonnull instancetype)assetWriterInputGroupWithInputs:(nonnull NSArray<AVAssetWriterInput *> *)inputs defaultInput:(nullable AVAssetWriterInput *)defaultInput;
/// Makes one for some inputs, and which of them is played at first.
- (nonnull instancetype)initWithInputs:(nonnull NSArray<AVAssetWriterInput *> *)inputs defaultInput:(nullable AVAssetWriterInput *)defaultInput __attribute__((objc_designated_initializer));
/// The inputs.
@property (readonly, nonatomic) NSArray<AVAssetWriterInput *> * _Nonnull inputs;
/// The one that is played at first, or nil.
@property (readonly, nonatomic, nullable) AVAssetWriterInput *defaultInput;
@end

@protocol AVAssetWriterDelegate;

/// Giving the file to a delegate in parts. Not offered here.
API_AVAILABLE(ios(4.1), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWriter(AVAssetWriterSegmentation)
/// How long a part should be. Kept, but not used here.
@property (nonatomic) CMTime preferredOutputSegmentInterval API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Where the first part starts. Kept, but not used here.
@property (nonatomic) CMTime initialSegmentStartTime API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The rules the parts follow. Kept, but not used here.
@property (copy, nonatomic, nullable) AVFileTypeProfile outputFileTypeProfile API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Who would get the parts.
@property (weak, nullable) id<AVAssetWriterDelegate> delegate API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Ends the part that is being written. Does nothing here.
- (void)flushSegment API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Gets a file in parts.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVAssetWriterDelegate <NSObject>
@optional
/// A part is done, with what is known about it.
- (void)assetWriter:(nonnull AVAssetWriter *)writer didOutputSegmentData:(nonnull NSData *)segmentData segmentType:(AVAssetSegmentType)segmentType segmentReport:(nullable AVAssetSegmentReport *)segmentReport;
/// A part is done.
- (void)assetWriter:(nonnull AVAssetWriter *)writer didOutputSegmentData:(nonnull NSData *)segmentData segmentType:(AVAssetSegmentType)segmentType;
@end

/// Storage that is set aside for recording.
@interface AVAssetWriter(AVAssetWriterProVideoStorage)
/// Whether there is such storage. Never here.
@property (readonly, getter=isProVideoStorageSupported, nonatomic) BOOL proVideoStorageSupported API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether it is used. Can only be set to NO.
@property (nonatomic) BOOL usesProVideoStorage API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
