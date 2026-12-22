#pragma once
#include <os/availability.h>
#include <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AXHearingDeviceEar : NSUInteger;
typedef enum AXHearingDeviceEar AXHearingDeviceEar;

enum API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos) __attribute__((swift_name("AXMFiHearingDevice.Ear"))) AXHearingDeviceEar : NSUInteger {
    AXHearingDeviceEarNone = 0,
    AXHearingDeviceEarLeft = 1 << 1,
    AXHearingDeviceEarRight = 1 << 2,
    AXHearingDeviceEarBoth = AXHearingDeviceEarLeft | AXHearingDeviceEarRight
};
#else

enum API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos) __attribute__((swift_name("AXMFiHearingDevice.Ear"))) {
    AXHearingDeviceEarNone = 0,
    AXHearingDeviceEarLeft = 1 << 1,
    AXHearingDeviceEarRight = 1 << 2,
    AXHearingDeviceEarBoth = AXHearingDeviceEarLeft | AXHearingDeviceEarRight
};
#endif
#ifdef __OBJC__
__attribute__((visibility("default"))) extern AXHearingDeviceEar AXMFiHearingDeviceStreamingEar(void) API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos) __attribute__((swift_name("AXMFiHearingDevice.streamingEar()")));
#else
__attribute__((visibility("default"))) extern int AXMFiHearingDeviceStreamingEar(void) API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos) __attribute__((swift_name("AXMFiHearingDevice.streamingEar()")));
#endif
__attribute__((visibility("default"))) extern const NSNotificationName AXMFiHearingDeviceStreamingEarDidChangeNotification API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos) __attribute__((swift_name("AXMFiHearingDevice.streamingEarDidChangeNotification")));
__attribute__((visibility("default"))) extern BOOL AXSupportsBidirectionalAXMFiHearingDeviceStreaming(void) API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos) __attribute__((swift_name("AXMFiHearingDevice.supportsBidirectionalStreaming()")));
#ifdef __OBJC__
__attribute__((visibility("default"))) extern NSArray<NSUUID *> * _Nonnull AXMFiHearingDevicePairedUUIDs(void) API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos) __attribute__((swift_name("AXMFiHearingDevice.pairedDeviceIdentifiers()")));
#endif
__attribute__((visibility("default"))) extern const NSNotificationName AXMFiHearingDevicePairedUUIDsDidChangeNotification API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos) __attribute__((swift_name("AXMFiHearingDevice.pairedUUIDsDidChangeNotification")));

#ifdef __cplusplus
}
#endif
