#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKConstants.h>

@class PKSecureElementPass;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKVehicleConnectionErrorCode : NSInteger;
typedef enum PKVehicleConnectionErrorCode PKVehicleConnectionErrorCode API_AVAILABLE(ios(15.4));

enum PKVehicleConnectionErrorCode : NSInteger {
    PKVehicleConnectionErrorCodeUnknown = 0,
    PKVehicleConnectionErrorCodeSessionUnableToStart,
    PKVehicleConnectionErrorCodeSessionNotActive
};
enum __attribute__((enum_extensibility(open))) PKVehicleConnectionSessionConnectionState : NSInteger;
typedef enum PKVehicleConnectionSessionConnectionState PKVehicleConnectionSessionConnectionState API_AVAILABLE(ios(15.4));

enum PKVehicleConnectionSessionConnectionState : NSInteger {
    PKVehicleConnectionSessionConnectionStateDisconnected = 0,
    PKVehicleConnectionSessionConnectionStateConnected,
    PKVehicleConnectionSessionConnectionStateConnecting,
    PKVehicleConnectionSessionConnectionStateFailedToConnect
};

API_AVAILABLE(ios(15.4))
@protocol PKVehicleConnectionDelegate <NSObject>
- (void)sessionDidChangeConnectionState:(PKVehicleConnectionSessionConnectionState)newState;
- (void)sessionDidReceiveData:(nonnull NSData *)data;
@end

API_AVAILABLE(ios(15.4))
@interface PKVehicleConnectionSession : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, weak) id<PKVehicleConnectionDelegate> _Nullable delegate;
@property (readonly, assign, nonatomic) PKVehicleConnectionSessionConnectionState connectionStatus;
+ (void)sessionForPass:(nonnull PKSecureElementPass *)pass delegate:(nonnull id<PKVehicleConnectionDelegate>)delegate completion:(nonnull void (^)(PKVehicleConnectionSession * _Nullable __strong, NSError * _Nullable))completion;
- (BOOL)sendData:(nonnull NSData *)message error:(NSError * _Nullable * _Nullable)error;
- (void)invalidate;
@end

#ifdef __cplusplus
}
#endif
