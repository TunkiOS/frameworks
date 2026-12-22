// Placeholder bodies for what DirectoryService declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <DirectoryService/DirectoryService.h>
#import <DirectoryService/DirServices.h>
#import <DirectoryService/DirServicesConst.h>
#import <DirectoryService/DirServicesCustom.h>
#import <DirectoryService/DirServicesTypes.h>
#import <DirectoryService/DirServicesUtils.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "DirectoryService: %s is not implemented\n", name);
    abort();
}

tDirStatus dsAddAttribute(tRecordReference inRecordReference, tDataNodePtr inNewAttribute, tAccessControlEntryPtr inNewAttributeAccess, tDataNodePtr inFirstAttributeValue) { Stop(__func__); }
tDirStatus dsAddAttributeValue(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tDataNodePtr inAttributeValue) { Stop(__func__); }
tDirStatus dsAddChildPIDToReference(tDirReference inDirRef, SInt32 inValidChildPID, UInt32 inValidAPIReferenceToGrantChild) { Stop(__func__); }
tAttributeValueEntryPtr dsAllocAttributeValueEntry(tDirReference inDirRef, UInt32 inAttrValueID, void *inAttrValueData, UInt32 inAttrValueDataLen) { Stop(__func__); }
char **dsAllocStringsFromList(tDirReference inDirRef, const tDataList *inDataList) { Stop(__func__); }
tDirStatus dsAppendAuthBuffer(tDataBufferPtr inOutAuthBuffer, UInt32 inCount, UInt32 inLen, const void *inData, ...) { Stop(__func__); }
tDirStatus dsAppendAuthBufferWithAuthorityAttribute(tDirNodeReference inNodeRef, tDataBufferPtr inRecordListBuffPtr, tAttributeEntryPtr inAttributePtr, tAttributeValueListRef inValueRef, const char *inUserName, tDataBufferPtr inOutAuthBuffer) { Stop(__func__); }
tDirStatus dsAppendAuthBufferWithAuthorityStrings(const char *inUserName, const char *inAuthAuthority[], tDataBufferPtr inOutAuthBuffer) { Stop(__func__); }
tDirStatus dsAppendStringToList(tDataListPtr inDataList, const char *inCString) { Stop(__func__); }
tDirStatus dsAppendStringToListAlloc(tDirReference inDirReferences, tDataListPtr inDataList, const char *inCString) { Stop(__func__); }
tDataListPtr dsBuildFromPath(tDirReference inDirReference, const char *inPathCString, const char *inPathSeparatorCString) { Stop(__func__); }
tDataListPtr dsBuildListFromNodes(tDirReference inDirReferences, tDataNodePtr in1stDataNodePtr, ...) { Stop(__func__); }
tDirStatus dsBuildListFromNodesAlloc(tDirReference inDirReferences, tDataListPtr inDataList, tDataNodePtr in1stDataNodePtr, ...) { Stop(__func__); }
tDirStatus dsBuildListFromPathAlloc(tDirReference inDirReference, tDataListPtr inDataList, const char *inPathCString, const char *inPathSeparatorCString) { Stop(__func__); }
tDataListPtr dsBuildListFromStrings(tDirReference inDirReference, const char *in1stCString, ...) { Stop(__func__); }
tDirStatus dsBuildListFromStringsAlloc(tDirReference inDirReferences, tDataListPtr inDataList, const char *in1stCString, ...) { Stop(__func__); }
tDirStatus dsBuildListFromStringsAllocV(tDirReference inDirRef, tDataList *inDataList, const char *in1stCString, va_list args) { Stop(__func__); }
tDirStatus dsCloseAttributeList(tAttributeListRef inAttributeListRef) { Stop(__func__); }
tDirStatus dsCloseAttributeValueList(tAttributeValueListRef inAttributeValueListRef) { Stop(__func__); }
tDirStatus dsCloseDirNode(tDirNodeReference inDirNodeReference) { Stop(__func__); }
tDirStatus dsCloseDirService(tDirReference inDirReference) { Stop(__func__); }
tDirStatus dsCloseRecord(tRecordReference inRecordReference) { Stop(__func__); }
char *dsCopyDirStatusName(SInt32 inDirStatus) { Stop(__func__); }
tDirStatus dsCreateRecord(tDirNodeReference inDirNodeReference, tDataNodePtr inRecordType, tDataNodePtr inRecordName) { Stop(__func__); }
tDirStatus dsCreateRecordAndOpen(tDirNodeReference inDirNodeReference, tDataNodePtr inRecordType, tDataNodePtr inRecordName, tRecordReference *outRecordReference) { Stop(__func__); }
tDataBufferPtr dsDataBufferAllocate(tDirReference inDirReference, UInt32 inBufferSize) { Stop(__func__); }
tDirStatus dsDataBufferDeAllocate(tDirReference inDirReference, tDataBufferPtr inDataBufferPtr) { Stop(__func__); }
tDataListPtr dsDataListAllocate(tDirReference inDirReference) { Stop(__func__); }
tDataListPtr dsDataListCopyList(tDirReference inDirReference, const tDataList *inDataListSource) { Stop(__func__); }
tDirStatus dsDataListDeAllocate(tDirReference inDirReference, tDataListPtr inDataList, int inDeAllocateNodesFlag) { Stop(__func__); }
tDirStatus dsDataListDeallocate(tDirReference inDirReference, tDataListPtr inDataList) { Stop(__func__); }
tDirStatus dsDataListDeleteThisNode(tDirReference inDirReference, tDataListPtr inDataList, UInt32 inNodeIndex) { Stop(__func__); }
tDirStatus dsDataListGetNode(tDataListPtr inDataListPtr, UInt32 inNodeIndex, tDataNodePtr *outDataNode) { Stop(__func__); }
tDirStatus dsDataListGetNodeAlloc(tDirReference inDirReference, const tDataList *inDataListPtr, UInt32 inNodeIndex, tDataNodePtr *outDataNode) { Stop(__func__); }
UInt32 dsDataListGetNodeCount(const tDataList *inDataList) { Stop(__func__); }
tDirStatus dsDataListInsertAfter(tDirReference inDirReferences, tDataListPtr inDataList, tDataNodePtr inInsertDataNode, const UInt32 inNodeIndex) { Stop(__func__); }
tDirStatus dsDataListInsertNode(tDataListPtr inDataList, tDataNodePtr inAfterDataNode, tDataNodePtr inInsertDataNode) { Stop(__func__); }
tDirStatus dsDataListMergeList(tDataListPtr inDataList, tDataNodePtr inAfterDataNode, tDataListPtr inMergeDataList) { Stop(__func__); }
tDirStatus dsDataListMergeListAfter(tDataListPtr inTargetList, tDataListPtr inSourceList, const UInt32 inNodeIndex) { Stop(__func__); }
tDirStatus dsDataListRemoveNodes(tDataListPtr inDataList, tDataNodePtr in1stDataNode, UInt32 inDeleteCount) { Stop(__func__); }
tDirStatus dsDataListRemoveThisNode(tDataListPtr inDataList, UInt32 inNodeIndex, UInt32 inDeleteCount) { Stop(__func__); }
tDataNodePtr dsDataNodeAllocateBlock(tDirReference inDirReference, UInt32 inDataNodeSize, UInt32 inDataNodeLength, tBuffer inDataNodeBuffer) { Stop(__func__); }
tDataNodePtr dsDataNodeAllocateString(tDirReference inDirReference, const char *inCString) { Stop(__func__); }
tDirStatus dsDataNodeDeAllocate(tDirReference inDirReference, tDataNodePtr inDataNodePtr) { Stop(__func__); }
UInt32 dsDataNodeGetLength(tDataNodePtr inDataNodePtr) { Stop(__func__); }
UInt32 dsDataNodeGetSize(tDataNodePtr inDataNodePtr) { Stop(__func__); }
tDirStatus dsDataNodeSetLength(tDataNodePtr inDataNodePtr, UInt32 inDataNodeLength) { Stop(__func__); }
tDirStatus dsDeallocAttributeEntry(tDirReference inDirRef, tAttributeEntryPtr inAttrEntry) { Stop(__func__); }
tDirStatus dsDeallocAttributeValueEntry(tDirReference inDirRef, tAttributeValueEntryPtr inAttrValueEntry) { Stop(__func__); }
tDirStatus dsDeallocRecordEntry(tDirReference inDirRef, tRecordEntryPtr inRecEntry) { Stop(__func__); }
tDirStatus dsDeleteRecord(tRecordReference inRecordReference) { Stop(__func__); }
tDirStatus dsDoAttributeValueSearch(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordTypeList, tDataNodePtr inAttributeType, tDirPatternMatch inPatternMatchType, tDataNodePtr inPattern2Match, UInt32 *inOutMatchRecordCount, tContextData *inOutContinueData) { Stop(__func__); }
tDirStatus dsDoAttributeValueSearchWithData(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordTypeList, tDataNodePtr inAttributeMatchType, tDirPatternMatch inPatternMatchType, tDataNodePtr inPatternToMatch, tDataListPtr inAttributeTypeRequestList, int inAttributeInfoOnly, UInt32 *inOutMatchRecordCount, tContextData *inOutContinueData) { Stop(__func__); }
tDirStatus dsDoDirNodeAuth(tDirNodeReference inDirNodeReference, tDataNodePtr inDirNodeAuthName, int inDirNodeAuthOnlyFlag, tDataBufferPtr inAuthStepData, tDataBufferPtr outAuthStepDataResponse, tContextData *inOutContinueData) { Stop(__func__); }
tDirStatus dsDoDirNodeAuthOnRecordType(tDirNodeReference inDirNodeReference, tDataNodePtr inDirNodeAuthName, int inDirNodeAuthOnlyFlag, tDataBufferPtr inAuthStepData, tDataBufferPtr outAuthStepDataResponse, tContextData *inOutContinueData, tDataNodePtr inRecordType) { Stop(__func__); }
tDirStatus dsDoMultipleAttributeValueSearch(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordTypeList, tDataNodePtr inAttributeType, tDirPatternMatch inPatternMatchType, tDataListPtr inPatterns2Match, UInt32 *inOutMatchRecordCount, tContextData *inOutContinueData) { Stop(__func__); }
tDirStatus dsDoMultipleAttributeValueSearchWithData(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordTypeList, tDataNodePtr inAttributeMatchType, tDirPatternMatch inPatternMatchType, tDataListPtr inPatternsToMatch, tDataListPtr inAttributeTypeRequestList, int inAttributeInfoOnly, UInt32 *inOutMatchRecordCount, tContextData *inOutContinueData) { Stop(__func__); }
tDirStatus dsDoPlugInCustomCall(tDirNodeReference inDirNodeReference, UInt32 inCustomRequestCode, tDataBufferPtr inCustomRequestData, tDataBufferPtr outCustomRequestResponse) { Stop(__func__); }
tDirStatus dsFillAuthBuffer(tDataBufferPtr inOutAuthBuffer, UInt32 inCount, UInt32 inLen, const void *inData, ...) { Stop(__func__); }
tDirStatus dsFindDirNodes(tDirReference inDirReference, tDataBufferPtr inOutDataBufferPtr, tDataListPtr inNodeNamePattern, tDirPatternMatch inPatternMatchType, UInt32 *outDirNodeCount, tContextData *inOutContinueData) { Stop(__func__); }
tDirStatus dsFlushRecord(tRecordReference inRecordReference) { Stop(__func__); }
tDirStatus dsGetAttributeEntry(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tAttributeListRef inAttributeListRef, UInt32 inAttributeInfoIndex, tAttributeValueListRef *outAttributeValueListRef, tAttributeEntryPtr *outAttributeInfoPtr) { Stop(__func__); }
tDirStatus dsGetAttributeValue(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, UInt32 inAttributeValueIndex, tAttributeValueListRef inAttributeValueListRef, tAttributeValueEntryPtr *outAttributeValue) { Stop(__func__); }
tDirStatus dsGetCustomAllocate(tDirReference inDirReference, fpCustomAllocate *outCustomAllocate, fpCustomDeAllocate *outCustomDeAllocate, tClientData *outClientData) { Stop(__func__); }
tDirStatus dsGetCustomThread(tDirReference inDirReference, fpCustomThreadBlock *outCustomBlock, fpCustomThreadUnBlock *outCustomUnBlock, fpCustomThreadYield *outCustomYield, tClientData *outClientData) { Stop(__func__); }
UInt32 dsGetDataLength(const tDataList *inDataList) { Stop(__func__); }
tDirStatus dsGetDirNodeCount(tDirReference inDirReference, UInt32 *outDirectoryNodeCount) { Stop(__func__); }
tDirStatus dsGetDirNodeCountWithInfo(tDirReference inDirReference, UInt32 *outDirectoryNodeCount, UInt32 *outDirectoryNodeChangeToken) { Stop(__func__); }
tDirStatus dsGetDirNodeInfo(tDirNodeReference inDirNodeReference, tDataListPtr inDirNodeInfoTypeList, tDataBufferPtr inOutDataBuffer, int inAttributeInfoOnly, UInt32 *outAttributeInfoCount, tAttributeListRef *outAttributeListRef, tContextData *inOutContinueData) { Stop(__func__); }
tDirStatus dsGetDirNodeList(tDirReference inDirReference, tDataBufferPtr inOutDataBufferPtr, UInt32 *outDirNodeCount, tContextData *inOutContinueData) { Stop(__func__); }
tDirStatus dsGetDirNodeName(tDirReference inDirReference, tDataBufferPtr inOutDataBuffer, UInt32 inDirNodeIndex, tDataListPtr *inOutDataList) { Stop(__func__); }
tDirStatus dsGetNextAttributeEntry(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tAttributeListRef inAttributeListRef, UInt32 inAttributeInfoIndex, SInt32 *inOutAttributeOffset, tAttributeValueListRef *outAttributeValueListRef, tAttributeEntryPtr *outAttributeInfoPtr) { Stop(__func__); }
tDirStatus dsGetNextAttributeValue(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, UInt32 inAttributeValueIndex, SInt32 *inOutAttributeValueOffset, tAttributeValueListRef inAttributeValueListRef, tAttributeValueEntryPtr *outAttributeValue) { Stop(__func__); }
char *dsGetPathFromList(tDirReference inDirReference, const tDataList *inDataList, const char *inDelimiter) { Stop(__func__); }
tDirStatus dsGetRecordAttributeInfo(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tAttributeEntryPtr *outAttributeInfoPtr) { Stop(__func__); }
tDirStatus dsGetRecordAttributeValueByID(tRecordReference inRecordReference, tDataNodePtr inAttributeType, UInt32 inValueID, tAttributeValueEntryPtr *outEntryPtr) { Stop(__func__); }
tDirStatus dsGetRecordAttributeValueByIndex(tRecordReference inRecordReference, tDataNodePtr inAttributeType, UInt32 inValueIndex, tAttributeValueEntryPtr *outEntryPtr) { Stop(__func__); }
tDirStatus dsGetRecordAttributeValueByValue(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tDataNodePtr inAttributeValue, tAttributeValueEntryPtr *outEntryPtr) { Stop(__func__); }
tDirStatus dsGetRecordEntry(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, UInt32 inRecordEntryIndex, tAttributeListRef *outAttributeListRef, tRecordEntryPtr *outRecordEntryPtr) { Stop(__func__); }
tDirStatus dsGetRecordList(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordNameList, tDirPatternMatch inPatternMatchType, tDataListPtr inRecordTypeList, tDataListPtr inAttributeTypeList, int inAttributeInfoOnly, UInt32 *inOutRecordEntryCount, tContextData *inOutContinueData) { Stop(__func__); }
tDirStatus dsGetRecordNameFromEntry(tRecordEntryPtr inRecEntryPtr, char **outRecName) { Stop(__func__); }
tDirStatus dsGetRecordReferenceInfo(tRecordReference inRecordReference, tRecordEntryPtr *outRecordInfo) { Stop(__func__); }
tDirStatus dsGetRecordTypeFromEntry(tRecordEntryPtr inRecEntryPtr, char **outRecType) { Stop(__func__); }
tDirStatus dsOpenDirNode(tDirReference inDirReference, tDataListPtr inDirNodeName, tDirNodeReference *outDirNodeReference) { Stop(__func__); }
tDirStatus dsOpenDirService(tDirReference *outDirReference) { Stop(__func__); }
tDirStatus dsOpenDirServiceLocal(tDirReference *outDirRef, const char *inFilePath) { Stop(__func__); }
tDirStatus dsOpenDirServiceProxy(tDirReference *outDirRef, const char *inHostOrIPAddress, UInt32 inIPPort, tDataNodePtr inAuthMethod, tDataBufferPtr inAuthStepData, tDataBufferPtr outAuthStepDataResponse, tContextData *ioContinueData) { Stop(__func__); }
tDirStatus dsOpenRecord(tDirNodeReference inDirNodeReference, tDataNodePtr inRecordType, tDataNodePtr inRecordName, tRecordReference *outRecordReference) { Stop(__func__); }
tDirStatus dsParseAuthAuthority(const char *inAuthAuthority, char **outVersion, char **outAuthTag, char **outAuthData) { Stop(__func__); }
tDirStatus dsRegisterCustomMemory(tDirReference inDirReference, fpCustomAllocate inCustomAllocate, fpCustomDeAllocate inCustomDeAllocate, tClientData inClientData) { Stop(__func__); }
tDirStatus dsRegisterCustomThread(tDirReference inDirReference, fpCustomThreadBlock inCustomBlock, fpCustomThreadUnBlock inCustomUnBlock, fpCustomThreadYield inCustomYield, tClientData inClientData) { Stop(__func__); }
tDirStatus dsReleaseContinueData(tDirReference inDirReference, tContextData inContinueData) { Stop(__func__); }
tDirStatus dsRemoveAttribute(tRecordReference inRecordReference, tDataNodePtr inAttribute) { Stop(__func__); }
tDirStatus dsRemoveAttributeValue(tRecordReference inRecordReference, tDataNodePtr inAttributeType, UInt32 inAttributeValueID) { Stop(__func__); }
tDirStatus dsServiceInformationAllocate(CFDictionaryRef inServiceInfo, UInt32 inBufferSize, tDataBufferPtr *outPackedServiceInfo) { Stop(__func__); }
tDirStatus dsSetAttributeValue(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tAttributeValueEntryPtr inAttributeValuePtr) { Stop(__func__); }
tDirStatus dsSetAttributeValues(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tDataListPtr inAttributeValuesPtr) { Stop(__func__); }
tDirStatus dsSetRecordName(tRecordReference inRecordReference, tDataNodePtr inNewRecordName) { Stop(__func__); }
tDirStatus dsSetRecordType(tRecordReference inRecordReference, tDataNodePtr inNewRecordType) { Stop(__func__); }
tDirStatus dsUnRegisterCustomMemory(tDirReference inDirReference, fpCustomAllocate inCustomAllocate, fpCustomDeAllocate inCustomDeAllocate, tClientData inClientData) { Stop(__func__); }
tDirStatus dsUnRegisterCustomThread(tDirReference inDirReference, fpCustomThreadBlock inCustomBlock, fpCustomThreadUnBlock inCustomUnBlock, fpCustomThreadYield inCustomYield, tClientData inClientData) { Stop(__func__); }
tDirStatus dsVerifyDirRefNum(tDirReference inDirReference) { Stop(__func__); }
