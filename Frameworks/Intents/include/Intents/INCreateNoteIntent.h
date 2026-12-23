#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INNoteContent;
@class INNoteContentResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to create note.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INCreateNoteIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithTitle:(nullable INSpeakableString *)title content:(nullable INNoteContent *)content groupName:(nullable INSpeakableString *)groupName __attribute__((objc_designated_initializer));
/// Its title.
@property (readonly, copy, atomic, nullable) INSpeakableString *title;
/// The content.
@property (readonly, copy, atomic, nullable) INNoteContent *content;
/// The group name.
@property (readonly, copy, atomic, nullable) INSpeakableString *groupName;
@end

@class INCreateNoteIntentResponse;

/// Something that can create note.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@protocol INCreateNoteIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleCreateNote:(nonnull INCreateNoteIntent *)intent completion:(nonnull void (^)(INCreateNoteIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmCreateNote:(nonnull INCreateNoteIntent *)intent completion:(nonnull void (^)(INCreateNoteIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the title, and calls the block with what the app makes of it.
- (void)resolveTitleForCreateNote:(nonnull INCreateNoteIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTitle(for:with:)")));
/// Looks at the content, and calls the block with what the app makes of it.
- (void)resolveContentForCreateNote:(nonnull INCreateNoteIntent *)intent withCompletion:(nonnull void (^)(INNoteContentResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveContent(for:with:)")));
/// Looks at the group name, and calls the block with what the app makes of it.
- (void)resolveGroupNameForCreateNote:(nonnull INCreateNoteIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGroupName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
