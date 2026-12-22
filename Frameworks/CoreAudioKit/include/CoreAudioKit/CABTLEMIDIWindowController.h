#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

@class CABTLEMIDIImpl;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, watchos)
@interface CABTLEMIDIWindowController : NSWindowController {
@private
    CABTLEMIDIImpl *_impl;
}
@end

#ifdef __cplusplus
}
#endif
