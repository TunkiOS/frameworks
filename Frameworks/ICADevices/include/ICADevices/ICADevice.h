#pragma once
#include <os/availability.h>
#include <ICADevices/ICAApplication.h>

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICDHeader {
    ICAError err API_UNAVAILABLE(ios);
    unsigned long refcon API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICDHeader ICDHeader API_UNAVAILABLE(ios);
typedef void (*ICDCompletion)(ICDHeader *) API_UNAVAILABLE(ios);

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_NewObjectPB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject parentObject API_UNAVAILABLE(ios);
    ICAObjectInfo objectInfo API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_NewObjectPB ICD_NewObjectPB API_UNAVAILABLE(ios);

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) extern ICAError ICDNewObject(ICD_NewObjectPB *pb, ICDCompletion completion) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#pragma pack(push, 2)
struct API_UNAVAILABLE(ios) ICD_DisposeObjectPB {
    ICDHeader header API_UNAVAILABLE(ios);
    ICAObject object API_UNAVAILABLE(ios);
};
#pragma pack(pop)
typedef struct ICD_DisposeObjectPB ICD_DisposeObjectPB API_UNAVAILABLE(ios);
API_UNAVAILABLE(ios) extern ICAError ICDDisposeObject(ICD_DisposeObjectPB *pb, ICDCompletion completion) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
