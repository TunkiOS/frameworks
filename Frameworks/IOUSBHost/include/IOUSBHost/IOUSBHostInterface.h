#pragma once
#include <os/availability.h>
#import <IOUSBHost/IOUSBHostObject.h>

@class IOUSBHostPipe;

@interface IOUSBHostInterface : IOUSBHostObject
+ (nonnull CFMutableDictionaryRef)createMatchingDictionaryWithVendorID:(nullable NSNumber *)vendorID productID:(nullable NSNumber *)productID bcdDevice:(nullable NSNumber *)bcdDevice interfaceNumber:(nullable NSNumber *)interfaceNumber configurationValue:(nullable NSNumber *)configurationValue interfaceClass:(nullable NSNumber *)interfaceClass interfaceSubclass:(nullable NSNumber *)interfaceSubclass interfaceProtocol:(nullable NSNumber *)interfaceProtocol speed:(nullable NSNumber *)speed productIDArray:(nullable NSArray *)productIDArray __attribute__((swift_private));
- (nullable instancetype)initWithIOService:(io_service_t)ioService options:(IOUSBHostObjectInitOptions)options queue:(nullable dispatch_queue_t)queue error:(NSError * _Nullable * _Nullable)error interestHandler:(nullable IOUSBHostInterestHandler)interestHandler __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly) NSTimeInterval idleTimeout;
- (BOOL)setIdleTimeout:(NSTimeInterval)idleTimeout error:(NSError * _Nullable * _Nullable)error;
@property (readonly) const IOUSBConfigurationDescriptor * _Nonnull configurationDescriptor;
@property (readonly) const IOUSBInterfaceDescriptor * _Nonnull interfaceDescriptor;
- (BOOL)selectAlternateSetting:(NSUInteger)alternateSetting error:(NSError * _Nullable * _Nullable)error;
- (nullable IOUSBHostPipe *)copyPipeWithAddress:(NSUInteger)address error:(NSError * _Nullable * _Nullable)error;
@end
