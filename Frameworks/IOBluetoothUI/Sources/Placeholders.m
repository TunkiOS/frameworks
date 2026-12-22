// Placeholder bodies for what IOBluetoothUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <IOBluetoothUI/IOBluetoothUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOBluetooth\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "IOBluetoothUI: %s is not implemented\n", name);
    abort();
}

IOBluetoothDeviceSelectorControllerRef IOBluetoothGetDeviceSelectorController(void) { Stop(__func__); }
IOBluetoothPairingControllerRef IOBluetoothGetPairingController(void) { Stop(__func__); }
IOReturn IOBluetoothValidateHardwareWithDescription(CFStringRef cancelButtonTitle, CFStringRef descriptionText) { Stop(__func__); }

@implementation IOBluetoothAccessibilityIgnoredImageCell
@end

@implementation IOBluetoothAccessibilityIgnoredTextFieldCell
@end

@implementation IOBluetoothDeviceSelectorController
+ (IOBluetoothDeviceSelectorController *)deviceSelector { Stop(__func__); }
- (int)runModal { Stop(__func__); }
- (IOReturn)beginSheetModalForWindow:(NSWindow *)sheetWindow modalDelegate:(id)modalDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
- (NSArray *)getResults { Stop(__func__); }
- (void)setOptions:(IOBluetoothServiceBrowserControllerOptions)options { Stop(__func__); }
- (IOBluetoothServiceBrowserControllerOptions)getOptions { Stop(__func__); }
- (void)setSearchAttributes:(const IOBluetoothDeviceSearchAttributes *)searchAttributes { Stop(__func__); }
- (const IOBluetoothDeviceSearchAttributes *)getSearchAttributes { Stop(__func__); }
- (void)addAllowedUUID:(IOBluetoothSDPUUID *)allowedUUID { Stop(__func__); }
- (void)addAllowedUUIDArray:(NSArray *)allowedUUIDArray { Stop(__func__); }
- (void)clearAllowedUUIDs { Stop(__func__); }
- (void)setTitle:(NSString *)windowTitle { Stop(__func__); }
- (NSString *)getTitle { Stop(__func__); }
- (void)setHeader:(NSString *)headerText { Stop(__func__); }
- (NSString *)getHeader { Stop(__func__); }
- (void)setDescriptionText:(NSString *)descriptionText { Stop(__func__); }
- (NSString *)getDescriptionText { Stop(__func__); }
- (void)setPrompt:(NSString *)prompt { Stop(__func__); }
- (NSString *)getPrompt { Stop(__func__); }
- (void)setCancel:(NSString *)prompt { Stop(__func__); }
- (NSString *)getCancel { Stop(__func__); }
@end

@implementation IOBluetoothObjectPushUIController
- (IOBluetoothObjectPushUIController *)initObjectPushWithBluetoothDevice:(IOBluetoothDevice *)inDevice withFiles:(NSArray *)inFiles delegate:(id)inDelegate { Stop(__func__); }
- (void)runModal { Stop(__func__); }
- (void)runPanel { Stop(__func__); }
- (IOReturn)beginSheetModalForWindow:(NSWindow *)sheetWindow modalDelegate:(id)modalDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (void)setTitle:(NSString *)windowTitle { Stop(__func__); }
- (NSString *)getTitle { Stop(__func__); }
- (void)setIconImage:(NSImage *)image { Stop(__func__); }
- (IOBluetoothDevice *)getDevice { Stop(__func__); }
- (BOOL)isTransferInProgress { Stop(__func__); }
@end

@implementation IOBluetoothPairingController
+ (IOBluetoothPairingController *)pairingController { Stop(__func__); }
- (int)runModal { Stop(__func__); }
- (NSArray *)getResults { Stop(__func__); }
- (void)setOptions:(IOBluetoothServiceBrowserControllerOptions)options { Stop(__func__); }
- (IOBluetoothServiceBrowserControllerOptions)getOptions { Stop(__func__); }
- (void)setSearchAttributes:(const IOBluetoothDeviceSearchAttributes *)searchAttributes { Stop(__func__); }
- (const IOBluetoothDeviceSearchAttributes *)getSearchAttributes { Stop(__func__); }
- (void)addAllowedUUID:(IOBluetoothSDPUUID *)allowedUUID { Stop(__func__); }
- (void)addAllowedUUIDArray:(NSArray *)allowedUUIDArray { Stop(__func__); }
- (void)clearAllowedUUIDs { Stop(__func__); }
- (void)setTitle:(NSString *)windowTitle { Stop(__func__); }
- (NSString *)getTitle { Stop(__func__); }
- (void)setDescriptionText:(NSString *)descriptionText { Stop(__func__); }
- (NSString *)getDescriptionText { Stop(__func__); }
- (void)setPrompt:(NSString *)prompt { Stop(__func__); }
- (NSString *)getPrompt { Stop(__func__); }
@end

@implementation IOBluetoothPasskeyDisplay
- (BOOL)usePasskeyNotificaitons { Stop(__func__); }
- (void)setUsePasskeyNotificaitons:(BOOL)value { Stop(__func__); }
- (BOOL)isIncomingRequest { Stop(__func__); }
- (void)setIsIncomingRequest:(BOOL)value { Stop(__func__); }
- (NSString *)passkey { Stop(__func__); }
- (void)setPasskey:(NSString *)value { Stop(__func__); }
- (NSImage *)returnImage { Stop(__func__); }
- (void)setReturnImage:(NSImage *)value { Stop(__func__); }
- (NSImage *)returnHighlightImage { Stop(__func__); }
- (void)setReturnHighlightImage:(NSImage *)value { Stop(__func__); }
- (NSView *)centeredView { Stop(__func__); }
- (void)setCenteredView:(NSView *)value { Stop(__func__); }
- (NSLayoutConstraint *)backgroundImageConstraint { Stop(__func__); }
- (void)setBackgroundImageConstraint:(NSLayoutConstraint *)value { Stop(__func__); }
+ (IOBluetoothPasskeyDisplay *)sharedDisplayView { Stop(__func__); }
- (void)setPasskey:(NSString *)inString forDevice:(IOBluetoothDevice *)device usingSSP:(BOOL)isSSP { Stop(__func__); }
- (void)advancePasskeyIndicator { Stop(__func__); }
- (void)retreatPasskeyIndicator { Stop(__func__); }
- (void)resetPasskeyIndicator { Stop(__func__); }
- (void)setupUIForDevice:(IOBluetoothDevice *)device { Stop(__func__); }
- (void)setupUIForSSPDevice:(IOBluetoothDevice *)device { Stop(__func__); }
- (void)setPasskeyString:(NSString *)inString { Stop(__func__); }
- (void)setPasskeyIndicatorEnabled:(BOOL)inEnabled { Stop(__func__); }
- (void)resetAll { Stop(__func__); }
@end

@implementation IOBluetoothServiceBrowserController
+ (IOBluetoothServiceBrowserController *)serviceBrowserController:(IOBluetoothServiceBrowserControllerOptions)inOptions { Stop(__func__); }
+ (IOReturn)browseDevices:(IOBluetoothSDPServiceRecord * *)outRecord options:(IOBluetoothServiceBrowserControllerOptions)inOptions { Stop(__func__); }
+ (IOReturn)browseDevicesAsSheetForWindow:(IOBluetoothSDPServiceRecord * *)outRecord options:(IOBluetoothServiceBrowserControllerOptions)inOptions window:(NSWindow *)inWindow { Stop(__func__); }
+ (IOBluetoothServiceBrowserController *)withServiceBrowserControllerRef:(IOBluetoothServiceBrowserControllerRef)serviceBrowserControllerRef { Stop(__func__); }
- (IOBluetoothServiceBrowserControllerRef)getServiceBrowserControllerRef { Stop(__func__); }
- (IOReturn)discover:(IOBluetoothSDPServiceRecord * *)outRecord { Stop(__func__); }
- (IOReturn)discoverAsSheetForWindow:(NSWindow *)sheetWindow withRecord:(IOBluetoothSDPServiceRecord * *)outRecord { Stop(__func__); }
- (IOReturn)discoverWithDeviceAttributes:(IOBluetoothDeviceSearchAttributes *)deviceAttributes serviceList:(NSArray *)serviceArray serviceRecord:(IOBluetoothSDPServiceRecord * *)outRecord { Stop(__func__); }
- (void)setOptions:(IOBluetoothServiceBrowserControllerOptions)inOptions { Stop(__func__); }
- (int)runModal { Stop(__func__); }
- (IOReturn)beginSheetModalForWindow:(NSWindow *)sheetWindow modalDelegate:(id)modalDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
- (NSArray *)getResults { Stop(__func__); }
- (IOBluetoothServiceBrowserControllerOptions)getOptions { Stop(__func__); }
- (void)setSearchAttributes:(const IOBluetoothDeviceSearchAttributes *)searchAttributes { Stop(__func__); }
- (const IOBluetoothDeviceSearchAttributes *)getSearchAttributes { Stop(__func__); }
- (void)addAllowedUUID:(IOBluetoothSDPUUID *)allowedUUID { Stop(__func__); }
- (void)addAllowedUUIDArray:(NSArray *)allowedUUIDArray { Stop(__func__); }
- (void)clearAllowedUUIDs { Stop(__func__); }
- (void)setTitle:(NSString *)windowTitle { Stop(__func__); }
- (NSString *)getTitle { Stop(__func__); }
- (void)setDescriptionText:(NSString *)descriptionText { Stop(__func__); }
- (NSString *)getDescriptionText { Stop(__func__); }
- (void)setPrompt:(NSString *)prompt { Stop(__func__); }
- (NSString *)getPrompt { Stop(__func__); }
@end
