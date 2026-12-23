#pragma once
#include <os/availability.h>
#import <IOKit/IOKitLib.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/OBEX.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaquePrivOBEXSessionData;
/// What a session keeps for itself.
typedef struct OpaquePrivOBEXSessionData *PrivOBEXSessionDataRef;
@class OBEXSession;
/// What happened to a connection.
typedef uint32_t OBEXTransportEventType;

/// What can happen to a connection.
enum OBEXTransportEventTypes {
    /// Data has come.
    kOBEXTransportEventTypeDataReceived = 'DatA',
    /// The connection has changed.
    kOBEXTransportEventTypeStatus = 'StaT'
};
struct OBEXTransportEvent;
typedef struct OBEXTransportEvent OBEXTransportEvent;

/// Something that has happened to a connection.
struct OBEXTransportEvent {
    /// What kind it is.
    OBEXTransportEventType type;
    /// Whether it worked.
    OBEXError status;
    /// The bytes.
    void *dataPtr;
    /// How many bytes there are.
    size_t dataLength;
};

/// Exchanges objects with another device. The subclasses have the connection.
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
/// Connects to the server.
- (OBEXError)OBEXConnect:(OBEXFlags)inFlags maxPacketLength:(OBEXMaxPacketLength)inMaxPacketLength optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Leaves the server.
- (OBEXError)OBEXDisconnect:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Sends an object.
- (OBEXError)OBEXPut:(Boolean)isFinalChunk headersData:(void *)inHeadersData headersDataLength:(size_t)inHeadersDataLength bodyData:(void *)inBodyData bodyDataLength:(size_t)inBodyDataLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Asks for an object.
- (OBEXError)OBEXGet:(Boolean)isFinalChunk headers:(void *)inHeaders headersLength:(size_t)inHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Breaks off what is going on.
- (OBEXError)OBEXAbort:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Goes to another folder.
- (OBEXError)OBEXSetPath:(OBEXFlags)inFlags constants:(OBEXConstants)inConstants optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Answers a connect command.
- (OBEXError)OBEXConnectResponse:(OBEXOpCode)inResponseOpCode flags:(OBEXFlags)inFlags maxPacketLength:(OBEXMaxPacketLength)inMaxPacketLength optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Answers a disconnect command.
- (OBEXError)OBEXDisconnectResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Answers a put command.
- (OBEXError)OBEXPutResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Answers a get command.
- (OBEXError)OBEXGetResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Answers a abort command.
- (OBEXError)OBEXAbortResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Answers a set path command.
- (OBEXError)OBEXSetPathResponse:(OBEXOpCode)inResponseOpCode optionalHeaders:(void *)inOptionalHeaders optionalHeadersLength:(size_t)inOptionalHeadersLength eventSelector:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// How many bytes fit into a command.
- (OBEXMaxPacketLength)getAvailableCommandPayloadLength:(OBEXOpCode)inOpCode;
/// How many bytes fit into an answer.
- (OBEXMaxPacketLength)getAvailableCommandResponsePayloadLength:(OBEXOpCode)inOpCode;
/// How many bytes a packet can have.
- (OBEXMaxPacketLength)getMaxPacketLength;
/// Whether it is connected.
- (BOOL)hasOpenOBEXConnection;
/// Sets the function that is told of everything.
- (void)setEventCallback:(OBEXSessionEventCallback)inEventCallback;
/// Sets what that function is given.
- (void)setEventRefCon:(void *)inRefCon;
/// Sets the method that is told of everything.
- (void)setEventSelector:(SEL)inEventSelector target:(id)inEventSelectorTarget refCon:(void *)inUserRefCon;
/// Takes data that came from a client.
- (void)serverHandleIncomingData:(OBEXTransportEvent *)event;
/// Takes data that came from a server.
- (void)clientHandleIncomingData:(OBEXTransportEvent *)event;
/// Sends bytes as they are.
- (OBEXError)sendDataToTransport:(void *)inDataToSend dataLength:(size_t)inDataLength;
/// Opens its connection, and calls a method later.
- (OBEXError)openTransportConnection:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Whether its connection is open.
- (Boolean)hasOpenTransportConnection;
/// Closes its connection.
- (OBEXError)closeTransportConnection;
@end

#ifdef __cplusplus
}
#endif
