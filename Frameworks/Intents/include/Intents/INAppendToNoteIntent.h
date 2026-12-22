#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INNote;
@class INNoteContent;
@class INNoteContentResolutionResult;
@class INNoteResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INAppendToNoteIntent : INIntent
- (nonnull instancetype)initWithTargetNote:(nullable INNote *)targetNote content:(nullable INNoteContent *)content __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INNote *targetNote;
@property (readonly, copy, atomic, nullable) INNoteContent *content;
@end

@class INAppendToNoteIntentResponse;

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INAppendToNoteIntentHandling <NSObject>
- (void)handleAppendToNote:(nonnull INAppendToNoteIntent *)intent completion:(nonnull void (^)(INAppendToNoteIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmAppendToNote:(nonnull INAppendToNoteIntent *)intent completion:(nonnull void (^)(INAppendToNoteIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveTargetNoteForAppendToNote:(nonnull INAppendToNoteIntent *)intent withCompletion:(nonnull void (^)(INNoteResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTargetNote(for:with:)")));
- (void)resolveContentForAppendToNote:(nonnull INAppendToNoteIntent *)intent withCompletion:(nonnull void (^)(INNoteContentResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveContent(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
