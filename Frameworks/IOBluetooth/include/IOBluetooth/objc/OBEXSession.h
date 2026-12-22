#pragma once
#include <os/availability.h>
#import <IOKit/IOKitLib.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/OBEX.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaquePrivOBEXSessionData;
typedef struct OpaquePrivOBEXSessionData *PrivOBEXSessionDataRef;
@class OBEXSession;
typedef uint32_t OBEXTransportEventType;

enum OBEXTransportEventTypes {
    kOBEXTransportEventTypeDataReceived = 'DatA',
    kOBEXTransportEventTypeStatus = 'StaT'
};
struct OBEXTransportEvent;
typedef struct OBEXTransportEvent OBEXTransportEvent;

struct OBEXTransportEvent {
    OBEXTransportEventType type;
    OBEXError status;
    void *dataPtr;
    size_t dataLength;
};

API_UNAVAILABLE(ios, watchos, tvos)
@interface OBEXSession : NSObject {
@protected
    BOOL mHasOBEXConnection;
    BOOL mIsServer;
    OBEXMaxPacketLength mMaxPacketLength;
    uint8_t *mReceivePacketBuffer;
    size_t mResponsePacketDataLengthExpected;
    size_t mResponsePacketDataLengthSoFar;
    OBEXOpCode mIncompletePacketResponseCode;
    PrivOBEXSessionDataRef mPrivateOBEXSessionData;
    OBEXMaxPacketLength mTheirMaxPacketLength;
    OBEXMaxPacketLength mOurMaxPacketLength;
}
- (OBEXError)OBEXConnect:(OBEXFlags)inFlags maxPacketLength:(OBEXMaxPacketLength)inMaxPacketLength optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXDisconnect:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXPut:(Boolean)isFinalChunk headersData:(void *)inHeadersData headersDataLength:(size_t)inHeadersDataLength bodyData:(void *)inBodyData bodyDataLength:(size_t)inBodyDataLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXGet:(Boolean)isFinalChunk headers:(void *)inHeaders headersLength:(size_t)inHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXAbort:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXSetPath:(OBEXFlags)inFlags constants:(OBEXConstants)inConstants optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXConnectResponse:(OBEXOpCode)inResponseOpCode flags:(OBEXFlags)inFlags maxPacketLength:(OBEXMaxPacketLength)inMaxPacketLength optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXDisconnectResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXPutResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXGetResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXAbortResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXError)OBEXSetPathResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (OBEXMaxPacketLength)getAvailableCommandPayloadLength:(OBEXOpCode)inOpCode;
- (OBEXMaxPacketLength)getAvailableCommandResponsePayloadLength:(OBEXOpCode)inOpCode;
- (OBEXMaxPacketLength)getMaxPacketLength;
- (BOOL)hasOpenOBEXConnection;
- (void)setEventCallback:(OBEXSessionEventCallback)inEventCallback;
- (void)setEventRefCon:(void *)inRefCon;
- (void)setEventSelector:(SEL)inEventSelector target:(id)inEventSelectorTarget refCon:(void *)inUserRefCon;
- (void)serverHandleIncomingData:(OBEXTransportEvent *)event;
- (void)clientHandleIncomingData:(OBEXTransportEvent *)event;
- (OBEXError)sendDataToTransport:(void *)inDataToSend dataLength:(size_t)inDataLength;
- (OBEXError)openTransportConnection:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (Boolean)hasOpenTransportConnection;
- (OBEXError)closeTransportConnection;
@end

#ifdef __cplusplus
}
#endif
