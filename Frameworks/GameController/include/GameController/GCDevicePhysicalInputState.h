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

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCDevicePhysicalInputState <NSObject>
@property (readonly, weak) id<GCDevice> _Nullable device;
@property (readonly) NSTimeInterval lastEventTimestamp;
@property (readonly) NSTimeInterval lastEventLatency;
@property (readonly) GCPhysicalInputElementCollection<NSString<GCPhysicalInputElementName> *,id<GCPhysicalInputElement>> *elements __attribute__((swift_private));
@property (readonly) GCPhysicalInputElementCollection<NSString<GCButtonElementName> *,id<GCButtonElement>> *buttons __attribute__((swift_private));
@property (readonly) GCPhysicalInputElementCollection<NSString<GCAxisElementName> *,id<GCAxisElement>> *axes __attribute__((swift_private));
@property (readonly) GCPhysicalInputElementCollection<NSString<GCSwitchElementName> *,id<GCSwitchElement>> *switches __attribute__((swift_private));
@property (readonly) GCPhysicalInputElementCollection<NSString<GCDirectionPadElementName> *,id<GCDirectionPadElement>> *dpads __attribute__((swift_private));
- (__kindof id<GCPhysicalInputElement> _Nullable)objectForKeyedSubscript:(nonnull NSString *)key;
@end

#ifdef __cplusplus
}
#endif
