#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCInputNames.h>
#import <GameController/GCPhysicalInputElement.h>
#import <GameController/GCButtonElement.h>
#import <GameController/GCAxisElement.h>
#import <GameController/GCSwitchElement.h>
#import <GameController/GCDirectionPadElement.h>

@protocol GCDevice;

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of a device at one moment.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCDevicePhysicalInputState <NSObject>
/// The device.
@property (readonly, weak) id<GCDevice> _Nullable device;
/// When something last changed, in seconds since the device was started.
@property (readonly) NSTimeInterval lastEventTimestamp;
/// How many seconds the last change took to get here.
@property (readonly) NSTimeInterval lastEventLatency;
/// All parts.
@property (readonly) GCPhysicalInputElementCollection<NSString<GCPhysicalInputElementName> *,id<GCPhysicalInputElement>> *elements __attribute__((swift_private));
/// The buttons.
@property (readonly) GCPhysicalInputElementCollection<NSString<GCButtonElementName> *,id<GCButtonElement>> *buttons __attribute__((swift_private));
/// The axes.
@property (readonly) GCPhysicalInputElementCollection<NSString<GCAxisElementName> *,id<GCAxisElement>> *axes __attribute__((swift_private));
/// The switches.
@property (readonly) GCPhysicalInputElementCollection<NSString<GCSwitchElementName> *,id<GCSwitchElement>> *switches __attribute__((swift_private));
/// The direction pads and sticks.
@property (readonly) GCPhysicalInputElementCollection<NSString<GCDirectionPadElementName> *,id<GCDirectionPadElement>> *dpads __attribute__((swift_private));
/// The part with a name.
- (__kindof id<GCPhysicalInputElement> _Nullable)objectForKeyedSubscript:(nonnull NSString *)key;
@end

#ifdef __cplusplus
}
#endif
