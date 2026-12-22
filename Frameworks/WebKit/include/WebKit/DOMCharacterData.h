#pragma once
#include <os/availability.h>
#import <WebKit/DOMNode.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCharacterData : DOMNode
@property (copy) NSString *data;
@property (readonly) unsigned int length;
- (NSString *)substringData:(unsigned int)offset length:(unsigned int)length API_AVAILABLE(macos(10.5));
- (void)appendData:(NSString *)data;
- (void)insertData:(unsigned int)offset data:(NSString *)data API_AVAILABLE(macos(10.5));
- (void)deleteData:(unsigned int)offset length:(unsigned int)length API_AVAILABLE(macos(10.5));
- (void)replaceData:(unsigned int)offset length:(unsigned int)length data:(NSString *)data API_AVAILABLE(macos(10.5));
@end

@interface DOMCharacterData(DOMCharacterDataDeprecated)
- (NSString *)substringData:(unsigned int)offset :(unsigned int)length API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (void)insertData:(unsigned int)offset :(NSString *)data API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (void)deleteData:(unsigned int)offset :(unsigned int)length API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (void)replaceData:(unsigned int)offset :(unsigned int)length :(NSString *)data API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
