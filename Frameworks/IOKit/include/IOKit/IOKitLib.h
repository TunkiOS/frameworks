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
/// Gives the port that stands for the kernel. Zero does as well wherever one is asked for.
kern_return_t IOMainPort(mach_port_t bootstrapPort, mach_port_t *mainPort) API_AVAILABLE(macos(12.0), ios(15.0), watchos(8.0), tvos(15.0));
extern const mach_port_t kIOMasterPortDefault API_AVAILABLE(macCatalyst(1.0)) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
/// The earlier name of `IOMainPort`.
kern_return_t IOMasterPort(mach_port_t bootstrapPort, mach_port_t *mainPort) API_AVAILABLE(macCatalyst(1.0)) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
/// Makes a port for notifications. The caller destroys it.
IONotificationPortRef IONotificationPortCreate(mach_port_t mainPort);
/// Destroys a port, after which it calls nobody.
void IONotificationPortDestroy(IONotificationPortRef notify);
/// The source that makes a port's calls on a run loop. The port keeps it.
CFRunLoopSourceRef IONotificationPortGetRunLoopSource(IONotificationPortRef notify);
/// The Mach port of a notification port.
mach_port_t IONotificationPortGetMachPort(IONotificationPortRef notify);
/// Lets messages raise the importance of the program. It has no effect here.
kern_return_t IONotificationPortSetImportanceReceiver(IONotificationPortRef notify);
/// Has a port make its calls on a queue.
void IONotificationPortSetDispatchQueue(IONotificationPortRef notify, dispatch_queue_t queue) API_AVAILABLE(macos(10.6));
/// Makes the call that a message received by the program itself stands for. No message comes here.
void IODispatchCalloutFromMessage(void *unused, mach_msg_header_t *msg, void *reference);
/// Makes a port that messages of a kind can be received on.
kern_return_t IOCreateReceivePort(uint32_t msgType, mach_port_t *recvPort);
/// Gives up one use of an object. After the last its name means nothing.
kern_return_t IOObjectRelease(io_object_t object);
/// Adds one use of an object.
kern_return_t IOObjectRetain(io_object_t object);
/// Copies the name of an object's class.
kern_return_t IOObjectGetClass(io_object_t object, io_name_t className);
/// The name of an object's class, which the caller releases.
CFStringRef IOObjectCopyClass(io_object_t object) API_AVAILABLE(macos(10.4));
/// The class above another, or null if there is none or the class isn't known.
CFStringRef IOObjectCopySuperclassForClass(CFStringRef classname) API_AVAILABLE(macos(10.4));
/// The identifier of the kernel's bundle that has a class.
CFStringRef IOObjectCopyBundleIdentifierForClass(CFStringRef classname) API_AVAILABLE(macos(10.4));
/// Whether an object is of a class or of one below it.
boolean_t IOObjectConformsTo(io_object_t object, const io_name_t className);
/// Whether two names are for the same object.
boolean_t IOObjectIsEqualTo(io_object_t object, io_object_t anObject);
/// How often the kernel holds an object. A number for debugging.
uint32_t IOObjectGetKernelRetainCount(io_object_t object) API_AVAILABLE(macos(10.6));
/// How often the program holds an object.
uint32_t IOObjectGetUserRetainCount(io_object_t object) API_AVAILABLE(macos(10.6));
/// The same as `IOObjectGetKernelRetainCount`.
uint32_t IOObjectGetRetainCount(io_object_t object);
/// The next object, which the caller releases, or 0 at the end.
io_object_t IOIteratorNext(io_iterator_t iterator);
/// Goes back to the start.
void IOIteratorReset(io_iterator_t iterator);
/// Whether nothing has changed the registry since the iterator started. If something has, it has to be reset.
boolean_t IOIteratorIsValid(io_iterator_t iterator);
/// One service that a dictionary describes, or 0. The function releases the dictionary.
io_service_t IOServiceGetMatchingService(mach_port_t mainPort, CFDictionaryRef matching __attribute__((cf_consumed)));
/// All services that a dictionary describes. The function releases the dictionary.
kern_return_t IOServiceGetMatchingServices(mach_port_t mainPort, CFDictionaryRef matching __attribute__((cf_consumed)), io_iterator_t *existing);
/// An earlier way to hear of services, over a port of the program's own. It isn't supported here.
kern_return_t IOServiceAddNotification(mach_port_t mainPort, const io_name_t notificationType, CFDictionaryRef matching, mach_port_t wakePort, uintptr_t reference, io_iterator_t *notification) __attribute__((deprecated("No longer supported."))) API_UNAVAILABLE(ios, macCatalyst);
/// Calls the program when services come or go. It is armed once the iterator has been emptied. The function releases the dictionary.
kern_return_t IOServiceAddMatchingNotification(IONotificationPortRef notifyPort, const io_name_t notificationType, CFDictionaryRef matching __attribute__((cf_consumed)), IOServiceMatchingCallback callback, void *refCon, io_iterator_t *notification);
/// Calls the program with what one service has to tell, until the notification is released.
kern_return_t IOServiceAddInterestNotification(IONotificationPortRef notifyPort, io_service_t service, const io_name_t interestType, IOServiceInterestCallback callback, void *refCon, io_object_t *notification);
/// Whether a dictionary describes a service.
kern_return_t IOServiceMatchPropertyTable(io_service_t service, CFDictionaryRef matching, boolean_t *matches);
/// How many things a service still has to start.
kern_return_t IOServiceGetBusyState(io_service_t service, uint32_t *busyState);
/// Waits until a service has started all it has to.
kern_return_t IOServiceWaitQuiet(io_service_t service, mach_timespec_t *waitTime);
/// How many things all services together still have to start.
kern_return_t IOKitGetBusyState(mach_port_t mainPort, uint32_t *busyState);
/// Waits as `IOKitWaitQuiet` does, with options.
kern_return_t IOKitWaitQuietWithOptions(mach_port_t mainPort, mach_timespec_t *waitTime, IOOptionBits options) API_UNAVAILABLE(macos, ios, watchos, tvos);
/// Waits until all services have started what they have to.
kern_return_t IOKitWaitQuiet(mach_port_t mainPort, mach_timespec_t *waitTime);
/// Opens a connection to a service. No service here takes one from this function.
kern_return_t IOServiceOpen(io_service_t service, task_port_t owningTask, uint32_t type, io_connect_t *connect);
/// Asks a service to look for what is attached to it.
kern_return_t IOServiceRequestProbe(io_service_t service, uint32_t options) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);

enum {
    kIOServiceInteractionAllowed = 1
};
/// Asks the user to let the program use a service.
kern_return_t IOServiceAuthorize(io_service_t service, uint32_t options) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Opens a service as a file. It returns -1 here, as no service can.
int IOServiceOpenAsFileDescriptor(io_service_t service, int oflag) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Closes a connection.
kern_return_t IOServiceClose(io_connect_t connect);
/// Adds one use of a connection.
kern_return_t IOConnectAddRef(io_connect_t connect);
/// Gives up one use of a connection.
kern_return_t IOConnectRelease(io_connect_t connect);
/// The service a connection goes to, which the caller releases.
kern_return_t IOConnectGetService(io_connect_t connect, io_service_t *service);
/// Sets the port for a connection's messages.
kern_return_t IOConnectSetNotificationPort(io_connect_t connect, uint32_t type, mach_port_t port, uintptr_t reference);
/// Maps memory of a service into a task.
kern_return_t IOConnectMapMemory(io_connect_t connect, uint32_t memoryType, task_port_t intoTask, mach_vm_address_t *atAddress, mach_vm_size_t *ofSize, IOOptionBits options);
/// Maps memory of a service into a task, with addresses of 64 bits.
kern_return_t IOConnectMapMemory64(io_connect_t connect, uint32_t memoryType, task_port_t intoTask, mach_vm_address_t *atAddress, mach_vm_size_t *ofSize, IOOptionBits options);
/// Takes back a mapping.
kern_return_t IOConnectUnmapMemory(io_connect_t connect, uint32_t memoryType, task_port_t fromTask, mach_vm_address_t atAddress);
/// Takes back a mapping with an address of 64 bits.
kern_return_t IOConnectUnmapMemory64(io_connect_t connect, uint32_t memoryType, task_port_t fromTask, mach_vm_address_t atAddress);
/// Gives a connection properties.
kern_return_t IOConnectSetCFProperties(io_connect_t connect, CFTypeRef properties) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Gives a connection one property.
kern_return_t IOConnectSetCFProperty(io_connect_t connect, CFStringRef propertyName, CFTypeRef property) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Calls a function of the service by its number, with numbers and bytes in and out.
kern_return_t IOConnectCallMethod(mach_port_t connection, uint32_t selector, const uint64_t *input, uint32_t inputCnt, const void *inputStruct, size_t inputStructCnt, uint64_t *output, uint32_t *outputCnt, void *outputStruct, size_t *outputStructCnt) API_AVAILABLE(macos(10.5));
/// Calls a function that answers later, over a port.
kern_return_t IOConnectCallAsyncMethod(mach_port_t connection, uint32_t selector, mach_port_t wake_port, uint64_t *reference, uint32_t referenceCnt, const uint64_t *input, uint32_t inputCnt, const void *inputStruct, size_t inputStructCnt, uint64_t *output, uint32_t *outputCnt, void *outputStruct, size_t *outputStructCnt) API_AVAILABLE(macos(10.5));
/// Calls a function that takes and gives bytes.
kern_return_t IOConnectCallStructMethod(mach_port_t connection, uint32_t selector, const void *inputStruct, size_t inputStructCnt, void *outputStruct, size_t *outputStructCnt) API_AVAILABLE(macos(10.5));
/// Calls a function that takes and gives bytes, and answers later.
kern_return_t IOConnectCallAsyncStructMethod(mach_port_t connection, uint32_t selector, mach_port_t wake_port, uint64_t *reference, uint32_t referenceCnt, const void *inputStruct, size_t inputStructCnt, void *outputStruct, size_t *outputStructCnt) API_AVAILABLE(macos(10.5));
/// Calls a function that takes and gives numbers.
kern_return_t IOConnectCallScalarMethod(mach_port_t connection, uint32_t selector, const uint64_t *input, uint32_t inputCnt, uint64_t *output, uint32_t *outputCnt) API_AVAILABLE(macos(10.5));
/// Calls a function that takes and gives numbers, and answers later.
kern_return_t IOConnectCallAsyncScalarMethod(mach_port_t connection, uint32_t selector, mach_port_t wake_port, uint64_t *reference, uint32_t referenceCnt, const uint64_t *input, uint32_t inputCnt, uint64_t *output, uint32_t *outputCnt) API_AVAILABLE(macos(10.5));
/// Calls a fast function of the service, without arguments. No service here has any.
kern_return_t IOConnectTrap0(io_connect_t connect, uint32_t index) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Calls a fast function of the service with one argument.
kern_return_t IOConnectTrap1(io_connect_t connect, uint32_t index, uintptr_t p1) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Calls a fast function of the service with two arguments.
kern_return_t IOConnectTrap2(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Calls a fast function of the service with three arguments.
kern_return_t IOConnectTrap3(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Calls a fast function of the service with four arguments.
kern_return_t IOConnectTrap4(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3, uintptr_t p4) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Calls a fast function of the service with five arguments.
kern_return_t IOConnectTrap5(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3, uintptr_t p4, uintptr_t p5) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Calls a fast function of the service with six arguments.
kern_return_t IOConnectTrap6(io_connect_t connect, uint32_t index, uintptr_t p1, uintptr_t p2, uintptr_t p3, uintptr_t p4, uintptr_t p5, uintptr_t p6) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Tells one connection of another.
kern_return_t IOConnectAddClient(io_connect_t connect, io_connect_t client) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// The entry above all others, which the caller releases.
io_registry_entry_t IORegistryGetRootEntry(mach_port_t mainPort);
/// The entry at a path that starts with its plane, or 0.
io_registry_entry_t IORegistryEntryFromPath(mach_port_t mainPort, const io_string_t path);
/// The same as `IORegistryEntryFromPath`, for a path of any length.
io_registry_entry_t IORegistryEntryCopyFromPath(mach_port_t mainPort, CFStringRef path) API_AVAILABLE(macos(10.11));

enum {
    kIORegistryIterateRecursively = 1,
    kIORegistryIterateParents = 2
};
/// Goes through a plane from the root.
kern_return_t IORegistryCreateIterator(mach_port_t mainPort, const io_name_t plane, IOOptionBits options, io_iterator_t *iterator);
/// Goes through a plane from an entry, down or up. The entry itself isn't among what it gives.
kern_return_t IORegistryEntryCreateIterator(io_registry_entry_t entry, const io_name_t plane, IOOptionBits options, io_iterator_t *iterator);
/// Goes on with what is below the entry that came last.
kern_return_t IORegistryIteratorEnterEntry(io_iterator_t iterator);
/// Goes back to where the iterator was before it entered an entry.
kern_return_t IORegistryIteratorExitEntry(io_iterator_t iterator);
/// Copies the name of an entry.
kern_return_t IORegistryEntryGetName(io_registry_entry_t entry, io_name_t name);
/// Copies the name an entry has in a plane.
kern_return_t IORegistryEntryGetNameInPlane(io_registry_entry_t entry, const io_name_t plane, io_name_t name);
/// Copies what tells an entry from others of its name in a plane.
kern_return_t IORegistryEntryGetLocationInPlane(io_registry_entry_t entry, const io_name_t plane, io_name_t location);
/// Copies the path of an entry, if it fits 512 bytes.
kern_return_t IORegistryEntryGetPath(io_registry_entry_t entry, const io_name_t plane, io_string_t path);
/// The path of an entry, of any length.
CFStringRef IORegistryEntryCopyPath(io_registry_entry_t entry, const io_name_t plane) API_AVAILABLE(macos(10.11));
/// The number that no other entry has had since the machine started.
kern_return_t IORegistryEntryGetRegistryEntryID(io_registry_entry_t entry, uint64_t *entryID);
/// All properties of an entry.
kern_return_t IORegistryEntryCreateCFProperties(io_registry_entry_t entry, CFMutableDictionaryRef *properties, CFAllocatorRef allocator, IOOptionBits options);
/// One property of an entry, or null.
CFTypeRef IORegistryEntryCreateCFProperty(io_registry_entry_t entry, CFStringRef key, CFAllocatorRef allocator, IOOptionBits options);
/// A property of an entry or, with the options, of the nearest one below or above it that has it.
CFTypeRef IORegistryEntrySearchCFProperty(io_registry_entry_t entry, const io_name_t plane, CFStringRef key, CFAllocatorRef allocator, IOOptionBits options) __attribute__((cf_returns_retained));
/// Copies a property as plain bytes. It works for text, data, numbers and booleans.
kern_return_t IORegistryEntryGetProperty(io_registry_entry_t entry, const io_name_t propertyName, io_struct_inband_t buffer, uint32_t *size) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Asks an entry to change properties. None here lets a program do so.
kern_return_t IORegistryEntrySetCFProperties(io_registry_entry_t entry, CFTypeRef properties) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Asks an entry to change one property. None here lets a program do so.
kern_return_t IORegistryEntrySetCFProperty(io_registry_entry_t entry, CFStringRef propertyName, CFTypeRef property) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
/// Goes through the entries right below one.
kern_return_t IORegistryEntryGetChildIterator(io_registry_entry_t entry, const io_name_t plane, io_iterator_t *iterator);
/// The first entry below one.
kern_return_t IORegistryEntryGetChildEntry(io_registry_entry_t entry, const io_name_t plane, io_registry_entry_t *child);
/// Goes through the entries right above one.
kern_return_t IORegistryEntryGetParentIterator(io_registry_entry_t entry, const io_name_t plane, io_iterator_t *iterator);
/// The first entry above one.
kern_return_t IORegistryEntryGetParentEntry(io_registry_entry_t entry, const io_name_t plane, io_registry_entry_t *parent);
/// Whether an entry is in a plane.
boolean_t IORegistryEntryInPlane(io_registry_entry_t entry, const io_name_t plane);
/// A dictionary for the services of a class and of those below it.
CFMutableDictionaryRef IOServiceMatching(const char *name) __attribute__((cf_returns_retained));
/// A dictionary for the services with a name.
CFMutableDictionaryRef IOServiceNameMatching(const char *name) __attribute__((cf_returns_retained));
/// A dictionary for the service with a BSD name, such as "en0".
CFMutableDictionaryRef IOBSDNameMatching(mach_port_t mainPort, uint32_t options, const char *bsdName) __attribute__((cf_returns_retained));
/// A dictionary for the service at a path of the device tree.
CFMutableDictionaryRef IOOpenFirmwarePathMatching(mach_port_t mainPort, uint32_t options, const char *path) __attribute__((deprecated("No longer supported."))) API_UNAVAILABLE(ios, macCatalyst);
/// A dictionary for the entry with a number.
CFMutableDictionaryRef IORegistryEntryIDMatching(uint64_t entryID) __attribute__((cf_returns_retained));
/// Turns a path of the device tree into a BSD name. It isn't supported here.
kern_return_t IOServiceOFPathToBSDName(mach_port_t mainPort, const io_name_t openFirmwarePath, io_name_t bsdName) __attribute__((deprecated("No longer supported."))) API_UNAVAILABLE(ios, macCatalyst);
typedef void (*IOAsyncCallback0)(void *, IOReturn);
typedef void (*IOAsyncCallback1)(void *, IOReturn, void *);
typedef void (*IOAsyncCallback2)(void *, IOReturn, void *, void *);
typedef void (*IOAsyncCallback)(void *, IOReturn, void **, uint32_t);
/// Takes apart a message of the kernel's. None comes here.
kern_return_t OSGetNotificationFromMessage(mach_msg_header_t *msg, uint32_t index, uint32_t *type, uintptr_t *reference, void **content, vm_size_t *size) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueSendData(mach_port_t mainPort, uint32_t flag, const char *buffer, uint32_t size) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueTerminate(mach_port_t mainPort, uint32_t flag, io_name_t description) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueGetData(mach_port_t mainPort, uint32_t flag, char **buffer, uint32_t *size) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueModuleLoaded(mach_port_t mainPort, io_name_t name) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);
kern_return_t IOCatalogueReset(mach_port_t mainPort, uint32_t flag) API_AVAILABLE(macos(1.0)) API_UNAVAILABLE(ios, macCatalyst);

#ifdef __cplusplus
}
#endif
