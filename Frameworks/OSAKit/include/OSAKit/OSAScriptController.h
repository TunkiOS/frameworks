#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

@class OSAScriptView;
@class OSAScript;
@class OSALanguage;
@class OSAScriptControllerPrivate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_UNAVAILABLE(ios) OSAScriptState : NSInteger;
typedef enum OSAScriptState OSAScriptState API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) OSAScriptState : NSInteger {
    OSAScriptStopped API_UNAVAILABLE(ios),
    OSAScriptRunning API_UNAVAILABLE(ios),
    OSAScriptRecording API_UNAVAILABLE(ios)
};

API_UNAVAILABLE(ios)
@interface OSAScriptController : NSController {
@protected
    OSAScriptView *scriptView;
    NSTextView *resultView;
@private
    OSAScriptControllerPrivate *_private;
}
@property (strong, nullable) OSAScriptView *scriptView;
@property (strong, nullable) NSTextView *resultView;
@property (copy, nullable) OSAScript *script;
@property (strong, nullable) OSALanguage *language;
@property (readonly) OSAScriptState scriptState;
@property (readonly, getter=isCompiling) BOOL compiling;
- (void)compileScript:(nullable id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)recordScript:(nullable id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)runScript:(nullable id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)stopScript:(nullable id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
