#pragma once
#include <os/availability.h>
#import <IOUSBHost/IOUSBHostObject.h>

@interface IOUSBHostDevice : IOUSBHostObject
+ (nonnull CFMutableDictionaryRef)createMatchingDictionaryWithVendorID:(nullable NSNumber *)vendorID productID:(nullable NSNumber *)productID bcdDevice:(nullable NSNumber *)bcdDevice deviceClass:(nullable NSNumber *)deviceClass deviceSubclass:(nullable NSNumber *)deviceSubclass deviceProtocol:(nullable NSNumber *)deviceProtocol speed:(nullable NSNumber *)speed productIDArray:(nullable NSArray *)productIDArray __attribute__((swift_private));
- (BOOL)configureWithValue:(NSUInteger)value matchInterfaces:(BOOL)matchInterfaces error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (BOOL)configureWithValue:(NSUInteger)value error:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@property (readonly, nullable) const IOUSBConfigurationDescriptor *configurationDescriptor;
- (BOOL)resetWithError:(NSError * _Nullable * _Nullable)error;
@end
