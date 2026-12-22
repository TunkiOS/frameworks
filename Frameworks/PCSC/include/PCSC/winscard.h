#pragma once
#include <os/availability.h>
#include <PCSC/pcsclite.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern int32_t SCardEstablishContext(uint32_t dwScope, const void *pvReserved1, const void *pvReserved2, LPSCARDCONTEXT phContext);
__attribute__((visibility("default"))) extern int32_t SCardReleaseContext(SCARDCONTEXT hContext);
__attribute__((visibility("default"))) extern int32_t SCardIsValidContext(SCARDCONTEXT hContext);
__attribute__((visibility("default"))) extern int32_t SCardSetTimeout(SCARDCONTEXT hContext, uint32_t dwTimeout);
__attribute__((visibility("default"))) extern int32_t SCardConnect(SCARDCONTEXT hContext, const char *szReader, uint32_t dwShareMode, uint32_t dwPreferredProtocols, LPSCARDHANDLE phCard, uint32_t *pdwActiveProtocol);
__attribute__((visibility("default"))) extern int32_t SCardReconnect(SCARDHANDLE hCard, uint32_t dwShareMode, uint32_t dwPreferredProtocols, uint32_t dwInitialization, uint32_t *pdwActiveProtocol);
__attribute__((visibility("default"))) extern int32_t SCardDisconnect(SCARDHANDLE hCard, uint32_t dwDisposition);
__attribute__((visibility("default"))) extern int32_t SCardBeginTransaction(SCARDHANDLE hCard);
__attribute__((visibility("default"))) extern int32_t SCardEndTransaction(SCARDHANDLE hCard, uint32_t dwDisposition);
__attribute__((visibility("default"))) extern int32_t SCardCancelTransaction(SCARDHANDLE hCard);
__attribute__((visibility("default"))) extern int32_t SCardStatus(SCARDHANDLE hCard, char *mszReaderNames, uint32_t *pcchReaderLen, uint32_t *pdwState, uint32_t *pdwProtocol, unsigned char *pbAtr, uint32_t *pcbAtrLen);
__attribute__((visibility("default"))) extern int32_t SCardGetStatusChange(SCARDCONTEXT hContext, uint32_t dwTimeout, LPSCARD_READERSTATE_A rgReaderStates, uint32_t cReaders);
__attribute__((visibility("default"))) extern int32_t SCardControl(SCARDHANDLE hCard, const void *pbSendBuffer, uint32_t cbSendLength, void *pbRecvBuffer, uint32_t *pcbRecvLength);
__attribute__((visibility("default"))) extern int32_t SCardControl132(SCARDHANDLE hCard, uint32_t dwControlCode, const void *pbSendBuffer, uint32_t cbSendLength, void *pbRecvBuffer, uint32_t cbRecvLength, uint32_t *lpBytesReturned);
__attribute__((visibility("default"))) extern int32_t SCardTransmit(SCARDHANDLE hCard, LPCSCARD_IO_REQUEST pioSendPci, const unsigned char *pbSendBuffer, uint32_t cbSendLength, LPSCARD_IO_REQUEST pioRecvPci, unsigned char *pbRecvBuffer, uint32_t *pcbRecvLength);
__attribute__((visibility("default"))) extern int32_t SCardListReaderGroups(SCARDCONTEXT hContext, char *mszGroups, uint32_t *pcchGroups);
__attribute__((visibility("default"))) extern int32_t SCardListReaders(SCARDCONTEXT hContext, const char *mszGroups, char *mszReaders, uint32_t *pcchReaders);
__attribute__((visibility("default"))) extern int32_t SCardCancel(SCARDCONTEXT hContext);
__attribute__((visibility("default"))) extern int32_t SCardGetAttrib(SCARDHANDLE hCard, uint32_t dwAttrId, uint8_t *pbAttr, uint32_t *pcbAttrLen);
__attribute__((visibility("default"))) extern int32_t SCardSetAttrib(SCARDHANDLE hCard, uint32_t dwAttrId, const uint8_t *pbAttr, uint32_t cbAttrLen);
__attribute__((visibility("default"))) extern void SCardUnload(void);

#ifdef __cplusplus
}
#endif
