#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// A sound's stream format, as a value of an `AudioStreamBasicDescription`.
QTKIT_EXTERN NSString * const QTFormatDescriptionAudioStreamBasicDescriptionAttribute;
/// Data the sound's decoder needs.
QTKIT_EXTERN NSString * const QTFormatDescriptionAudioMagicCookieAttribute;
/// Where the channels play, as data of an `AudioChannelLayout`.
QTKIT_EXTERN NSString * const QTFormatDescriptionAudioChannelLayoutAttribute;
/// The size of the clean part of a picture, with its pixels made square.
QTKIT_EXTERN NSString * const QTFormatDescriptionVideoCleanApertureDisplaySizeAttribute;
/// The size of the whole picture, with its pixels made square.
QTKIT_EXTERN NSString * const QTFormatDescriptionVideoProductionApertureDisplaySizeAttribute;
/// The size of a picture as it is encoded, in pixels.
QTKIT_EXTERN NSString * const QTFormatDescriptionVideoEncodedPixelsSizeAttribute;

/// The format of media: its kind, its codec, and what its samples look like.
@interface QTFormatDescription : NSObject
/// The kind of media, as one of the `QTMediaType` constants.
- (nullable NSString *)mediaType;
/// The four-character code of the codec.
- (UInt32)formatType;
/// A line about the format to show people.
- (nullable NSString *)localizedFormatSummary;
/// The format as a QuickTime sample description, in the machine's byte order.
- (nullable NSData *)quickTimeSampleDescription;
/// Everything the format says, under the keys above.
- (NSDictionary *)formatDescriptionAttributes;
/// What the format says under one key, or nil. Key-value coding reads the same keys.
- (nullable id)attributeForKey:(NSString *)key;
/// Whether two descriptions are of the same format.
- (BOOL)isEqualToFormatDescription:(QTFormatDescription *)formatDescription;
@end

NS_ASSUME_NONNULL_END
