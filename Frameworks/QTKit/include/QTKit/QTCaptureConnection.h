#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@class QTFormatDescription;

NS_ASSUME_NONNULL_BEGIN

QTKIT_EXTERN NSString * const QTCaptureConnectionFormatDescriptionWillChangeNotification;
QTKIT_EXTERN NSString * const QTCaptureConnectionFormatDescriptionDidChangeNotification;
QTKIT_EXTERN NSString * const QTCaptureConnectionAttributeWillChangeNotification;
QTKIT_EXTERN NSString * const QTCaptureConnectionAttributeDidChangeNotification;
QTKIT_EXTERN NSString * const QTCaptureConnectionChangedAttributeKey;
QTKIT_EXTERN NSString * const QTCaptureConnectionAudioAveragePowerLevelsAttribute;
QTKIT_EXTERN NSString * const QTCaptureConnectionAudioPeakHoldLevelsAttribute;
QTKIT_EXTERN NSString * const QTCaptureConnectionAudioMasterVolumeAttribute;
QTKIT_EXTERN NSString * const QTCaptureConnectionAudioVolumesAttribute;
QTKIT_EXTERN NSString * const QTCaptureConnectionEnabledAudioChannelsAttribute;

@interface QTCaptureConnection : NSObject
- (id)owner;
- (nullable NSString *)mediaType;
- (nullable QTFormatDescription *)formatDescription;
- (BOOL)isEnabled;
- (void)setEnabled:(BOOL)enabled;
- (NSDictionary *)connectionAttributes;
- (void)setConnectionAttributes:(NSDictionary *)connectionAttributes;
- (BOOL)attributeIsReadOnly:(NSString *)attributeKey;
- (nullable id)attributeForKey:(NSString *)attributeKey;
- (void)setAttribute:(nullable id)attribute forKey:(NSString *)key;
@end

NS_ASSUME_NONNULL_END
