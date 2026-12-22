// Placeholder bodies for what PCSC declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <PCSC/PCSC.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "PCSC: %s is not implemented\n", name);
    abort();
}

MSC_RV MSCBeginTransaction(MSCLPTokenConnection pConnection) { Stop(__func__); }
MSC_RV MSCCancelEventWait(void) { Stop(__func__); }
MSC_RV MSCChangePIN(MSCLPTokenConnection pConnection, MSCUChar8 pinNum, MSCPUChar8 pOldPinCode, MSCUChar8 oldPinCodeSize, MSCPUChar8 pNewPinCode, MSCUChar8 newPinCodeSize) { Stop(__func__); }
MSCUChar8 MSCClearReset(MSCLPTokenConnection pConnection) { Stop(__func__); }
MSC_RV MSCComputeCrypt(MSCLPTokenConnection pConnection, MSCLPCryptInit cryptInit, MSCPUChar8 pInputData, MSCULong32 inputDataSize, MSCPUChar8 pOutputData, MSCPULong32 outputDataSize) { Stop(__func__); }
MSC_RV MSCCreateObject(MSCLPTokenConnection pConnection, MSCString objectID, MSCULong32 objectSize, MSCLPObjectACL pObjectACL) { Stop(__func__); }
MSC_RV MSCCreatePIN(MSCLPTokenConnection pConnection, MSCUChar8 pinNum, MSCUChar8 pinAttempts, MSCPUChar8 pPinCode, MSCULong32 pinCodeSize, MSCPUChar8 pUnblockCode, MSCUChar8 unblockCodeSize) { Stop(__func__); }
MSC_RV MSCDeleteObject(MSCLPTokenConnection pConnection, MSCString objectID, MSCUChar8 zeroFlag) { Stop(__func__); }
MSC_RV MSCEndTransaction(MSCLPTokenConnection pConnection, MSCULong32 endAction) { Stop(__func__); }
MSC_RV MSCEstablishConnection(MSCLPTokenInfo tokenStruct, MSCULong32 sharingMode, MSCPUChar8 applicationName, MSCULong32 nameSize, MSCLPTokenConnection pConnection) { Stop(__func__); }
MSC_RV MSCExportKey(MSCLPTokenConnection pConnection, MSCUChar8 keyNum, MSCPUChar8 pKeyBlob, MSCPULong32 keyBlobSize, MSCPVoid32 pAddParams, MSCUChar8 addParamsSize) { Stop(__func__); }
MSC_RV MSCExtAuthenticate(MSCLPTokenConnection pConnection, MSCUChar8 keyNum, MSCUChar8 cipherMode, MSCUChar8 cipherDirection, MSCPUChar8 pData, MSCULong32 dataSize) { Stop(__func__); }
MSC_RV MSCExtendedFeature(MSCLPTokenConnection pConnection, MSCULong32 extFeature, MSCPUChar8 outData, MSCULong32 outLength, MSCPUChar8 inData, MSCPULong32 inLength) { Stop(__func__); }
MSC_RV MSCGenerateKeys(MSCLPTokenConnection pConnection, MSCUChar8 prvKeyNum, MSCUChar8 pubKeyNum, MSCLPGenKeyParams pParams) { Stop(__func__); }
MSC_RV MSCGetCapabilities(MSCLPTokenConnection pConnection, MSCULong32 Tag, MSCPUChar8 Value, MSCPULong32 Length) { Stop(__func__); }
MSC_RV MSCGetChallenge(MSCLPTokenConnection pConnection, MSCPUChar8 pSeed, MSCUShort16 seedSize, MSCPUChar8 pRandomData, MSCUShort16 randomDataSize) { Stop(__func__); }
MSC_RV MSCGetKeyAttributes(MSCLPTokenConnection pConnection, MSCUChar8 keyNumber, MSCLPKeyInfo pKeyInfo) { Stop(__func__); }
MSC_RV MSCGetObjectAttributes(MSCLPTokenConnection pConnection, MSCString objectID, MSCLPObjectInfo pObjectInfo) { Stop(__func__); }
MSC_RV MSCGetStatus(MSCLPTokenConnection pConnection, MSCLPStatusInfo pStatusInfo) { Stop(__func__); }
MSC_RV MSCImportKey(MSCLPTokenConnection pConnection, MSCUChar8 keyNum, MSCLPKeyACL pKeyACL, MSCPUChar8 pKeyBlob, MSCULong32 keyBlobSize, MSCLPKeyPolicy keyPolicy, MSCPVoid32 pAddParams, MSCUChar8 addParamsSize) { Stop(__func__); }
MSCUChar8 MSCIsTokenChanged(MSCLPTokenConnection pConnection) { Stop(__func__); }
MSCUChar8 MSCIsTokenKnown(MSCLPTokenConnection pConnection) { Stop(__func__); }
MSCUChar8 MSCIsTokenMoved(MSCLPTokenConnection pConnection) { Stop(__func__); }
MSCUChar8 MSCIsTokenReset(MSCLPTokenConnection pConnection) { Stop(__func__); }
MSC_RV MSCListKeys(MSCLPTokenConnection pConnection, MSCUChar8 seqOption, MSCLPKeyInfo pKeyInfo) { Stop(__func__); }
MSC_RV MSCListObjects(MSCLPTokenConnection pConnection, MSCUChar8 seqOption, MSCLPObjectInfo pObjectInfo) { Stop(__func__); }
MSC_RV MSCListPINs(MSCLPTokenConnection pConnection, MSCPUShort16 pPinBitMask) { Stop(__func__); }
MSC_RV MSCListTokens(MSCULong32 listScope, MSCLPTokenInfo tokenArray, MSCPULong32 arrayLength) { Stop(__func__); }
MSC_RV MSCLogoutAll(MSCLPTokenConnection pConnection) { Stop(__func__); }
MSC_RV MSCReadAllocateObject(MSCLPTokenConnection pConnection, MSCString objectID, MSCPUChar8 *pOutputData, MSCPULong32 dataSize, LPRWEventCallback rwCallback, MSCPVoid32 addParams) { Stop(__func__); }
MSC_RV MSCReadObject(MSCLPTokenConnection pConnection, MSCString objectID, MSCULong32 offset, MSCPUChar8 pOutputData, MSCULong32 dataSize, LPRWEventCallback rwCallback, MSCPVoid32 addParams) { Stop(__func__); }
MSC_RV MSCReleaseConnection(MSCLPTokenConnection pConnection, MSCULong32 endAction) { Stop(__func__); }
MSC_RV MSCUnblockPIN(MSCLPTokenConnection pConnection, MSCUChar8 pinNum, MSCPUChar8 pUnblockCode, MSCULong32 unblockCodeSize) { Stop(__func__); }
MSC_RV MSCVerifyPIN(MSCLPTokenConnection pConnection, MSCUChar8 pinNum, MSCPUChar8 pPinCode, MSCULong32 pinCodeSize) { Stop(__func__); }
MSC_RV MSCWaitForTokenEvent(MSCLPTokenInfo tokenArray, MSCULong32 arraySize, MSCULong32 timeoutValue) { Stop(__func__); }
MSC_RV MSCWriteFramework(MSCLPTokenConnection pConnection, MSCLPInitTokenParams pInitParams) { Stop(__func__); }
MSC_RV MSCWriteObject(MSCLPTokenConnection pConnection, MSCString objectID, MSCULong32 offset, MSCPUChar8 pInputData, MSCULong32 dataSize, LPRWEventCallback rwCallback, MSCPVoid32 addParams) { Stop(__func__); }
int32_t SCardBeginTransaction(SCARDHANDLE hCard) { Stop(__func__); }
int32_t SCardCancel(SCARDCONTEXT hContext) { Stop(__func__); }
int32_t SCardCancelTransaction(SCARDHANDLE hCard) { Stop(__func__); }
int32_t SCardConnect(SCARDCONTEXT hContext, const char *szReader, uint32_t dwShareMode, uint32_t dwPreferredProtocols, LPSCARDHANDLE phCard, uint32_t *pdwActiveProtocol) { Stop(__func__); }
int32_t SCardControl(SCARDHANDLE hCard, const void *pbSendBuffer, uint32_t cbSendLength, void *pbRecvBuffer, uint32_t *pcbRecvLength) { Stop(__func__); }
int32_t SCardControl132(SCARDHANDLE hCard, uint32_t dwControlCode, const void *pbSendBuffer, uint32_t cbSendLength, void *pbRecvBuffer, uint32_t cbRecvLength, uint32_t *lpBytesReturned) { Stop(__func__); }
int32_t SCardDisconnect(SCARDHANDLE hCard, uint32_t dwDisposition) { Stop(__func__); }
int32_t SCardEndTransaction(SCARDHANDLE hCard, uint32_t dwDisposition) { Stop(__func__); }
int32_t SCardEstablishContext(uint32_t dwScope, const void *pvReserved1, const void *pvReserved2, LPSCARDCONTEXT phContext) { Stop(__func__); }
int32_t SCardGetAttrib(SCARDHANDLE hCard, uint32_t dwAttrId, uint8_t *pbAttr, uint32_t *pcbAttrLen) { Stop(__func__); }
int32_t SCardGetStatusChange(SCARDCONTEXT hContext, uint32_t dwTimeout, LPSCARD_READERSTATE_A rgReaderStates, uint32_t cReaders) { Stop(__func__); }
int32_t SCardIsValidContext(SCARDCONTEXT hContext) { Stop(__func__); }
int32_t SCardListReaderGroups(SCARDCONTEXT hContext, char *mszGroups, uint32_t *pcchGroups) { Stop(__func__); }
int32_t SCardListReaders(SCARDCONTEXT hContext, const char *mszGroups, char *mszReaders, uint32_t *pcchReaders) { Stop(__func__); }
int32_t SCardReconnect(SCARDHANDLE hCard, uint32_t dwShareMode, uint32_t dwPreferredProtocols, uint32_t dwInitialization, uint32_t *pdwActiveProtocol) { Stop(__func__); }
int32_t SCardReleaseContext(SCARDCONTEXT hContext) { Stop(__func__); }
int32_t SCardSetAttrib(SCARDHANDLE hCard, uint32_t dwAttrId, const uint8_t *pbAttr, uint32_t cbAttrLen) { Stop(__func__); }
int32_t SCardSetTimeout(SCARDCONTEXT hContext, uint32_t dwTimeout) { Stop(__func__); }
int32_t SCardStatus(SCARDHANDLE hCard, char *mszReaderNames, uint32_t *pcchReaderLen, uint32_t *pdwState, uint32_t *pdwProtocol, unsigned char *pbAtr, uint32_t *pcbAtrLen) { Stop(__func__); }
int32_t SCardTransmit(SCARDHANDLE hCard, LPCSCARD_IO_REQUEST pioSendPci, const unsigned char *pbSendBuffer, uint32_t cbSendLength, LPSCARD_IO_REQUEST pioRecvPci, unsigned char *pbRecvBuffer, uint32_t *pcbRecvLength) { Stop(__func__); }
void SCardUnload(void) { Stop(__func__); }
char *msc_error(unsigned long errorCode) { Stop(__func__); }
char *pcsc_stringify_error(int32_t err) { Stop(__func__); }
