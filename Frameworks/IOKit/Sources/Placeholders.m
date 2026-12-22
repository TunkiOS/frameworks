// Placeholder bodies for what IOKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <IOKit/AppleConvergedIPCKeys.h>
#import <IOKit/IOBSD.h>
#import <IOKit/IOCFBundle.h>
#import <IOKit/IOCFPlugIn.h>
#import <IOKit/IOCFSerialize.h>
#import <IOKit/IOCFURLAccess.h>
#import <IOKit/IOCFUnserialize.h>
#import <IOKit/IODataQueueClient.h>
#import <IOKit/IODataQueueShared.h>
#import <IOKit/IOKitKeys.h>
#import <IOKit/IOKitLib.h>
#import <IOKit/IOKitServer.h>
#import <IOKit/IOMapTypes.h>
#import <IOKit/IOMessage.h>
#import <IOKit/IORPC.h>
#import <IOKit/IOReturn.h>
#import <IOKit/IOSharedLock.h>
#import <IOKit/IOTypes.h>
#import <IOKit/IOUserServer.h>
#import <IOKit/OSMessageNotification.h>
#import <IOKit/audio/IOAudioDefines.h>
#import <IOKit/audio/IOAudioLib.h>
#import <IOKit/audio/IOAudioTypes.h>
#import <IOKit/avc/IOFireWireAVCConsts.h>
#import <IOKit/avc/IOFireWireAVCLib.h>
#import <IOKit/firewire/IOFWIsoch.h>
#import <IOKit/firewire/IOFireWireFamilyCommon.h>
#import <IOKit/firewire/IOFireWireLib.h>
#import <IOKit/firewire/IOFireWireLibIsoch.h>
#import <IOKit/graphics/IOAccelClientConnect.h>
#import <IOKit/graphics/IOAccelSurfaceConnect.h>
#import <IOKit/graphics/IOAccelTypes.h>
#import <IOKit/graphics/IOFramebufferShared.h>
#import <IOKit/graphics/IOGraphicsEngine.h>
#import <IOKit/graphics/IOGraphicsInterface.h>
#import <IOKit/graphics/IOGraphicsInterfaceTypes.h>
#import <IOKit/graphics/IOGraphicsLib.h>
#import <IOKit/graphics/IOGraphicsTypes.h>
#import <IOKit/hid/IOHIDBase.h>
#import <IOKit/hid/IOHIDDevice.h>
#import <IOKit/hid/IOHIDDeviceKeys.h>
#import <IOKit/hid/IOHIDDevicePlugIn.h>
#import <IOKit/hid/IOHIDDeviceTypes.h>
#import <IOKit/hid/IOHIDElement.h>
#import <IOKit/hid/IOHIDEventServiceKeys.h>
#import <IOKit/hid/IOHIDEventServiceTypes.h>
#import <IOKit/hid/IOHIDKeys.h>
#import <IOKit/hid/IOHIDLib.h>
#import <IOKit/hid/IOHIDLibObsolete.h>
#import <IOKit/hid/IOHIDManager.h>
#import <IOKit/hid/IOHIDProperties.h>
#import <IOKit/hid/IOHIDQueue.h>
#import <IOKit/hid/IOHIDTransaction.h>
#import <IOKit/hid/IOHIDUsageTables.h>
#import <IOKit/hid/IOHIDValue.h>
#import <IOKit/hidsystem/IOHIDEventSystemClient.h>
#import <IOKit/hidsystem/IOHIDLib.h>
#import <IOKit/hidsystem/IOHIDParameter.h>
#import <IOKit/hidsystem/IOHIDServiceClient.h>
#import <IOKit/hidsystem/IOHIDShared.h>
#import <IOKit/hidsystem/IOHIDTypes.h>
#import <IOKit/hidsystem/IOHIDUserDevice.h>
#import <IOKit/hidsystem/IOLLEvent.h>
#import <IOKit/hidsystem/ev_keymap.h>
#import <IOKit/hidsystem/event_status_driver.h>
#import <IOKit/i2c/IOI2CInterface.h>
#import <IOKit/iokitmig.h>
#import <IOKit/kext/KextManager.h>
#import <IOKit/ndrvsupport/IOMacOSTypes.h>
#import <IOKit/ndrvsupport/IOMacOSVideo.h>
#import <IOKit/network/IOEthernetController.h>
#import <IOKit/network/IOEthernetInterface.h>
#import <IOKit/network/IOEthernetStats.h>
#import <IOKit/network/IONetworkController.h>
#import <IOKit/network/IONetworkData.h>
#import <IOKit/network/IONetworkInterface.h>
#import <IOKit/network/IONetworkLib.h>
#import <IOKit/network/IONetworkMedium.h>
#import <IOKit/network/IONetworkStack.h>
#import <IOKit/network/IONetworkStats.h>
#import <IOKit/network/IONetworkUserClient.h>
#import <IOKit/ps/IOPSKeys.h>
#import <IOKit/ps/IOPowerSources.h>
#import <IOKit/ps/IOUPSPlugIn.h>
#import <IOKit/pwr_mgt/IOPM.h>
#import <IOKit/pwr_mgt/IOPMKeys.h>
#import <IOKit/pwr_mgt/IOPMLib.h>
#import <IOKit/pwr_mgt/IOPMLibDefs.h>
#import <IOKit/sbp2/IOFireWireSBP2Lib.h>
#import <IOKit/scsi/IOSCSIMultimediaCommandsDevice.h>
#import <IOKit/scsi/SCSICmds_INQUIRY_Definitions.h>
#import <IOKit/scsi/SCSICmds_MODE_Definitions.h>
#import <IOKit/scsi/SCSICmds_READ_CAPACITY_Definitions.h>
#import <IOKit/scsi/SCSICmds_REPORT_LUNS_Definitions.h>
#import <IOKit/scsi/SCSICmds_REQUEST_SENSE_Defs.h>
#import <IOKit/scsi/SCSICommandDefinitions.h>
#import <IOKit/scsi/SCSICommandOperationCodes.h>
#import <IOKit/scsi/SCSITask.h>
#import <IOKit/scsi/SCSITaskLib.h>
#import <IOKit/serial/IOSerialKeys.h>
#import <IOKit/serial/ioss.h>
#import <IOKit/storage/IOAppleLabelScheme.h>
#import <IOKit/storage/IOApplePartitionScheme.h>
#import <IOKit/storage/IOBDBlockStorageDevice.h>
#import <IOKit/storage/IOBDMedia.h>
#import <IOKit/storage/IOBDMediaBSDClient.h>
#import <IOKit/storage/IOBDTypes.h>
#import <IOKit/storage/IOBlockStorageDevice.h>
#import <IOKit/storage/IOBlockStorageDriver.h>
#import <IOKit/storage/IOCDBlockStorageDevice.h>
#import <IOKit/storage/IOCDMedia.h>
#import <IOKit/storage/IOCDMediaBSDClient.h>
#import <IOKit/storage/IOCDPartitionScheme.h>
#import <IOKit/storage/IOCDTypes.h>
#import <IOKit/storage/IODVDBlockStorageDevice.h>
#import <IOKit/storage/IODVDMedia.h>
#import <IOKit/storage/IODVDMediaBSDClient.h>
#import <IOKit/storage/IODVDTypes.h>
#import <IOKit/storage/IOFDiskPartitionScheme.h>
#import <IOKit/storage/IOFilterScheme.h>
#import <IOKit/storage/IOFireWireStorageCharacteristics.h>
#import <IOKit/storage/IOGUIDPartitionScheme.h>
#import <IOKit/storage/IOMedia.h>
#import <IOKit/storage/IOMediaBSDClient.h>
#import <IOKit/storage/IOPartitionScheme.h>
#import <IOKit/storage/IOStorage.h>
#import <IOKit/storage/IOStorageCardCharacteristics.h>
#import <IOKit/storage/IOStorageControllerCharacteristics.h>
#import <IOKit/storage/IOStorageDeviceCharacteristics.h>
#import <IOKit/storage/IOStorageProtocolCharacteristics.h>
#import <IOKit/storage/ata/ATASMARTLib.h>
#import <IOKit/storage/ata/IOATAStorageDefines.h>
#import <IOKit/storage/nvme/NVMeSMARTLibExternal.h>
#import <IOKit/stream/IOStreamLib.h>
#import <IOKit/stream/IOStreamShared.h>
#import <IOKit/usb/AppleUSBDefinitions.h>
#import <IOKit/usb/IOUSBHostFamilyDefinitions.h>
#import <IOKit/usb/IOUSBLib.h>
#import <IOKit/usb/USB.h>
#import <IOKit/usb/USBSpec.h>
#import <IOKit/video/IOVideoDeviceLib.h>
#import <IOKit/video/IOVideoDeviceShared.h>
#import <IOKit/video/IOVideoDeviceUserClient.h>
#import <IOKit/video/IOVideoTypes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "IOKit: %s is not implemented\n", name);
    abort();
}

IOReturn IOAccelFindAccelerator(io_service_t framebuffer, io_service_t *pAccelerator, UInt32 *pFramebufferIndex) { Stop(__func__); }
IOReturn IOAllowPowerChange(io_connect_t kernelPort, intptr_t notificationID) { Stop(__func__); }
CFMutableDictionaryRef IOBSDNameMatching(mach_port_t mainPort, uint32_t options, const char *bsdName) { Stop(__func__); }
CFDataRef IOCFSerialize(CFTypeRef object, CFOptionFlags options) { Stop(__func__); }
CFTypeRef IOCFUnserialize(const char *buffer, CFAllocatorRef allocator, CFOptionFlags options, CFStringRef *errorString) { Stop(__func__); }
CFTypeRef IOCFUnserializeBinary(const char *buffer, size_t bufferSize, CFAllocatorRef allocator, CFOptionFlags options, CFStringRef *errorString) { Stop(__func__); }
CFTypeRef IOCFUnserializeWithSize(const char *buffer, size_t bufferSize, CFAllocatorRef allocator, CFOptionFlags options, CFStringRef *errorString) { Stop(__func__); }
IOReturn IOCancelPowerChange(io_connect_t kernelPort, intptr_t notificationID) { Stop(__func__); }
kern_return_t IOCatalogueGetData(mach_port_t mainPort, uint32_t flag, char **buffer, uint32_t *size) { Stop(__func__); }
kern_return_t IOCatalogueModuleLoaded(mach_port_t mainPort, io_name_t name) { Stop(__func__); }
kern_return_t IOCatalogueReset(mach_port_t mainPort, uint32_t flag) { Stop(__func__); }
kern_return_t IOCatalogueSendData(mach_port_t mainPort, uint32_t flag, const char *buffer, uint32_t size) { Stop(__func__); }
kern_return_t IOCatalogueTerminate(mach_port_t mainPort, uint32_t flag, io_name_t description) { Stop(__func__); }
kern_return_t IOConnectAddClient(io_connect_t connect, io_connect_t client) { Stop(__func__); }
kern_return_t IOConnectAddRef(io_connect_t connect) { Stop(__func__); }
kern_return_t IOConnectCallAsyncMethod(mach_port_t connection, uint32_t selector, mach_port_t wake_port, uint64_t *reference, uint32_t referenceCnt, const uint64_t *input, uint32_t inputCnt, const void *inputStruct, size_t inputStructCnt, uint64_t *output, uint32_t *outputCnt, void *outputStruct, size_t *outputStructCnt) { Stop(__func__); }
kern_return_t IOConnectCallAsyncScalarMethod(mach_port_t connection, uint32_t selector, mach_port_t wake_port, uint64_t *reference, uint32_t referenceCnt, const uint64_t *input, uint32_t inputCnt, uint64_t *output, uint32_t *outputCnt) { Stop(__func__); }
kern_return_t IOConnectCallAsyncStructMethod(mach_port_t connection, uint32_t selector, mach_port_t wake_port, uint64_t *reference, uint32_t referenceCnt, const void *inputStruct, size_t inputStructCnt, void *outputStruct, size_t *outputStructCnt) { Stop(__func__); }
kern_return_t IOConnectCallMethod(mach_port_t connection, uint32_t selector, const uint64_t *input, uint32_t inputCnt, const void *inputStruct, size_t inputStructCnt, uint64_t *output, uint32_t *outputCnt, void *outputStruct, size_t *outputStructCnt) { Stop(__func__); }
kern_return_t IOConnectCallScalarMethod(mach_port_t connection, uint32_t selector, const uint64_t *input, uint32_t inputCnt, uint64_t *output, uint32_t *outputCnt) { Stop(__func__); }
kern_return_t IOConnectCallStructMethod(mach_port_t connection, uint32_t selector, const void *inputStruct, size_t inputStructCnt, void *outputStruct, size_t *outputStructCnt) { Stop(__func__); }
kern_return_t IOConnectGetService(io_connect_t connect, io_service_t *service) { Stop(__func__); }
kern_return_t IOConnectMapMemory(io_connect_t connect, uint32_t memoryType, task_port_t intoTask, mach_vm_address_t *atAddress, mach_vm_size_t *ofSize, IOOptionBits options) { Stop(__func__); }
kern_return_t IOConnectMapMemory64(io_connect_t connect, uint32_t memoryType, task_port_t intoTask, mach_vm_address_t *atAddress, mach_vm_size_t *ofSize, IOOptionBits options) { Stop(__func__); }
kern_return_t IOConnectRelease(io_connect_t connect) { Stop(__func__); }
kern_return_t IOConnectSetCFProperties(io_connect_t connect, CFTypeRef properties) { Stop(__func__); }
kern_return_t IOConnectSetCFProperty(io_connect_t connect, CFStringRef propertyName, CFTypeRef property) { Stop(__func__); }
kern_return_t IOConnectSetNotificationPort(io_connect_t connect, uint32_t type, mach_port_t port, uintptr_t reference) { Stop(__func__); }
kern_return_t IOConnectTrap0(io_connect_t connect, uint32_t index) { Stop(__func__); }
kern_return_t IOConnectTrap1(io_connect_t connect, uint32_t index, uintptr_t p1) { Stop(__func__); }
kern_return_t IOConnectTrap2(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2) { Stop(__func__); }
kern_return_t IOConnectTrap3(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3) { Stop(__func__); }
kern_return_t IOConnectTrap4(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3, uintptr_t p4) { Stop(__func__); }
kern_return_t IOConnectTrap5(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3, uintptr_t p4, uintptr_t p5) { Stop(__func__); }
kern_return_t IOConnectTrap6(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3, uintptr_t p4, uintptr_t p5, uintptr_t p6) { Stop(__func__); }
kern_return_t IOConnectUnmapMemory(io_connect_t connect, uint32_t memoryType, task_port_t fromTask, mach_vm_address_t atAddress) { Stop(__func__); }
kern_return_t IOConnectUnmapMemory64(io_connect_t connect, uint32_t memoryType, task_port_t fromTask, mach_vm_address_t atAddress) { Stop(__func__); }
CFDictionaryRef IOCopySystemLoadAdvisoryDetailed(void) { Stop(__func__); }
kern_return_t IOCreatePlugInInterfaceForService(io_service_t service, CFUUIDRef pluginType, CFUUIDRef interfaceType, IOCFPlugInInterface ***theInterface, SInt32 *theScore) { Stop(__func__); }
kern_return_t IOCreateReceivePort(uint32_t msgType, mach_port_t *recvPort) { Stop(__func__); }
mach_port_t IODataQueueAllocateNotificationPort(void) { Stop(__func__); }
Boolean IODataQueueDataAvailable(IODataQueueMemory *dataQueue) { Stop(__func__); }
IOReturn IODataQueueDequeue(IODataQueueMemory *dataQueue, void *data, uint32_t *dataSize) { Stop(__func__); }
IOReturn IODataQueueEnqueue(IODataQueueMemory *dataQueue, void *data, uint32_t dataSize) { Stop(__func__); }
IODataQueueEntry *IODataQueuePeek(IODataQueueMemory *dataQueue) { Stop(__func__); }
IOReturn IODataQueueSetNotificationPort(IODataQueueMemory *dataQueue, mach_port_t notifyPort) { Stop(__func__); }
IOReturn IODataQueueWaitForAvailableData(IODataQueueMemory *dataQueue, mach_port_t notificationPort) { Stop(__func__); }
IOReturn IODeregisterApp(io_object_t *notifier) { Stop(__func__); }
IOReturn IODeregisterForSystemPower(io_object_t *notifier) { Stop(__func__); }
kern_return_t IODestroyPlugInInterface(IOCFPlugInInterface **interface) { Stop(__func__); }
void IODispatchCalloutFromMessage(void *unused, mach_msg_header_t *msg, void *reference) { Stop(__func__); }
IOReturn IODisplayCommitParameters(io_service_t service, IOOptionBits options) { Stop(__func__); }
IOReturn IODisplayCopyFloatParameters(io_service_t service, IOOptionBits options, CFDictionaryRef *params) { Stop(__func__); }
IOReturn IODisplayCopyParameters(io_service_t service, IOOptionBits options, CFDictionaryRef *params) { Stop(__func__); }
CFDictionaryRef IODisplayCreateInfoDictionary(io_service_t framebuffer, IOOptionBits options) { Stop(__func__); }
io_service_t IODisplayForFramebuffer(io_service_t framebuffer, IOOptionBits options) { Stop(__func__); }
IOReturn IODisplayGetFloatParameter(io_service_t service, IOOptionBits options, CFStringRef parameterName, float *value) { Stop(__func__); }
IOReturn IODisplayGetIntegerRangeParameter(io_service_t service, IOOptionBits options, CFStringRef parameterName, SInt32 *value, SInt32 *min, SInt32 *max) { Stop(__func__); }
SInt32 IODisplayMatchDictionaries(CFDictionaryRef matching1, CFDictionaryRef matching2, IOOptionBits options) { Stop(__func__); }
IOReturn IODisplaySetFloatParameter(io_service_t service, IOOptionBits options, CFStringRef parameterName, float value) { Stop(__func__); }
IOReturn IODisplaySetIntegerParameter(io_service_t service, IOOptionBits options, CFStringRef parameterName, SInt32 value) { Stop(__func__); }
IOReturn IODisplaySetParameters(io_service_t service, IOOptionBits options, CFDictionaryRef params) { Stop(__func__); }
IOReturn IOFBCopyI2CInterfaceForBus(io_service_t framebuffer, IOOptionBits bus, io_service_t *interface) { Stop(__func__); }
IOReturn IOFBGetI2CInterfaceCount(io_service_t framebuffer, IOItemCount *count) { Stop(__func__); }
kern_return_t IOFramebufferOpen(io_service_t service, task_port_t owningTask, unsigned int type, io_connect_t *connect) { Stop(__func__); }
IOSystemLoadAdvisoryLevel IOGetSystemLoadAdvisory(void) { Stop(__func__); }
bool IOHIDAccessCheckAuditToken(IOHIDRequestType requestType, audit_token_t token) { Stop(__func__); }
IOHIDAccessType IOHIDCheckAccess(IOHIDRequestType requestType) { Stop(__func__); }
kern_return_t IOHIDCopyCFTypeParameter(io_connect_t handle, CFStringRef key, CFTypeRef *parameter) { Stop(__func__); }
kern_return_t IOHIDCreateSharedMemory(io_connect_t connect, unsigned int version) { Stop(__func__); }
void IOHIDDeviceActivate(IOHIDDeviceRef _Nonnull device) { Stop(__func__); }
void IOHIDDeviceCancel(IOHIDDeviceRef _Nonnull device) { Stop(__func__); }
IOReturn IOHIDDeviceClose(IOHIDDeviceRef _Nonnull device, IOOptionBits options) { Stop(__func__); }
Boolean IOHIDDeviceConformsTo(IOHIDDeviceRef _Nonnull device, uint32_t usagePage, uint32_t usage) { Stop(__func__); }
CFArrayRef _Nullable IOHIDDeviceCopyMatchingElements(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nullable matching, IOOptionBits options) { Stop(__func__); }
IOReturn IOHIDDeviceCopyValueMultiple(IOHIDDeviceRef _Nonnull device, CFArrayRef _Nonnull elements, CFDictionaryRef _Nullable * _Nullable pMultiple) { Stop(__func__); }
IOReturn IOHIDDeviceCopyValueMultipleWithCallback(IOHIDDeviceRef _Nonnull device, CFArrayRef _Nonnull elements, CFDictionaryRef _Nullable * _Nullable pMultiple, CFTimeInterval timeout, IOHIDValueMultipleCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
IOHIDDeviceRef _Nullable IOHIDDeviceCreate(CFAllocatorRef _Nullable allocator, io_service_t service) { Stop(__func__); }
CFTypeRef _Nullable IOHIDDeviceGetProperty(IOHIDDeviceRef _Nonnull device, CFStringRef _Nonnull key) { Stop(__func__); }
IOReturn IOHIDDeviceGetReport(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, uint8_t * _Nonnull report, CFIndex * _Nonnull pReportLength) { Stop(__func__); }
IOReturn IOHIDDeviceGetReportWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, uint8_t * _Nonnull report, CFIndex * _Nonnull pReportLength, CFTimeInterval timeout, IOHIDReportCallback _Nonnull callback, void * _Nonnull context) { Stop(__func__); }
io_service_t IOHIDDeviceGetService(IOHIDDeviceRef _Nonnull device) { Stop(__func__); }
CFTypeID IOHIDDeviceGetTypeID(void) { Stop(__func__); }
IOReturn IOHIDDeviceGetValue(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull * _Nonnull pValue) { Stop(__func__); }
IOReturn IOHIDDeviceGetValueWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull * _Nonnull pValue, CFTimeInterval timeout, IOHIDValueCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
IOReturn IOHIDDeviceGetValueWithOptions(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull * _Nonnull pValue, uint32_t options) { Stop(__func__); }
IOReturn IOHIDDeviceOpen(IOHIDDeviceRef _Nonnull device, IOOptionBits options) { Stop(__func__); }
void IOHIDDeviceRegisterInputReportCallback(IOHIDDeviceRef _Nonnull device, uint8_t * _Nonnull report, CFIndex reportLength, IOHIDReportCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void IOHIDDeviceRegisterInputReportWithTimeStampCallback(IOHIDDeviceRef _Nonnull device, uint8_t * _Nonnull report, CFIndex reportLength, IOHIDReportWithTimeStampCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void IOHIDDeviceRegisterInputValueCallback(IOHIDDeviceRef _Nonnull device, IOHIDValueCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void IOHIDDeviceRegisterRemovalCallback(IOHIDDeviceRef _Nonnull device, IOHIDCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void IOHIDDeviceScheduleWithRunLoop(IOHIDDeviceRef _Nonnull device, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void IOHIDDeviceSetCancelHandler(IOHIDDeviceRef _Nonnull device, dispatch_block_t _Nonnull handler) { Stop(__func__); }
void IOHIDDeviceSetDispatchQueue(IOHIDDeviceRef _Nonnull device, dispatch_queue_t _Nonnull queue) { Stop(__func__); }
void IOHIDDeviceSetInputValueMatching(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nullable matching) { Stop(__func__); }
void IOHIDDeviceSetInputValueMatchingMultiple(IOHIDDeviceRef _Nonnull device, CFArrayRef _Nullable multiple) { Stop(__func__); }
Boolean IOHIDDeviceSetProperty(IOHIDDeviceRef _Nonnull device, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) { Stop(__func__); }
IOReturn IOHIDDeviceSetReport(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, const uint8_t * _Nonnull report, CFIndex reportLength) { Stop(__func__); }
IOReturn IOHIDDeviceSetReportWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, const uint8_t * _Nonnull report, CFIndex reportLength, CFTimeInterval timeout, IOHIDReportCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
IOReturn IOHIDDeviceSetValue(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull value) { Stop(__func__); }
IOReturn IOHIDDeviceSetValueMultiple(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nonnull multiple) { Stop(__func__); }
IOReturn IOHIDDeviceSetValueMultipleWithCallback(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nonnull multiple, CFTimeInterval timeout, IOHIDValueMultipleCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
IOReturn IOHIDDeviceSetValueWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull value, CFTimeInterval timeout, IOHIDValueCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void IOHIDDeviceUnscheduleFromRunLoop(IOHIDDeviceRef _Nonnull device, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void IOHIDElementAttach(IOHIDElementRef _Nonnull element, IOHIDElementRef _Nonnull toAttach) { Stop(__func__); }
CFArrayRef _Nullable IOHIDElementCopyAttached(IOHIDElementRef _Nonnull element) { Stop(__func__); }
IOHIDElementRef _Nonnull IOHIDElementCreateWithDictionary(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nonnull dictionary) { Stop(__func__); }
void IOHIDElementDetach(IOHIDElementRef _Nonnull element, IOHIDElementRef _Nonnull toDetach) { Stop(__func__); }
CFArrayRef _Nullable IOHIDElementGetChildren(IOHIDElementRef _Nonnull element) { Stop(__func__); }
IOHIDElementCollectionType IOHIDElementGetCollectionType(IOHIDElementRef _Nonnull element) { Stop(__func__); }
IOHIDElementCookie IOHIDElementGetCookie(IOHIDElementRef _Nonnull element) { Stop(__func__); }
IOHIDDeviceRef _Nonnull IOHIDElementGetDevice(IOHIDElementRef _Nonnull element) { Stop(__func__); }
CFIndex IOHIDElementGetLogicalMax(IOHIDElementRef _Nonnull element) { Stop(__func__); }
CFIndex IOHIDElementGetLogicalMin(IOHIDElementRef _Nonnull element) { Stop(__func__); }
CFStringRef _Nonnull IOHIDElementGetName(IOHIDElementRef _Nonnull element) { Stop(__func__); }
IOHIDElementRef _Nullable IOHIDElementGetParent(IOHIDElementRef _Nonnull element) { Stop(__func__); }
CFIndex IOHIDElementGetPhysicalMax(IOHIDElementRef _Nonnull element) { Stop(__func__); }
CFIndex IOHIDElementGetPhysicalMin(IOHIDElementRef _Nonnull element) { Stop(__func__); }
CFTypeRef _Nullable IOHIDElementGetProperty(IOHIDElementRef _Nonnull element, CFStringRef _Nonnull key) { Stop(__func__); }
uint32_t IOHIDElementGetReportCount(IOHIDElementRef _Nonnull element) { Stop(__func__); }
uint32_t IOHIDElementGetReportID(IOHIDElementRef _Nonnull element) { Stop(__func__); }
uint32_t IOHIDElementGetReportSize(IOHIDElementRef _Nonnull element) { Stop(__func__); }
IOHIDElementType IOHIDElementGetType(IOHIDElementRef _Nonnull element) { Stop(__func__); }
CFTypeID IOHIDElementGetTypeID(void) { Stop(__func__); }
uint32_t IOHIDElementGetUnit(IOHIDElementRef _Nonnull element) { Stop(__func__); }
uint32_t IOHIDElementGetUnitExponent(IOHIDElementRef _Nonnull element) { Stop(__func__); }
uint32_t IOHIDElementGetUsage(IOHIDElementRef _Nonnull element) { Stop(__func__); }
uint32_t IOHIDElementGetUsagePage(IOHIDElementRef _Nonnull element) { Stop(__func__); }
Boolean IOHIDElementHasNullState(IOHIDElementRef _Nonnull element) { Stop(__func__); }
Boolean IOHIDElementHasPreferredState(IOHIDElementRef _Nonnull element) { Stop(__func__); }
Boolean IOHIDElementIsArray(IOHIDElementRef _Nonnull element) { Stop(__func__); }
Boolean IOHIDElementIsNonLinear(IOHIDElementRef _Nonnull element) { Stop(__func__); }
Boolean IOHIDElementIsRelative(IOHIDElementRef _Nonnull element) { Stop(__func__); }
Boolean IOHIDElementIsVirtual(IOHIDElementRef _Nonnull element) { Stop(__func__); }
Boolean IOHIDElementIsWrapping(IOHIDElementRef _Nonnull element) { Stop(__func__); }
Boolean IOHIDElementSetProperty(IOHIDElementRef _Nonnull element, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) { Stop(__func__); }
CFTypeRef _Nullable IOHIDEventSystemClientCopyProperty(IOHIDEventSystemClientRef _Nonnull client, CFStringRef _Nonnull key) { Stop(__func__); }
CFArrayRef _Nullable IOHIDEventSystemClientCopyServices(IOHIDEventSystemClientRef _Nonnull client) { Stop(__func__); }
IOHIDEventSystemClientRef _Nonnull IOHIDEventSystemClientCreateSimpleClient(CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFTypeID IOHIDEventSystemClientGetTypeID(void) { Stop(__func__); }
Boolean IOHIDEventSystemClientSetProperty(IOHIDEventSystemClientRef _Nonnull client, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) { Stop(__func__); }
kern_return_t IOHIDGetAccelerationWithKey(io_connect_t handle, CFStringRef key, double *acceleration) { Stop(__func__); }
kern_return_t IOHIDGetActivityState(io_connect_t handle, bool *hidActivityIdle) { Stop(__func__); }
kern_return_t IOHIDGetButtonEventNum(io_connect_t connect, NXMouseButton button, int *eventNum) { Stop(__func__); }
kern_return_t IOHIDGetModifierLockState(io_connect_t handle, int selector, bool *state) { Stop(__func__); }
kern_return_t IOHIDGetMouseAcceleration(io_connect_t handle, double *acceleration) { Stop(__func__); }
kern_return_t IOHIDGetMouseButtonMode(io_connect_t handle, int *mode) { Stop(__func__); }
kern_return_t IOHIDGetParameter(io_connect_t handle, CFStringRef key, IOByteCount maxSize, void *bytes, IOByteCount *actualSize) { Stop(__func__); }
kern_return_t IOHIDGetScrollAcceleration(io_connect_t handle, double *acceleration) { Stop(__func__); }
kern_return_t IOHIDGetStateForSelector(io_connect_t handle, int selector, UInt32 *state) { Stop(__func__); }
void IOHIDManagerActivate(IOHIDManagerRef _Nonnull manager) { Stop(__func__); }
void IOHIDManagerCancel(IOHIDManagerRef _Nonnull manager) { Stop(__func__); }
IOReturn IOHIDManagerClose(IOHIDManagerRef _Nonnull manager, IOOptionBits options) { Stop(__func__); }
CFSetRef _Nullable IOHIDManagerCopyDevices(IOHIDManagerRef _Nonnull manager) { Stop(__func__); }
IOHIDManagerRef _Nonnull IOHIDManagerCreate(CFAllocatorRef _Nullable allocator, IOOptionBits options) { Stop(__func__); }
CFTypeRef _Nullable IOHIDManagerGetProperty(IOHIDManagerRef _Nonnull manager, CFStringRef _Nonnull key) { Stop(__func__); }
CFTypeID IOHIDManagerGetTypeID(void) { Stop(__func__); }
IOReturn IOHIDManagerOpen(IOHIDManagerRef _Nonnull manager, IOOptionBits options) { Stop(__func__); }
void IOHIDManagerRegisterDeviceMatchingCallback(IOHIDManagerRef _Nonnull manager, IOHIDDeviceCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void IOHIDManagerRegisterDeviceRemovalCallback(IOHIDManagerRef _Nonnull manager, IOHIDDeviceCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void IOHIDManagerRegisterInputReportCallback(IOHIDManagerRef _Nonnull manager, IOHIDReportCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void IOHIDManagerRegisterInputReportWithTimeStampCallback(IOHIDManagerRef _Nonnull manager, IOHIDReportWithTimeStampCallback _Nonnull callback, void * _Nullable context) { Stop(__func__); }
void IOHIDManagerRegisterInputValueCallback(IOHIDManagerRef _Nonnull manager, IOHIDValueCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
void IOHIDManagerSaveToPropertyDomain(IOHIDManagerRef _Nonnull manager, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName, IOOptionBits options) { Stop(__func__); }
void IOHIDManagerScheduleWithRunLoop(IOHIDManagerRef _Nonnull manager, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void IOHIDManagerSetCancelHandler(IOHIDManagerRef _Nonnull manager, dispatch_block_t _Nonnull handler) { Stop(__func__); }
void IOHIDManagerSetDeviceMatching(IOHIDManagerRef _Nonnull manager, CFDictionaryRef _Nullable matching) { Stop(__func__); }
void IOHIDManagerSetDeviceMatchingMultiple(IOHIDManagerRef _Nonnull manager, CFArrayRef _Nullable multiple) { Stop(__func__); }
void IOHIDManagerSetDispatchQueue(IOHIDManagerRef _Nonnull manager, dispatch_queue_t _Nonnull queue) { Stop(__func__); }
void IOHIDManagerSetInputValueMatching(IOHIDManagerRef _Nonnull manager, CFDictionaryRef _Nullable matching) { Stop(__func__); }
void IOHIDManagerSetInputValueMatchingMultiple(IOHIDManagerRef _Nonnull manager, CFArrayRef _Nullable multiple) { Stop(__func__); }
Boolean IOHIDManagerSetProperty(IOHIDManagerRef _Nonnull manager, CFStringRef _Nonnull key, CFTypeRef _Nonnull value) { Stop(__func__); }
void IOHIDManagerUnscheduleFromRunLoop(IOHIDManagerRef _Nonnull manager, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
kern_return_t IOHIDPostEvent(io_connect_t connect, UInt32 eventType, IOGPoint location, const NXEventData *eventData, UInt32 eventDataVersion, IOOptionBits eventFlags, IOOptionBits options) { Stop(__func__); }
void IOHIDQueueActivate(IOHIDQueueRef _Nonnull queue) { Stop(__func__); }
void IOHIDQueueAddElement(IOHIDQueueRef _Nonnull queue, IOHIDElementRef _Nonnull element) { Stop(__func__); }
void IOHIDQueueCancel(IOHIDQueueRef _Nonnull queue) { Stop(__func__); }
Boolean IOHIDQueueContainsElement(IOHIDQueueRef _Nonnull queue, IOHIDElementRef _Nonnull element) { Stop(__func__); }
IOHIDValueRef _Nullable IOHIDQueueCopyNextValue(IOHIDQueueRef _Nonnull queue) { Stop(__func__); }
IOHIDValueRef _Nullable IOHIDQueueCopyNextValueWithTimeout(IOHIDQueueRef _Nonnull queue, CFTimeInterval timeout) { Stop(__func__); }
IOHIDQueueRef _Nullable IOHIDQueueCreate(CFAllocatorRef _Nullable allocator, IOHIDDeviceRef _Nonnull device, CFIndex depth, IOOptionBits options) { Stop(__func__); }
CFIndex IOHIDQueueGetDepth(IOHIDQueueRef _Nonnull queue) { Stop(__func__); }
IOHIDDeviceRef _Nonnull IOHIDQueueGetDevice(IOHIDQueueRef _Nonnull queue) { Stop(__func__); }
CFTypeID IOHIDQueueGetTypeID(void) { Stop(__func__); }
void IOHIDQueueRegisterValueAvailableCallback(IOHIDQueueRef _Nonnull queue, IOHIDCallback _Nonnull callback, void * _Nullable context) { Stop(__func__); }
void IOHIDQueueRemoveElement(IOHIDQueueRef _Nonnull queue, IOHIDElementRef _Nonnull element) { Stop(__func__); }
void IOHIDQueueScheduleWithRunLoop(IOHIDQueueRef _Nonnull queue, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void IOHIDQueueSetCancelHandler(IOHIDQueueRef _Nonnull queue, dispatch_block_t _Nonnull handler) { Stop(__func__); }
void IOHIDQueueSetDepth(IOHIDQueueRef _Nonnull queue, CFIndex depth) { Stop(__func__); }
void IOHIDQueueSetDispatchQueue(IOHIDQueueRef _Nonnull queue, dispatch_queue_t _Nonnull dispatchQueue) { Stop(__func__); }
void IOHIDQueueStart(IOHIDQueueRef _Nonnull queue) { Stop(__func__); }
void IOHIDQueueStop(IOHIDQueueRef _Nonnull queue) { Stop(__func__); }
void IOHIDQueueUnscheduleFromRunLoop(IOHIDQueueRef _Nonnull queue, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
kern_return_t IOHIDRegisterVirtualDisplay(io_connect_t handle, UInt32 *display_token) { Stop(__func__); }
bool IOHIDRequestAccess(IOHIDRequestType requestType) { Stop(__func__); }
boolean_t IOHIDServiceClientConformsTo(IOHIDServiceClientRef _Nonnull service, uint32_t usagePage, uint32_t usage) { Stop(__func__); }
CFTypeRef _Nullable IOHIDServiceClientCopyProperty(IOHIDServiceClientRef _Nonnull service, CFStringRef _Nonnull key) { Stop(__func__); }
CFTypeRef _Nonnull IOHIDServiceClientGetRegistryID(IOHIDServiceClientRef _Nonnull service) { Stop(__func__); }
CFTypeID IOHIDServiceClientGetTypeID(void) { Stop(__func__); }
Boolean IOHIDServiceClientSetProperty(IOHIDServiceClientRef _Nonnull service, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) { Stop(__func__); }
kern_return_t IOHIDSetAccelerationWithKey(io_connect_t handle, CFStringRef key, double acceleration) { Stop(__func__); }
kern_return_t IOHIDSetCFTypeParameter(io_connect_t handle, CFStringRef key, CFTypeRef parameter) { Stop(__func__); }
kern_return_t IOHIDSetCursorEnable(io_connect_t connect, boolean_t enable) { Stop(__func__); }
kern_return_t IOHIDSetEventsEnable(io_connect_t connect, boolean_t enable) { Stop(__func__); }
kern_return_t IOHIDSetModifierLockState(io_connect_t handle, int selector, bool state) { Stop(__func__); }
kern_return_t IOHIDSetMouseAcceleration(io_connect_t handle, double acceleration) { Stop(__func__); }
kern_return_t IOHIDSetMouseButtonMode(io_connect_t handle, int mode) { Stop(__func__); }
kern_return_t IOHIDSetMouseLocation(io_connect_t connect, int x, int y) { Stop(__func__); }
kern_return_t IOHIDSetParameter(io_connect_t handle, CFStringRef key, const void *bytes, IOByteCount size) { Stop(__func__); }
kern_return_t IOHIDSetScrollAcceleration(io_connect_t handle, double acceleration) { Stop(__func__); }
kern_return_t IOHIDSetStateForSelector(io_connect_t handle, int selector, UInt32 state) { Stop(__func__); }
kern_return_t IOHIDSetVirtualDisplayBounds(io_connect_t handle, UInt32 display_token, const IOGBounds *bounds) { Stop(__func__); }
void IOHIDTransactionAddElement(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element) { Stop(__func__); }
void IOHIDTransactionClear(IOHIDTransactionRef _Nonnull transaction) { Stop(__func__); }
IOReturn IOHIDTransactionCommit(IOHIDTransactionRef _Nonnull transaction) { Stop(__func__); }
IOReturn IOHIDTransactionCommitWithCallback(IOHIDTransactionRef _Nonnull transaction, CFTimeInterval timeout, IOHIDCallback _Nullable callback, void * _Nullable context) { Stop(__func__); }
Boolean IOHIDTransactionContainsElement(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element) { Stop(__func__); }
IOHIDTransactionRef _Nullable IOHIDTransactionCreate(CFAllocatorRef _Nullable allocator, IOHIDDeviceRef _Nonnull device, IOHIDTransactionDirectionType direction, IOOptionBits options) { Stop(__func__); }
IOHIDDeviceRef _Nonnull IOHIDTransactionGetDevice(IOHIDTransactionRef _Nonnull transaction) { Stop(__func__); }
IOHIDTransactionDirectionType IOHIDTransactionGetDirection(IOHIDTransactionRef _Nonnull transaction) { Stop(__func__); }
CFTypeID IOHIDTransactionGetTypeID(void) { Stop(__func__); }
IOHIDValueRef _Nullable IOHIDTransactionGetValue(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element, IOOptionBits options) { Stop(__func__); }
void IOHIDTransactionRemoveElement(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element) { Stop(__func__); }
void IOHIDTransactionScheduleWithRunLoop(IOHIDTransactionRef _Nonnull transaction, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
void IOHIDTransactionSetDirection(IOHIDTransactionRef _Nonnull transaction, IOHIDTransactionDirectionType direction) { Stop(__func__); }
void IOHIDTransactionSetValue(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull value, IOOptionBits options) { Stop(__func__); }
void IOHIDTransactionUnscheduleFromRunLoop(IOHIDTransactionRef _Nonnull transaction, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) { Stop(__func__); }
kern_return_t IOHIDUnregisterVirtualDisplay(io_connect_t handle, UInt32 display_token) { Stop(__func__); }
void IOHIDUserDeviceActivate(IOHIDUserDeviceRef _Nonnull device) { Stop(__func__); }
void IOHIDUserDeviceCancel(IOHIDUserDeviceRef _Nonnull device) { Stop(__func__); }
CFTypeRef _Nullable IOHIDUserDeviceCopyProperty(IOHIDUserDeviceRef _Nonnull device, CFStringRef _Nonnull key) { Stop(__func__); }
IOHIDUserDeviceRef _Nullable IOHIDUserDeviceCreateWithProperties(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nonnull properties, IOOptionBits options) { Stop(__func__); }
CFTypeID IOHIDUserDeviceGetTypeID(void) { Stop(__func__); }
IOReturn IOHIDUserDeviceHandleReportWithTimeStamp(IOHIDUserDeviceRef _Nonnull device, uint64_t timestamp, const uint8_t * _Nonnull report, CFIndex reportLength) { Stop(__func__); }
void IOHIDUserDeviceRegisterGetReportBlock(IOHIDUserDeviceRef _Nonnull device, IOHIDUserDeviceGetReportBlock _Nonnull block) { Stop(__func__); }
void IOHIDUserDeviceRegisterSetReportBlock(IOHIDUserDeviceRef _Nonnull device, IOHIDUserDeviceSetReportBlock _Nonnull block) { Stop(__func__); }
void IOHIDUserDeviceSetCancelHandler(IOHIDUserDeviceRef _Nonnull device, dispatch_block_t _Nonnull handler) { Stop(__func__); }
void IOHIDUserDeviceSetDispatchQueue(IOHIDUserDeviceRef _Nonnull device, dispatch_queue_t _Nonnull queue) { Stop(__func__); }
Boolean IOHIDUserDeviceSetProperty(IOHIDUserDeviceRef _Nonnull device, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) { Stop(__func__); }
IOHIDValueRef _Nullable IOHIDValueCreateWithBytes(CFAllocatorRef _Nullable allocator, IOHIDElementRef _Nonnull element, uint64_t timeStamp, const uint8_t * _Nonnull bytes, CFIndex length) { Stop(__func__); }
IOHIDValueRef _Nullable IOHIDValueCreateWithBytesNoCopy(CFAllocatorRef _Nullable allocator, IOHIDElementRef _Nonnull element, uint64_t timeStamp, const uint8_t * _Nonnull bytes, CFIndex length) { Stop(__func__); }
IOHIDValueRef _Nonnull IOHIDValueCreateWithIntegerValue(CFAllocatorRef _Nullable allocator, IOHIDElementRef _Nonnull element, uint64_t timeStamp, CFIndex value) { Stop(__func__); }
const uint8_t * _Nonnull IOHIDValueGetBytePtr(IOHIDValueRef _Nonnull value) { Stop(__func__); }
IOHIDElementRef _Nonnull IOHIDValueGetElement(IOHIDValueRef _Nonnull value) { Stop(__func__); }
CFIndex IOHIDValueGetIntegerValue(IOHIDValueRef _Nonnull value) { Stop(__func__); }
CFIndex IOHIDValueGetLength(IOHIDValueRef _Nonnull value) { Stop(__func__); }
double_t IOHIDValueGetScaledValue(IOHIDValueRef _Nonnull value, IOHIDValueScaleType type) { Stop(__func__); }
uint64_t IOHIDValueGetTimeStamp(IOHIDValueRef _Nonnull value) { Stop(__func__); }
CFTypeID IOHIDValueGetTypeID(void) { Stop(__func__); }
IOReturn IOI2CCopyInterfaceForID(CFTypeRef identifier, io_service_t *interface) { Stop(__func__); }
IOReturn IOI2CInterfaceClose(IOI2CConnectRef connect, IOOptionBits options) { Stop(__func__); }
IOReturn IOI2CInterfaceOpen(io_service_t interface, IOOptionBits options, IOI2CConnectRef *connect) { Stop(__func__); }
IOReturn IOI2CSendRequest(IOI2CConnectRef connect, IOOptionBits options, IOI2CRequest *request) { Stop(__func__); }
boolean_t IOIteratorIsValid(io_iterator_t iterator) { Stop(__func__); }
io_object_t IOIteratorNext(io_iterator_t iterator) { Stop(__func__); }
void IOIteratorReset(io_iterator_t iterator) { Stop(__func__); }
kern_return_t IOKitGetBusyState(mach_port_t mainPort, uint32_t *busyState) { Stop(__func__); }
kern_return_t IOKitWaitQuiet(mach_port_t mainPort, mach_timespec_t *waitTime) { Stop(__func__); }
kern_return_t IOMainPort(mach_port_t bootstrapPort, mach_port_t *mainPort) { Stop(__func__); }
kern_return_t IOMasterPort(mach_port_t bootstrapPort, mach_port_t *mainPort) { Stop(__func__); }
IOReturn IONetworkClose(io_connect_t con) { Stop(__func__); }
IOReturn IONetworkGetDataCapacity(io_connect_t conObject, IONDHandle dataHandle, UInt32 *capacityP) { Stop(__func__); }
IOReturn IONetworkGetDataHandle(io_connect_t conObject, const char *dataName, IONDHandle *dataHandleP) { Stop(__func__); }
IOReturn IONetworkGetPacketFiltersMask(io_connect_t connect, const io_name_t filterGroup, UInt32 *filtersMask, IOOptionBits options) { Stop(__func__); }
IOReturn IONetworkOpen(io_object_t obj, io_connect_t *con) { Stop(__func__); }
IOReturn IONetworkReadData(io_connect_t conObj, IONDHandle dataHandle, UInt8 *destBuf, UInt32 *inOutSizeP) { Stop(__func__); }
IOReturn IONetworkResetData(io_connect_t conObject, IONDHandle dataHandle) { Stop(__func__); }
IOReturn IONetworkSetPacketFiltersMask(io_connect_t connect, const io_name_t filterGroup, UInt32 filtersMask, IOOptionBits options) { Stop(__func__); }
IOReturn IONetworkWriteData(io_connect_t conObj, IONDHandle dataHandle, UInt8 *srcBuf, UInt32 inSize) { Stop(__func__); }
IONotificationPortRef IONotificationPortCreate(mach_port_t mainPort) { Stop(__func__); }
void IONotificationPortDestroy(IONotificationPortRef notify) { Stop(__func__); }
mach_port_t IONotificationPortGetMachPort(IONotificationPortRef notify) { Stop(__func__); }
CFRunLoopSourceRef IONotificationPortGetRunLoopSource(IONotificationPortRef notify) { Stop(__func__); }
void IONotificationPortSetDispatchQueue(IONotificationPortRef notify, dispatch_queue_t queue) { Stop(__func__); }
kern_return_t IONotificationPortSetImportanceReceiver(IONotificationPortRef notify) { Stop(__func__); }
boolean_t IOObjectConformsTo(io_object_t object, const io_name_t className) { Stop(__func__); }
CFStringRef IOObjectCopyBundleIdentifierForClass(CFStringRef classname) { Stop(__func__); }
CFStringRef IOObjectCopyClass(io_object_t object) { Stop(__func__); }
CFStringRef IOObjectCopySuperclassForClass(CFStringRef classname) { Stop(__func__); }
kern_return_t IOObjectGetClass(io_object_t object, io_name_t className) { Stop(__func__); }
uint32_t IOObjectGetKernelRetainCount(io_object_t object) { Stop(__func__); }
uint32_t IOObjectGetRetainCount(io_object_t object) { Stop(__func__); }
uint32_t IOObjectGetUserRetainCount(io_object_t object) { Stop(__func__); }
boolean_t IOObjectIsEqualTo(io_object_t object, io_object_t anObject) { Stop(__func__); }
kern_return_t IOObjectRelease(io_object_t object) { Stop(__func__); }
kern_return_t IOObjectRetain(io_object_t object) { Stop(__func__); }
CFMutableDictionaryRef IOOpenFirmwarePathMatching(mach_port_t mainPort, uint32_t options, const char *path) { Stop(__func__); }
CFDictionaryRef IOPMAssertionCopyProperties(IOPMAssertionID theAssertion) { Stop(__func__); }
IOReturn IOPMAssertionCreate(CFStringRef AssertionType, IOPMAssertionLevel AssertionLevel, IOPMAssertionID *AssertionID) { Stop(__func__); }
IOReturn IOPMAssertionCreateWithDescription(CFStringRef AssertionType, CFStringRef Name, CFStringRef Details, CFStringRef HumanReadableReason, CFStringRef LocalizationBundlePath, CFTimeInterval Timeout, CFStringRef TimeoutAction, IOPMAssertionID *AssertionID) { Stop(__func__); }
IOReturn IOPMAssertionCreateWithName(CFStringRef AssertionType, IOPMAssertionLevel AssertionLevel, CFStringRef AssertionName, IOPMAssertionID *AssertionID) { Stop(__func__); }
IOReturn IOPMAssertionCreateWithProperties(CFDictionaryRef AssertionProperties, IOPMAssertionID *AssertionID) { Stop(__func__); }
IOReturn IOPMAssertionDeclareUserActivity(CFStringRef AssertionName, IOPMUserActiveType userType, IOPMAssertionID *AssertionID) { Stop(__func__); }
IOReturn IOPMAssertionRelease(IOPMAssertionID AssertionID) { Stop(__func__); }
void IOPMAssertionRetain(IOPMAssertionID theAssertion) { Stop(__func__); }
IOReturn IOPMAssertionSetProperty(IOPMAssertionID theAssertion, CFStringRef theProperty, CFTypeRef theValue) { Stop(__func__); }
IOReturn IOPMCancelScheduledPowerEvent(CFDateRef time_to_wake, CFStringRef my_id, CFStringRef type) { Stop(__func__); }
IOReturn IOPMCopyAssertionsByProcess(CFDictionaryRef *AssertionsByPID) { Stop(__func__); }
IOReturn IOPMCopyAssertionsStatus(CFDictionaryRef *AssertionsStatus) { Stop(__func__); }
IOReturn IOPMCopyBatteryInfo(mach_port_t masterPort, CFArrayRef *info) { Stop(__func__); }
IOReturn IOPMCopyCPUPowerStatus(CFDictionaryRef *cpuPowerStatus) { Stop(__func__); }
CFArrayRef IOPMCopyScheduledPowerEvents(void) { Stop(__func__); }
IOReturn IOPMDeclareNetworkClientActivity(CFStringRef AssertionName, IOPMAssertionID *AssertionID) { Stop(__func__); }
io_connect_t IOPMFindPowerManagement(mach_port_t master_device_port) { Stop(__func__); }
IOReturn IOPMGetAggressiveness(io_connect_t fb, unsigned long type, unsigned long *aggressiveness) { Stop(__func__); }
IOReturn IOPMGetThermalWarningLevel(uint32_t *thermalLevel) { Stop(__func__); }
IOReturn IOPMSchedulePowerEvent(CFDateRef time_to_wake, CFStringRef my_id, CFStringRef type) { Stop(__func__); }
IOReturn IOPMSetAggressiveness(io_connect_t fb, unsigned long type, unsigned long aggressiveness) { Stop(__func__); }
boolean_t IOPMSleepEnabled(void) { Stop(__func__); }
IOReturn IOPMSleepSystem(io_connect_t fb) { Stop(__func__); }
CFDictionaryRef IOPSCopyExternalPowerAdapterDetails(void) { Stop(__func__); }
CFTypeRef IOPSCopyPowerSourcesInfo(void) { Stop(__func__); }
CFArrayRef IOPSCopyPowerSourcesList(CFTypeRef blob) { Stop(__func__); }
CFRunLoopSourceRef IOPSCreateLimitedPowerNotification(IOPowerSourceCallbackType callback, void *context) { Stop(__func__); }
IOPSLowBatteryWarningLevel IOPSGetBatteryWarningLevel(void) { Stop(__func__); }
CFDictionaryRef IOPSGetPowerSourceDescription(CFTypeRef blob, CFTypeRef ps) { Stop(__func__); }
CFStringRef IOPSGetProvidingPowerSourceType(CFTypeRef snapshot) { Stop(__func__); }
CFTimeInterval IOPSGetTimeRemainingEstimate(void) { Stop(__func__); }
CFRunLoopSourceRef IOPSNotificationCreateRunLoopSource(IOPowerSourceCallbackType callback, void *context) { Stop(__func__); }
io_connect_t IORegisterApp(void *refcon, io_service_t theDriver, IONotificationPortRef *thePortRef, IOServiceInterestCallback callback, io_object_t *notifier) { Stop(__func__); }
io_connect_t IORegisterForSystemPower(void *refcon, IONotificationPortRef *thePortRef, IOServiceInterestCallback callback, io_object_t *notifier) { Stop(__func__); }
kern_return_t IORegistryCreateIterator(mach_port_t mainPort, const io_name_t plane, IOOptionBits options, io_iterator_t *iterator) { Stop(__func__); }
io_registry_entry_t IORegistryEntryCopyFromPath(mach_port_t mainPort, CFStringRef path) { Stop(__func__); }
CFStringRef IORegistryEntryCopyPath(io_registry_entry_t entry, const io_name_t plane) { Stop(__func__); }
kern_return_t IORegistryEntryCreateCFProperties(io_registry_entry_t entry, CFMutableDictionaryRef *properties, CFAllocatorRef allocator, IOOptionBits options) { Stop(__func__); }
CFTypeRef IORegistryEntryCreateCFProperty(io_registry_entry_t entry, CFStringRef key, CFAllocatorRef allocator, IOOptionBits options) { Stop(__func__); }
kern_return_t IORegistryEntryCreateIterator(io_registry_entry_t entry, const io_name_t plane, IOOptionBits options, io_iterator_t *iterator) { Stop(__func__); }
io_registry_entry_t IORegistryEntryFromPath(mach_port_t mainPort, const io_string_t path) { Stop(__func__); }
kern_return_t IORegistryEntryGetChildEntry(io_registry_entry_t entry, const io_name_t plane, io_registry_entry_t *child) { Stop(__func__); }
kern_return_t IORegistryEntryGetChildIterator(io_registry_entry_t entry, const io_name_t plane, io_iterator_t *iterator) { Stop(__func__); }
kern_return_t IORegistryEntryGetLocationInPlane(io_registry_entry_t entry, const io_name_t plane, io_name_t location) { Stop(__func__); }
kern_return_t IORegistryEntryGetName(io_registry_entry_t entry, io_name_t name) { Stop(__func__); }
kern_return_t IORegistryEntryGetNameInPlane(io_registry_entry_t entry, const io_name_t plane, io_name_t name) { Stop(__func__); }
kern_return_t IORegistryEntryGetParentEntry(io_registry_entry_t entry, const io_name_t plane, io_registry_entry_t *parent) { Stop(__func__); }
kern_return_t IORegistryEntryGetParentIterator(io_registry_entry_t entry, const io_name_t plane, io_iterator_t *iterator) { Stop(__func__); }
kern_return_t IORegistryEntryGetPath(io_registry_entry_t entry, const io_name_t plane, io_string_t path) { Stop(__func__); }
kern_return_t IORegistryEntryGetProperty(io_registry_entry_t entry, const io_name_t propertyName, io_struct_inband_t buffer, uint32_t *size) { Stop(__func__); }
kern_return_t IORegistryEntryGetRegistryEntryID(io_registry_entry_t entry, uint64_t *entryID) { Stop(__func__); }
CFMutableDictionaryRef IORegistryEntryIDMatching(uint64_t entryID) { Stop(__func__); }
boolean_t IORegistryEntryInPlane(io_registry_entry_t entry, const io_name_t plane) { Stop(__func__); }
CFTypeRef IORegistryEntrySearchCFProperty(io_registry_entry_t entry, const io_name_t plane, CFStringRef key, CFAllocatorRef allocator, IOOptionBits options) { Stop(__func__); }
kern_return_t IORegistryEntrySetCFProperties(io_registry_entry_t entry, CFTypeRef properties) { Stop(__func__); }
kern_return_t IORegistryEntrySetCFProperty(io_registry_entry_t entry, CFStringRef propertyName, CFTypeRef property) { Stop(__func__); }
io_registry_entry_t IORegistryGetRootEntry(mach_port_t mainPort) { Stop(__func__); }
kern_return_t IORegistryIteratorEnterEntry(io_iterator_t iterator) { Stop(__func__); }
kern_return_t IORegistryIteratorExitEntry(io_iterator_t iterator) { Stop(__func__); }
kern_return_t IOServiceAddInterestNotification(IONotificationPortRef notifyPort, io_service_t service, const io_name_t interestType, IOServiceInterestCallback callback, void *refCon, io_object_t *notification) { Stop(__func__); }
kern_return_t IOServiceAddMatchingNotification(IONotificationPortRef notifyPort, const io_name_t notificationType, CFDictionaryRef matching, IOServiceMatchingCallback callback, void *refCon, io_iterator_t *notification) { Stop(__func__); }
kern_return_t IOServiceAddNotification(mach_port_t mainPort, const io_name_t notificationType, CFDictionaryRef matching, mach_port_t wakePort, uintptr_t reference, io_iterator_t *notification) { Stop(__func__); }
kern_return_t IOServiceAuthorize(io_service_t service, uint32_t options) { Stop(__func__); }
kern_return_t IOServiceClose(io_connect_t connect) { Stop(__func__); }
kern_return_t IOServiceGetBusyState(io_service_t service, uint32_t *busyState) { Stop(__func__); }
io_service_t IOServiceGetMatchingService(mach_port_t mainPort, CFDictionaryRef matching) { Stop(__func__); }
kern_return_t IOServiceGetMatchingServices(mach_port_t mainPort, CFDictionaryRef matching, io_iterator_t *existing) { Stop(__func__); }
kern_return_t IOServiceMatchPropertyTable(io_service_t service, CFDictionaryRef matching, boolean_t *matches) { Stop(__func__); }
CFMutableDictionaryRef IOServiceMatching(const char *name) { Stop(__func__); }
CFMutableDictionaryRef IOServiceNameMatching(const char *name) { Stop(__func__); }
kern_return_t IOServiceOFPathToBSDName(mach_port_t mainPort, const io_name_t openFirmwarePath, io_name_t bsdName) { Stop(__func__); }
kern_return_t IOServiceOpen(io_service_t service, task_port_t owningTask, uint32_t type, io_connect_t *connect) { Stop(__func__); }
int IOServiceOpenAsFileDescriptor(io_service_t service, int oflag) { Stop(__func__); }
kern_return_t IOServiceRequestProbe(io_service_t service, uint32_t options) { Stop(__func__); }
kern_return_t IOServiceWaitQuiet(io_service_t service, mach_timespec_t *waitTime) { Stop(__func__); }
Boolean IOURLCreateDataAndPropertiesFromResource(CFAllocatorRef alloc, CFURLRef url, CFDataRef *resourceData, CFDictionaryRef *properties, CFArrayRef desiredProperties, SInt32 *errorCode) { Stop(__func__); }
CFTypeRef IOURLCreatePropertyFromResource(CFAllocatorRef alloc, CFURLRef url, CFStringRef property, SInt32 *errorCode) { Stop(__func__); }
CFDictionaryRef KextManagerCopyLoadedKextInfo(CFArrayRef kextIdentifiers, CFArrayRef infoKeys) { Stop(__func__); }
CFURLRef KextManagerCreateURLForBundleIdentifier(CFAllocatorRef allocator, CFStringRef kextIdentifier) { Stop(__func__); }
OSReturn KextManagerLoadKextWithIdentifier(CFStringRef kextIdentifier, CFArrayRef dependencyKextAndFolderURLs) { Stop(__func__); }
OSReturn KextManagerLoadKextWithURL(CFURLRef kextURL, CFArrayRef dependencyKextAndFolderURLs) { Stop(__func__); }
OSReturn KextManagerUnloadKextWithIdentifier(CFStringRef kextIdentifier) { Stop(__func__); }
double NXClickTime(NXEventHandle handle) { Stop(__func__); }
void NXCloseEventStatus(NXEventHandle handle) { Stop(__func__); }
NXEventSystemInfoType NXEventSystemInfo(NXEventHandle handle, char *flavor, int *evs_info, unsigned int *evs_info_cnt) { Stop(__func__); }
void NXGetClickSpace(NXEventHandle handle, NXSize *area) { Stop(__func__); }
double NXKeyRepeatInterval(NXEventHandle handle) { Stop(__func__); }
double NXKeyRepeatThreshold(NXEventHandle handle) { Stop(__func__); }
NXEventHandle NXOpenEventStatus(void) { Stop(__func__); }
void NXResetKeyboard(NXEventHandle handle) { Stop(__func__); }
void NXResetMouse(NXEventHandle handle) { Stop(__func__); }
void NXSetClickSpace(NXEventHandle handle, NXSize *area) { Stop(__func__); }
void NXSetClickTime(NXEventHandle handle, double seconds) { Stop(__func__); }
void NXSetKeyRepeatInterval(NXEventHandle handle, double seconds) { Stop(__func__); }
void NXSetKeyRepeatThreshold(NXEventHandle handle, double threshold) { Stop(__func__); }
kern_return_t OSGetNotificationFromMessage(mach_msg_header_t *msg, uint32_t index, uint32_t *type, uintptr_t *reference, void **content, vm_size_t *size) { Stop(__func__); }
