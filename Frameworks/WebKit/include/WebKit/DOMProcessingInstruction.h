#pragma once
#include <os/availability.h>
#import <WebKit/DOMCharacterData.h>

@class DOMStyleSheet;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMProcessingInstruction : DOMCharacterData
@property (readonly, copy) NSString *target;
@property (readonly, strong) DOMStyleSheet *sheet API_AVAILABLE(macos(10.4));
@end

#ifdef __cplusplus
}
#endif
