#pragma once
#include <os/availability.h>
#import <IOBluetooth/objc/IOBluetoothHandsFree.h>

@class IOBluetoothHandsFreeAudioGatewayExpansion;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothHandsFreeAudioGateway : IOBluetoothHandsFree {
@protected
    BOOL _indicatorMode;
    BOOL _indicatorEventReporting;
    IOBluetoothHandsFreeAudioGatewayExpansion *_expansion;
}
- (instancetype)initWithDevice:(IOBluetoothDevice *)device delegate:(id)inDelegate API_AVAILABLE(macos(10.7));
- (void)createIndicator:(NSString *)indicatorName min:(int)minValue max:(int)maxValue currentValue:(int)currentValue API_AVAILABLE(macos(10.7));
- (void)processATCommand:(NSString *)atCommand API_AVAILABLE(macos(10.7));
- (void)sendOKResponse API_AVAILABLE(macos(10.7));
- (void)sendResponse:(NSString *)response API_AVAILABLE(macos(10.7));
- (void)sendResponse:(NSString *)response withOK:(BOOL)withOK API_AVAILABLE(macos(10.7));
@end

API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothHandsFreeAudioGatewayDelegate
@optional
- (void)handsFree:(IOBluetoothHandsFreeAudioGateway *)device hangup:(NSNumber *)hangup API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeAudioGateway *)device redial:(NSNumber *)redial API_AVAILABLE(macos(10.7));
@end

#ifdef __cplusplus
}
#endif
