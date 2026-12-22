#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Availability.h>

@class IOBluetoothDevice;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface IOBluetoothObjectPushUIController : NSWindowController
- (IOBluetoothObjectPushUIController *)initObjectPushWithBluetoothDevice:(IOBluetoothDevice *)inDevice withFiles:(NSArray *)inFiles delegate:(id)inDelegate API_UNAVAILABLE(ios);
- (void)runModal API_UNAVAILABLE(ios);
- (void)runPanel API_UNAVAILABLE(ios);
- (IOReturn)beginSheetModalForWindow:(NSWindow *)sheetWindow modalDelegate:(id)modalDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo API_UNAVAILABLE(ios);
- (void)stop API_UNAVAILABLE(ios);
- (void)setTitle:(NSString *)windowTitle API_UNAVAILABLE(ios);
- (NSString *)getTitle API_UNAVAILABLE(ios);
- (void)setIconImage:(NSImage *)image API_UNAVAILABLE(ios);
- (IOBluetoothDevice *)getDevice API_UNAVAILABLE(ios);
- (BOOL)isTransferInProgress API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
