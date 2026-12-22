#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@class QTFormatDescription;

NS_ASSUME_NONNULL_BEGIN

/// Posted just before a connection's format changes.
QTKIT_EXTERN NSString * const QTCaptureConnectionFormatDescriptionWillChangeNotification;
/// Posted just after a connection's format changed.
QTKIT_EXTERN NSString * const QTCaptureConnectionFormatDescriptionDidChangeNotification;
/// Posted just before an attribute is set. User info has its key.
QTKIT_EXTERN NSString * const QTCaptureConnectionAttributeWillChangeNotification;
/// Posted just after an attribute was set. User info has its key.
QTKIT_EXTERN NSString * const QTCaptureConnectionAttributeDidChangeNotification;
/// User info: the key of the attribute that changes.
QTKIT_EXTERN NSString * const QTCaptureConnectionChangedAttributeKey;
/// How loud each channel is, as an array of numbers in decibels. Read-only.
QTKIT_EXTERN NSString * const QTCaptureConnectionAudioAveragePowerLevelsAttribute;
/// The loudest each channel was of late, as an array of numbers in decibels. Read-only.
QTKIT_EXTERN NSString * const QTCaptureConnectionAudioPeakHoldLevelsAttribute;
/// How loud all channels are made, as a number: 1 leaves them as they are.
QTKIT_EXTERN NSString * const QTCaptureConnectionAudioMasterVolumeAttribute;
/// How loud each channel is made, as an array of numbers.
QTKIT_EXTERN NSString * const QTCaptureConnectionAudioVolumesAttribute;
/// The channels that are heard, as an index set: all at first.
QTKIT_EXTERN NSString * const QTCaptureConnectionEnabledAudioChannelsAttribute;

/// A stream of media between a session and one of its inputs or outputs.
@interface QTCaptureConnection : NSObject
/// The input or the output the connection is of.
- (id)owner;
/// The type of the media, as one of the `QTMediaType` constants.
- (nullable NSString *)mediaType;
/// The format of what goes through, or nil if it isn't known yet.
- (nullable QTFormatDescription *)formatDescription;
/// Whether media goes through. It does at first.
- (BOOL)isEnabled;
/// Lets media through, or stops it.
- (void)setEnabled:(BOOL)enabled;
/// All the attributes with their values. Only connections for sound have any.
- (NSDictionary *)connectionAttributes;
/// Sets several attributes. If one can't be set, none is, and an exception is raised.
- (void)setConnectionAttributes:(NSDictionary *)connectionAttributes;
/// Whether an attribute can't be set, or doesn't exist.
- (BOOL)attributeIsReadOnly:(NSString *)attributeKey;
/// An attribute, or nil if there is none for the key. Key-value coding reads the same keys.
- (nullable id)attributeForKey:(NSString *)attributeKey;
/// Sets an attribute. Raises an exception for one that is read-only or doesn't exist.
- (void)setAttribute:(nullable id)attribute forKey:(NSString *)key;
@end

NS_ASSUME_NONNULL_END
