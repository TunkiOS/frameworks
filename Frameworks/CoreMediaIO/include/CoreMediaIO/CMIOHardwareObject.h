#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

typedef UInt32 CMIOObjectPropertySelector;
#endif
typedef UInt32 CMIOObjectPropertyScope;
typedef UInt32 CMIOObjectPropertyElement;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

struct API_AVAILABLE(macos(10.7)) CMIOObjectPropertyAddress {
    CMIOObjectPropertySelector mSelector;
    CMIOObjectPropertyScope mScope;
    CMIOObjectPropertyElement mElement;
};
#else

struct API_AVAILABLE(macos(10.7)) CMIOObjectPropertyAddress {
    int mSelector;
    CMIOObjectPropertyScope mScope;
    CMIOObjectPropertyElement mElement;
};
#endif
typedef struct CMIOObjectPropertyAddress CMIOObjectPropertyAddress;

enum {
    kCMIOObjectPropertySelectorWildcard = '****',
    kCMIOObjectPropertyScopeWildcard = '****',
    kCMIOObjectPropertyElementWildcard = 4294967295UL
};
typedef UInt32 CMIOClassID;
typedef UInt32 CMIOObjectID;
typedef OSStatus (*CMIOObjectPropertyListenerProc)(CMIOObjectID, UInt32, const CMIOObjectPropertyAddress *, void *);
typedef void (^CMIOObjectPropertyListenerBlock)(UInt32, const CMIOObjectPropertyAddress *);

enum {
    kCMIOObjectPropertyScopeGlobal = 'glob',
    kCMIOObjectPropertyElementMain = 0UL,
    kCMIOObjectPropertyElementMaster API_DEPRECATED("No longer supported.", macos(10.4, 12.0)) = kCMIOObjectPropertyElementMain,
    kCMIOObjectClassID = 'aobj',
    kCMIOObjectClassIDWildcard = '****',
    kCMIOObjectUnknown = 0UL
};

enum {
    kCMIOObjectPropertyClass = 'clas',
    kCMIOObjectPropertyOwner = 'stdv',
    kCMIOObjectPropertyCreator = 'oplg',
    kCMIOObjectPropertyName = 'lnam',
    kCMIOObjectPropertyManufacturer = 'lmak',
    kCMIOObjectPropertyElementName = 'lchn',
    kCMIOObjectPropertyElementCategoryName = 'lccn',
    kCMIOObjectPropertyElementNumberName = 'lcnn',
    kCMIOObjectPropertyOwnedObjects = 'ownd',
    kCMIOObjectPropertyListenerAdded = 'lisa',
    kCMIOObjectPropertyListenerRemoved = 'lisr'
};
extern void CMIOObjectShow(CMIOObjectID objectID) API_AVAILABLE(macos(10.7));
extern Boolean CMIOObjectHasProperty(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOObjectIsPropertySettable(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, Boolean *isSettable) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOObjectGetPropertyDataSize(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, UInt32 qualifierDataSize, const void *qualifierData, UInt32 *dataSize) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOObjectGetPropertyData(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, UInt32 qualifierDataSize, const void *qualifierData, UInt32 dataSize, UInt32 *dataUsed, void *data) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOObjectSetPropertyData(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, UInt32 qualifierDataSize, const void *qualifierData, UInt32 dataSize, const void *data) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOObjectAddPropertyListener(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, CMIOObjectPropertyListenerProc listener, void *clientData) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOObjectRemovePropertyListener(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, CMIOObjectPropertyListenerProc listener, void *clientData) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOObjectAddPropertyListenerBlock(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, dispatch_queue_t dispatchQueue, CMIOObjectPropertyListenerBlock listener) API_AVAILABLE(macos(10.8));
extern OSStatus CMIOObjectRemovePropertyListenerBlock(CMIOObjectID objectID, const CMIOObjectPropertyAddress *address, dispatch_queue_t dispatchQueue, CMIOObjectPropertyListenerBlock listener) API_AVAILABLE(macos(10.8));

#ifdef __cplusplus
}
#endif
