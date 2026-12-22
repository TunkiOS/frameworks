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

/// A request to append to note.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INAppendToNoteIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithTargetNote:(nullable INNote *)targetNote content:(nullable INNoteContent *)content __attribute__((objc_designated_initializer));
/// The target note.
@property (readonly, copy, atomic, nullable) INNote *targetNote;
/// The content.
@property (readonly, copy, atomic, nullable) INNoteContent *content;
@end

@class INAppendToNoteIntentResponse;

/// Something that can append to note.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INAppendToNoteIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleAppendToNote:(nonnull INAppendToNoteIntent *)intent completion:(nonnull void (^)(INAppendToNoteIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmAppendToNote:(nonnull INAppendToNoteIntent *)intent completion:(nonnull void (^)(INAppendToNoteIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the target note, and calls the block with what the app makes of it.
- (void)resolveTargetNoteForAppendToNote:(nonnull INAppendToNoteIntent *)intent withCompletion:(nonnull void (^)(INNoteResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTargetNote(for:with:)")));
/// Looks at the content, and calls the block with what the app makes of it.
- (void)resolveContentForAppendToNote:(nonnull INAppendToNoteIntent *)intent withCompletion:(nonnull void (^)(INNoteContentResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveContent(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
