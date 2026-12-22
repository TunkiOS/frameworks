#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOUSBHost/IOUSBHostDefinitions.h>

@class IOUSBHostObject;
typedef void (^IOUSBHostInterestHandler)(IOUSBHostObject * _Nonnull __strong, uint32_t, void * _Nullable);

@interface IOUSBHostObject : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithIOService:(io_service_t)ioService options:(IOUSBHostObjectInitOptions)options queue:(nullable dispatch_queue_t)queue error:(NSError * _Nullable * _Nullable)error interestHandler:(nullable IOUSBHostInterestHandler)interestHandler __attribute__((objc_designated_initializer)) __attribute__((swift_private));
- (nullable instancetype)initWithIOService:(io_service_t)ioService queue:(nullable dispatch_queue_t)queue error:(NSError * _Nullable * _Nullable)error interestHandler:(nullable IOUSBHostInterestHandler)interestHandler NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (void)destroy;
- (void)destroyWithOptions:(IOUSBHostObjectDestroyOptions)options;
@property (readonly) io_service_t ioService;
@property (readonly) dispatch_queue_t _Nonnull queue;
- (BOOL)sendDeviceRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (BOOL)sendDeviceRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred error:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)sendDeviceRequest:(IOUSBDeviceRequest)request error:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)enqueueDeviceRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler __attribute__((swift_private));
- (BOOL)enqueueDeviceRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)enqueueDeviceRequest:(IOUSBDeviceRequest)request error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)abortDeviceRequestsWithOption:(IOUSBHostAbortOption)option error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (BOOL)abortDeviceRequestsWithError:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable const IOUSBDescriptor *)descriptorWithType:(tIOUSBDescriptorType)type length:(nonnull NSUInteger *)length index:(NSUInteger)index languageID:(NSUInteger)languageID requestType:(tIOUSBDeviceRequestTypeValue)requestType requestRecipient:(tIOUSBDeviceRequestRecipientValue)requestRecipient error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (nullable const IOUSBDescriptor *)descriptorWithType:(tIOUSBDescriptorType)type length:(nonnull NSUInteger *)length index:(NSUInteger)index languageID:(NSUInteger)languageID error:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable const IOUSBDescriptor *)descriptorWithType:(tIOUSBDescriptorType)type length:(nonnull NSUInteger *)length error:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@property (readonly, nullable) const IOUSBDeviceDescriptor *deviceDescriptor;
@property (readonly, nullable) const IOUSBBOSDescriptor *capabilityDescriptors;
- (nullable const IOUSBConfigurationDescriptor *)configurationDescriptorWithIndex:(NSUInteger)index error:(NSError * _Nullable * _Nullable)error;
- (nullable const IOUSBConfigurationDescriptor *)configurationDescriptorWithConfigurationValue:(NSUInteger)configurationValue error:(NSError * _Nullable * _Nullable)error;
- (nullable const NSString *)stringWithIndex:(NSUInteger)index languageID:(NSUInteger)languageID error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (nullable const NSString *)stringWithIndex:(NSUInteger)index error:(NSError * _Nullable * _Nullable)error NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@property (readonly) NSUInteger deviceAddress;
- (uint64_t)frameNumberWithTime:(nullable IOUSBHostTime *)time __attribute__((swift_private));
- (uint64_t)currentMicroframeWithTime:(nullable IOUSBHostTime *)time error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (uint64_t)referenceMicroframeWithTime:(nullable IOUSBHostTime *)time error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private));
- (nullable NSMutableData *)ioDataWithCapacity:(NSUInteger)capacity error:(NSError * _Nullable * _Nullable)error;
- (nullable NSMutableData *)dataWithCapacity:(NSUInteger)capacity options:(IOUSBHostObjectDataOptions)options error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.4));
@end
