#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <DirectoryService/DirServicesTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

tDirStatus dsOpenDirService(tDirReference *outDirReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#define DSPROXY 1

tDirStatus dsOpenDirServiceProxy(tDirReference *outDirRef, const char *inHostOrIPAddress, UInt32 inIPPort, tDataNodePtr inAuthMethod, tDataBufferPtr inAuthStepData, tDataBufferPtr outAuthStepDataResponse, tContextData *ioContinueData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsOpenDirServiceLocal(tDirReference *outDirRef, const char *inFilePath) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsCloseDirService(tDirReference inDirReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsAddChildPIDToReference(tDirReference inDirRef, SInt32 inValidChildPID, UInt32 inValidAPIReferenceToGrantChild) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetDirNodeCount(tDirReference inDirReference, UInt32 *outDirectoryNodeCount) API_DEPRECATED("No longer supported.", macos(10.2, 10.6));
tDirStatus dsGetDirNodeCountWithInfo(tDirReference inDirReference, UInt32 *outDirectoryNodeCount, UInt32 *outDirectoryNodeChangeToken) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetDirNodeList(tDirReference inDirReference, tDataBufferPtr inOutDataBufferPtr, UInt32 *outDirNodeCount, tContextData *inOutContinueData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsReleaseContinueData(tDirReference inDirReference, tContextData inContinueData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsFindDirNodes(tDirReference inDirReference, tDataBufferPtr inOutDataBufferPtr, tDataListPtr inNodeNamePattern, tDirPatternMatch inPatternMatchType, UInt32 *outDirNodeCount, tContextData *inOutContinueData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetDirNodeName(tDirReference inDirReference, tDataBufferPtr inOutDataBuffer, UInt32 inDirNodeIndex, tDataListPtr *inOutDataList) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsOpenDirNode(tDirReference inDirReference, tDataListPtr inDirNodeName, tDirNodeReference *outDirNodeReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsCloseDirNode(tDirNodeReference inDirNodeReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetDirNodeInfo(tDirNodeReference inDirNodeReference, tDataListPtr inDirNodeInfoTypeList, tDataBufferPtr inOutDataBuffer, int inAttributeInfoOnly, UInt32 *outAttributeInfoCount, tAttributeListRef *outAttributeListRef, tContextData *inOutContinueData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetRecordList(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordNameList, tDirPatternMatch inPatternMatchType, tDataListPtr inRecordTypeList, tDataListPtr inAttributeTypeList, int inAttributeInfoOnly, UInt32 *inOutRecordEntryCount, tContextData *inOutContinueData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetRecordEntry(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, UInt32 inRecordEntryIndex, tAttributeListRef *outAttributeListRef, tRecordEntryPtr *outRecordEntryPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetAttributeEntry(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tAttributeListRef inAttributeListRef, UInt32 inAttributeInfoIndex, tAttributeValueListRef *outAttributeValueListRef, tAttributeEntryPtr *outAttributeInfoPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetAttributeValue(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, UInt32 inAttributeValueIndex, tAttributeValueListRef inAttributeValueListRef, tAttributeValueEntryPtr *outAttributeValue) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetNextAttributeEntry(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tAttributeListRef inAttributeListRef, UInt32 inAttributeInfoIndex, SInt32 *inOutAttributeOffset, tAttributeValueListRef *outAttributeValueListRef, tAttributeEntryPtr *outAttributeInfoPtr) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
tDirStatus dsGetNextAttributeValue(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, UInt32 inAttributeValueIndex, SInt32 *inOutAttributeValueOffset, tAttributeValueListRef inAttributeValueListRef, tAttributeValueEntryPtr *outAttributeValue) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
tDirStatus dsCloseAttributeList(tAttributeListRef inAttributeListRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsCloseAttributeValueList(tAttributeValueListRef inAttributeValueListRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsOpenRecord(tDirNodeReference inDirNodeReference, tDataNodePtr inRecordType, tDataNodePtr inRecordName, tRecordReference *outRecordReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetRecordReferenceInfo(tRecordReference inRecordReference, tRecordEntryPtr *outRecordInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetRecordAttributeInfo(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tAttributeEntryPtr *outAttributeInfoPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetRecordAttributeValueByID(tRecordReference inRecordReference, tDataNodePtr inAttributeType, UInt32 inValueID, tAttributeValueEntryPtr *outEntryPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetRecordAttributeValueByIndex(tRecordReference inRecordReference, tDataNodePtr inAttributeType, UInt32 inValueIndex, tAttributeValueEntryPtr *outEntryPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetRecordAttributeValueByValue(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tDataNodePtr inAttributeValue, tAttributeValueEntryPtr *outEntryPtr) API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
tDirStatus dsFlushRecord(tRecordReference inRecordReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsCloseRecord(tRecordReference inRecordReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsSetRecordName(tRecordReference inRecordReference, tDataNodePtr inNewRecordName) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsSetRecordType(tRecordReference inRecordReference, tDataNodePtr inNewRecordType) API_DEPRECATED("No longer supported.", macos(10.0, 10.2));
tDirStatus dsDeleteRecord(tRecordReference inRecordReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsCreateRecord(tDirNodeReference inDirNodeReference, tDataNodePtr inRecordType, tDataNodePtr inRecordName) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsCreateRecordAndOpen(tDirNodeReference inDirNodeReference, tDataNodePtr inRecordType, tDataNodePtr inRecordName, tRecordReference *outRecordReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsAddAttribute(tRecordReference inRecordReference, tDataNodePtr inNewAttribute, tAccessControlEntryPtr inNewAttributeAccess, tDataNodePtr inFirstAttributeValue) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsRemoveAttribute(tRecordReference inRecordReference, tDataNodePtr inAttribute) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsAddAttributeValue(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tDataNodePtr inAttributeValue) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsRemoveAttributeValue(tRecordReference inRecordReference, tDataNodePtr inAttributeType, UInt32 inAttributeValueID) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsSetAttributeValue(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tAttributeValueEntryPtr inAttributeValuePtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsSetAttributeValues(tRecordReference inRecordReference, tDataNodePtr inAttributeType, tDataListPtr inAttributeValuesPtr) API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
tDirStatus dsDoDirNodeAuth(tDirNodeReference inDirNodeReference, tDataNodePtr inDirNodeAuthName, int inDirNodeAuthOnlyFlag, tDataBufferPtr inAuthStepData, tDataBufferPtr outAuthStepDataResponse, tContextData *inOutContinueData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDoDirNodeAuthOnRecordType(tDirNodeReference inDirNodeReference, tDataNodePtr inDirNodeAuthName, int inDirNodeAuthOnlyFlag, tDataBufferPtr inAuthStepData, tDataBufferPtr outAuthStepDataResponse, tContextData *inOutContinueData, tDataNodePtr inRecordType) API_DEPRECATED("No longer supported.", macos(10.3, 10.6));
tDirStatus dsDoAttributeValueSearch(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordTypeList, tDataNodePtr inAttributeType, tDirPatternMatch inPatternMatchType, tDataNodePtr inPattern2Match, UInt32 *inOutMatchRecordCount, tContextData *inOutContinueData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDoMultipleAttributeValueSearch(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordTypeList, tDataNodePtr inAttributeType, tDirPatternMatch inPatternMatchType, tDataListPtr inPatterns2Match, UInt32 *inOutMatchRecordCount, tContextData *inOutContinueData) API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
tDirStatus dsDoAttributeValueSearchWithData(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordTypeList, tDataNodePtr inAttributeMatchType, tDirPatternMatch inPatternMatchType, tDataNodePtr inPatternToMatch, tDataListPtr inAttributeTypeRequestList, int inAttributeInfoOnly, UInt32 *inOutMatchRecordCount, tContextData *inOutContinueData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDoMultipleAttributeValueSearchWithData(tDirNodeReference inDirNodeReference, tDataBufferPtr inOutDataBuffer, tDataListPtr inRecordTypeList, tDataNodePtr inAttributeMatchType, tDirPatternMatch inPatternMatchType, tDataListPtr inPatternsToMatch, tDataListPtr inAttributeTypeRequestList, int inAttributeInfoOnly, UInt32 *inOutMatchRecordCount, tContextData *inOutContinueData) API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
tDirStatus dsDoPlugInCustomCall(tDirNodeReference inDirNodeReference, UInt32 inCustomRequestCode, tDataBufferPtr inCustomRequestData, tDataBufferPtr outCustomRequestResponse) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsVerifyDirRefNum(tDirReference inDirReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#ifdef __cplusplus
}
#endif
