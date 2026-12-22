#pragma once
#include <os/availability.h>
#include <PCSC/pcsclite.h>
#include <PCSC/winscard.h>
#include <stdint.h>

typedef uint32_t MSC_RV;
typedef char MSCChar8;
typedef uint8_t *MSCPUChar8;
typedef const uint8_t *MSCPCUChar8;
typedef uint8_t MSCUChar8;
typedef uint16_t *MSCPUShort16;
typedef uint16_t MSCUShort16;
typedef int16_t *MSCPShort16;
typedef int16_t MSCShort16;
typedef uint32_t *MSCPULong32;
typedef uint32_t MSCULong32;
typedef int32_t *MSCPLong32;
typedef int32_t MSCLong32;
typedef const void *MSCPCVoid32;
typedef void *MSCPVoid32;
typedef const char *MSCCString;
typedef char *MSCString;

typedef struct {
    MSCPVoid32 pvfWriteFramework;
    MSCPVoid32 pvfInitializePlugin;
    MSCPVoid32 pvfIdentifyToken;
    MSCPVoid32 pvfFinalizePlugin;
    MSCPVoid32 pvfGetStatus;
    MSCPVoid32 pvfGetCapabilities;
    MSCPVoid32 pvfExtendedFeature;
    MSCPVoid32 pvfGenerateKeys;
    MSCPVoid32 pvfImportKey;
    MSCPVoid32 pvfExportKey;
    MSCPVoid32 pvfComputeCrypt;
    MSCPVoid32 pvfExtAuthenticate;
    MSCPVoid32 pvfListKeys;
    MSCPVoid32 pvfCreatePIN;
    MSCPVoid32 pvfVerifyPIN;
    MSCPVoid32 pvfChangePIN;
    MSCPVoid32 pvfUnblockPIN;
    MSCPVoid32 pvfListPINs;
    MSCPVoid32 pvfCreateObject;
    MSCPVoid32 pvfDeleteObject;
    MSCPVoid32 pvfWriteObject;
    MSCPVoid32 pvfReadObject;
    MSCPVoid32 pvfListObjects;
    MSCPVoid32 pvfLogoutAll;
    MSCPVoid32 pvfGetChallenge;
} CFDyLibPointers;
typedef CFDyLibPointers *LPCFDyLibPointers;

#define MSC_MAXSIZE_TOKENAME 150
#define MSC_MAXSIZE_SVCPROV 200
#define MSC_MAXSIZE_OBJID 16
#define MSC_MAXSIZE_AID 64
#define MSC_MAXSIZE_MAC 128
#define MSC_MAXSIZE_LABEL 32
#define MSC_MAXSIZE_CERT_ISSUER 512
#define MSC_MAXSIZE_CERT_SUBJECT 512
#define MSC_MAXSIZE_CERT_SERIAL 512
#define MSC_MAXSIZE_BUFFER MAX_BUFFER_SIZE

typedef struct {
    MSCChar8 tokenName[150];
    MSCChar8 slotName[52];
    MSCChar8 svProvider[200];
    MSCUChar8 tokenId[33];
    MSCUChar8 tokenApp[64];
    MSCULong32 tokenAppLen;
    MSCULong32 tokenIdLength;
    MSCULong32 tokenState;
    MSCULong32 tokenType;
    MSCPVoid32 addParams;
    MSCULong32 addParamsSize;
} MSCTokenInfo;
typedef MSCTokenInfo *MSCLPTokenInfo;
typedef MSCULong32 (*MSCCallBack)(MSCLPTokenInfo, MSCULong32, MSCPVoid32);

typedef struct {
    MSCULong32 arraySize;
    MSCLPTokenInfo tokenArray;
    MSCPVoid32 appData;
    MSCCallBack callBack;
} MSCEventWaitInfo;
typedef MSCEventWaitInfo *MSCLPEventWaitInfo;
typedef MSC_RV (*LPRWEventCallback)(MSCPVoid32, int);

typedef struct {
    MSCLong32 hContext;
    MSCLong32 hCard;
    LPSCARD_IO_REQUEST ioType;
    MSCUChar8 pMac[128];
    MSCULong32 macSize;
    MSCPVoid32 tokenLibHandle;
    CFDyLibPointers libPointers;
    MSCTokenInfo tokenInfo;
    MSCUChar8 loggedIDs;
    MSCULong32 shareMode;
    LPRWEventCallback rwCallback;
} MSCTokenConnection;
typedef MSCTokenConnection *MSCLPTokenConnection;

#define MSC_OK MSC_SUCCESS
