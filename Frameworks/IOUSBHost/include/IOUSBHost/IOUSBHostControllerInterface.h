#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>
#import <IOUSBHost/IOUSBHostControllerInterfaceDefinitions.h>
#import <IOUSBHost/IOUSBHostCIControllerStateMachine.h>
#import <IOUSBHost/IOUSBHostCIPortStateMachine.h>

@class IOUSBHostControllerInterface;
typedef void (^IOUSBHostControllerInterfaceCommandHandler)(IOUSBHostControllerInterface * _Nonnull __strong, IOUSBHostCIMessage);
typedef void (^IOUSBHostControllerInterfaceDoorbellHandler)(IOUSBHostControllerInterface * _Nonnull __strong, IOUSBHostCIDoorbell * _Nonnull, uint32_t);

@interface IOUSBHostControllerInterface : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithCapabilities:(nonnull NSData *)capabilities queue:(nullable dispatch_queue_t)queue interruptRateHz:(NSUInteger)interruptRateHz error:(NSError * _Nullable * _Nullable)error commandHandler:(nonnull IOUSBHostControllerInterfaceCommandHandler)commandHandler doorbellHandler:(nonnull IOUSBHostControllerInterfaceDoorbellHandler)doorbellHandler interestHandler:(nullable IOServiceInterestCallback)interestHandler __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (void)destroy;
@property (readonly) dispatch_queue_t _Nonnull queue;
- (BOOL)enqueueInterrupt:(nonnull const IOUSBHostCIMessage *)interrupt error:(NSError * _Nullable * _Nullable)error;
- (BOOL)enqueueInterrupt:(nonnull const IOUSBHostCIMessage *)interrupt expedite:(BOOL)expedite error:(NSError * _Nullable * _Nullable)error;
- (BOOL)enqueueInterrupts:(nonnull const IOUSBHostCIMessage *)interrupts count:(NSUInteger)count error:(NSError * _Nullable * _Nullable)error;
- (BOOL)enqueueInterrupts:(nonnull const IOUSBHostCIMessage *)interrupts count:(NSUInteger)count expedite:(BOOL)expedite error:(NSError * _Nullable * _Nullable)error;
@property (nonatomic) NSUInteger interruptRateHz;
- (nonnull NSString *)descriptionForMessage:(nonnull const IOUSBHostCIMessage *)message;
@property (readonly, nonatomic) IOUSBHostCIControllerStateMachine * _Nonnull controllerStateMachine;
- (nonnull IOUSBHostCIPortStateMachine *)getPortStateMachineForCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error;
- (nonnull IOUSBHostCIPortStateMachine *)getPortStateMachineForPort:(NSUInteger)port error:(NSError * _Nullable * _Nullable)error;
@property (readonly, nonatomic) const IOUSBHostCIMessage * _Nonnull capabilities;
- (nonnull const IOUSBHostCIMessage *)capabilitiesForPort:(NSUInteger)port;
@property (readonly, nonatomic) NSUUID * _Nonnull uuid;
@end
