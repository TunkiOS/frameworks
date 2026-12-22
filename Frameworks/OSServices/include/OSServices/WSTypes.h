#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    errWSInternalError = -65793L,
    errWSTransportError = -65794L,
    errWSParseError = -65795L,
    errWSTimeoutError = -65796L
};

enum WSTypeID {
    eWSUnknownType = 0,
    eWSNullType = 1,
    eWSBooleanType = 2,
    eWSIntegerType = 3,
    eWSDoubleType = 4,
    eWSStringType = 5,
    eWSDateType = 6,
    eWSDataType = 7,
    eWSArrayType = 8,
    eWSDictionaryType = 9
};
typedef enum WSTypeID WSTypeID;
typedef void *(*WSClientContextRetainCallBackProcPtr)(void *) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
typedef void (*WSClientContextReleaseCallBackProcPtr)(void *) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
typedef CFStringRef (*WSClientContextCopyDescriptionCallBackProcPtr)(void *) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);

#pragma pack(push, 2)
struct API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos) WSClientContext {
    CFIndex version;
    void *info;
    WSClientContextRetainCallBackProcPtr retain;
    WSClientContextReleaseCallBackProcPtr release;
    WSClientContextCopyDescriptionCallBackProcPtr copyDescription;
};
#pragma pack(pop)
typedef struct WSClientContext WSClientContext API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSXMLRPCProtocol API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSSOAP1999Protocol API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFStringRef kWSSOAP2001Protocol API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern WSTypeID WSGetWSTypeIDFromCFType(CFTypeRef ref) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFTypeID WSGetCFTypeIDFromWSTypeID(WSTypeID typeID) API_DEPRECATED("No longer supported.", macos(10.2, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
