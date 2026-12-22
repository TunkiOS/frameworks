#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMediaIO/CMIOExtensionProperties.h>

@class CMIOExtensionDevice;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const _Nonnull CMIOExtensionInfoDictionaryKey API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);
extern NSString *const _Nonnull CMIOExtensionMachServiceNameKey API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos);

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionProviderProperties : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)providerPropertiesWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary;
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertiesDictionary __attribute__((objc_designated_initializer));
@property (atomic, strong, nullable) NSString *name;
@property (atomic, strong, nullable) NSString *manufacturer;
- (void)setPropertyState:(nullable CMIOExtensionPropertyState *)propertyState forProperty:(nonnull CMIOExtensionProperty)property;
@property (copy, atomic) NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> * _Nonnull propertiesDictionary;
@end

API_AVAILABLE(macCatalyst(15.4), macos(12.3)) API_UNAVAILABLE(ios, tvos, visionos)
@protocol CMIOExtensionProviderSource <NSObject>
- (BOOL)connectClient:(nonnull CMIOExtensionClient *)client error:(NSError * _Nullable * _Nullable)outError __attribute__((swift_name("connect(to:)")));
- (void)disconnectClient:(nonnull CMIOExtensionClient *)client __attribute__((swift_name("disconnect(from:)")));
@property (readonly, copy, atomic) NSSet<CMIOExtensionProperty> * _Nonnull availableProperties;
- (nullable CMIOExtensionProviderProperties *)providerPropertiesForProperties:(nonnull NSSet<CMIOExtensionProperty> *)properties error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)setProviderProperties:(nonnull CMIOExtensionProviderProperties *)providerProperties error:(NSError * _Nullable * _Nullable)outError;
@end

API_AVAILABLE(macos(12.3), macCatalyst(15.4)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionProvider : NSObject
+ (void)startServiceWithProvider:(nonnull CMIOExtensionProvider *)provider __attribute__((swift_name("startService(provider:)")));
+ (void)stopServiceWithProvider:(nonnull CMIOExtensionProvider *)provider __attribute__((swift_name("stopService(provider:)"))) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4)) API_UNAVAILABLE(watchos, macCatalyst);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)providerWithSource:(nonnull id<CMIOExtensionProviderSource>)source clientQueue:(nullable dispatch_queue_t)clientQueue;
- (nonnull instancetype)initWithSource:(nonnull id<CMIOExtensionProviderSource>)source clientQueue:(nullable dispatch_queue_t)clientQueue __attribute__((objc_designated_initializer));
@property (readonly, atomic, weak) id<CMIOExtensionProviderSource> _Nullable source;
@property (readonly, atomic, strong) dispatch_queue_t _Nonnull clientQueue;
@property (readonly, copy, atomic) NSArray<CMIOExtensionClient *> * _Nonnull connectedClients;
@property (readonly, copy, atomic) NSArray<CMIOExtensionDevice *> * _Nonnull devices;
- (BOOL)addDevice:(nonnull CMIOExtensionDevice *)device error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)removeDevice:(nonnull CMIOExtensionDevice *)device error:(NSError * _Nullable * _Nullable)outError;
- (void)notifyPropertiesChanged:(nonnull NSDictionary<CMIOExtensionProperty,CMIOExtensionPropertyState *> *)propertyStates;
@end

API_AVAILABLE(macCatalyst(17.0), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos)
@interface CMIOExtensionProvider(SignalHandling)
+ (void)ignoreSIGTERM;
@end

#ifdef __cplusplus
}
#endif
