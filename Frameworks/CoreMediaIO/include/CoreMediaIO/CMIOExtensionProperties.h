#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>

typedef NSString *CMIOExtensionProperty __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);

#ifdef __cplusplus
extern "C" {
#endif

extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyProviderName API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyProviderManufacturer API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceModel API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceIsSuspended API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceTransportType API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceLinkedCoreAudioDeviceUID API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceCanBeDefaultInputDevice API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceCanBeDefaultOutputDevice API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyDeviceLatency API_AVAILABLE(macos(14.4), macCatalyst(17.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamActiveFormatIndex API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamFrameDuration API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamMaxFrameDuration API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamSinkBufferQueueSize API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamSinkBuffersRequiredForStartup API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamSinkBufferUnderrunCount API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamSinkEndOfData API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern const CMIOExtensionProperty _Nonnull CMIOExtensionPropertyStreamLatency API_AVAILABLE(macos(14.4), macCatalyst(17.4)) API_UNAVAILABLE(ios, tvos, visionos);

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionPropertyAttributes<ObjectType> : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)propertyAttributesWithMinValue:(nullable ObjectType)minValue maxValue:(nullable ObjectType)maxValue validValues:(nullable NSArray<ObjectType> *)validValues readOnly:(BOOL)readOnly;
- (nonnull instancetype)initWithMinValue:(nullable ObjectType)minValue maxValue:(nullable ObjectType)maxValue validValues:(nullable NSArray<ObjectType> *)validValues readOnly:(BOOL)readOnly __attribute__((objc_designated_initializer));
@property (readonly, class) CMIOExtensionPropertyAttributes * _Nonnull readOnlyPropertyAttribute;
@property (readonly, copy, atomic, nullable) ObjectType minValue;
@property (readonly, copy, atomic, nullable) ObjectType maxValue;
@property (readonly, copy, atomic, nullable) NSArray<ObjectType> *validValues;
@property (readonly, getter=isReadOnly, atomic) BOOL readOnly;
@end

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionPropertyState<ObjectType> : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)propertyStateWithValue:(nullable ObjectType)value;
+ (nonnull instancetype)propertyStateWithValue:(nullable ObjectType)value attributes:(nullable CMIOExtensionPropertyAttributes<ObjectType> *)attributes;
- (nonnull instancetype)initWithValue:(nullable ObjectType)value;
- (nonnull instancetype)initWithValue:(nullable ObjectType)value attributes:(nullable CMIOExtensionPropertyAttributes<ObjectType> *)attributes __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) ObjectType value;
@property (readonly, atomic, strong, nullable) CMIOExtensionPropertyAttributes<ObjectType> *attributes;
@end

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionStreamCustomClockConfiguration : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)customClockConfigurationWithClockName:(nonnull NSString *)clockName sourceIdentifier:(nonnull NSUUID *)sourceIdentifier getTimeCallMinimumInterval:(CMTime)getTimeCallMinimumInterval numberOfEventsForRateSmoothing:(uint32_t)numberOfEventsForRateSmoothing numberOfAveragesForRateSmoothing:(uint32_t)numberOfAveragesForRateSmoothing;
- (nonnull instancetype)initWithClockName:(nonnull NSString *)clockName sourceIdentifier:(nonnull NSUUID *)sourceIdentifier getTimeCallMinimumInterval:(CMTime)getTimeCallMinimumInterval numberOfEventsForRateSmoothing:(uint32_t)numberOfEventsForRateSmoothing numberOfAveragesForRateSmoothing:(uint32_t)numberOfAveragesForRateSmoothing __attribute__((objc_designated_initializer));
@property (readonly, atomic, strong) NSString * _Nonnull clockName;
@property (readonly, atomic, strong) NSUUID * _Nonnull sourceIdentifier;
@property (readonly, atomic) CMTime getTimeCallMinimumInterval;
@property (readonly, atomic) uint32_t numberOfEventsForRateSmoothing;
@property (readonly, atomic) uint32_t numberOfAveragesForRateSmoothing;
@end

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionStreamFormat : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)streamFormatWithFormatDescription:(nonnull CMFormatDescriptionRef)formatDescription maxFrameDuration:(CMTime)maxFrameDuration minFrameDuration:(CMTime)minFrameDuration validFrameDurations:(nullable NSArray<NSDictionary *> *)validFrameDurations __attribute__((swift_private));
- (nonnull instancetype)initWithFormatDescription:(nonnull CMFormatDescriptionRef)formatDescription maxFrameDuration:(CMTime)maxFrameDuration minFrameDuration:(CMTime)minFrameDuration validFrameDurations:(nullable NSArray<NSDictionary *> *)validFrameDurations __attribute__((swift_private)) __attribute__((objc_designated_initializer));
@property (readonly, atomic, strong) __attribute__((NSObject)) CMFormatDescriptionRef _Nonnull formatDescription;
@property (readonly, atomic) CMTime minFrameDuration;
@property (readonly, atomic) CMTime maxFrameDuration;
@property (readonly, atomic, strong, nullable) NSArray<NSDictionary *> *validFrameDurations __attribute__((swift_private));
@end

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionScheduledOutput : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)scheduledOutputWithSequenceNumber:(uint64_t)sequenceNumber hostTimeInNanoseconds:(uint64_t)hostTimeInNanoseconds;
- (nonnull instancetype)initWithSequenceNumber:(uint64_t)sequenceNumber hostTimeInNanoseconds:(uint64_t)hostTimeInNanoseconds __attribute__((objc_designated_initializer));
@property (readonly, atomic) uint64_t sequenceNumber;
@property (readonly, atomic) uint64_t hostTimeInNanoseconds;
@end

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionClient : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, atomic) NSUUID * _Nonnull clientID;
@property (readonly, copy, atomic, nullable) NSString *signingID API_AVAILABLE(macos(13.0));
@property (readonly, atomic) pid_t pid;
@end

#ifdef __cplusplus
}
#endif
