#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@class QTTrack;

NS_ASSUME_NONNULL_BEGIN

QTKIT_EXTERN NSString * const QTMediaTypeVideo;
QTKIT_EXTERN NSString * const QTMediaTypeSound;
QTKIT_EXTERN NSString * const QTMediaTypeText;
QTKIT_EXTERN NSString * const QTMediaTypeBase;
QTKIT_EXTERN NSString * const QTMediaTypeMPEG;
QTKIT_EXTERN NSString * const QTMediaTypeMusic;
QTKIT_EXTERN NSString * const QTMediaTypeTimeCode;
QTKIT_EXTERN NSString * const QTMediaTypeSprite;
QTKIT_EXTERN NSString * const QTMediaTypeFlash;
QTKIT_EXTERN NSString * const QTMediaTypeMovie;
QTKIT_EXTERN NSString * const QTMediaTypeTween;
QTKIT_EXTERN NSString * const QTMediaType3D;
QTKIT_EXTERN NSString * const QTMediaTypeSkin;
QTKIT_EXTERN NSString * const QTMediaTypeQTVR;
QTKIT_EXTERN NSString * const QTMediaTypeHint;
QTKIT_EXTERN NSString * const QTMediaTypeStream;
QTKIT_EXTERN NSString * const QTMediaTypeMuxed;
QTKIT_EXTERN NSString * const QTMediaTypeQuartzComposer;
QTKIT_EXTERN NSString * const QTMediaTypeSubtitle;
QTKIT_EXTERN NSString * const QTMediaTypeClosedCaption;
QTKIT_EXTERN NSString * const QTMediaCharacteristicVisual;
QTKIT_EXTERN NSString * const QTMediaCharacteristicAudio;
QTKIT_EXTERN NSString * const QTMediaCharacteristicCanSendVideo;
QTKIT_EXTERN NSString * const QTMediaCharacteristicProvidesActions;
QTKIT_EXTERN NSString * const QTMediaCharacteristicNonLinear;
QTKIT_EXTERN NSString * const QTMediaCharacteristicCanStep;
QTKIT_EXTERN NSString * const QTMediaCharacteristicHasNoDuration;
QTKIT_EXTERN NSString * const QTMediaCharacteristicHasSkinData;
QTKIT_EXTERN NSString * const QTMediaCharacteristicProvidesKeyFocus;
QTKIT_EXTERN NSString * const QTMediaCharacteristicHasVideoFrameRate;
QTKIT_EXTERN NSString * const QTMediaCreationTimeAttribute;
QTKIT_EXTERN NSString * const QTMediaDurationAttribute;
QTKIT_EXTERN NSString * const QTMediaModificationTimeAttribute;
QTKIT_EXTERN NSString * const QTMediaSampleCountAttribute;
QTKIT_EXTERN NSString * const QTMediaQualityAttribute;
QTKIT_EXTERN NSString * const QTMediaTimeScaleAttribute;
QTKIT_EXTERN NSString * const QTMediaTypeAttribute;

@interface QTMedia : NSObject
- (nullable QTTrack *)track;
- (NSDictionary *)mediaAttributes;
- (void)setMediaAttributes:(nullable NSDictionary *)attributes;
- (nullable id)attributeForKey:(NSString *)attributeKey;
- (void)setAttribute:(nullable id)value forKey:(NSString *)attributeKey;
- (BOOL)hasCharacteristic:(NSString *)characteristic;
@end

NS_ASSUME_NONNULL_END
