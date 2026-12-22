#import <CoreAudio/CoreAudioTypes.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTTime.h>

@class QTFormatDescription;

NS_ASSUME_NONNULL_BEGIN

/// The SMPTE time the samples were recorded with.
QTKIT_EXTERN NSString * const QTSampleBufferSMPTETimeAttribute;
/// When the samples were recorded.
QTKIT_EXTERN NSString * const QTSampleBufferDateRecordedAttribute;
/// The host time at which the samples were captured.
QTKIT_EXTERN NSString * const QTSampleBufferHostTimeAttribute;
/// Why a scene starts at these samples, as one of the two values below.
QTKIT_EXTERN NSString * const QTSampleBufferSceneChangeTypeAttribute;
/// The device marked a new scene.
QTKIT_EXTERN NSString * const QTSampleBufferExplicitSceneChange;
/// The device's time stamps jump here.
QTKIT_EXTERN NSString * const QTSampleBufferTimeStampDiscontinuitySceneChange;

/// What an audio buffer list must be like.
typedef NSUInteger QTSampleBufferAudioBufferListOptions;
enum {
    /// The sound starts on a 16-byte boundary, as audio units need.
    QTSampleBufferAudioBufferListOptionAssure16ByteAlignment = 1,
};

/// Samples of media, with their format and times.
@interface QTSampleBuffer : NSObject
/// The samples' data. Raises an exception once the samples have been freed.
- (nullable void *)bytesForAllSamples;
/// The number of bytes of all the samples. Raises an exception once they have been freed.
- (NSUInteger)lengthForAllSamples;
/// The format of the samples.
- (nullable QTFormatDescription *)formatDescription;
/// How long the samples last.
- (QTTime)duration;
/// When the samples are decoded.
- (QTTime)decodeTime;
/// When the samples are shown or heard.
- (QTTime)presentationTime;
/// How many samples there are.
- (NSUInteger)numberOfSamples;
/// Everything else known of the samples, under the keys above.
- (NSDictionary *)sampleBufferAttributes;
/// What is known under one key, or nil. Key-value coding reads the same keys.
- (nullable id)attributeForKey:(NSString *)key;
@end

/// Control over the samples' memory, which is freed when the use count falls to zero.
@interface QTSampleBuffer (QTSampleBuffer_UseCount)
/// The number of uses. A new buffer has one.
- (NSUInteger)sampleUseCount;
/// Keeps the samples' memory until a matching decrement.
- (void)incrementSampleUseCount;
/// Ends one use of the samples' memory.
- (void)decrementSampleUseCount;
@end

/// Samples of sound, as Core Audio reads them.
@interface QTSampleBuffer (QTAudioSampleBuffer)
/// The sound as a buffer list that is valid as long as the samples are.
- (nullable AudioBufferList *)audioBufferListWithOptions:(QTSampleBufferAudioBufferListOptions)options;
/// Describes a range of packets, for sound whose packets differ in size. Returns NO for any other.
- (BOOL)getAudioStreamPacketDescriptions:(AudioStreamPacketDescription *)audioStreamPacketDescriptions inRange:(NSRange)range;
@end

NS_ASSUME_NONNULL_END
