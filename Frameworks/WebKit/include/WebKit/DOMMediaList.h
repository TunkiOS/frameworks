#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMMediaList : DOMObject
@property (copy) NSString *mediaText;
@property (readonly) unsigned int length;
- (NSString *)item:(unsigned int)index;
- (void)deleteMedium:(NSString *)oldMedium;
- (void)appendMedium:(NSString *)newMedium;
@end

#ifdef __cplusplus
}
#endif
