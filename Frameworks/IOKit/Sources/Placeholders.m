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
CFDataRef IOCFSerialize(CFTypeRef object, CFOptionFlags options) { Stop(__func__); }
CFTypeRef IOCFUnserialize(const char *buffer, CFAllocatorRef allocator, CFOptionFlags options, CFStringRef *errorString) { Stop(__func__); }
CFTypeRef IOCFUnserializeBinary(const char *buffer, size_t bufferSize, CFAllocatorRef allocator, CFOptionFlags options, CFStringRef *errorString) { Stop(__func__); }
CFTypeRef IOCFUnserializeWithSize(const char *buffer, size_t bufferSize, CFAllocatorRef allocator, CFOptionFlags options, CFStringRef *errorString) { Stop(__func__); }
kern_return_t IOCatalogueGetData(mach_port_t mainPort, uint32_t flag, char **buffer, uint32_t *size) { Stop(__func__); }
kern_return_t IOCatalogueModuleLoaded(mach_port_t mainPort, io_name_t name) { Stop(__func__); }
kern_return_t IOCatalogueReset(mach_port_t mainPort, uint32_t flag) { Stop(__func__); }
kern_return_t IOCatalogueSendData(mach_port_t mainPort, uint32_t flag, const char *buffer, uint32_t size) { Stop(__func__); }
kern_return_t IOCatalogueTerminate(mach_port_t mainPort, uint32_t flag, io_name_t description) { Stop(__func__); }
mach_port_t IODataQueueAllocateNotificationPort(void) { Stop(__func__); }
Boolean IODataQueueDataAvailable(IODataQueueMemory *dataQueue) { Stop(__func__); }
IOReturn IODataQueueDequeue(IODataQueueMemory *dataQueue, void *data, uint32_t *dataSize) { Stop(__func__); }
IOReturn IODataQueueEnqueue(IODataQueueMemory *dataQueue, void *data, uint32_t dataSize) { Stop(__func__); }
IODataQueueEntry *IODataQueuePeek(IODataQueueMemory *dataQueue) { Stop(__func__); }
IOReturn IODataQueueSetNotificationPort(IODataQueueMemory *dataQueue, mach_port_t notifyPort) { Stop(__func__); }
IOReturn IODataQueueWaitForAvailableData(IODataQueueMemory *dataQueue, mach_port_t notificationPort) { Stop(__func__); }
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
bool IOHIDAccessCheckAuditToken(IOHIDRequestType requestType, audit_token_t token) { Stop(__func__); }
IOHIDAccessType IOHIDCheckAccess(IOHIDRequestType requestType) { Stop(__func__); }
kern_return_t IOHIDCopyCFTypeParameter(io_connect_t handle, CFStringRef key, CFTypeRef *parameter) { Stop(__func__); }
kern_return_t IOHIDCreateSharedMemory(io_connect_t connect, unsigned int version) { Stop(__func__); }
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
kern_return_t IOHIDPostEvent(io_connect_t connect, UInt32 eventType, IOGPoint location, const NXEventData *eventData, UInt32 eventDataVersion, IOOptionBits eventFlags, IOOptionBits options) { Stop(__func__); }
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
IOReturn IOI2CCopyInterfaceForID(CFTypeRef identifier, io_service_t *interface) { Stop(__func__); }
IOReturn IOI2CInterfaceClose(IOI2CConnectRef connect, IOOptionBits options) { Stop(__func__); }
IOReturn IOI2CInterfaceOpen(io_service_t interface, IOOptionBits options, IOI2CConnectRef *connect) { Stop(__func__); }
IOReturn IOI2CSendRequest(IOI2CConnectRef connect, IOOptionBits options, IOI2CRequest *request) { Stop(__func__); }
IOReturn IONetworkClose(io_connect_t con) { Stop(__func__); }
IOReturn IONetworkGetDataCapacity(io_connect_t conObject, IONDHandle dataHandle, UInt32 *capacityP) { Stop(__func__); }
IOReturn IONetworkGetDataHandle(io_connect_t conObject, const char *dataName, IONDHandle *dataHandleP) { Stop(__func__); }
IOReturn IONetworkGetPacketFiltersMask(io_connect_t connect, const io_name_t filterGroup, UInt32 *filtersMask, IOOptionBits options) { Stop(__func__); }
IOReturn IONetworkOpen(io_object_t obj, io_connect_t *con) { Stop(__func__); }
IOReturn IONetworkReadData(io_connect_t conObj, IONDHandle dataHandle, UInt8 *destBuf, UInt32 *inOutSizeP) { Stop(__func__); }
IOReturn IONetworkResetData(io_connect_t conObject, IONDHandle dataHandle) { Stop(__func__); }
IOReturn IONetworkSetPacketFiltersMask(io_connect_t connect, const io_name_t filterGroup, UInt32 filtersMask, IOOptionBits options) { Stop(__func__); }
IOReturn IONetworkWriteData(io_connect_t conObj, IONDHandle dataHandle, UInt8 *srcBuf, UInt32 inSize) { Stop(__func__); }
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
