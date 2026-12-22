#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

QTKIT_EXTERN NSString * const QTCaptureDeviceWasConnectedNotification;
QTKIT_EXTERN NSString * const QTCaptureDeviceWasDisconnectedNotification;
QTKIT_EXTERN NSString * const QTCaptureDeviceFormatDescriptionsWillChangeNotification;
QTKIT_EXTERN NSString * const QTCaptureDeviceFormatDescriptionsDidChangeNotification;
QTKIT_EXTERN NSString * const QTCaptureDeviceAttributeWillChangeNotification;
QTKIT_EXTERN NSString * const QTCaptureDeviceAttributeDidChangeNotification;
QTKIT_EXTERN NSString * const QTCaptureDeviceChangedAttributeKey;
QTKIT_EXTERN NSString * const QTCaptureDeviceSuspendedAttribute;
QTKIT_EXTERN NSString * const QTCaptureDeviceLinkedDevicesAttribute;
QTKIT_EXTERN NSString * const QTCaptureDeviceAvailableInputSourcesAttribute;
QTKIT_EXTERN NSString * const QTCaptureDeviceInputSourceIdentifierAttribute;
QTKIT_EXTERN NSString * const QTCaptureDeviceInputSourceIdentifierKey;
QTKIT_EXTERN NSString * const QTCaptureDeviceInputSourceLocalizedDisplayNameKey;
QTKIT_EXTERN NSString * const QTCaptureDeviceAVCTransportControlsAttribute;
QTKIT_EXTERN NSString * const QTCaptureDeviceAVCTransportControlsPlaybackModeKey;
QTKIT_EXTERN NSString * const QTCaptureDeviceAVCTransportControlsSpeedKey;

typedef NSUInteger QTCaptureDeviceAVCTransportControlsPlaybackMode;
enum {
    QTCaptureDeviceAVCTransportControlsNotPlayingMode = 0,
    QTCaptureDeviceAVCTransportControlsPlayingMode = 1,
};

typedef NSInteger QTCaptureDeviceAVCTransportControlsSpeed;
enum {
    QTCaptureDeviceAVCTransportControlsFastestReverseSpeed = -19000,
    QTCaptureDeviceAVCTransportControlsVeryFastReverseSpeed = -16000,
    QTCaptureDeviceAVCTransportControlsFastReverseSpeed = -13000,
    QTCaptureDeviceAVCTransportControlsNormalReverseSpeed = -10000,
    QTCaptureDeviceAVCTransportControlsSlowReverseSpeed = -7000,
    QTCaptureDeviceAVCTransportControlsVerySlowReverseSpeed = -4000,
    QTCaptureDeviceAVCTransportControlsSlowestReverseSpeed = -1000,
    QTCaptureDeviceAVCTransportControlsStoppedSpeed = 0,
    QTCaptureDeviceAVCTransportControlsSlowestForwardSpeed = 1000,
    QTCaptureDeviceAVCTransportControlsVerySlowForwardSpeed = 4000,
    QTCaptureDeviceAVCTransportControlsSlowForwardSpeed = 7000,
    QTCaptureDeviceAVCTransportControlsNormalForwardSpeed = 10000,
    QTCaptureDeviceAVCTransportControlsFastForwardSpeed = 13000,
    QTCaptureDeviceAVCTransportControlsVeryFastForwardSpeed = 16000,
    QTCaptureDeviceAVCTransportControlsFastestForwardSpeed = 19000,
};

@interface QTCaptureDevice : NSObject <NSCoding>
+ (NSArray *)inputDevices;
+ (NSArray *)inputDevicesWithMediaType:(NSString *)mediaType;
+ (nullable QTCaptureDevice *)defaultInputDeviceWithMediaType:(NSString *)mediaType;
+ (nullable QTCaptureDevice *)deviceWithUniqueID:(NSString *)deviceUniqueID;
- (nullable NSString *)uniqueID;
- (nullable NSString *)modelUniqueID;
- (NSString *)localizedDisplayName;
- (NSArray *)formatDescriptions;
- (BOOL)hasMediaType:(NSString *)mediaType;
- (NSDictionary *)deviceAttributes;
- (void)setDeviceAttributes:(NSDictionary *)deviceAttributes;
- (BOOL)attributeIsReadOnly:(NSString *)attributeKey;
- (nullable id)attributeForKey:(NSString *)attributeKey;
- (void)setAttribute:(nullable id)attribute forKey:(NSString *)attributeKey;
- (BOOL)isConnected;
- (BOOL)isInUseByAnotherApplication;
- (BOOL)isOpen;
- (BOOL)open:(NSError **)errorPtr;
- (void)close;
@end

NS_ASSUME_NONNULL_END
