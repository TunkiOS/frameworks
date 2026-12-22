#pragma once
#include <os/availability.h>

#define __DirServicesUtils_h__ 1

#include <stdarg.h>
#include <AvailabilityMacros.h>
#include <DirectoryService/DirServicesTypes.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

tDataBufferPtr dsDataBufferAllocate(tDirReference inDirReference, UInt32 inBufferSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataBufferDeAllocate(tDirReference inDirReference, tDataBufferPtr inDataBufferPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDataNodePtr dsDataNodeAllocateBlock(tDirReference inDirReference, UInt32 inDataNodeSize, UInt32 inDataNodeLength, tBuffer inDataNodeBuffer) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDataNodePtr dsDataNodeAllocateString(tDirReference inDirReference, const char *inCString) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataNodeDeAllocate(tDirReference inDirReference, tDataNodePtr inDataNodePtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataNodeSetLength(tDataNodePtr inDataNodePtr, UInt32 inDataNodeLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
UInt32 dsDataNodeGetLength(tDataNodePtr inDataNodePtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
UInt32 dsDataNodeGetSize(tDataNodePtr inDataNodePtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDataListPtr dsDataListAllocate(tDirReference inDirReference) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListDeallocate(tDirReference inDirReference, tDataListPtr inDataList) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListDeAllocate(tDirReference inDirReference, tDataListPtr inDataList, int inDeAllocateNodesFlag) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
char *dsGetPathFromList(tDirReference inDirReference, const tDataList *inDataList, const char *inDelimiter) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDataListPtr dsBuildFromPath(tDirReference inDirReference, const char *inPathCString, const char *inPathSeparatorCString) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsBuildListFromPathAlloc(tDirReference inDirReference, tDataListPtr inDataList, const char *inPathCString, const char *inPathSeparatorCString) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsBuildListFromNodesAlloc(tDirReference inDirReferences, tDataListPtr inDataList, tDataNodePtr in1stDataNodePtr, ...) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDataListPtr dsBuildListFromStrings(tDirReference inDirReference, const char *in1stCString, ...) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsBuildListFromStringsAlloc(tDirReference inDirReferences, tDataListPtr inDataList, const char *in1stCString, ...) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsBuildListFromStringsAllocV(tDirReference inDirRef, tDataList *inDataList, const char *in1stCString, va_list args) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsAppendStringToListAlloc(tDirReference inDirReferences, tDataListPtr inDataList, const char *inCString) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
UInt32 dsDataListGetNodeCount(const tDataList *inDataList) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
char **dsAllocStringsFromList(tDirReference inDirRef, const tDataList *inDataList) API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
UInt32 dsGetDataLength(const tDataList *inDataList);
tDirStatus dsDataListInsertAfter(tDirReference inDirReferences, tDataListPtr inDataList, tDataNodePtr inInsertDataNode, const UInt32 inNodeIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListMergeListAfter(tDataListPtr inTargetList, tDataListPtr inSourceList, const UInt32 inNodeIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDataListPtr dsDataListCopyList(tDirReference inDirReference, const tDataList *inDataListSource) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListDeleteThisNode(tDirReference inDirReference, tDataListPtr inDataList, UInt32 inNodeIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListGetNodeAlloc(tDirReference inDirReference, const tDataList *inDataListPtr, UInt32 inNodeIndex, tDataNodePtr *outDataNode) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tAttributeValueEntryPtr dsAllocAttributeValueEntry(tDirReference inDirRef, UInt32 inAttrValueID, void *inAttrValueData, UInt32 inAttrValueDataLen) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDeallocAttributeValueEntry(tDirReference inDirRef, tAttributeValueEntryPtr inAttrValueEntry) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDeallocAttributeEntry(tDirReference inDirRef, tAttributeEntryPtr inAttrEntry) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDeallocRecordEntry(tDirReference inDirRef, tRecordEntryPtr inRecEntry) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetRecordNameFromEntry(tRecordEntryPtr inRecEntryPtr, char **outRecName) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsGetRecordTypeFromEntry(tRecordEntryPtr inRecEntryPtr, char **outRecType) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsParseAuthAuthority(const char *inAuthAuthority, char **outVersion, char **outAuthTag, char **outAuthData) API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
char *dsCopyDirStatusName(SInt32 inDirStatus) API_DEPRECATED("No longer supported.", macos(10.4, 10.6));
tDirStatus dsFillAuthBuffer(tDataBufferPtr inOutAuthBuffer, UInt32 inCount, UInt32 inLen, const void *inData, ...) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
tDirStatus dsAppendAuthBuffer(tDataBufferPtr inOutAuthBuffer, UInt32 inCount, UInt32 inLen, const void *inData, ...) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
tDirStatus dsAppendAuthBufferWithAuthorityAttribute(tDirNodeReference inNodeRef, tDataBufferPtr inRecordListBuffPtr, tAttributeEntryPtr inAttributePtr, tAttributeValueListRef inValueRef, const char *inUserName, tDataBufferPtr inOutAuthBuffer) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
tDirStatus dsAppendAuthBufferWithAuthorityStrings(const char *inUserName, const char *inAuthAuthority[], tDataBufferPtr inOutAuthBuffer) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
tDirStatus dsServiceInformationAllocate(CFDictionaryRef inServiceInfo, UInt32 inBufferSize, tDataBufferPtr *outPackedServiceInfo) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
tDataListPtr dsBuildListFromNodes(tDirReference inDirReferences, tDataNodePtr in1stDataNodePtr, ...) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsAppendStringToList(tDataListPtr inDataList, const char *inCString) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListInsertNode(tDataListPtr inDataList, tDataNodePtr inAfterDataNode, tDataNodePtr inInsertDataNode) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListMergeList(tDataListPtr inDataList, tDataNodePtr inAfterDataNode, tDataListPtr inMergeDataList) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListRemoveThisNode(tDataListPtr inDataList, UInt32 inNodeIndex, UInt32 inDeleteCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListRemoveNodes(tDataListPtr inDataList, tDataNodePtr in1stDataNode, UInt32 inDeleteCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
tDirStatus dsDataListGetNode(tDataListPtr inDataListPtr, UInt32 inNodeIndex, tDataNodePtr *outDataNode) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#ifdef __cplusplus
}
#endif
