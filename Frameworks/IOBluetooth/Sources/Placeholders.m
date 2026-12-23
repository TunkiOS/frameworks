// Placeholder bodies for what IOBluetooth declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <IOBluetooth/IOBluetooth.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreAudio\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "IOBluetooth: %s is not implemented\n", name);
    abort();
}

OBEXError IOBluetoothOBEXSessionCreateWithIOBluetoothDeviceRefAndChannelNumber(IOBluetoothDeviceRef inDeviceRef, BluetoothRFCOMMChannelID inChannelID, OBEXSessionRef *outSessionRef) { Stop(__func__); }
OBEXError IOBluetoothOBEXSessionCreateWithIOBluetoothSDPServiceRecordRef(IOBluetoothSDPServiceRecordRef inSDPServiceRef, OBEXSessionRef *outSessionRef) { Stop(__func__); }
OBEXError IOBluetoothOBEXSessionCreateWithIncomingIOBluetoothRFCOMMChannel(IOBluetoothRFCOMMChannelRef inRFCOMMChannelRef, OBEXSessionEventCallback inCallback, void *inUserRefCon, OBEXSessionRef *outSessionRef) { Stop(__func__); }
OBEXError IOBluetoothOBEXSessionOpenTransportConnection(OBEXSessionRef inSessionRef, IOBluetoothOBEXSessionOpenConnectionCallback inCallback, void *inUserRefCon) { Stop(__func__); }
long IOBluetoothPackData(void *ioBuffer, const char *inFormat, ...) { Stop(__func__); }
long IOBluetoothPackDataList(void *ioBuffer, const char *inFormat, va_list inArgs) { Stop(__func__); }
long IOBluetoothUnpackData(ByteCount inBufferSize, const void *inBuffer, const char *inFormat, ...) { Stop(__func__); }
long IOBluetoothUnpackDataList(ByteCount inBufferSize, const void *inBuffer, const char *inFormat, va_list inArgs) { Stop(__func__); }
OBEXError OBEXAddApplicationParameterHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddAuthorizationChallengeHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddAuthorizationResponseHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddBodyHeader(const void *inHeaderData, uint32_t inHeaderDataLength, Boolean isEndOfBody, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddByteSequenceHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddConnectionIDHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddCountHeader(uint32_t count, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddDescriptionHeader(CFStringRef description, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddHTTPHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddLengthHeader(uint32_t length, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddNameHeader(CFStringRef name, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddObjectClassHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddTargetHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddTime4ByteHeader(uint32_t time4Byte, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddTimeISOHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddTypeHeader(CFStringRef type, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddUserDefinedHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
OBEXError OBEXAddWhoHeader(const void *inHeaderData, uint32_t inHeaderDataLength, CFMutableDictionaryRef dictRef) { Stop(__func__); }
CFDataRef OBEXCreateVCard(const void *inFirstName, uint32_t inFirstNameLength, const void *inLastName, uint32_t inLastNameLength, const void *inFriendlyName, uint32_t inFriendlyNameLength, const void *inNameCharset, uint32_t inNameCharsetLength, const void *inHomePhone, uint32_t inHomePhoneLength, const void *inWorkPhone, uint32_t inWorkPhoneLength, const void *inCellPhone, uint32_t inCellPhoneLength, const void *inFaxPhone, uint32_t inFaxPhoneLength, const void *inEMailAddress, uint32_t inEMailAddressLength, const void *inEMailAddressCharset, uint32_t inEMailAddressCharsetLength, const void *inOrganization, uint32_t inOrganizationLength, const void *inOrganizationCharset, uint32_t inOrganizationCharsetLength, const void *inTitle, uint32_t inTitleLength, const void *inTitleCharset, uint32_t inTitleCharsetLength) { Stop(__func__); }
CFDataRef OBEXCreateVEvent(const char *inCharset, uint32_t inCharsetLength, const char *inEncoding, uint32_t inEncodingLength, const char *inEventStartDate, uint32_t inEventStartDateLength, const char *inEventEndDate, uint32_t inEventEndDateLength, const char *inAlarmDate, uint32_t inAlarmDateLength, const char *inCategory, uint32_t inCategoryLength, const char *inSummary, uint32_t inSummaryLength, const char *inLocation, uint32_t inLocationLength, const char *inXIRMCLUID, uint32_t inXIRMCLUIDLength) { Stop(__func__); }
CFDictionaryRef OBEXGetHeaders(const void *inData, size_t inDataSize) { Stop(__func__); }
CFMutableDataRef OBEXHeadersToBytes(CFDictionaryRef dictionaryOfHeaders) { Stop(__func__); }
OBEXError OBEXSessionAbort(OBEXSessionRef inSessionRef, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionAbortResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionConnect(OBEXSessionRef inSessionRef, OBEXFlags inFlags, OBEXMaxPacketLength inMaxPacketLength, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionConnectResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, OBEXFlags inFlags, OBEXMaxPacketLength inMaxPacketLength, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionDelete(OBEXSessionRef inSessionRef) { Stop(__func__); }
OBEXError OBEXSessionDisconnect(OBEXSessionRef inSessionRef, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionDisconnectResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionGet(OBEXSessionRef inSessionRef, Boolean inIsFinalChunk, void *inHeadersData, size_t inHeadersDataLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionGetAvailableCommandPayloadLength(OBEXSessionRef inSessionRef, OBEXOpCode inOpCode, OBEXMaxPacketLength *outLength) { Stop(__func__); }
OBEXError OBEXSessionGetAvailableCommandResponsePayloadLength(OBEXSessionRef inSessionRef, OBEXOpCode inOpCode, OBEXMaxPacketLength *outLength) { Stop(__func__); }
OBEXError OBEXSessionGetMaxPacketLength(OBEXSessionRef inSessionRef, OBEXMaxPacketLength *outLength) { Stop(__func__); }
OBEXError OBEXSessionGetResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionHasOpenOBEXConnection(OBEXSessionRef inSessionRef, Boolean *outIsConnected) { Stop(__func__); }
OBEXError OBEXSessionPut(OBEXSessionRef inSessionRef, Boolean inIsFinalChunk, void *inHeadersData, size_t inHeadersDataLength, void *inBodyData, size_t inBodyDataLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionPutResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionSetPath(OBEXSessionRef inSessionRef, OBEXFlags inFlags, OBEXConstants inConstants, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionSetPathResponse(OBEXSessionRef inSessionRef, OBEXOpCode inResponseOpCode, void *inOptionalHeaders, size_t inOptionalHeadersLength, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }
OBEXError OBEXSessionSetServerCallback(OBEXSessionRef inSessionRef, OBEXSessionEventCallback inCallback, void *inUserRefCon) { Stop(__func__); }


@implementation IOBluetoothHandsFree
- (uint32_t)supportedFeatures { Stop(__func__); }
- (void)setSupportedFeatures:(uint32_t)value { Stop(__func__); }
- (float)inputVolume { Stop(__func__); }
- (void)setInputVolume:(float)value { Stop(__func__); }
- (BOOL)isInputMuted { Stop(__func__); }
- (void)setInputMuted:(BOOL)value { Stop(__func__); }
- (float)outputVolume { Stop(__func__); }
- (void)setOutputVolume:(float)value { Stop(__func__); }
- (BOOL)isOutputMuted { Stop(__func__); }
- (void)setOutputMuted:(BOOL)value { Stop(__func__); }
- (IOBluetoothDevice *)device { Stop(__func__); }
- (uint32_t)deviceSupportedFeatures { Stop(__func__); }
- (uint32_t)deviceSupportedSMSServices { Stop(__func__); }
- (uint32_t)deviceCallHoldModes { Stop(__func__); }
- (IOBluetoothSMSMode)SMSMode { Stop(__func__); }
- (BOOL)isSMSEnabled { Stop(__func__); }
- (id<IOBluetoothHandsFreeDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<IOBluetoothHandsFreeDelegate>)value { Stop(__func__); }
- (int)indicator:(NSString *)indicatorName { Stop(__func__); }
- (void)setIndicator:(NSString *)indicatorName value:(int)indicatorValue { Stop(__func__); }
- (instancetype)initWithDevice:(IOBluetoothDevice *)device delegate:(id<IOBluetoothHandsFreeDelegate>)inDelegate { Stop(__func__); }
- (void)connect { Stop(__func__); }
- (void)disconnect { Stop(__func__); }
- (BOOL)isConnected { Stop(__func__); }
- (void)connectSCO { Stop(__func__); }
- (void)disconnectSCO { Stop(__func__); }
- (BOOL)isSCOConnected { Stop(__func__); }
@end

@implementation IOBluetoothHandsFreeAudioGateway
- (instancetype)initWithDevice:(IOBluetoothDevice *)device delegate:(id)inDelegate { Stop(__func__); }
- (void)createIndicator:(NSString *)indicatorName min:(int)minValue max:(int)maxValue currentValue:(int)currentValue { Stop(__func__); }
- (void)processATCommand:(NSString *)atCommand { Stop(__func__); }
- (void)sendOKResponse { Stop(__func__); }
- (void)sendResponse:(NSString *)response { Stop(__func__); }
- (void)sendResponse:(NSString *)response withOK:(BOOL)withOK { Stop(__func__); }
@end

@implementation IOBluetoothHandsFreeDevice
- (instancetype)initWithDevice:(IOBluetoothDevice *)device delegate:(id)delegate { Stop(__func__); }
- (void)dialNumber:(NSString *)aNumber { Stop(__func__); }
- (void)memoryDial:(int)memoryLocation { Stop(__func__); }
- (void)redial { Stop(__func__); }
- (void)endCall { Stop(__func__); }
- (void)acceptCall { Stop(__func__); }
- (void)acceptCallOnPhone { Stop(__func__); }
- (void)sendDTMF:(NSString *)character { Stop(__func__); }
- (void)subscriberNumber { Stop(__func__); }
- (void)currentCallList { Stop(__func__); }
- (void)releaseHeldCalls { Stop(__func__); }
- (void)releaseActiveCalls { Stop(__func__); }
- (void)releaseCall:(int)index { Stop(__func__); }
- (void)holdCall { Stop(__func__); }
- (void)placeAllOthersOnHold:(int)index { Stop(__func__); }
- (void)addHeldCall { Stop(__func__); }
- (void)callTransfer { Stop(__func__); }
- (void)transferAudioToComputer { Stop(__func__); }
- (void)transferAudioToPhone { Stop(__func__); }
- (void)sendSMS:(NSString *)aNumber message:(NSString *)aMessage { Stop(__func__); }
- (void)sendATCommand:(NSString *)atCommand { Stop(__func__); }
- (void)sendATCommand:(NSString *)atCommand timeout:(float)timeout selector:(SEL)selector target:(id)target { Stop(__func__); }
@end

@implementation IOBluetoothOBEXSession
+ (instancetype)withSDPServiceRecord:(IOBluetoothSDPServiceRecord *)inSDPServiceRecord { Stop(__func__); }
+ (instancetype)withDevice:(IOBluetoothDevice *)inDevice channelID:(BluetoothRFCOMMChannelID)inRFCOMMChannelID { Stop(__func__); }
+ (instancetype)withIncomingRFCOMMChannel:(IOBluetoothRFCOMMChannel *)inChannel eventSelector:(SEL)inEventSelector selectorTarget:(id)inEventSelectorTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (instancetype)initWithSDPServiceRecord:(IOBluetoothSDPServiceRecord *)inSDPServiceRecord { Stop(__func__); }
- (instancetype)initWithDevice:(IOBluetoothDevice *)inDevice channelID:(BluetoothRFCOMMChannelID)inChannelID { Stop(__func__); }
- (instancetype)initWithIncomingRFCOMMChannel:(IOBluetoothRFCOMMChannel *)inChannel eventSelector:(SEL)inEventSelector selectorTarget:(id)inEventSelectorTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (IOBluetoothRFCOMMChannel *)getRFCOMMChannel { Stop(__func__); }
- (IOBluetoothDevice *)getDevice { Stop(__func__); }
- (IOReturn)sendBufferTroughChannel { Stop(__func__); }
- (void)restartTransmission { Stop(__func__); }
- (BOOL)isSessionTargetAMac { Stop(__func__); }
- (OBEXError)openTransportConnection:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (Boolean)hasOpenTransportConnection { Stop(__func__); }
- (OBEXError)closeTransportConnection { Stop(__func__); }
- (OBEXError)sendDataToTransport:(void *)inDataToSend dataLength:(size_t)inDataLength { Stop(__func__); }
- (void)setOpenTransportConnectionAsyncSelector:(SEL)inSelector target:(id)inSelectorTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (void)setOBEXSessionOpenConnectionCallback:(IOBluetoothOBEXSessionOpenConnectionCallback)inCallback refCon:(void *)inUserRefCon { Stop(__func__); }
@end

@implementation OBEXFileTransferServices
- (id)delegate { Stop(__func__); }
- (void)setDelegate:(id)value { Stop(__func__); }
+ (instancetype)withOBEXSession:(IOBluetoothOBEXSession *)inOBEXSession { Stop(__func__); }
- (instancetype)initWithOBEXSession:(IOBluetoothOBEXSession *)inOBEXSession { Stop(__func__); }
- (NSString *)currentPath { Stop(__func__); }
- (BOOL)isBusy { Stop(__func__); }
- (BOOL)isConnected { Stop(__func__); }
- (OBEXError)connectToFTPService { Stop(__func__); }
- (OBEXError)connectToObjectPushService { Stop(__func__); }
- (OBEXError)disconnect { Stop(__func__); }
- (OBEXError)changeCurrentFolderToRoot { Stop(__func__); }
- (OBEXError)changeCurrentFolderBackward { Stop(__func__); }
- (OBEXError)changeCurrentFolderForwardToPath:(NSString *)inDirName { Stop(__func__); }
- (OBEXError)createFolder:(NSString *)inDirName { Stop(__func__); }
- (OBEXError)removeItem:(NSString *)inItemName { Stop(__func__); }
- (OBEXError)retrieveFolderListing { Stop(__func__); }
- (OBEXError)sendFile:(NSString *)inLocalPathAndName { Stop(__func__); }
- (OBEXError)copyRemoteFile:(NSString *)inRemoteFileName toLocalPath:(NSString *)inLocalPathAndName { Stop(__func__); }
- (OBEXError)sendData:(NSData *)inData type:(NSString *)inType name:(NSString *)inName { Stop(__func__); }
- (OBEXError)getDefaultVCard:(NSString *)inLocalPathAndName { Stop(__func__); }
- (OBEXError)abort { Stop(__func__); }
@end

@implementation OBEXSession
- (OBEXError)OBEXConnect:(OBEXFlags)inFlags maxPacketLength:(OBEXMaxPacketLength)inMaxPacketLength optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXDisconnect:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXPut:(Boolean)isFinalChunk headersData:(void *)inHeadersData headersDataLength:(size_t)inHeadersDataLength bodyData:(void *)inBodyData bodyDataLength:(size_t)inBodyDataLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXGet:(Boolean)isFinalChunk headers:(void *)inHeaders headersLength:(size_t)inHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXAbort:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXSetPath:(OBEXFlags)inFlags constants:(OBEXConstants)inConstants optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXConnectResponse:(OBEXOpCode)inResponseOpCode flags:(OBEXFlags)inFlags maxPacketLength:(OBEXMaxPacketLength)inMaxPacketLength optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXDisconnectResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXPutResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXGetResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXAbortResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXError)OBEXSetPathResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (OBEXMaxPacketLength)getAvailableCommandPayloadLength:(OBEXOpCode)inOpCode { Stop(__func__); }
- (OBEXMaxPacketLength)getAvailableCommandResponsePayloadLength:(OBEXOpCode)inOpCode { Stop(__func__); }
- (OBEXMaxPacketLength)getMaxPacketLength { Stop(__func__); }
- (BOOL)hasOpenOBEXConnection { Stop(__func__); }
- (void)setEventCallback:(OBEXSessionEventCallback)inEventCallback { Stop(__func__); }
- (void)setEventRefCon:(void *)inRefCon { Stop(__func__); }
- (void)setEventSelector:(SEL)inEventSelector target:(id)inEventSelectorTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (void)serverHandleIncomingData:(OBEXTransportEvent *)event { Stop(__func__); }
- (void)clientHandleIncomingData:(OBEXTransportEvent *)event { Stop(__func__); }
- (OBEXError)sendDataToTransport:(void *)inDataToSend dataLength:(size_t)inDataLength { Stop(__func__); }
- (OBEXError)openTransportConnection:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon { Stop(__func__); }
- (Boolean)hasOpenTransportConnection { Stop(__func__); }
- (OBEXError)closeTransportConnection { Stop(__func__); }
@end

@implementation NSMutableDictionary (IOBluetoothPlaceholders)
+ (instancetype)dictionaryWithOBEXHeadersData:(const void *)inHeadersData headersDataSize:(size_t)inDataSize { Stop(__func__); }
+ (instancetype)dictionaryWithOBEXHeadersData:(NSData *)inHeadersData { Stop(__func__); }
- (NSMutableData *)getHeaderBytes { Stop(__func__); }
- (OBEXError)addTargetHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addHTTPHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addBodyHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength endOfBody:(BOOL)isEndOfBody { Stop(__func__); }
- (OBEXError)addWhoHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addConnectionIDHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addApplicationParameterHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addByteSequenceHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addObjectClassHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addAuthorizationChallengeHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addAuthorizationResponseHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addTimeISOHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addTypeHeader:(NSString *)type { Stop(__func__); }
- (OBEXError)addLengthHeader:(uint32_t)length { Stop(__func__); }
- (OBEXError)addTime4ByteHeader:(uint32_t)time4Byte { Stop(__func__); }
- (OBEXError)addCountHeader:(uint32_t)inCount { Stop(__func__); }
- (OBEXError)addDescriptionHeader:(NSString *)inDescriptionString { Stop(__func__); }
- (OBEXError)addNameHeader:(NSString *)inNameString { Stop(__func__); }
- (OBEXError)addUserDefinedHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
- (OBEXError)addImageHandleHeader:(NSString *)type { Stop(__func__); }
- (OBEXError)addImageDescriptorHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength { Stop(__func__); }
+ (instancetype)withOBEXHeadersData:(const void *)inHeadersData headersDataSize:(size_t)inDataSize { Stop(__func__); }
@end
