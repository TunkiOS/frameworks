#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@class QTTrack;

NS_ASSUME_NONNULL_BEGIN

/// Video.
QTKIT_EXTERN NSString * const QTMediaTypeVideo;
/// Sound.
QTKIT_EXTERN NSString * const QTMediaTypeSound;
/// Text.
QTKIT_EXTERN NSString * const QTMediaTypeText;
/// Media of no particular type.
QTKIT_EXTERN NSString * const QTMediaTypeBase;
/// MPEG, with pictures and sound in one stream.
QTKIT_EXTERN NSString * const QTMediaTypeMPEG;
/// Notes to be played.
QTKIT_EXTERN NSString * const QTMediaTypeMusic;
/// Time codes.
QTKIT_EXTERN NSString * const QTMediaTypeTimeCode;
/// Sprites.
QTKIT_EXTERN NSString * const QTMediaTypeSprite;
/// Flash.
QTKIT_EXTERN NSString * const QTMediaTypeFlash;
/// Other movies.
QTKIT_EXTERN NSString * const QTMediaTypeMovie;
/// Values that change with time.
QTKIT_EXTERN NSString * const QTMediaTypeTween;
/// QuickDraw 3D.
QTKIT_EXTERN NSString * const QTMediaType3D;
/// The shape of a player's window.
QTKIT_EXTERN NSString * const QTMediaTypeSkin;
/// QuickTime VR.
QTKIT_EXTERN NSString * const QTMediaTypeQTVR;
/// How to send another track over a network.
QTKIT_EXTERN NSString * const QTMediaTypeHint;
/// A stream from a network.
QTKIT_EXTERN NSString * const QTMediaTypeStream;
/// Several kinds of media in one stream.
QTKIT_EXTERN NSString * const QTMediaTypeMuxed;
/// Quartz Composer.
QTKIT_EXTERN NSString * const QTMediaTypeQuartzComposer;
/// Subtitles.
QTKIT_EXTERN NSString * const QTMediaTypeSubtitle;
/// Closed captions.
QTKIT_EXTERN NSString * const QTMediaTypeClosedCaption;
/// It can be seen.
QTKIT_EXTERN NSString * const QTMediaCharacteristicVisual;
/// It can be heard.
QTKIT_EXTERN NSString * const QTMediaCharacteristicAudio;
/// It can draw to a video device.
QTKIT_EXTERN NSString * const QTMediaCharacteristicCanSendVideo;
/// It has actions.
QTKIT_EXTERN NSString * const QTMediaCharacteristicProvidesActions;
/// It doesn't play from a start to an end.
QTKIT_EXTERN NSString * const QTMediaCharacteristicNonLinear;
/// It can go from picture to picture.
QTKIT_EXTERN NSString * const QTMediaCharacteristicCanStep;
/// It lasts no particular time.
QTKIT_EXTERN NSString * const QTMediaCharacteristicHasNoDuration;
/// It has the shape of a player's window.
QTKIT_EXTERN NSString * const QTMediaCharacteristicHasSkinData;
/// It takes keys.
QTKIT_EXTERN NSString * const QTMediaCharacteristicProvidesKeyFocus;
/// It has a number of pictures a second.
QTKIT_EXTERN NSString * const QTMediaCharacteristicHasVideoFrameRate;
/// When the media was made, a date.
QTKIT_EXTERN NSString * const QTMediaCreationTimeAttribute;
/// How long the media is, a time in a value.
QTKIT_EXTERN NSString * const QTMediaDurationAttribute;
/// When the media was last changed, a date.
QTKIT_EXTERN NSString * const QTMediaModificationTimeAttribute;
/// How many samples the media has, a number.
QTKIT_EXTERN NSString * const QTMediaSampleCountAttribute;
/// How well the media suits playing, a number.
QTKIT_EXTERN NSString * const QTMediaQualityAttribute;
/// How many units of the media's time make a second, a number.
QTKIT_EXTERN NSString * const QTMediaTimeScaleAttribute;
/// The media's type, one of the `QTMediaType` constants.
QTKIT_EXTERN NSString * const QTMediaTypeAttribute;

/// The samples a track is made of.
@interface QTMedia : NSObject
/// The track the media is in.
- (nullable QTTrack *)track;
/// Every attribute the media has a value for.
- (NSDictionary *)mediaAttributes;
/// Sets several attributes.
- (void)setMediaAttributes:(nullable NSDictionary *)attributes;
/// The value of an attribute, or nil without one.
- (nullable id)attributeForKey:(NSString *)attributeKey;
/// Sets an attribute. One that can't be set is left as it is.
- (void)setAttribute:(nullable id)value forKey:(NSString *)attributeKey;
/// Whether the media has a characteristic, one of the `QTMediaCharacteristic` constants.
- (BOOL)hasCharacteristic:(NSString *)characteristic;
@end

NS_ASSUME_NONNULL_END
