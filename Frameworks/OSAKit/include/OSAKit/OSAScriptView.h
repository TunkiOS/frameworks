#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

@class OSAScriptViewPrivate;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface OSAScriptView : NSTextView {
@private
    OSAScriptViewPrivate *_private;
}
@property (copy, nullable) NSString *source;
@property BOOL usesScriptAssistant;
@property BOOL usesTabs;
@property NSUInteger tabWidth;
@property BOOL wrapsLines;
@property BOOL indentsWrappedLines;
@property NSUInteger indentWidth;
@end

#ifdef __cplusplus
}
#endif
