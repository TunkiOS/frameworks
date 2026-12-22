#pragma once
#include <os/availability.h>
#import <IOKit/IOKitLib.h>
#import <stdlib.h>
#import <IOBluetooth/OBEX.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Headers in a dictionary.
API_UNAVAILABLE(ios, tvos, watchos)
@interface NSMutableDictionary(NSDictionaryOBEXExtensions)
/// Reads headers.
+ (instancetype)dictionaryWithOBEXHeadersData:(const void *)inHeadersData headersDataSize:(size_t)inDataSize;
/// Reads headers.
+ (instancetype)dictionaryWithOBEXHeadersData:(NSData *)inHeadersData;
/// Writes the headers.
- (NSMutableData *)getHeaderBytes;
/// Adds the header target.
- (OBEXError)addTargetHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header HTTP.
- (OBEXError)addHTTPHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds a part of the object, which can be the last.
- (OBEXError)addBodyHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength endOfBody:(BOOL)isEndOfBody;
/// Adds the header who.
- (OBEXError)addWhoHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header connection ID.
- (OBEXError)addConnectionIDHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header application parameter.
- (OBEXError)addApplicationParameterHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header byte sequence.
- (OBEXError)addByteSequenceHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header object class.
- (OBEXError)addObjectClassHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header authorization challenge.
- (OBEXError)addAuthorizationChallengeHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header authorization response.
- (OBEXError)addAuthorizationResponseHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header time ISO.
- (OBEXError)addTimeISOHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header type.
- (OBEXError)addTypeHeader:(NSString *)type;
/// Adds the header length.
- (OBEXError)addLengthHeader:(uint32_t)length;
/// Adds the header time4 byte.
- (OBEXError)addTime4ByteHeader:(uint32_t)time4Byte;
/// Adds the header count.
- (OBEXError)addCountHeader:(uint32_t)inCount;
/// Adds the header description.
- (OBEXError)addDescriptionHeader:(NSString *)inDescriptionString;
/// Adds the header name.
- (OBEXError)addNameHeader:(NSString *)inNameString;
/// Adds the header user defined.
- (OBEXError)addUserDefinedHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Adds the header image handle.
- (OBEXError)addImageHandleHeader:(NSString *)type;
/// Adds the header image descriptor.
- (OBEXError)addImageDescriptorHeader:(const void *)inHeaderData length:(uint32_t)inHeaderDataLength;
/// Reads headers, the older way.
+ (instancetype)withOBEXHeadersData:(const void *)inHeadersData headersDataSize:(size_t)inDataSize API_DEPRECATED("No longer supported.", macos(10.2, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
