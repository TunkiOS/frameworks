#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <sys/types.h>
#include <mach/mach_types.h>
#include <mach/mach_init.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFRunLoop.h>
#include <IOKit/IOTypes.h>
#include <IOKit/IOKitKeys.h>
#include <IOKit/OSMessageNotification.h>
#include <AvailabilityMacros.h>
#include <dispatch/dispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

struct IONotificationPort;
typedef struct IONotificationPort *IONotificationPortRef;
typedef void (*IOServiceMatchingCallback)(void *, io_iterator_t);
typedef void (*IOServiceInterestCallback)(void *, io_service_t, uint32_t, void *);
extern const mach_port_t kIOMainPortDefault API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
kern_return_t IOMainPort(mach_port_t bootstrapPort, mach_port_t *mainPort) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
extern const mach_port_t kIOMasterPortDefault API_AVAILABLE(macCatalyst(1.0)) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
kern_return_t IOMasterPort(mach_port_t bootstrapPort, mach_port_t *mainPort) API_AVAILABLE(macCatalyst(1.0)) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
IONotificationPortRef IONotificationPortCreate(mach_port_t mainPort);
void IONotificationPortDestroy(IONotificationPortRef notify);
CFRunLoopSourceRef IONotificationPortGetRunLoopSource(IONotificationPortRef notify);
mach_port_t IONotificationPortGetMachPort(IONotificationPortRef notify);
kern_return_t IONotificationPortSetImportanceReceiver(IONotificationPortRef notify);
void IONotificationPortSetDispatchQueue(IONotificationPortRef notify, dispatch_queue_t queue) API_AVAILABLE(macos(10.6));
void IODispatchCalloutFromMessage(void *unused, mach_msg_header_t *msg, void *reference);
kern_return_t IOCreateReceivePort(uint32_t msgType, mach_port_t *recvPort);
kern_return_t IOObjectRelease(io_object_t object);
kern_return_t IOObjectRetain(io_object_t object);
kern_return_t IOObjectGetClass(io_object_t object, io_name_t className);
CFStringRef IOObjectCopyClass(io_object_t object) API_AVAILABLE(macos(10.4));
CFStringRef IOObjectCopySuperclassForClass(CFStringRef classname) API_AVAILABLE(macos(10.4));
CFStringRef IOObjectCopyBundleIdentifierForClass(CFStringRef classname) API_AVAILABLE(macos(10.4));
boolean_t IOObjectConformsTo(io_object_t object, const io_name_t className);
boolean_t IOObjectIsEqualTo(io_object_t object, io_object_t anObject);
uint32_t IOObjectGetKernelRetainCount(io_object_t object) API_AVAILABLE(macos(10.6));
uint32_t IOObjectGetUserRetainCount(io_object_t object) API_AVAILABLE(macos(10.6));
uint32_t IOObjectGetRetainCount(io_object_t object);
io_object_t IOIteratorNext(io_iterator_t iterator);
void IOIteratorReset(io_iterator_t iterator);
boolean_t IOIteratorIsValid(io_iterator_t iterator);
io_service_t IOServiceGetMatchingService(mach_port_t mainPort, CFDictionaryRef matching __attribute__((cf_consumed)));
kern_return_t IOServiceGetMatchingServices(mach_port_t mainPort, CFDictionaryRef matching __attribute__((cf_consumed)), io_iterator_t *existing);
kern_return_t IOServiceAddNotification(mach_port_t mainPort, const io_name_t notificationType, CFDictionaryRef matching, mach_port_t wakePort, uintptr_t reference, io_iterator_t *notification) __attribute__((deprecated("No longer supported."))) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOServiceAddMatchingNotification(IONotificationPortRef notifyPort, const io_name_t notificationType, CFDictionaryRef matching __attribute__((cf_consumed)), IOServiceMatchingCallback callback, void *refCon, io_iterator_t *notification);
kern_return_t IOServiceAddInterestNotification(IONotificationPortRef notifyPort, io_service_t service, const io_name_t interestType, IOServiceInterestCallback callback, void *refCon, io_object_t *notification);
kern_return_t IOServiceMatchPropertyTable(io_service_t service, CFDictionaryRef matching, boolean_t *matches);
kern_return_t IOServiceGetBusyState(io_service_t service, uint32_t *busyState);
kern_return_t IOServiceWaitQuiet(io_service_t service, mach_timespec_t *waitTime);
kern_return_t IOKitGetBusyState(mach_port_t mainPort, uint32_t *busyState);
kern_return_t IOKitWaitQuietWithOptions(mach_port_t mainPort, mach_timespec_t *waitTime, IOOptionBits options) API_UNAVAILABLE(macos, ios, watchos, tvos);
kern_return_t IOKitWaitQuiet(mach_port_t mainPort, mach_timespec_t *waitTime);
kern_return_t IOServiceOpen(io_service_t service, task_port_t owningTask, uint32_t type, io_connect_t *connect);
kern_return_t IOServiceRequestProbe(io_service_t service, uint32_t options) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);

enum {
    kIOServiceInteractionAllowed = 1
};
kern_return_t IOServiceAuthorize(io_service_t service, uint32_t options) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
int IOServiceOpenAsFileDescriptor(io_service_t service, int oflag) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOServiceClose(io_connect_t connect);
kern_return_t IOConnectAddRef(io_connect_t connect);
kern_return_t IOConnectRelease(io_connect_t connect);
kern_return_t IOConnectGetService(io_connect_t connect, io_service_t *service);
kern_return_t IOConnectSetNotificationPort(io_connect_t connect, uint32_t type, mach_port_t port, uintptr_t reference);
kern_return_t IOConnectMapMemory(io_connect_t connect, uint32_t memoryType, task_port_t intoTask, mach_vm_address_t *atAddress, mach_vm_size_t *ofSize, IOOptionBits options);
kern_return_t IOConnectMapMemory64(io_connect_t connect, uint32_t memoryType, task_port_t intoTask, mach_vm_address_t *atAddress, mach_vm_size_t *ofSize, IOOptionBits options);
kern_return_t IOConnectUnmapMemory(io_connect_t connect, uint32_t memoryType, task_port_t fromTask, mach_vm_address_t atAddress);
kern_return_t IOConnectUnmapMemory64(io_connect_t connect, uint32_t memoryType, task_port_t fromTask, mach_vm_address_t atAddress);
kern_return_t IOConnectSetCFProperties(io_connect_t connect, CFTypeRef properties) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOConnectSetCFProperty(io_connect_t connect, CFStringRef propertyName, CFTypeRef property) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOConnectCallMethod(mach_port_t connection, uint32_t selector, const uint64_t *input, uint32_t inputCnt, const void *inputStruct, size_t inputStructCnt, uint64_t *output, uint32_t *outputCnt, void *outputStruct, size_t *outputStructCnt) API_AVAILABLE(macos(10.5));
kern_return_t IOConnectCallAsyncMethod(mach_port_t connection, uint32_t selector, mach_port_t wake_port, uint64_t *reference, uint32_t referenceCnt, const uint64_t *input, uint32_t inputCnt, const void *inputStruct, size_t inputStructCnt, uint64_t *output, uint32_t *outputCnt, void *outputStruct, size_t *outputStructCnt) API_AVAILABLE(macos(10.5));
kern_return_t IOConnectCallStructMethod(mach_port_t connection, uint32_t selector, const void *inputStruct, size_t inputStructCnt, void *outputStruct, size_t *outputStructCnt) API_AVAILABLE(macos(10.5));
kern_return_t IOConnectCallAsyncStructMethod(mach_port_t connection, uint32_t selector, mach_port_t wake_port, uint64_t *reference, uint32_t referenceCnt, const void *inputStruct, size_t inputStructCnt, void *outputStruct, size_t *outputStructCnt) API_AVAILABLE(macos(10.5));
kern_return_t IOConnectCallScalarMethod(mach_port_t connection, uint32_t selector, const uint64_t *input, uint32_t inputCnt, uint64_t *output, uint32_t *outputCnt) API_AVAILABLE(macos(10.5));
kern_return_t IOConnectCallAsyncScalarMethod(mach_port_t connection, uint32_t selector, mach_port_t wake_port, uint64_t *reference, uint32_t referenceCnt, const uint64_t *input, uint32_t inputCnt, uint64_t *output, uint32_t *outputCnt) API_AVAILABLE(macos(10.5));
kern_return_t IOConnectTrap0(io_connect_t connect, uint32_t index) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOConnectTrap1(io_connect_t connect, uint32_t index, uintptr_t p1) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOConnectTrap2(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOConnectTrap3(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOConnectTrap4(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3, uintptr_t p4) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOConnectTrap5(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3, uintptr_t p4, uintptr_t p5) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOConnectTrap6(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3, uintptr_t p4, uintptr_t p5, uintptr_t p6) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOConnectAddClient(io_connect_t connect, io_connect_t client) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
io_registry_entry_t IORegistryGetRootEntry(mach_port_t mainPort);
io_registry_entry_t IORegistryEntryFromPath(mach_port_t mainPort, const io_string_t path);
io_registry_entry_t IORegistryEntryCopyFromPath(mach_port_t mainPort, CFStringRef path) API_AVAILABLE(macos(10.11));

enum {
    kIORegistryIterateRecursively = 1,
    kIORegistryIterateParents = 2
};
kern_return_t IORegistryCreateIterator(mach_port_t mainPort, const io_name_t plane, IOOptionBits options, io_iterator_t *iterator);
kern_return_t IORegistryEntryCreateIterator(io_registry_entry_t entry, const io_name_t plane, IOOptionBits options, io_iterator_t *iterator);
kern_return_t IORegistryIteratorEnterEntry(io_iterator_t iterator);
kern_return_t IORegistryIteratorExitEntry(io_iterator_t iterator);
kern_return_t IORegistryEntryGetName(io_registry_entry_t entry, io_name_t name);
kern_return_t IORegistryEntryGetNameInPlane(io_registry_entry_t entry, const io_name_t plane, io_name_t name);
kern_return_t IORegistryEntryGetLocationInPlane(io_registry_entry_t entry, const io_name_t plane, io_name_t location);
kern_return_t IORegistryEntryGetPath(io_registry_entry_t entry, const io_name_t plane, io_string_t path);
CFStringRef IORegistryEntryCopyPath(io_registry_entry_t entry, const io_name_t plane) API_AVAILABLE(macos(10.11));
kern_return_t IORegistryEntryGetRegistryEntryID(io_registry_entry_t entry, uint64_t *entryID);
kern_return_t IORegistryEntryCreateCFProperties(io_registry_entry_t entry, CFMutableDictionaryRef *properties, CFAllocatorRef allocator, IOOptionBits options);
CFTypeRef IORegistryEntryCreateCFProperty(io_registry_entry_t entry, CFStringRef key, CFAllocatorRef allocator, IOOptionBits options);
CFTypeRef IORegistryEntrySearchCFProperty(io_registry_entry_t entry, const io_name_t plane, CFStringRef key, CFAllocatorRef allocator, IOOptionBits options) __attribute__((cf_returns_retained));
kern_return_t IORegistryEntryGetProperty(io_registry_entry_t entry, const io_name_t propertyName, io_struct_inband_t buffer, uint32_t *size) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IORegistryEntrySetCFProperties(io_registry_entry_t entry, CFTypeRef properties) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IORegistryEntrySetCFProperty(io_registry_entry_t entry, CFStringRef propertyName, CFTypeRef property) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IORegistryEntryGetChildIterator(io_registry_entry_t entry, const io_name_t plane, io_iterator_t *iterator);
kern_return_t IORegistryEntryGetChildEntry(io_registry_entry_t entry, const io_name_t plane, io_registry_entry_t *child);
kern_return_t IORegistryEntryGetParentIterator(io_registry_entry_t entry, const io_name_t plane, io_iterator_t *iterator);
kern_return_t IORegistryEntryGetParentEntry(io_registry_entry_t entry, const io_name_t plane, io_registry_entry_t *parent);
boolean_t IORegistryEntryInPlane(io_registry_entry_t entry, const io_name_t plane);
CFMutableDictionaryRef IOServiceMatching(const char *name) __attribute__((cf_returns_retained));
CFMutableDictionaryRef IOServiceNameMatching(const char *name) __attribute__((cf_returns_retained));
CFMutableDictionaryRef IOBSDNameMatching(mach_port_t mainPort, uint32_t options, const char *bsdName) __attribute__((cf_returns_retained));
CFMutableDictionaryRef IOOpenFirmwarePathMatching(mach_port_t mainPort, uint32_t options, const char *path) __attribute__((deprecated("No longer supported."))) API_UNAVAILABLE(ios, macCatalyst);
CFMutableDictionaryRef IORegistryEntryIDMatching(uint64_t entryID) __attribute__((cf_returns_retained));
kern_return_t IOServiceOFPathToBSDName(mach_port_t mainPort, const io_name_t openFirmwarePath, io_name_t bsdName) __attribute__((deprecated("No longer supported."))) API_UNAVAILABLE(ios, macCatalyst);
typedef void (*IOAsyncCallback0)(void *, IOReturn);
typedef void (*IOAsyncCallback1)(void *, IOReturn, void *);
typedef void (*IOAsyncCallback2)(void *, IOReturn, void *, void *);
typedef void (*IOAsyncCallback)(void *, IOReturn, void **, uint32_t);
kern_return_t OSGetNotificationFromMessage(mach_msg_header_t *msg, uint32_t index, uint32_t *type, uintptr_t *reference, void **content, vm_size_t *size) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueSendData(mach_port_t mainPort, uint32_t flag, const char *buffer, uint32_t size) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueTerminate(mach_port_t mainPort, uint32_t flag, io_name_t description) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueGetData(mach_port_t mainPort, uint32_t flag, char **buffer, uint32_t *size) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueModuleLoaded(mach_port_t mainPort, io_name_t name) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueReset(mach_port_t mainPort, uint32_t flag) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);

#ifdef __cplusplus
}
#endif
