// Placeholder bodies for what IOUSBHost declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <IOUSBHost/IOUSBHost.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "IOUSBHost: %s is not implemented\n", name);
    abort();
}

const IOUSBDeviceCapabilityBillboard *IOUSBGetBillboardDescriptor(const IOUSBBOSDescriptor *bosDescriptor) { Stop(__func__); }
uint32_t IOUSBGetConfigurationMaxPowerMilliAmps(uint32_t usbDeviceSpeed, const IOUSBConfigurationDescriptor *descriptor) { Stop(__func__); }
const IOUSBDeviceCapabilityContainerID *IOUSBGetContainerIDDescriptor(const IOUSBBOSDescriptor *bosDescriptor) { Stop(__func__); }
uint8_t IOUSBGetEndpointAddress(const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
uint32_t IOUSBGetEndpointBurstSize(uint32_t usbDeviceSpeed, const IOUSBEndpointDescriptor *descriptor, const IOUSBSuperSpeedEndpointCompanionDescriptor *companionDescriptor, const IOUSBSuperSpeedPlusIsochronousEndpointCompanionDescriptor *sspCompanionDescriptor) { Stop(__func__); }
uint8_t IOUSBGetEndpointDirection(const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
uint32_t IOUSBGetEndpointIntervalEncodedMicroframes(uint32_t usbDeviceSpeed, const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
uint32_t IOUSBGetEndpointIntervalFrames(uint32_t usbDeviceSpeed, const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
uint32_t IOUSBGetEndpointIntervalMicroframes(uint32_t usbDeviceSpeed, const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
uint16_t IOUSBGetEndpointMaxPacketSize(uint32_t usbDeviceSpeed, const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
uint32_t IOUSBGetEndpointMaxStreams(uint32_t usbDeviceSpeed, const IOUSBEndpointDescriptor *descriptor, const IOUSBSuperSpeedEndpointCompanionDescriptor *companionDescriptor) { Stop(__func__); }
uint32_t IOUSBGetEndpointMaxStreamsEncoded(uint32_t usbDeviceSpeed, const IOUSBEndpointDescriptor *descriptor, const IOUSBSuperSpeedEndpointCompanionDescriptor *companionDescriptor) { Stop(__func__); }
uint8_t IOUSBGetEndpointMult(uint32_t usbDeviceSpeed, const IOUSBEndpointDescriptor *descriptor, const IOUSBSuperSpeedEndpointCompanionDescriptor *companionDescriptor, const IOUSBSuperSpeedPlusIsochronousEndpointCompanionDescriptor *sspCompanionDescriptor) { Stop(__func__); }
uint8_t IOUSBGetEndpointNumber(const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
uint8_t IOUSBGetEndpointSynchronizationType(const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
uint8_t IOUSBGetEndpointType(const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
uint8_t IOUSBGetEndpointUsageType(const IOUSBEndpointDescriptor *descriptor) { Stop(__func__); }
const IOUSBDescriptorHeader *IOUSBGetNextAssociatedDescriptor(const IOUSBConfigurationDescriptor *configurationDescriptor, const IOUSBDescriptorHeader *parentDescriptor, const IOUSBDescriptorHeader *currentDescriptor) { Stop(__func__); }
const IOUSBDescriptorHeader *IOUSBGetNextAssociatedDescriptorWithType(const IOUSBConfigurationDescriptor *configurationDescriptor, const IOUSBDescriptorHeader *parentDescriptor, const IOUSBDescriptorHeader *currentDescriptor, const uint8_t type) { Stop(__func__); }
const IOUSBDeviceCapabilityDescriptorHeader *IOUSBGetNextCapabilityDescriptor(const IOUSBBOSDescriptor *bosDescriptor, const IOUSBDeviceCapabilityDescriptorHeader *currentDescriptor) { Stop(__func__); }
const IOUSBDeviceCapabilityDescriptorHeader *IOUSBGetNextCapabilityDescriptorWithType(const IOUSBBOSDescriptor *bosDescriptor, const IOUSBDeviceCapabilityDescriptorHeader *currentDescriptor, const uint8_t type) { Stop(__func__); }
const IOUSBDescriptorHeader *IOUSBGetNextDescriptor(const IOUSBConfigurationDescriptor *configurationDescriptor, const IOUSBDescriptorHeader *currentDescriptor) { Stop(__func__); }
const IOUSBDescriptorHeader *IOUSBGetNextDescriptorWithType(const IOUSBConfigurationDescriptor *configurationDescriptor, const IOUSBDescriptorHeader *currentDescriptor, const uint8_t type) { Stop(__func__); }
const IOUSBEndpointDescriptor *IOUSBGetNextEndpointDescriptor(const IOUSBConfigurationDescriptor *configurationDescriptor, const IOUSBInterfaceDescriptor *interfaceDescriptor, const IOUSBDescriptorHeader *currentDescriptor) { Stop(__func__); }
const IOUSBInterfaceAssociationDescriptor *IOUSBGetNextInterfaceAssociationDescriptor(const IOUSBConfigurationDescriptor *configurationDescriptor, const IOUSBDescriptorHeader *currentDescriptor) { Stop(__func__); }
const IOUSBInterfaceDescriptor *IOUSBGetNextInterfaceDescriptor(const IOUSBConfigurationDescriptor *configurationDescriptor, const IOUSBDescriptorHeader *currentDescriptor) { Stop(__func__); }
const IOUSBPlatformCapabilityDescriptor *IOUSBGetPlatformCapabilityDescriptor(const IOUSBBOSDescriptor *bosDescriptor) { Stop(__func__); }
const IOUSBPlatformCapabilityDescriptor *IOUSBGetPlatformCapabilityDescriptorWithUUID(const IOUSBBOSDescriptor *bosDescriptor, uuid_t uuid) { Stop(__func__); }
const IOUSBDeviceCapabilitySuperSpeedUSB *IOUSBGetSuperSpeedDeviceCapabilityDescriptor(const IOUSBBOSDescriptor *bosDescriptor) { Stop(__func__); }
const IOUSBDeviceCapabilitySuperSpeedPlusUSB *IOUSBGetSuperSpeedPlusDeviceCapabilityDescriptor(const IOUSBBOSDescriptor *bosDescriptor) { Stop(__func__); }
const IOUSBDeviceCapabilityUSB2Extension *IOUSBGetUSB20ExtensionDeviceCapabilityDescriptor(const IOUSBBOSDescriptor *bosDescriptor) { Stop(__func__); }
const char *IOUSBHostCIControllerStateToString(IOUSBHostCIControllerState controllerState) { Stop(__func__); }
const char *IOUSBHostCIDeviceSpeedToString(IOUSBHostCIDeviceSpeed speed) { Stop(__func__); }
const char *IOUSBHostCIDeviceStateToString(IOUSBHostCIDeviceState deviceState) { Stop(__func__); }
const char *IOUSBHostCIEndpointStateToString(IOUSBHostCIEndpointState endpointState) { Stop(__func__); }
const char *IOUSBHostCIExceptionTypeToString(IOUSBHostCIExceptionType exceptionType) { Stop(__func__); }
bool IOUSBHostCILinkStateEnabled(const IOUSBHostCILinkState linkState) { Stop(__func__); }
const char *IOUSBHostCILinkStateToString(IOUSBHostCILinkState linkState) { Stop(__func__); }
IOUSBHostCIMessageStatus IOUSBHostCIMessageStatusFromIOReturn(IOReturn status) { Stop(__func__); }
IOReturn IOUSBHostCIMessageStatusToIOReturn(IOUSBHostCIMessageStatus status) { Stop(__func__); }
const char *IOUSBHostCIMessageStatusToString(IOUSBHostCIMessageStatus status) { Stop(__func__); }
const char *IOUSBHostCIMessageTypeToString(IOUSBHostCIMessageType type) { Stop(__func__); }
const char *IOUSBHostCIPortStateToString(IOUSBHostCIPortState portState) { Stop(__func__); }

@implementation IOUSBHostCIControllerStateMachine
- (nullable instancetype)initWithInterface:(nonnull IOUSBHostControllerInterface *)interface error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)inspectCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status frame:(uint64_t)frame timestamp:(uint64_t)timestamp error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueUpdatedFrame:(uint64_t)frame timestamp:(uint64_t)timestamp error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (IOUSBHostCIControllerState)controllerState { Stop(__func__); }
- (IOUSBHostControllerInterface *)controllerInterface { Stop(__func__); }
@end

@implementation IOUSBHostCIDeviceStateMachine
- (nullable instancetype)initWithInterface:(nonnull IOUSBHostControllerInterface *)interface command:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)inspectCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status deviceAddress:(NSUInteger)deviceAddress error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (IOUSBHostCIDeviceState)deviceState { Stop(__func__); }
- (NSUInteger)completeRoute { Stop(__func__); }
- (NSUInteger)deviceAddress { Stop(__func__); }
- (IOUSBHostControllerInterface *)controllerInterface { Stop(__func__); }
@end

@implementation IOUSBHostCIEndpointStateMachine
- (nullable instancetype)initWithInterface:(nonnull IOUSBHostControllerInterface *)interface command:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)inspectCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)processDoorbell:(const IOUSBHostCIDoorbell)doorbell error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueTransferCompletionForMessage:(nonnull const IOUSBHostCIMessage *)message status:(IOUSBHostCIMessageStatus)status transferLength:(NSUInteger)transferLength error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (IOUSBHostCIEndpointState)endpointState { Stop(__func__); }
- (NSUInteger)deviceAddress { Stop(__func__); }
- (NSUInteger)endpointAddress { Stop(__func__); }
- (const IOUSBHostCIMessage *)currentTransferMessage { Stop(__func__); }
- (IOUSBHostControllerInterface *)controllerInterface { Stop(__func__); }
@end

@implementation IOUSBHostCIPortStateMachine
- (nullable instancetype)initWithInterface:(nonnull IOUSBHostControllerInterface *)interface portNumber:(NSUInteger)portNumber error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)inspectCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)respondToCommand:(nonnull const IOUSBHostCIMessage *)command status:(const IOUSBHostCIMessageStatus)status error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSUInteger)portNumber { Stop(__func__); }
- (IOUSBHostCIPortState)portState { Stop(__func__); }
- (IOUSBHostCIPortStatus)portStatus { Stop(__func__); }
- (IOUSBHostControllerInterface *)controllerInterface { Stop(__func__); }
- (BOOL)powered { Stop(__func__); }
- (void)setPowered:(BOOL)value { Stop(__func__); }
- (BOOL)connected { Stop(__func__); }
- (void)setConnected:(BOOL)value { Stop(__func__); }
- (BOOL)overcurrent { Stop(__func__); }
- (void)setOvercurrent:(BOOL)value { Stop(__func__); }
- (BOOL)updateLinkState:(const IOUSBHostCILinkState)linkState speed:(const IOUSBHostCIDeviceSpeed)speed inhibitLinkStateChange:(const BOOL)inhibitLinkStateChange error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (IOUSBHostCILinkState)linkState { Stop(__func__); }
- (IOUSBHostCIDeviceSpeed)speed { Stop(__func__); }
@end

@implementation IOUSBHostControllerInterface
- (nullable instancetype)initWithCapabilities:(nonnull NSData *)capabilities queue:(nullable dispatch_queue_t)queue interruptRateHz:(NSUInteger)interruptRateHz error:(NSError * _Nullable * _Nullable)error commandHandler:(nonnull IOUSBHostControllerInterfaceCommandHandler)commandHandler doorbellHandler:(nonnull IOUSBHostControllerInterfaceDoorbellHandler)doorbellHandler interestHandler:(nullable IOServiceInterestCallback)interestHandler { Stop(__func__); }
- (void)destroy { Stop(__func__); }
- (dispatch_queue_t)queue { Stop(__func__); }
- (BOOL)enqueueInterrupt:(nonnull const IOUSBHostCIMessage *)interrupt error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueInterrupt:(nonnull const IOUSBHostCIMessage *)interrupt expedite:(BOOL)expedite error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueInterrupts:(nonnull const IOUSBHostCIMessage *)interrupts count:(NSUInteger)count error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueInterrupts:(nonnull const IOUSBHostCIMessage *)interrupts count:(NSUInteger)count expedite:(BOOL)expedite error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSUInteger)interruptRateHz { Stop(__func__); }
- (void)setInterruptRateHz:(NSUInteger)value { Stop(__func__); }
- (nonnull NSString *)descriptionForMessage:(nonnull const IOUSBHostCIMessage *)message { Stop(__func__); }
- (IOUSBHostCIControllerStateMachine *)controllerStateMachine { Stop(__func__); }
- (nonnull IOUSBHostCIPortStateMachine *)getPortStateMachineForCommand:(nonnull const IOUSBHostCIMessage *)command error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull IOUSBHostCIPortStateMachine *)getPortStateMachineForPort:(NSUInteger)port error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (const IOUSBHostCIMessage *)capabilities { Stop(__func__); }
- (nonnull const IOUSBHostCIMessage *)capabilitiesForPort:(NSUInteger)port { Stop(__func__); }
- (NSUUID *)uuid { Stop(__func__); }
@end

@implementation IOUSBHostDevice
+ (nonnull CFMutableDictionaryRef)createMatchingDictionaryWithVendorID:(nullable NSNumber *)vendorID productID:(nullable NSNumber *)productID bcdDevice:(nullable NSNumber *)bcdDevice deviceClass:(nullable NSNumber *)deviceClass deviceSubclass:(nullable NSNumber *)deviceSubclass deviceProtocol:(nullable NSNumber *)deviceProtocol speed:(nullable NSNumber *)speed productIDArray:(nullable NSArray *)productIDArray { Stop(__func__); }
- (BOOL)configureWithValue:(NSUInteger)value matchInterfaces:(BOOL)matchInterfaces error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)configureWithValue:(NSUInteger)value error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (const IOUSBConfigurationDescriptor *)configurationDescriptor { Stop(__func__); }
- (BOOL)resetWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation IOUSBHostIOSource
- (IOUSBHostInterface *)hostInterface { Stop(__func__); }
- (NSUInteger)deviceAddress { Stop(__func__); }
- (NSUInteger)endpointAddress { Stop(__func__); }
@end

@implementation IOUSBHostInterface
+ (nonnull CFMutableDictionaryRef)createMatchingDictionaryWithVendorID:(nullable NSNumber *)vendorID productID:(nullable NSNumber *)productID bcdDevice:(nullable NSNumber *)bcdDevice interfaceNumber:(nullable NSNumber *)interfaceNumber configurationValue:(nullable NSNumber *)configurationValue interfaceClass:(nullable NSNumber *)interfaceClass interfaceSubclass:(nullable NSNumber *)interfaceSubclass interfaceProtocol:(nullable NSNumber *)interfaceProtocol speed:(nullable NSNumber *)speed productIDArray:(nullable NSArray *)productIDArray { Stop(__func__); }
- (nullable instancetype)initWithIOService:(io_service_t)ioService options:(IOUSBHostObjectInitOptions)options queue:(nullable dispatch_queue_t)queue error:(NSError * _Nullable * _Nullable)error interestHandler:(nullable IOUSBHostInterestHandler)interestHandler { Stop(__func__); }
- (NSTimeInterval)idleTimeout { Stop(__func__); }
- (BOOL)setIdleTimeout:(NSTimeInterval)idleTimeout error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (const IOUSBConfigurationDescriptor *)configurationDescriptor { Stop(__func__); }
- (const IOUSBInterfaceDescriptor *)interfaceDescriptor { Stop(__func__); }
- (BOOL)selectAlternateSetting:(NSUInteger)alternateSetting error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable IOUSBHostPipe *)copyPipeWithAddress:(NSUInteger)address error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation IOUSBHostObject
- (nullable instancetype)initWithIOService:(io_service_t)ioService options:(IOUSBHostObjectInitOptions)options queue:(nullable dispatch_queue_t)queue error:(NSError * _Nullable * _Nullable)error interestHandler:(nullable IOUSBHostInterestHandler)interestHandler { Stop(__func__); }
- (nullable instancetype)initWithIOService:(io_service_t)ioService queue:(nullable dispatch_queue_t)queue error:(NSError * _Nullable * _Nullable)error interestHandler:(nullable IOUSBHostInterestHandler)interestHandler { Stop(__func__); }
- (void)destroy { Stop(__func__); }
- (void)destroyWithOptions:(IOUSBHostObjectDestroyOptions)options { Stop(__func__); }
- (io_service_t)ioService { Stop(__func__); }
- (dispatch_queue_t)queue { Stop(__func__); }
- (BOOL)sendDeviceRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendDeviceRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendDeviceRequest:(IOUSBDeviceRequest)request error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueDeviceRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)enqueueDeviceRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)enqueueDeviceRequest:(IOUSBDeviceRequest)request error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)abortDeviceRequestsWithOption:(IOUSBHostAbortOption)option error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)abortDeviceRequestsWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable const IOUSBDescriptor *)descriptorWithType:(tIOUSBDescriptorType)type length:(nonnull NSUInteger *)length index:(NSUInteger)index languageID:(NSUInteger)languageID requestType:(tIOUSBDeviceRequestTypeValue)requestType requestRecipient:(tIOUSBDeviceRequestRecipientValue)requestRecipient error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable const IOUSBDescriptor *)descriptorWithType:(tIOUSBDescriptorType)type length:(nonnull NSUInteger *)length index:(NSUInteger)index languageID:(NSUInteger)languageID error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable const IOUSBDescriptor *)descriptorWithType:(tIOUSBDescriptorType)type length:(nonnull NSUInteger *)length error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (const IOUSBDeviceDescriptor *)deviceDescriptor { Stop(__func__); }
- (const IOUSBBOSDescriptor *)capabilityDescriptors { Stop(__func__); }
- (nullable const IOUSBConfigurationDescriptor *)configurationDescriptorWithIndex:(NSUInteger)index error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable const IOUSBConfigurationDescriptor *)configurationDescriptorWithConfigurationValue:(NSUInteger)configurationValue error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable const NSString *)stringWithIndex:(NSUInteger)index languageID:(NSUInteger)languageID error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable const NSString *)stringWithIndex:(NSUInteger)index error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSUInteger)deviceAddress { Stop(__func__); }
- (uint64_t)frameNumberWithTime:(nullable IOUSBHostTime *)time { Stop(__func__); }
- (uint64_t)currentMicroframeWithTime:(nullable IOUSBHostTime *)time error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (uint64_t)referenceMicroframeWithTime:(nullable IOUSBHostTime *)time error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSMutableData *)ioDataWithCapacity:(NSUInteger)capacity error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSMutableData *)dataWithCapacity:(NSUInteger)capacity options:(IOUSBHostObjectDataOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation IOUSBHostPipe
- (const IOUSBHostIOSourceDescriptors *)originalDescriptors { Stop(__func__); }
- (const IOUSBHostIOSourceDescriptors *)descriptors { Stop(__func__); }
- (BOOL)adjustPipeWithDescriptors:(nonnull const IOUSBHostIOSourceDescriptors *)descriptors error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSTimeInterval)idleTimeout { Stop(__func__); }
- (BOOL)setIdleTimeout:(NSTimeInterval)idleTimeout error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)clearStallWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendControlRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendControlRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendControlRequest:(IOUSBDeviceRequest)request error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueControlRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)enqueueControlRequest:(IOUSBDeviceRequest)request data:(nullable NSMutableData *)data error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)enqueueControlRequest:(IOUSBDeviceRequest)request error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)abortWithOption:(IOUSBHostAbortOption)option error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)abortWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendIORequestWithData:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueIORequestWithData:(nullable NSMutableData *)data completionTimeout:(NSTimeInterval)completionTimeout error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)sendIORequestWithData:(nonnull NSMutableData *)data frameList:(nonnull IOUSBHostIsochronousFrame *)frameList frameListCount:(NSUInteger)frameListCount firstFrameNumber:(uint64_t)firstFrameNumber error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueIORequestWithData:(nonnull NSMutableData *)data frameList:(nonnull IOUSBHostIsochronousFrame *)frameList frameListCount:(NSUInteger)frameListCount firstFrameNumber:(uint64_t)firstFrameNumber error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostIsochronousCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)sendIORequestWithData:(nonnull NSMutableData *)data transactionList:(nonnull IOUSBHostIsochronousTransaction *)transactionList transactionListCount:(NSUInteger)transactionListCount firstFrameNumber:(uint64_t)firstFrameNumber options:(IOUSBHostIsochronousTransferOptions)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueIORequestWithData:(nonnull NSMutableData *)data transactionList:(nonnull IOUSBHostIsochronousTransaction *)transactionList transactionListCount:(NSUInteger)transactionListCount firstFrameNumber:(uint64_t)firstFrameNumber options:(IOUSBHostIsochronousTransferOptions)options error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostIsochronousTransactionCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)enableStreamsWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)disableStreamsWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable IOUSBHostStream *)copyStreamWithStreamID:(NSUInteger)streamID error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation IOUSBHostStream
- (IOUSBHostPipe *)hostPipe { Stop(__func__); }
- (NSUInteger)streamID { Stop(__func__); }
- (BOOL)abortWithOption:(IOUSBHostAbortOption)option error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)abortWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendIORequestWithData:(nullable NSMutableData *)data bytesTransferred:(nullable NSUInteger *)bytesTransferred error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)enqueueIORequestWithData:(nullable NSMutableData *)data error:(NSError * _Nullable * _Nullable)error completionHandler:(nullable IOUSBHostCompletionHandler)completionHandler { Stop(__func__); }
@end
