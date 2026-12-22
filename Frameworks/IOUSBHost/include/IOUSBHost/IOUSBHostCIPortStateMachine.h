#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOUSBHost/IOUSBHostControllerInterfaceDefinitions.h>

@class IOUSBHostControllerInterface;

@interface IOUSBHostCIPortStateMachine : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithInterface:(nonnull IOUSBHostControllerInterface *)interface portNumber:(NSUInteger)portNumber error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (BOOL)inspectCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error;
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status error:(NSError * _Nullable * _Nullable)error;
@property (readonly, nonatomic) NSUInteger portNumber;
@property (readonly, nonatomic) IOUSBHostCIPortState portState;
@property (readonly, nonatomic) IOUSBHostCIPortStatus portStatus;
@property (readonly, nonatomic) IOUSBHostControllerInterface * _Nonnull controllerInterface;
@property (readwrite, nonatomic) BOOL powered;
@property (readwrite, nonatomic) BOOL connected;
@property (readwrite, nonatomic) BOOL overcurrent;
- (BOOL)updateLinkState:(const IOUSBHostCILinkState)linkState speed:(const IOUSBHostCIDeviceSpeed)speed inhibitLinkStateChange:(const BOOL)inhibitLinkStateChange error:(NSError * _Nullable * _Nullable)error;
@property (readonly, nonatomic) IOUSBHostCILinkState linkState;
@property (readonly, nonatomic) IOUSBHostCIDeviceSpeed speed;
@end
