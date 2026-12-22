// Placeholder bodies for what DeviceDiscoveryExtension declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <DeviceDiscoveryExtension/DeviceDiscoveryExtension.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Network\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "DeviceDiscoveryExtension: %s is not implemented\n", name);
    abort();
}

NSString * _Nonnull DDDeviceCategoryToString(DDDeviceCategory inValue) { Stop(__func__); }
NSString * _Nonnull DDDeviceMediaPlaybackStateToString(DDDeviceMediaPlaybackState inValue) { Stop(__func__); }
NSString * _Nonnull DDDeviceProtocolToString(DDDeviceProtocol inValue) { Stop(__func__); }
NSString * _Nonnull DDDeviceStateToString(DDDeviceState inValue) { Stop(__func__); }
NSString * _Nonnull DDEventTypeToString(DDEventType inValue) { Stop(__func__); }

@implementation DDDevice
- (nonnull instancetype)initWithDisplayName:(nonnull NSString *)displayName category:(DDDeviceCategory)category protocolType:(nonnull UTType *)protocolType identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (DDDeviceSupports)deviceSupports { Stop(__func__); }
- (void)setDeviceSupports:(DDDeviceSupports)value { Stop(__func__); }
- (NSUUID *)bluetoothIdentifier { Stop(__func__); }
- (void)setBluetoothIdentifier:(NSUUID *)value { Stop(__func__); }
- (DDDeviceCategory)category { Stop(__func__); }
- (void)setCategory:(DDDeviceCategory)value { Stop(__func__); }
- (NSString *)displayImageName { Stop(__func__); }
- (void)setDisplayImageName:(NSString *)value { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (void)setDisplayName:(NSString *)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
- (DDDeviceMediaPlaybackState)mediaPlaybackState { Stop(__func__); }
- (void)setMediaPlaybackState:(DDDeviceMediaPlaybackState)value { Stop(__func__); }
- (NSString *)mediaContentTitle { Stop(__func__); }
- (void)setMediaContentTitle:(NSString *)value { Stop(__func__); }
- (NSString *)mediaContentSubtitle { Stop(__func__); }
- (void)setMediaContentSubtitle:(NSString *)value { Stop(__func__); }
- (nw_endpoint_t)networkEndpoint { Stop(__func__); }
- (void)setNetworkEndpoint:(nw_endpoint_t)value { Stop(__func__); }
- (DDDeviceProtocol)protocol { Stop(__func__); }
- (void)setProtocol:(DDDeviceProtocol)value { Stop(__func__); }
- (UTType *)protocolType { Stop(__func__); }
- (void)setProtocolType:(UTType *)value { Stop(__func__); }
- (DDDeviceState)state { Stop(__func__); }
- (void)setState:(DDDeviceState)value { Stop(__func__); }
- (NSString *)SSID { Stop(__func__); }
- (void)setSSID:(NSString *)value { Stop(__func__); }
- (BOOL)supportsGrouping { Stop(__func__); }
- (void)setSupportsGrouping:(BOOL)value { Stop(__func__); }
- (NSData *)txtRecordData { Stop(__func__); }
- (void)setTxtRecordData:(NSData *)value { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (void)setUrl:(NSURL *)value { Stop(__func__); }
- (NSString *)wifiAwareServiceName { Stop(__func__); }
- (void)setWifiAwareServiceName:(NSString *)value { Stop(__func__); }
- (DDDeviceWiFiAwareServiceRole)wifiAwareServiceRole { Stop(__func__); }
- (void)setWifiAwareServiceRole:(DDDeviceWiFiAwareServiceRole)value { Stop(__func__); }
- (NSString *)wifiAwareModelName { Stop(__func__); }
- (void)setWifiAwareModelName:(NSString *)value { Stop(__func__); }
- (NSString *)wifiAwareVendorName { Stop(__func__); }
- (void)setWifiAwareVendorName:(NSString *)value { Stop(__func__); }
@end

@implementation DDDeviceEvent
- (nonnull instancetype)initWithEventType:(DDEventType)type device:(nonnull DDDevice *)device { Stop(__func__); }
- (DDDevice *)device { Stop(__func__); }
- (DDEventType)eventType { Stop(__func__); }
@end

@implementation DDDiscoverySession
- (void)reportEvent:(nonnull DDDeviceEvent *)inEvent { Stop(__func__); }
@end
