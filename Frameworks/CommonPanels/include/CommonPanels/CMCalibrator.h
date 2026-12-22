#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>

typedef void (*CalibrateEventProcPtr)(EventRecord *);
typedef CalibrateEventProcPtr CalibrateEventUPP;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kCalibratorNamePrefix = 'cali'
};

#pragma pack(push, 2)
struct CalibratorInfo {
    UInt32 dataSize;
    CMDisplayIDType displayID;
    UInt32 profileLocationSize;
    CMProfileLocation *profileLocationPtr;
    CalibrateEventUPP eventProc;
    Boolean isGood;
};
#pragma pack(pop)
typedef struct CalibratorInfo CalibratorInfo;
typedef Boolean (*CanCalibrateProcPtr)(CMDisplayIDType, unsigned char *);
typedef OSErr (*CalibrateProcPtr)(CalibratorInfo *);
typedef CanCalibrateProcPtr CanCalibrateUPP;
typedef CalibrateProcPtr CalibrateUPP;
extern CalibrateEventUPP NewCalibrateEventUPP(CalibrateEventProcPtr userRoutine);
extern CanCalibrateUPP NewCanCalibrateUPP(CanCalibrateProcPtr userRoutine);
extern CalibrateUPP NewCalibrateUPP(CalibrateProcPtr userRoutine);
extern void DisposeCalibrateEventUPP(CalibrateEventUPP userUPP);
extern void DisposeCanCalibrateUPP(CanCalibrateUPP userUPP);
extern void DisposeCalibrateUPP(CalibrateUPP userUPP);
extern void InvokeCalibrateEventUPP(EventRecord *event, CalibrateEventUPP userUPP);
extern Boolean InvokeCanCalibrateUPP(CMDisplayIDType displayID, Str255 errMessage, CanCalibrateUPP userUPP);
extern OSErr InvokeCalibrateUPP(CalibratorInfo *theInfo, CalibrateUPP userUPP);
extern OSErr CMCalibrateDisplay(CalibratorInfo *theInfo);

#ifdef __cplusplus
}
#endif
