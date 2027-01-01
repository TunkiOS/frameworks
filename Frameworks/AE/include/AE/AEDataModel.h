#pragma once
#include <AE/AEPortableTypes.h>

typedef ResType DescType;
typedef FourCharCode AEKeyword;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeBoolean = 'bool',
    typeChar = 'TEXT'
};
#else

enum {
    typeBoolean = 'bool',
    typeChar = 'TEXT'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeStyledUnicodeText = 'sutx',
    typeEncodedString = 'encs',
    typeUnicodeText = 'utxt',
    typeCString = 'cstr',
    typePString = 'pstr'
};
#else

enum {
    typeStyledUnicodeText = 'sutx',
    typeEncodedString = 'encs',
    typeUnicodeText = 'utxt',
    typeCString = 'cstr',
    typePString = 'pstr'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeUTF16ExternalRepresentation = 'ut16',
    typeUTF8Text = 'utf8'
};
#else

enum {
    typeUTF16ExternalRepresentation = 'ut16',
    typeUTF8Text = 'utf8'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeSInt16 = 'shor',
    typeUInt16 = 'ushr',
    typeSInt32 = 'long',
    typeUInt32 = 'magn',
    typeSInt64 = 'comp',
    typeUInt64 = 'ucom',
    typeIEEE32BitFloatingPoint = 'sing',
    typeIEEE64BitFloatingPoint = 'doub',
    type128BitFloatingPoint = 'ldbl',
    typeDecimalStruct = 'decm'
};
#else

enum {
    typeSInt16 = 'shor',
    typeUInt16 = 'ushr',
    typeSInt32 = 'long',
    typeUInt32 = 'magn',
    typeSInt64 = 'comp',
    typeUInt64 = 'ucom',
    typeIEEE32BitFloatingPoint = 'sing',
    typeIEEE64BitFloatingPoint = 'doub',
    type128BitFloatingPoint = 'ldbl',
    typeDecimalStruct = 'decm'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeAEList = 'list',
    typeAERecord = 'reco',
    typeAppleEvent = 'aevt',
    typeEventRecord = 'evrc',
    typeTrue = 'true',
    typeFalse = 'fals',
    typeAlias = 'alis',
    typeEnumerated = 'enum',
    typeType = 'type',
    typeAppParameters = 'appa',
    typeProperty = 'prop',
    typeFSRef = 'fsrf',
    typeFileURL = 'furl',
    typeBookmarkData = 'bmrk',
    typeKeyword = 'keyw',
    typeSectionH = 'sect',
    typeWildCard = '****',
    typeApplSignature = 'sign',
    typeQDRectangle = 'qdrt',
    typeFixed = 'fixd',
    typeProcessSerialNumber = 'psn ',
    typeApplicationURL = 'aprl',
    typeNull = 'null'
};
#else

enum {
    typeAEList = 'list',
    typeAERecord = 'reco',
    typeAppleEvent = 'aevt',
    typeEventRecord = 'evrc',
    typeTrue = 'true',
    typeFalse = 'fals',
    typeAlias = 'alis',
    typeEnumerated = 'enum',
    typeType = 'type',
    typeAppParameters = 'appa',
    typeProperty = 'prop',
    typeFSRef = 'fsrf',
    typeFileURL = 'furl',
    typeBookmarkData = 'bmrk',
    typeKeyword = 'keyw',
    typeSectionH = 'sect',
    typeWildCard = '****',
    typeApplSignature = 'sign',
    typeQDRectangle = 'qdrt',
    typeFixed = 'fixd',
    typeProcessSerialNumber = 'psn ',
    typeApplicationURL = 'aprl',
    typeNull = 'null'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeCFAttributedStringRef = 'cfas',
    typeCFMutableAttributedStringRef = 'cfaa',
    typeCFStringRef = 'cfst',
    typeCFMutableStringRef = 'cfms',
    typeCFArrayRef = 'cfar',
    typeCFMutableArrayRef = 'cfma',
    typeCFDictionaryRef = 'cfdc',
    typeCFMutableDictionaryRef = 'cfmd',
    typeCFNumberRef = 'cfnb',
    typeCFBooleanRef = 'cftf',
    typeCFTypeRef = 'cfty'
};
#else

enum {
    typeCFAttributedStringRef = 'cfas',
    typeCFMutableAttributedStringRef = 'cfaa',
    typeCFStringRef = 'cfst',
    typeCFMutableStringRef = 'cfms',
    typeCFArrayRef = 'cfar',
    typeCFMutableArrayRef = 'cfma',
    typeCFDictionaryRef = 'cfdc',
    typeCFMutableDictionaryRef = 'cfmd',
    typeCFNumberRef = 'cfnb',
    typeCFBooleanRef = 'cftf',
    typeCFTypeRef = 'cfty'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeKernelProcessID = 'kpid',
    typeMachPort = 'port'
};
#else

enum {
    typeKernelProcessID = 'kpid',
    typeMachPort = 'port'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeAuditToken = 'tokn'
};
#else

enum {
    typeAuditToken = 'tokn'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeApplicationBundleID = 'bund'
};
#else

enum {
    typeApplicationBundleID = 'bund'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyTransactionIDAttr = 'tran',
    keyReturnIDAttr = 'rtid',
    keyEventClassAttr = 'evcl',
    keyEventIDAttr = 'evid',
    keyAddressAttr = 'addr',
    keyOptionalKeywordAttr = 'optk',
    keyTimeoutAttr = 'timo',
    keyInteractLevelAttr = 'inte',
    keyEventSourceAttr = 'esrc',
    keyMissedKeywordAttr = 'miss',
    keyOriginalAddressAttr = 'from',
    keyAcceptTimeoutAttr = 'actm',
    keyReplyRequestedAttr = 'repq',
    keySenderEUIDAttr = 'seid',
    keySenderEGIDAttr = 'sgid',
    keySenderUIDAttr = 'uids',
    keySenderGIDAttr = 'gids',
    keySenderPIDAttr = 'spid',
    keySenderAuditTokenAttr = 'tokn',
    keySenderApplescriptEntitlementsAttr = 'entl',
    keySenderApplicationIdentifierEntitlementAttr = 'aiea',
    keySenderApplicationSandboxed = 'sssb',
    keyActualSenderAuditToken = 'acat',
    keyAppleEventAttributesAttr = 'attr'
};
#else

enum {
    keyTransactionIDAttr = 'tran',
    keyReturnIDAttr = 'rtid',
    keyEventClassAttr = 'evcl',
    keyEventIDAttr = 'evid',
    keyAddressAttr = 'addr',
    keyOptionalKeywordAttr = 'optk',
    keyTimeoutAttr = 'timo',
    keyInteractLevelAttr = 'inte',
    keyEventSourceAttr = 'esrc',
    keyMissedKeywordAttr = 'miss',
    keyOriginalAddressAttr = 'from',
    keyAcceptTimeoutAttr = 'actm',
    keyReplyRequestedAttr = 'repq',
    keySenderEUIDAttr = 'seid',
    keySenderEGIDAttr = 'sgid',
    keySenderUIDAttr = 'uids',
    keySenderGIDAttr = 'gids',
    keySenderPIDAttr = 'spid',
    keySenderAuditTokenAttr = 'tokn',
    keySenderApplescriptEntitlementsAttr = 'entl',
    keySenderApplicationIdentifierEntitlementAttr = 'aiea',
    keySenderApplicationSandboxed = 'sssb',
    keyActualSenderAuditToken = 'acat',
    keyAppleEventAttributesAttr = 'attr'
};
#endif

enum {
    kAEDebugPOSTHeader = (1 << 0),
    kAEDebugReplyHeader = (1 << 1),
    kAEDebugXMLRequest = (1 << 2),
    kAEDebugXMLResponse = (1 << 3),
    kAEDebugXMLDebugAll = (int)4294967295U
};

enum {
    kSOAP1999Schema = 'ss99',
    kSOAP2001Schema = 'ss01'
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyUserNameAttr = 'unam',
    keyUserPasswordAttr = 'pass',
    keyDisableAuthenticationAttr = 'auth',
    keyXMLDebuggingAttr = 'xdbg',
    kAERPCClass = 'rpc ',
    kAEXMLRPCScheme = 'RPC2',
    kAESOAPScheme = 'SOAP',
    kAESharedScriptHandler = 'wscp',
    keyRPCMethodName = 'meth',
    keyRPCMethodParam = 'parm',
    keyRPCMethodParamOrder = '/ord',
    keyAEPOSTHeaderData = 'phed',
    keyAEReplyHeaderData = 'rhed',
    keyAEXMLRequestData = 'xreq',
    keyAEXMLReplyData = 'xrep',
    keyAdditionalHTTPHeaders = 'ahed',
    keySOAPAction = 'sact',
    keySOAPMethodNameSpace = 'mspc',
    keySOAPMethodNameSpaceURI = 'mspu',
    keySOAPSchemaVersion = 'ssch'
};
#else

enum {
    keyUserNameAttr = 'unam',
    keyUserPasswordAttr = 'pass',
    keyDisableAuthenticationAttr = 'auth',
    keyXMLDebuggingAttr = 'xdbg',
    kAERPCClass = 'rpc ',
    kAEXMLRPCScheme = 'RPC2',
    kAESOAPScheme = 'SOAP',
    kAESharedScriptHandler = 'wscp',
    keyRPCMethodName = 'meth',
    keyRPCMethodParam = 'parm',
    keyRPCMethodParamOrder = '/ord',
    keyAEPOSTHeaderData = 'phed',
    keyAEReplyHeaderData = 'rhed',
    keyAEXMLRequestData = 'xreq',
    keyAEXMLReplyData = 'xrep',
    keyAdditionalHTTPHeaders = 'ahed',
    keySOAPAction = 'sact',
    keySOAPMethodNameSpace = 'mspc',
    keySOAPMethodNameSpaceURI = 'mspu',
    keySOAPSchemaVersion = 'ssch'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keySOAPStructureMetaData = '/smd',
    keySOAPSMDNamespace = 'ssns',
    keySOAPSMDNamespaceURI = 'ssnu',
    keySOAPSMDType = 'sstp'
};
#else

enum {
    keySOAPStructureMetaData = '/smd',
    keySOAPSMDNamespace = 'ssns',
    keySOAPSMDNamespaceURI = 'ssnu',
    keySOAPSMDType = 'sstp'
};
#endif

enum {
    kAEUseHTTPProxyAttr = 'xupr',
    kAEHTTPProxyPortAttr = 'xhtp',
    kAEHTTPProxyHostAttr = 'xhth'
};

enum {
    kAESocks4Protocol = 4,
    kAESocks5Protocol = 5
};

enum {
    kAEUseSocksAttr = 'xscs',
    kAESocksProxyAttr = 'xsok',
    kAESocksHostAttr = 'xshs',
    kAESocksPortAttr = 'xshp',
    kAESocksUserAttr = 'xshu',
    kAESocksPasswordAttr = 'xshw'
};

enum {
    kAEDescListFactorNone = 0,
    kAEDescListFactorType = 4,
    kAEDescListFactorTypeAndSize = 8
};

enum {
    kAutoGenerateReturnID = -1,
    kAnyTransactionID = 0
};
struct OpaqueAEDataStorageType;
typedef struct OpaqueAEDataStorageType *AEDataStorageType;
typedef AEDataStorageType *AEDataStorage;

// HIToolbox's header for platforms without Apple's SDK declares the same structure, under the same guard.
#ifndef __AEDESC_STRUCTURE__
#define __AEDESC_STRUCTURE__
#pragma pack(push, 2)
struct AEDesc {
    DescType descriptorType;
    AEDataStorage dataHandle;
};
#pragma pack(pop)
#endif
typedef struct AEDesc AEDesc;
typedef AEDesc *AEDescPtr;

#pragma pack(push, 2)
struct AEKeyDesc {
    AEKeyword descKey;
    AEDesc descContent;
};
#pragma pack(pop)
typedef struct AEKeyDesc AEKeyDesc;
typedef AEDesc AEDescList;
typedef AEDescList AERecord;
typedef AEDesc AEAddressDesc;
typedef AERecord AppleEvent;
typedef AppleEvent *AppleEventPtr;
typedef SInt16 AEReturnID;
typedef SInt32 AETransactionID;
typedef FourCharCode AEEventClass;
typedef FourCharCode AEEventID;
typedef SInt8 AEArrayType;

enum {
    kAEDataArray = 0,
    kAEPackedArray = 1,
    kAEDescArray = 3,
    kAEKeyDescArray = 4
};

enum {
    kAEHandleArray = 2
};

#pragma pack(push, 2)
union AEArrayData {
    SInt16 kAEDataArray[1];
    char kAEPackedArray[1];
    Handle kAEHandleArray[1];
    AEDesc kAEDescArray[1];
    AEKeyDesc kAEKeyDescArray[1];
};
#pragma pack(pop)
typedef union AEArrayData AEArrayData;
typedef AEArrayData *AEArrayDataPointer;
typedef SInt16 AESendPriority;

enum {
    kAENormalPriority = 0,
    kAEHighPriority = 1
};
typedef SInt32 AESendMode;

enum {
    kAENoReply = 1,
    kAEQueueReply = 2,
    kAEWaitReply = 3,
    kAEDontReconnect = 128,
    kAEWantReceipt = 512,
    kAENeverInteract = 16,
    kAECanInteract = 32,
    kAEAlwaysInteract = 48,
    kAECanSwitchLayer = 64,
    kAEDontRecord = 4096,
    kAEDontExecute = 8192,
    kAEProcessNonReplyEvents = 32768,
    kAEDoNotAutomaticallyAddAnnotationsToEvent = 65536
};

enum {
    kAEDefaultTimeout = -1,
    kNoTimeOut = -2
};
typedef OSErr (*AECoerceDescProcPtr)(const AEDesc *, DescType, SRefCon, AEDesc *);
typedef OSErr (*AECoercePtrProcPtr)(DescType, const void *, Size, DescType, SRefCon, AEDesc *);
typedef AECoerceDescProcPtr AECoerceDescUPP;
typedef AECoercePtrProcPtr AECoercePtrUPP;
extern AECoerceDescUPP NewAECoerceDescUPP(AECoerceDescProcPtr userRoutine) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern AECoercePtrUPP NewAECoercePtrUPP(AECoercePtrProcPtr userRoutine) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern void DisposeAECoerceDescUPP(AECoerceDescUPP userUPP) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern void DisposeAECoercePtrUPP(AECoercePtrUPP userUPP) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr InvokeAECoerceDescUPP(const AEDesc *fromDesc, DescType toType, SRefCon handlerRefcon, AEDesc *toDesc, AECoerceDescUPP userUPP) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr InvokeAECoercePtrUPP(DescType typeCode, const void *dataPtr, Size dataSize, DescType toType, SRefCon handlerRefcon, AEDesc *result, AECoercePtrUPP userUPP) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
typedef AECoerceDescUPP AECoercionHandlerUPP;
extern OSErr AEInstallCoercionHandler(DescType fromType, DescType toType, AECoercionHandlerUPP handler, SRefCon handlerRefcon, Boolean fromTypeIsDesc, Boolean isSysHandler) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AERemoveCoercionHandler(DescType fromType, DescType toType, AECoercionHandlerUPP handler, Boolean isSysHandler) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetCoercionHandler(DescType fromType, DescType toType, AECoercionHandlerUPP *handler, SRefCon *handlerRefcon, Boolean *fromTypeIsDesc, Boolean isSysHandler) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AECoercePtr(DescType typeCode, const void *dataPtr, Size dataSize, DescType toType, AEDesc *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AECoerceDesc(const AEDesc *theAEDesc, DescType toType, AEDesc *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern void AEInitializeDesc(AEDesc *desc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AECreateDesc(DescType typeCode, const void *dataPtr, Size dataSize, AEDesc *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEDisposeDesc(AEDesc *theAEDesc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEDuplicateDesc(const AEDesc *theAEDesc, AEDesc *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
typedef void (*AEDisposeExternalProcPtr)(const void *, Size, SRefCon);
typedef AEDisposeExternalProcPtr AEDisposeExternalUPP;
extern OSStatus AECreateDescFromExternalPtr(OSType descriptorType, const void *dataPtr, Size dataLength, AEDisposeExternalUPP disposeCallback, SRefCon disposeRefcon, AEDesc *theDesc) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AECompareDesc(const AEDesc *desc1, const AEDesc *desc2, Boolean *resultP) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AECreateList(const void *factoringPtr, Size factoredSize, Boolean isRecord, AEDescList *resultList) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AECountItems(const AEDescList *theAEDescList, long *theCount) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEPutPtr(AEDescList *theAEDescList, long index, DescType typeCode, const void *dataPtr, Size dataSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEPutDesc(AEDescList *theAEDescList, long index, const AEDesc *theAEDesc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetNthPtr(const AEDescList *theAEDescList, long index, DescType desiredType, AEKeyword *theAEKeyword, DescType *typeCode, void *dataPtr, Size maximumSize, Size *actualSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetNthDesc(const AEDescList *theAEDescList, long index, DescType desiredType, AEKeyword *theAEKeyword, AEDesc *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AESizeOfNthItem(const AEDescList *theAEDescList, long index, DescType *typeCode, Size *dataSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetArray(const AEDescList *theAEDescList, AEArrayType arrayType, AEArrayDataPointer arrayPtr, Size maximumSize, DescType *itemType, Size *itemSize, long *itemCount) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEPutArray(AEDescList *theAEDescList, AEArrayType arrayType, const AEArrayData *arrayPtr, DescType itemType, Size itemSize, long itemCount) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEDeleteItem(AEDescList *theAEDescList, long index) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean AECheckIsRecord(const AEDesc *theDesc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AECreateAppleEvent(AEEventClass theAEEventClass, AEEventID theAEEventID, const AEAddressDesc *target, AEReturnID returnID, AETransactionID transactionID, AppleEvent *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEPutParamPtr(AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType typeCode, const void *dataPtr, Size dataSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEPutParamDesc(AppleEvent *theAppleEvent, AEKeyword theAEKeyword, const AEDesc *theAEDesc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetParamPtr(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType desiredType, DescType *actualType, void *dataPtr, Size maximumSize, Size *actualSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetParamDesc(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType desiredType, AEDesc *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AESizeOfParam(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType *typeCode, Size *dataSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEDeleteParam(AppleEvent *theAppleEvent, AEKeyword theAEKeyword) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetAttributePtr(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType desiredType, DescType *typeCode, void *dataPtr, Size maximumSize, Size *actualSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetAttributeDesc(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType desiredType, AEDesc *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AESizeOfAttribute(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType *typeCode, Size *dataSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEPutAttributePtr(AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType typeCode, const void *dataPtr, Size dataSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEPutAttributeDesc(AppleEvent *theAppleEvent, AEKeyword theAEKeyword, const AEDesc *theAEDesc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern Size AESizeOfFlattenedDesc(const AEDesc *theAEDesc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEFlattenDesc(const AEDesc *theAEDesc, Ptr buffer, Size bufferSize, Size *actualSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEUnflattenDesc(const void *buffer, AEDesc *result) API_DEPRECATED("No longer supported.", macos(10.0, 11.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEUnflattenDescFromBytes(const void *buffer, size_t bufferLen, AEDesc *result) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetDescData(const AEDesc *theAEDesc, void *dataPtr, Size maximumSize) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern Size AEGetDescDataSize(const AEDesc *theAEDesc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEReplaceDescData(DescType typeCode, const void *dataPtr, Size dataSize, AEDesc *theAEDesc) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEGetDescDataRange(const AEDesc *dataDesc, void *buffer, Size offset, Size length) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
typedef OSErr (*AEEventHandlerProcPtr)(const AppleEvent *, AppleEvent *, SRefCon);
typedef AEEventHandlerProcPtr AEEventHandlerUPP;
extern AEDisposeExternalUPP NewAEDisposeExternalUPP(AEDisposeExternalProcPtr userRoutine) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
extern AEEventHandlerUPP NewAEEventHandlerUPP(AEEventHandlerProcPtr userRoutine) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern void DisposeAEDisposeExternalUPP(AEDisposeExternalUPP userUPP) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
extern void DisposeAEEventHandlerUPP(AEEventHandlerUPP userUPP) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern void InvokeAEDisposeExternalUPP(const void *dataPtr, Size dataLength, SRefCon refcon, AEDisposeExternalUPP userUPP) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr InvokeAEEventHandlerUPP(const AppleEvent *theAppleEvent, AppleEvent *reply, SRefCon handlerRefcon, AEEventHandlerUPP userUPP) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
