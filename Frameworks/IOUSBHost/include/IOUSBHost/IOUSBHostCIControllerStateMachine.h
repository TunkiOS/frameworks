#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOUSBHost/IOUSBHostControllerInterfaceDefinitions.h>

@class IOUSBHostControllerInterface;

@interface IOUSBHostCIControllerStateMachine : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithInterface:(nonnull IOUSBHostControllerInterface *)interface error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (BOOL)inspectCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error;
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status error:(NSError * _Nullable * _Nullable)error;
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status frame:(uint64_t)frame timestamp:(uint64_t)timestamp error:(NSError * _Nullable * _Nullable)error;
- (BOOL)enqueueUpdatedFrame:(uint64_t)frame timestamp:(uint64_t)timestamp error:(NSError * _Nullable * _Nullable)error;
@property (readonly, nonatomic) IOUSBHostCIControllerState controllerState;
@property (readonly, nonatomic) IOUSBHostControllerInterface * _Nonnull controllerInterface;
@end
