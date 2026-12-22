#pragma once
#include <os/availability.h>
#import <WebKit/DOMCharacterData.h>

@class DOMText;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMText : DOMCharacterData
@property (readonly, copy) NSString *wholeText API_AVAILABLE(macos(10.6));
- (DOMText *)splitText:(unsigned int)offset;
- (DOMText *)replaceWholeText:(NSString *)content API_AVAILABLE(macos(10.6));
@end

#ifdef __cplusplus
}
#endif
