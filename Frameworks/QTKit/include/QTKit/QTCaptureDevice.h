#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// Posted when a device is connected.
QTKIT_EXTERN NSString * const QTCaptureDeviceWasConnectedNotification;
/// Posted when a device is gone, after it was closed.
QTKIT_EXTERN NSString * const QTCaptureDeviceWasDisconnectedNotification;
/// Posted just before a device's formats change.
QTKIT_EXTERN NSString * const QTCaptureDeviceFormatDescriptionsWillChangeNotification;
/// Posted just after a device's formats changed.
QTKIT_EXTERN NSString * const QTCaptureDeviceFormatDescriptionsDidChangeNotification;
/// Posted just before an attribute changes. User info has its key.
QTKIT_EXTERN NSString * const QTCaptureDeviceAttributeWillChangeNotification;
/// Posted just after an attribute changed. User info has its key.
QTKIT_EXTERN NSString * const QTCaptureDeviceAttributeDidChangeNotification;
/// User info: the key of the attribute that changes.
QTKIT_EXTERN NSString * const QTCaptureDeviceChangedAttributeKey;
/// Whether the device gives nothing for now, as a camera that is covered. Read-only.
QTKIT_EXTERN NSString * const QTCaptureDeviceSuspendedAttribute;
/// The devices that are part of the same thing, as an array of capture devices. Read-only.
QTKIT_EXTERN NSString * const QTCaptureDeviceLinkedDevicesAttribute;
/// The sources the device can take its media from, as dictionaries with the two keys below. Read-only.
QTKIT_EXTERN NSString * const QTCaptureDeviceAvailableInputSourcesAttribute;
/// The identifier of the source it takes its media from.
QTKIT_EXTERN NSString * const QTCaptureDeviceInputSourceIdentifierAttribute;
/// A source's identifier.
QTKIT_EXTERN NSString * const QTCaptureDeviceInputSourceIdentifierKey;
/// A source's name, to show in a list.
QTKIT_EXTERN NSString * const QTCaptureDeviceInputSourceLocalizedDisplayNameKey;
/// How a tape moves, as a dictionary with the two keys below.
QTKIT_EXTERN NSString * const QTCaptureDeviceAVCTransportControlsAttribute;
/// Whether the tape plays, as one of the modes below.
QTKIT_EXTERN NSString * const QTCaptureDeviceAVCTransportControlsPlaybackModeKey;
/// How fast it moves, as one of the speeds below.
QTKIT_EXTERN NSString * const QTCaptureDeviceAVCTransportControlsSpeedKey;

/// Whether a tape plays.
typedef NSUInteger QTCaptureDeviceAVCTransportControlsPlaybackMode;
enum {
    /// It is wound, or stands still.
    QTCaptureDeviceAVCTransportControlsNotPlayingMode = 0,
    /// It plays.
    QTCaptureDeviceAVCTransportControlsPlayingMode = 1,
};

/// How fast a tape moves, and which way.
typedef NSInteger QTCaptureDeviceAVCTransportControlsSpeed;
enum {
    /// Backward as fast as it goes.
    QTCaptureDeviceAVCTransportControlsFastestReverseSpeed = -19000,
    /// Backward very fast.
    QTCaptureDeviceAVCTransportControlsVeryFastReverseSpeed = -16000,
    /// Backward fast.
    QTCaptureDeviceAVCTransportControlsFastReverseSpeed = -13000,
    /// Backward at the usual speed.
    QTCaptureDeviceAVCTransportControlsNormalReverseSpeed = -10000,
    /// Backward slowly.
    QTCaptureDeviceAVCTransportControlsSlowReverseSpeed = -7000,
    /// Backward very slowly.
    QTCaptureDeviceAVCTransportControlsVerySlowReverseSpeed = -4000,
    /// Backward as slowly as it goes.
    QTCaptureDeviceAVCTransportControlsSlowestReverseSpeed = -1000,
    /// It stands still.
    QTCaptureDeviceAVCTransportControlsStoppedSpeed = 0,
    /// Forward as slowly as it goes.
    QTCaptureDeviceAVCTransportControlsSlowestForwardSpeed = 1000,
    /// Forward very slowly.
    QTCaptureDeviceAVCTransportControlsVerySlowForwardSpeed = 4000,
    /// Forward slowly.
    QTCaptureDeviceAVCTransportControlsSlowForwardSpeed = 7000,
    /// Forward at the usual speed.
    QTCaptureDeviceAVCTransportControlsNormalForwardSpeed = 10000,
    /// Forward fast.
    QTCaptureDeviceAVCTransportControlsFastForwardSpeed = 13000,
    /// Forward very fast.
    QTCaptureDeviceAVCTransportControlsVeryFastForwardSpeed = 16000,
    /// Forward as fast as it goes.
    QTCaptureDeviceAVCTransportControlsFastestForwardSpeed = 19000,
};

/// A camera, a microphone or a tape deck. Each has one object as long as the program runs.
@interface QTCaptureDevice : NSObject <NSCoding>
/// The devices that are connected.
+ (NSArray *)inputDevices;
/// Those of them with a type of media.
+ (NSArray *)inputDevicesWithMediaType:(NSString *)mediaType;
/// The one the user would expect for a type of media, or nil if there is none.
+ (nullable QTCaptureDevice *)defaultInputDeviceWithMediaType:(NSString *)mediaType;
/// The device with an identifier, if it is or was connected since the program started.
+ (nullable QTCaptureDevice *)deviceWithUniqueID:(NSString *)deviceUniqueID NS_SWIFT_NAME(device(uniqueID:));
/// An identifier that it has each time it is connected to this computer.
- (nullable NSString *)uniqueID;
/// An identifier that all devices of its model have.
- (nullable NSString *)modelUniqueID;
/// Its name, to show in a list.
- (NSString *)localizedDisplayName;
/// The format of each stream of media it gives.
- (NSArray *)formatDescriptions;
/// Whether it gives a type of media.
- (BOOL)hasMediaType:(NSString *)mediaType;
/// All the attributes it has, with their values.
- (NSDictionary *)deviceAttributes;
/// Sets several attributes. If one can't be set, none is, and an exception is raised.
- (void)setDeviceAttributes:(NSDictionary *)deviceAttributes;
/// Whether an attribute can't be set, or the device doesn't have it.
- (BOOL)attributeIsReadOnly:(NSString *)attributeKey;
/// An attribute, or nil if the device doesn't have it. Key-value coding reads the same keys.
- (nullable id)attributeForKey:(NSString *)attributeKey;
/// Sets an attribute. Raises an exception for one that is read-only or that the device doesn't have.
- (void)setAttribute:(nullable id)attribute forKey:(NSString *)attributeKey;
/// Whether it is connected.
- (BOOL)isConnected;
/// Whether another program keeps it to itself.
- (BOOL)isInUseByAnotherApplication;
/// Whether this program has it open.
- (BOOL)isOpen;
/// Takes it for this program. Each time must be matched by a `close`. It fails if the device is gone or in use, or if
/// the user doesn't let the program use it.
- (BOOL)open:(NSError **)errorPtr;
/// Ends one `open:`. With the last the device is let go.
- (void)close;
@end

NS_ASSUME_NONNULL_END
