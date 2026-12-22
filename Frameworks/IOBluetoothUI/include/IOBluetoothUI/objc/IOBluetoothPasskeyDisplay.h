#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Availability.h>

@class IOBluetoothDevice;

typedef enum {
    kBluetoothKeyboardANSIReturn,
    kBluetoothKeyboardISOReturn,
    kBluetoothKeyboardJISReturn,
    kBluetoothKeyboardNoReturn
} BluetoothKeyboardReturnType;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface IOBluetoothPasskeyDisplay : NSView {
@protected
    NSImageView *mReturnImageView;
    NSImage *mReturnImage;
    NSImage *mReturnHighlightImage;
    NSImageView *mBackgroundImage;
    BOOL usePasskeyNotifications;
    BOOL isIncomingRequest;
    BOOL showFeedback;
    NSString *passkey;
    NSTextField *mPasskeyString;
    NSMutableArray *mPasskeyCharacters;
    NSUInteger mPasskeyIndex;
}
@property (assign) BOOL usePasskeyNotificaitons;
@property (assign) BOOL isIncomingRequest;
@property (copy) NSString *passkey;
@property (retain) NSImage *returnImage;
@property (retain) NSImage *returnHighlightImage;
@property (assign) NSView *centeredView;
@property (assign) NSLayoutConstraint *backgroundImageConstraint;
+ (IOBluetoothPasskeyDisplay *)sharedDisplayView API_UNAVAILABLE(ios);
- (void)setPasskey:(NSString *)inString forDevice:(IOBluetoothDevice *)device usingSSP:(BOOL)isSSP API_UNAVAILABLE(ios);
- (void)advancePasskeyIndicator API_UNAVAILABLE(ios);
- (void)retreatPasskeyIndicator API_UNAVAILABLE(ios);
- (void)resetPasskeyIndicator API_UNAVAILABLE(ios);
- (void)setupUIForDevice:(IOBluetoothDevice *)device API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios);
- (void)setupUIForSSPDevice:(IOBluetoothDevice *)device API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios);
- (void)setPasskeyString:(NSString *)inString API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios);
- (void)setPasskeyIndicatorEnabled:(BOOL)inEnabled API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios);
- (void)resetAll API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios);
@end

API_UNAVAILABLE(ios)
@interface IOBluetoothAccessibilityIgnoredTextFieldCell : NSTextFieldCell
@end

API_UNAVAILABLE(ios)
@interface IOBluetoothAccessibilityIgnoredImageCell : NSImageCell
@end

#ifdef __cplusplus
}
#endif
