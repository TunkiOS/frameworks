/* Plug-ins: bundles whose types and interfaces are found by UUID, in the way
 * of COM. See "CFPlugIn" and "CFPlugInInstance" in Apple's Core Foundation
 * documentation; what an interface looks like is in <CoreFoundation/CFPlugInCOM.h>. */
#ifndef _SYSROOT_CF_PLUGIN_H
#define _SYSROOT_CF_PLUGIN_H

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFBundle.h>
#include <CoreFoundation/CFString.h>
#include <CoreFoundation/CFURL.h>
#include <CoreFoundation/CFUUID.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

/* Keys of a plug-in's Info.plist: whether it registers its types itself and
 * with which function, one to call before unloading, its factories (UUID to
 * function name), and its types (UUID to factories). */
CF_EXPORT const CFStringRef kCFPlugInDynamicRegistrationKey;
CF_EXPORT const CFStringRef kCFPlugInDynamicRegisterFunctionKey;
CF_EXPORT const CFStringRef kCFPlugInUnloadFunctionKey;
CF_EXPORT const CFStringRef kCFPlugInFactoriesKey;
CF_EXPORT const CFStringRef kCFPlugInTypesKey;

/* What those functions look like. A factory gives an instance of a type, or
 * NULL. */
typedef void (*CFPlugInDynamicRegisterFunction)(CFPlugInRef plugIn);
typedef void (*CFPlugInUnloadFunction)(CFPlugInRef plugIn);
typedef void *(*CFPlugInFactoryFunction)(CFAllocatorRef allocator, CFUUIDRef type);

/* Plug-ins. One loaded on demand is unloaded when it has no instances. */
CF_EXPORT CFTypeID CFPlugInGetTypeID(void);
CF_EXPORT CFPlugInRef CFPlugInCreate(CFAllocatorRef allocator, CFURLRef url);
CF_EXPORT CFBundleRef CFPlugInGetBundle(CFPlugInRef plugIn);
CF_EXPORT Boolean CFPlugInIsLoadOnDemand(CFPlugInRef plugIn);
CF_EXPORT void CFPlugInSetLoadOnDemand(CFPlugInRef plugIn, Boolean onDemand);

/* The factories of a type, and an instance that one of them makes. */
CF_EXPORT CFArrayRef CFPlugInFindFactoriesForPlugInType(CFUUIDRef type) CF_RETURNS_RETAINED;
CF_EXPORT CFArrayRef CFPlugInFindFactoriesForPlugInTypeInPlugIn(CFUUIDRef type,
                                                                CFPlugInRef plugIn) CF_RETURNS_RETAINED;
CF_EXPORT void *CFPlugInInstanceCreate(CFAllocatorRef allocator, CFUUIDRef factory, CFUUIDRef type);

/* Registering: a factory by function or by name, and the types it makes. */
CF_EXPORT Boolean CFPlugInRegisterFactoryFunction(CFUUIDRef factory, CFPlugInFactoryFunction function);
CF_EXPORT Boolean CFPlugInRegisterFactoryFunctionByName(CFUUIDRef factory, CFPlugInRef plugIn, CFStringRef name);
CF_EXPORT Boolean CFPlugInUnregisterFactory(CFUUIDRef factory);
CF_EXPORT Boolean CFPlugInRegisterPlugInType(CFUUIDRef factory, CFUUIDRef type);
CF_EXPORT Boolean CFPlugInUnregisterPlugInType(CFUUIDRef factory, CFUUIDRef type);

/* A factory's count of instances, which keeps its code loaded. */
CF_EXPORT void CFPlugInAddInstanceForFactory(CFUUIDRef factory);
CF_EXPORT void CFPlugInRemoveInstanceForFactory(CFUUIDRef factory);

/* Instances as objects, an older form: data of a given size, and a function
 * that gives an interface's functions by name. */
struct CF_BRIDGED_MUTABLE_TYPE(id) __CFPlugInInstance;
typedef struct __CFPlugInInstance *CFPlugInInstanceRef;
typedef Boolean (*CFPlugInInstanceGetInterfaceFunction)(CFPlugInInstanceRef instance, CFStringRef interface,
                                                        void **functions);
typedef void (*CFPlugInInstanceDeallocateInstanceDataFunction)(void *data);
CF_EXPORT CFTypeID CFPlugInInstanceGetTypeID(void);
CF_EXPORT CFPlugInInstanceRef
CFPlugInInstanceCreateWithInstanceDataSize(CFAllocatorRef allocator, CFIndex size,
                                           CFPlugInInstanceDeallocateInstanceDataFunction deallocate,
                                           CFStringRef factory, CFPlugInInstanceGetInterfaceFunction getInterface);
CF_EXPORT Boolean CFPlugInInstanceGetInterfaceFunctionTable(CFPlugInInstanceRef instance, CFStringRef interface,
                                                            void **functions);
CF_EXPORT CFStringRef CFPlugInInstanceGetFactoryName(CFPlugInInstanceRef instance) CF_RETURNS_RETAINED;
CF_EXPORT void *CFPlugInInstanceGetInstanceData(CFPlugInInstanceRef instance);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
