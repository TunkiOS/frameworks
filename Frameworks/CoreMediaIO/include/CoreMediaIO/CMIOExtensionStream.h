#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMediaIO/CMIOExtensionProperties.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMIOExtensionStreamDirection : NSInteger;
typedef enum CMIOExtensionStreamDirection CMIOExtensionStreamDirection;

enum __attribute__((swift_name("CMIOExtensionStream.Direction"))) API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos) CMIOExtensionStreamDirection : NSInteger {
    CMIOExtensionStreamDirectionSource = 0,
    CMIOExtensionStreamDirectionSink = 1
};
enum __attribute__((enum_extensibility(open))) CMIOExtensionStreamClockType : NSInteger;
typedef enum CMIOExtensionStreamClockType CMIOExtensionStreamClockType;

enum __attribute__((swift_name("CMIOExtensionStream.ClockType"))) API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos) CMIOExtensionStreamClockType : NSInteger {
    CMIOExtensionStreamClockTypeHostTime = 0,
    CMIOExtensionStreamClockTypeLinkedCoreAudioDeviceUID = 1,
    CMIOExtensionStreamClockTypeCustom = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CMIOExtensionStreamDiscontinuityFlags : uint32_t;
typedef enum CMIOExtensionStreamDiscontinuityFlags CMIOExtensionStreamDiscontinuityFlags;

enum __attribute__((swift_name("CMIOExtensionStream.DiscontinuityFlags"))) API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos) CMIOExtensionStreamDiscontinuityFlags : uint32_t {
    CMIOExtensionStreamDiscontinuityFlagNone = 0,
    CMIOExtensionStreamDiscontinuityFlagUnknown = (1L << 0),
    CMIOExtensionStreamDiscontinuityFlagTime = (1L << 1),
    CMIOExtensionStreamDiscontinuityFlagSampleDropped = (1L << 6)
};

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionStreamProperties : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)streamPropertiesWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary;
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary __attribute__((objc_designated_initializer));
@property (atomic, strong, nullable) NSNumber *activeFormatIndex __attribute__((swift_private));
@property (atomic, strong, nullable) NSDictionary *frameDuration __attribute__((swift_private));
@property (atomic, strong, nullable) NSDictionary *maxFrameDuration __attribute__((swift_private));
@property (atomic, strong, nullable) NSNumber *sinkBufferQueueSize __attribute__((swift_private));
@property (atomic, strong, nullable) NSNumber *sinkBuffersRequiredForStartup __attribute__((swift_private));
@property (atomic, strong, nullable) NSNumber *sinkBufferUnderrunCount __attribute__((swift_private));
@property (atomic, strong, nullable) NSNumber *sinkEndOfData __attribute__((swift_private));
- (void)setPropertyState:(nullable CMIOExtensionPropertyState *)propertyState forProperty:(nonnull CMIOExtensionProperty)property;
@property (copy, atomic) NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> * _Nonnull propertiesDictionary;
@end

API_AVAILABLE(macCatalyst(15.4), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos)
@protocol CMIOExtensionStreamSource <NSObject>
@property (readonly, atomic) NSArray<CMIOExtensionStreamFormat *> * _Nonnull formats;
@property (readonly, copy, atomic) NSSet<CMIOExtensionProperty> * _Nonnull availableProperties;
- (nullable CMIOExtensionStreamProperties *)streamPropertiesForProperties:(nonnull NSSet<CMIOExtensionProperty> *)properties error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)setStreamProperties:(nonnull CMIOExtensionStreamProperties *)streamProperties error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)authorizedToStartStreamForClient:(nonnull CMIOExtensionClient *)client;
- (BOOL)startStreamAndReturnError:(NSError * _Nullable * _Nullable)outError;
- (BOOL)stopStreamAndReturnError:(NSError * _Nullable * _Nullable)outError;
@end

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionStream : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)streamWithLocalizedName:(nonnull NSString *)localizedName streamID:(nonnull NSUUID *)streamID direction:(CMIOExtensionStreamDirection)direction clockType:(CMIOExtensionStreamClockType)clockType source:(nonnull id<CMIOExtensionStreamSource>)source;
+ (nonnull instancetype)streamWithLocalizedName:(nonnull NSString *)localizedName streamID:(nonnull NSUUID *)streamID direction:(CMIOExtensionStreamDirection)direction customClockConfiguration:(nonnull CMIOExtensionStreamCustomClockConfiguration *)customClockConfiguration source:(nonnull id<CMIOExtensionStreamSource>)source;
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName streamID:(nonnull NSUUID *)streamID direction:(CMIOExtensionStreamDirection)direction clockType:(CMIOExtensionStreamClockType)clockType source:(nonnull id<CMIOExtensionStreamSource>)source;
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName streamID:(nonnull NSUUID *)streamID direction:(CMIOExtensionStreamDirection)direction customClockConfiguration:(nonnull CMIOExtensionStreamCustomClockConfiguration *)customClockConfiguration source:(nonnull id<CMIOExtensionStreamSource>)source;
@property (readonly, copy, atomic) NSString * _Nonnull localizedName;
@property (readonly, copy, atomic) NSUUID * _Nonnull streamID;
@property (readonly, atomic) CMIOExtensionStreamDirection direction;
@property (readonly, atomic) CMIOExtensionStreamClockType clockType;
@property (readonly, atomic, strong, nullable) CMIOExtensionStreamCustomClockConfiguration *customClockConfiguration;
@property (readonly, atomic, weak) id<CMIOExtensionStreamSource> _Nullable source;
@property (readonly, copy, atomic) NSArray<CMIOExtensionClient *> * _Nonnull streamingClients;
- (void)notifyPropertiesChanged:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertyStates;
- (void)sendSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer discontinuity:(CMIOExtensionStreamDiscontinuityFlags)discontinuity hostTimeInNanoseconds:(uint64_t)hostTimeInNanoseconds;
- (void)consumeSampleBufferFromClient:(nonnull CMIOExtensionClient *)client completionHandler:(nonnull void (^)(CMSampleBufferRef _Nullable, uint64_t, CMIOExtensionStreamDiscontinuityFlags, BOOL, NSError * _Nullable))completionHandler;
- (void)notifyScheduledOutputChanged:(nonnull CMIOExtensionScheduledOutput *)scheduledOutput;
@end

#ifdef __cplusplus
}
#endif
