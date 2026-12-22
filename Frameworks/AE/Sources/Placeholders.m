// Placeholder bodies for what AE declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AE/AE.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AE: %s is not implemented\n", name);
    abort();
}

OSStatus AEBuildAppleEvent(AEEventClass theClass, AEEventID theID, DescType addressType, const void *addressData, Size addressLength, SInt16 returnID, SInt32 transactionID, AppleEvent *result, AEBuildError *error, const char *paramsFmt, ...) { Stop(__func__); }
OSStatus AEBuildDesc(AEDesc *dst, AEBuildError *error, const char *src, ...) { Stop(__func__); }
OSStatus AEBuildParameters(AppleEvent *event, AEBuildError *error, const char *format, ...) { Stop(__func__); }
OSErr AECallObjectAccessor(DescType desiredClass, const AEDesc *containerToken, DescType containerClass, DescType keyForm, const AEDesc *keyData, AEDesc *token) { Stop(__func__); }
Boolean AECheckIsRecord(const AEDesc *theDesc) { Stop(__func__); }
OSErr AECoerceDesc(const AEDesc *theAEDesc, DescType toType, AEDesc *result) { Stop(__func__); }
OSErr AECoercePtr(DescType typeCode, const void *dataPtr, Size dataSize, DescType toType, AEDesc *result) { Stop(__func__); }
OSStatus AECompareDesc(const AEDesc *desc1, const AEDesc *desc2, Boolean *resultP) { Stop(__func__); }
OSErr AECountItems(const AEDescList *theAEDescList, long *theCount) { Stop(__func__); }
OSErr AECreateAppleEvent(AEEventClass theAEEventClass, AEEventID theAEEventID, const AEAddressDesc *target, AEReturnID returnID, AETransactionID transactionID, AppleEvent *result) { Stop(__func__); }
OSErr AECreateDesc(DescType typeCode, const void *dataPtr, Size dataSize, AEDesc *result) { Stop(__func__); }
OSStatus AECreateDescFromExternalPtr(OSType descriptorType, const void *dataPtr, Size dataLength, AEDisposeExternalUPP disposeCallback, SRefCon disposeRefcon, AEDesc *theDesc) { Stop(__func__); }
OSErr AECreateList(const void *factoringPtr, Size factoredSize, Boolean isRecord, AEDescList *resultList) { Stop(__func__); }
AERemoteProcessResolverRef AECreateRemoteProcessResolver(CFAllocatorRef allocator, CFURLRef url) { Stop(__func__); }
OSStatus AEDecodeMessage(mach_msg_header_t *header, AppleEvent *event, AppleEvent *reply) { Stop(__func__); }
OSErr AEDeleteItem(AEDescList *theAEDescList, long index) { Stop(__func__); }
OSErr AEDeleteParam(AppleEvent *theAppleEvent, AEKeyword theAEKeyword) { Stop(__func__); }
OSStatus AEDeterminePermissionToAutomateTarget(const AEAddressDesc *target, AEEventClass theAEEventClass, AEEventID theAEEventID, Boolean askUserIfNeeded) { Stop(__func__); }
OSErr AEDisposeDesc(AEDesc *theAEDesc) { Stop(__func__); }
void AEDisposeRemoteProcessResolver(AERemoteProcessResolverRef ref) { Stop(__func__); }
OSErr AEDisposeToken(AEDesc *theToken) { Stop(__func__); }
OSErr AEDuplicateDesc(const AEDesc *theAEDesc, AEDesc *result) { Stop(__func__); }
OSStatus AEFlattenDesc(const AEDesc *theAEDesc, Ptr buffer, Size bufferSize, Size *actualSize) { Stop(__func__); }
OSErr AEGetArray(const AEDescList *theAEDescList, AEArrayType arrayType, AEArrayDataPointer arrayPtr, Size maximumSize, DescType *itemType, Size *itemSize, long *itemCount) { Stop(__func__); }
OSErr AEGetAttributeDesc(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType desiredType, AEDesc *result) { Stop(__func__); }
OSErr AEGetAttributePtr(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType desiredType, DescType *typeCode, void *dataPtr, Size maximumSize, Size *actualSize) { Stop(__func__); }
OSErr AEGetCoercionHandler(DescType fromType, DescType toType, AECoercionHandlerUPP *handler, SRefCon *handlerRefcon, Boolean *fromTypeIsDesc, Boolean isSysHandler) { Stop(__func__); }
OSErr AEGetDescData(const AEDesc *theAEDesc, void *dataPtr, Size maximumSize) { Stop(__func__); }
OSStatus AEGetDescDataRange(const AEDesc *dataDesc, void *buffer, Size offset, Size length) { Stop(__func__); }
Size AEGetDescDataSize(const AEDesc *theAEDesc) { Stop(__func__); }
OSErr AEGetEventHandler(AEEventClass theAEEventClass, AEEventID theAEEventID, AEEventHandlerUPP *handler, SRefCon *handlerRefcon, Boolean isSysHandler) { Stop(__func__); }
OSErr AEGetNthDesc(const AEDescList *theAEDescList, long index, DescType desiredType, AEKeyword *theAEKeyword, AEDesc *result) { Stop(__func__); }
OSErr AEGetNthPtr(const AEDescList *theAEDescList, long index, DescType desiredType, AEKeyword *theAEKeyword, DescType *typeCode, void *dataPtr, Size maximumSize, Size *actualSize) { Stop(__func__); }
OSErr AEGetObjectAccessor(DescType desiredClass, DescType containerType, OSLAccessorUPP *accessor, SRefCon *accessorRefcon, Boolean isSysHandler) { Stop(__func__); }
OSErr AEGetParamDesc(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType desiredType, AEDesc *result) { Stop(__func__); }
OSErr AEGetParamPtr(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType desiredType, DescType *actualType, void *dataPtr, Size maximumSize, Size *actualSize) { Stop(__func__); }
mach_port_t AEGetRegisteredMachPort(void) { Stop(__func__); }
OSErr AEGetSpecialHandler(AEKeyword functionClass, AEEventHandlerUPP *handler, Boolean isSysHandler) { Stop(__func__); }
void AEInitializeDesc(AEDesc *desc) { Stop(__func__); }
OSErr AEInstallCoercionHandler(DescType fromType, DescType toType, AECoercionHandlerUPP handler, SRefCon handlerRefcon, Boolean fromTypeIsDesc, Boolean isSysHandler) { Stop(__func__); }
OSErr AEInstallEventHandler(AEEventClass theAEEventClass, AEEventID theAEEventID, AEEventHandlerUPP handler, SRefCon handlerRefcon, Boolean isSysHandler) { Stop(__func__); }
OSErr AEInstallObjectAccessor(DescType desiredClass, DescType containerType, OSLAccessorUPP theAccessor, SRefCon accessorRefcon, Boolean isSysHandler) { Stop(__func__); }
OSErr AEInstallSpecialHandler(AEKeyword functionClass, AEEventHandlerUPP handler, Boolean isSysHandler) { Stop(__func__); }
OSErr AEManagerInfo(AEKeyword keyWord, long *result) { Stop(__func__); }
OSErr AEObjectInit(void) { Stop(__func__); }
OSStatus AEPrintDescToHandle(const AEDesc *desc, Handle *result) { Stop(__func__); }
OSStatus AEProcessMessage(mach_msg_header_t *header) { Stop(__func__); }
OSErr AEPutArray(AEDescList *theAEDescList, AEArrayType arrayType, const AEArrayData *arrayPtr, DescType itemType, Size itemSize, long itemCount) { Stop(__func__); }
OSErr AEPutAttributeDesc(AppleEvent *theAppleEvent, AEKeyword theAEKeyword, const AEDesc *theAEDesc) { Stop(__func__); }
OSErr AEPutAttributePtr(AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType typeCode, const void *dataPtr, Size dataSize) { Stop(__func__); }
OSErr AEPutDesc(AEDescList *theAEDescList, long index, const AEDesc *theAEDesc) { Stop(__func__); }
OSErr AEPutParamDesc(AppleEvent *theAppleEvent, AEKeyword theAEKeyword, const AEDesc *theAEDesc) { Stop(__func__); }
OSErr AEPutParamPtr(AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType typeCode, const void *dataPtr, Size dataSize) { Stop(__func__); }
OSErr AEPutPtr(AEDescList *theAEDescList, long index, DescType typeCode, const void *dataPtr, Size dataSize) { Stop(__func__); }
CFArrayRef AERemoteProcessResolverGetProcesses(AERemoteProcessResolverRef ref, CFStreamError *outError) { Stop(__func__); }
void AERemoteProcessResolverScheduleWithRunLoop(AERemoteProcessResolverRef ref, CFRunLoopRef runLoop, CFStringRef runLoopMode, AERemoteProcessResolverCallback callback, const AERemoteProcessResolverContext *ctx) { Stop(__func__); }
OSErr AERemoveCoercionHandler(DescType fromType, DescType toType, AECoercionHandlerUPP handler, Boolean isSysHandler) { Stop(__func__); }
OSErr AERemoveEventHandler(AEEventClass theAEEventClass, AEEventID theAEEventID, AEEventHandlerUPP handler, Boolean isSysHandler) { Stop(__func__); }
OSErr AERemoveObjectAccessor(DescType desiredClass, DescType containerType, OSLAccessorUPP theAccessor, Boolean isSysHandler) { Stop(__func__); }
OSErr AERemoveSpecialHandler(AEKeyword functionClass, AEEventHandlerUPP handler, Boolean isSysHandler) { Stop(__func__); }
OSErr AEReplaceDescData(DescType typeCode, const void *dataPtr, Size dataSize, AEDesc *theAEDesc) { Stop(__func__); }
OSErr AEResolve(const AEDesc *objectSpecifier, short callbackFlags, AEDesc *theToken) { Stop(__func__); }
OSStatus AESendMessage(const AppleEvent *event, AppleEvent *reply, AESendMode sendMode, long timeOutInTicks) { Stop(__func__); }
OSErr AESetObjectCallbacks(OSLCompareUPP myCompareProc, OSLCountUPP myCountProc, OSLDisposeTokenUPP myDisposeTokenProc, OSLGetMarkTokenUPP myGetMarkTokenProc, OSLMarkUPP myMarkProc, OSLAdjustMarksUPP myAdjustMarksProc, OSLGetErrDescUPP myGetErrDescProcPtr) { Stop(__func__); }
OSErr AESizeOfAttribute(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType *typeCode, Size *dataSize) { Stop(__func__); }
Size AESizeOfFlattenedDesc(const AEDesc *theAEDesc) { Stop(__func__); }
OSErr AESizeOfNthItem(const AEDescList *theAEDescList, long index, DescType *typeCode, Size *dataSize) { Stop(__func__); }
OSErr AESizeOfParam(const AppleEvent *theAppleEvent, AEKeyword theAEKeyword, DescType *typeCode, Size *dataSize) { Stop(__func__); }
OSStatus AEStreamClose(AEStreamRef ref, AEDesc *desc) { Stop(__func__); }
OSStatus AEStreamCloseDesc(AEStreamRef ref) { Stop(__func__); }
OSStatus AEStreamCloseList(AEStreamRef ref) { Stop(__func__); }
OSStatus AEStreamCloseRecord(AEStreamRef ref) { Stop(__func__); }
AEStreamRef AEStreamCreateEvent(AEEventClass clazz, AEEventID id, DescType targetType, const void *targetData, Size targetLength, SInt16 returnID, SInt32 transactionID) { Stop(__func__); }
AEStreamRef AEStreamOpen(void) { Stop(__func__); }
OSStatus AEStreamOpenDesc(AEStreamRef ref, DescType newType) { Stop(__func__); }
AEStreamRef AEStreamOpenEvent(AppleEvent *event) { Stop(__func__); }
OSStatus AEStreamOpenKeyDesc(AEStreamRef ref, AEKeyword key, DescType newType) { Stop(__func__); }
OSStatus AEStreamOpenList(AEStreamRef ref) { Stop(__func__); }
OSStatus AEStreamOpenRecord(AEStreamRef ref, DescType newType) { Stop(__func__); }
OSStatus AEStreamOptionalParam(AEStreamRef ref, AEKeyword key) { Stop(__func__); }
OSStatus AEStreamSetRecordType(AEStreamRef ref, DescType newType) { Stop(__func__); }
OSStatus AEStreamWriteAEDesc(AEStreamRef ref, const AEDesc *desc) { Stop(__func__); }
OSStatus AEStreamWriteData(AEStreamRef ref, const void *data, Size length) { Stop(__func__); }
OSStatus AEStreamWriteDesc(AEStreamRef ref, DescType newType, const void *data, Size length) { Stop(__func__); }
OSStatus AEStreamWriteKey(AEStreamRef ref, AEKeyword key) { Stop(__func__); }
OSStatus AEStreamWriteKeyDesc(AEStreamRef ref, AEKeyword key, DescType newType, const void *data, Size length) { Stop(__func__); }
OSStatus AEUnflattenDesc(const void *buffer, AEDesc *result) { Stop(__func__); }
OSStatus AEUnflattenDescFromBytes(const void *buffer, size_t bufferLen, AEDesc *result) { Stop(__func__); }
OSErr CreateCompDescriptor(DescType comparisonOperator, AEDesc *operand1, AEDesc *operand2, Boolean disposeInputs, AEDesc *theDescriptor) { Stop(__func__); }
OSErr CreateLogicalDescriptor(AEDescList *theLogicalTerms, DescType theLogicOperator, Boolean disposeInputs, AEDesc *theDescriptor) { Stop(__func__); }
OSErr CreateObjSpecifier(DescType desiredClass, AEDesc *theContainer, DescType keyForm, AEDesc *keyData, Boolean disposeInputs, AEDesc *objSpecifier) { Stop(__func__); }
OSErr CreateOffsetDescriptor(long theOffset, AEDesc *theDescriptor) { Stop(__func__); }
OSErr CreateRangeDescriptor(AEDesc *rangeStart, AEDesc *rangeStop, Boolean disposeInputs, AEDesc *theDescriptor) { Stop(__func__); }
void DisposeAECoerceDescUPP(AECoerceDescUPP userUPP) { Stop(__func__); }
void DisposeAECoercePtrUPP(AECoercePtrUPP userUPP) { Stop(__func__); }
void DisposeAEDisposeExternalUPP(AEDisposeExternalUPP userUPP) { Stop(__func__); }
void DisposeAEEventHandlerUPP(AEEventHandlerUPP userUPP) { Stop(__func__); }
void DisposeOSLAccessorUPP(OSLAccessorUPP userUPP) { Stop(__func__); }
void DisposeOSLAdjustMarksUPP(OSLAdjustMarksUPP userUPP) { Stop(__func__); }
void DisposeOSLCompareUPP(OSLCompareUPP userUPP) { Stop(__func__); }
void DisposeOSLCountUPP(OSLCountUPP userUPP) { Stop(__func__); }
void DisposeOSLDisposeTokenUPP(OSLDisposeTokenUPP userUPP) { Stop(__func__); }
void DisposeOSLGetErrDescUPP(OSLGetErrDescUPP userUPP) { Stop(__func__); }
void DisposeOSLGetMarkTokenUPP(OSLGetMarkTokenUPP userUPP) { Stop(__func__); }
void DisposeOSLMarkUPP(OSLMarkUPP userUPP) { Stop(__func__); }
OSErr InvokeAECoerceDescUPP(const AEDesc *fromDesc, DescType toType, SRefCon handlerRefcon, AEDesc *toDesc, AECoerceDescUPP userUPP) { Stop(__func__); }
OSErr InvokeAECoercePtrUPP(DescType typeCode, const void *dataPtr, Size dataSize, DescType toType, SRefCon handlerRefcon, AEDesc *result, AECoercePtrUPP userUPP) { Stop(__func__); }
void InvokeAEDisposeExternalUPP(const void *dataPtr, Size dataLength, SRefCon refcon, AEDisposeExternalUPP userUPP) { Stop(__func__); }
OSErr InvokeAEEventHandlerUPP(const AppleEvent *theAppleEvent, AppleEvent *reply, SRefCon handlerRefcon, AEEventHandlerUPP userUPP) { Stop(__func__); }
OSErr InvokeOSLAccessorUPP(DescType desiredClass, const AEDesc *container, DescType containerClass, DescType form, const AEDesc *selectionData, AEDesc *value, SRefCon accessorRefcon, OSLAccessorUPP userUPP) { Stop(__func__); }
OSErr InvokeOSLAdjustMarksUPP(long newStart, long newStop, const AEDesc *markToken, OSLAdjustMarksUPP userUPP) { Stop(__func__); }
OSErr InvokeOSLCompareUPP(DescType oper, const AEDesc *obj1, const AEDesc *obj2, Boolean *result, OSLCompareUPP userUPP) { Stop(__func__); }
OSErr InvokeOSLCountUPP(DescType desiredType, DescType containerClass, const AEDesc *container, long *result, OSLCountUPP userUPP) { Stop(__func__); }
OSErr InvokeOSLDisposeTokenUPP(AEDesc *unneededToken, OSLDisposeTokenUPP userUPP) { Stop(__func__); }
OSErr InvokeOSLGetErrDescUPP(AEDesc **appDescPtr, OSLGetErrDescUPP userUPP) { Stop(__func__); }
OSErr InvokeOSLGetMarkTokenUPP(const AEDesc *dContainerToken, DescType containerClass, AEDesc *result, OSLGetMarkTokenUPP userUPP) { Stop(__func__); }
OSErr InvokeOSLMarkUPP(const AEDesc *dToken, const AEDesc *markToken, long index, OSLMarkUPP userUPP) { Stop(__func__); }
AECoerceDescUPP NewAECoerceDescUPP(AECoerceDescProcPtr userRoutine) { Stop(__func__); }
AECoercePtrUPP NewAECoercePtrUPP(AECoercePtrProcPtr userRoutine) { Stop(__func__); }
AEDisposeExternalUPP NewAEDisposeExternalUPP(AEDisposeExternalProcPtr userRoutine) { Stop(__func__); }
AEEventHandlerUPP NewAEEventHandlerUPP(AEEventHandlerProcPtr userRoutine) { Stop(__func__); }
OSLAccessorUPP NewOSLAccessorUPP(OSLAccessorProcPtr userRoutine) { Stop(__func__); }
OSLAdjustMarksUPP NewOSLAdjustMarksUPP(OSLAdjustMarksProcPtr userRoutine) { Stop(__func__); }
OSLCompareUPP NewOSLCompareUPP(OSLCompareProcPtr userRoutine) { Stop(__func__); }
OSLCountUPP NewOSLCountUPP(OSLCountProcPtr userRoutine) { Stop(__func__); }
OSLDisposeTokenUPP NewOSLDisposeTokenUPP(OSLDisposeTokenProcPtr userRoutine) { Stop(__func__); }
OSLGetErrDescUPP NewOSLGetErrDescUPP(OSLGetErrDescProcPtr userRoutine) { Stop(__func__); }
OSLGetMarkTokenUPP NewOSLGetMarkTokenUPP(OSLGetMarkTokenProcPtr userRoutine) { Stop(__func__); }
OSLMarkUPP NewOSLMarkUPP(OSLMarkProcPtr userRoutine) { Stop(__func__); }
OSStatus vAEBuildAppleEvent(AEEventClass theClass, AEEventID theID, DescType addressType, const void *addressData, Size addressLength, SInt16 returnID, SInt32 transactionID, AppleEvent *resultEvt, AEBuildError *error, const char *paramsFmt, va_list args) { Stop(__func__); }
OSStatus vAEBuildDesc(AEDesc *dst, AEBuildError *error, const char *src, va_list args) { Stop(__func__); }
OSStatus vAEBuildParameters(AppleEvent *event, AEBuildError *error, const char *format, va_list args) { Stop(__func__); }
