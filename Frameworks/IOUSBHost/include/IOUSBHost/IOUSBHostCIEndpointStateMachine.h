#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOUSBHost/IOUSBHostControllerInterfaceDefinitions.h>

@class IOUSBHostControllerInterface;

@interface IOUSBHostCIEndpointStateMachine : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithInterface:(nonnull IOUSBHostControllerInterface *)interface command:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (BOOL)inspectCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error;
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status error:(NSError * _Nullable * _Nullable)error;
- (BOOL)processDoorbell:(const IOUSBHostCIDoorbell)doorbell error:(NSError * _Nullable * _Nullable)error;
- (BOOL)enqueueTransferCompletionForMessage:(nonnull const IOUSBHostCIMessage *)message status:(IOUSBHostCIMessageStatus)status transferLength:(NSUInteger)transferLength error:(NSError * _Nullable * _Nullable)error;
@property (readonly, nonatomic) IOUSBHostCIEndpointState endpointState;
@property (readonly, nonatomic) NSUInteger deviceAddress;
@property (readonly, nonatomic) NSUInteger endpointAddress;
@property (readonly, nonatomic) const IOUSBHostCIMessage * _Nonnull currentTransferMessage;
@property (readonly, nonatomic) IOUSBHostControllerInterface * _Nonnull controllerInterface;
@end
