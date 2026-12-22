#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <IOBluetooth/objc/IOBluetoothDevice.h>
#import <IOBluetooth/objc/IOBluetoothSDPServiceRecord.h>
#import <IOBluetoothUI/IOBluetoothUIUserLib.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface IOBluetoothServiceBrowserController : NSWindowController
+ (IOBluetoothServiceBrowserController *)serviceBrowserController:(IOBluetoothServiceBrowserControllerOptions)inOptions API_UNAVAILABLE(ios);
+ (IOReturn)browseDevices:(IOBluetoothSDPServiceRecord * *)outRecord options:(IOBluetoothServiceBrowserControllerOptions)inOptions API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios);
+ (IOReturn)browseDevicesAsSheetForWindow:(IOBluetoothSDPServiceRecord * *)outRecord options:(IOBluetoothServiceBrowserControllerOptions)inOptions window:(NSWindow *)inWindow API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios);
+ (IOBluetoothServiceBrowserController *)withServiceBrowserControllerRef:(IOBluetoothServiceBrowserControllerRef)serviceBrowserControllerRef API_UNAVAILABLE(ios);
- (IOBluetoothServiceBrowserControllerRef)getServiceBrowserControllerRef API_UNAVAILABLE(ios);
- (IOReturn)discover:(IOBluetoothSDPServiceRecord * *)outRecord API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios);
- (IOReturn)discoverAsSheetForWindow:(NSWindow *)sheetWindow withRecord:(IOBluetoothSDPServiceRecord * *)outRecord API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios);
- (IOReturn)discoverWithDeviceAttributes:(IOBluetoothDeviceSearchAttributes *)deviceAttributes serviceList:(NSArray *)serviceArray serviceRecord:(IOBluetoothSDPServiceRecord * *)outRecord API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios);
- (void)setOptions:(IOBluetoothServiceBrowserControllerOptions)inOptions API_UNAVAILABLE(ios);
- (int)runModal API_UNAVAILABLE(ios);
- (IOReturn)beginSheetModalForWindow:(NSWindow *)sheetWindow modalDelegate:(id)modalDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo API_UNAVAILABLE(ios);
- (NSArray *)getResults API_UNAVAILABLE(ios);
- (IOBluetoothServiceBrowserControllerOptions)getOptions API_UNAVAILABLE(ios);
- (void)setSearchAttributes:(const IOBluetoothDeviceSearchAttributes *)searchAttributes API_UNAVAILABLE(ios);
- (const IOBluetoothDeviceSearchAttributes *)getSearchAttributes API_UNAVAILABLE(ios);
- (void)addAllowedUUID:(IOBluetoothSDPUUID *)allowedUUID API_UNAVAILABLE(ios);
- (void)addAllowedUUIDArray:(NSArray *)allowedUUIDArray API_UNAVAILABLE(ios);
- (void)clearAllowedUUIDs API_UNAVAILABLE(ios);
- (void)setTitle:(NSString *)windowTitle API_UNAVAILABLE(ios);
- (NSString *)getTitle API_UNAVAILABLE(ios);
- (void)setDescriptionText:(NSString *)descriptionText API_UNAVAILABLE(ios);
- (NSString *)getDescriptionText API_UNAVAILABLE(ios);
- (void)setPrompt:(NSString *)prompt API_UNAVAILABLE(ios);
- (NSString *)getPrompt API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
