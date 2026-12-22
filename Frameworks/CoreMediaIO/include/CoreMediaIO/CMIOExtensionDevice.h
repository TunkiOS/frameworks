#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMediaIO/CMIOExtensionProperties.h>

@class CMIOExtensionStream;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionDeviceProperties : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)devicePropertiesWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary;
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary __attribute__((objc_designated_initializer));
@property (atomic, strong, nullable) NSString *model;
@property (atomic, strong, nullable) NSNumber *suspended __attribute__((swift_private));
@property (atomic, strong, nullable) NSNumber *transportType __attribute__((swift_private));
@property (atomic, strong, nullable) NSString *linkedCoreAudioDeviceUID;
- (void)setPropertyState:(nullable CMIOExtensionPropertyState *)propertyState forProperty:(nonnull CMIOExtensionProperty)property;
@property (copy, atomic) NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> * _Nonnull propertiesDictionary;
@end

API_AVAILABLE(macCatalyst(15.4), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos)
@protocol CMIOExtensionDeviceSource <NSObject>
@property (readonly, copy, atomic) NSSet<CMIOExtensionProperty> * _Nonnull availableProperties;
- (nullable CMIOExtensionDeviceProperties *)devicePropertiesForProperties:(nonnull NSSet<CMIOExtensionProperty> *)properties error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)setDeviceProperties:(nonnull CMIOExtensionDeviceProperties *)deviceProperties error:(NSError * _Nullable * _Nullable)outError;
@end

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionDevice : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)deviceWithLocalizedName:(nonnull NSString *)localizedName deviceID:(nonnull NSUUID *)deviceID legacyDeviceID:(nullable NSString *)legacyDeviceID source:(nonnull id<CMIOExtensionDeviceSource>)source;
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName deviceID:(nonnull NSUUID *)deviceID legacyDeviceID:(nullable NSString *)legacyDeviceID source:(nonnull id<CMIOExtensionDeviceSource>)source __attribute__((objc_designated_initializer));
+ (nonnull instancetype)deviceWithLocalizedName:(nonnull NSString *)localizedName deviceID:(nonnull NSUUID *)deviceID source:(nonnull id<CMIOExtensionDeviceSource>)source API_UNAVAILABLE(macos);
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName deviceID:(nonnull NSUUID *)deviceID source:(nonnull id<CMIOExtensionDeviceSource>)source API_UNAVAILABLE(macos);
@property (readonly, copy, atomic) NSString * _Nonnull localizedName;
@property (readonly, copy, atomic) NSUUID * _Nonnull deviceID;
@property (readonly, copy, atomic) NSString * _Nonnull legacyDeviceID;
@property (readonly, atomic, weak) id<CMIOExtensionDeviceSource> _Nullable source;
@property (readonly, copy, atomic) NSArray<CMIOExtensionStream *> * _Nonnull streams;
- (BOOL)addStream:(nonnull CMIOExtensionStream *)stream error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)removeStream:(nonnull CMIOExtensionStream *)stream error:(NSError * _Nullable * _Nullable)outError;
- (void)notifyPropertiesChanged:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertyStates;
@end

#ifdef __cplusplus
}
#endif
