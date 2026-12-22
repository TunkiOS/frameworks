#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOUSBHost/IOUSBHostControllerInterfaceDefinitions.h>

@class IOUSBHostControllerInterface;

@interface IOUSBHostCIDeviceStateMachine : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithInterface:(nonnull IOUSBHostControllerInterface *)interface command:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (BOOL)inspectCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error;
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status error:(NSError * _Nullable * _Nullable)error;
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status deviceAddress:(NSUInteger)deviceAddress error:(NSError * _Nullable * _Nullable)error;
@property (readonly, nonatomic) IOUSBHostCIDeviceState deviceState;
@property (readonly, nonatomic) NSUInteger completeRoute;
@property (readonly, nonatomic) NSUInteger deviceAddress;
@property (readonly, nonatomic) IOUSBHostControllerInterface * _Nonnull controllerInterface;
@end
