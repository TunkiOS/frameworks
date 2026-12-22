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

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INCreateNoteIntent : INIntent
- (nonnull instancetype)initWithTitle:(nullable INSpeakableString *)title content:(nullable INNoteContent *)content groupName:(nullable INSpeakableString *)groupName __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INSpeakableString *title;
@property (readonly, copy, atomic, nullable) INNoteContent *content;
@property (readonly, copy, atomic, nullable) INSpeakableString *groupName;
@end

@class INCreateNoteIntentResponse;

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@protocol INCreateNoteIntentHandling <NSObject>
- (void)handleCreateNote:(nonnull INCreateNoteIntent *)intent completion:(nonnull void (^)(INCreateNoteIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmCreateNote:(nonnull INCreateNoteIntent *)intent completion:(nonnull void (^)(INCreateNoteIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveTitleForCreateNote:(nonnull INCreateNoteIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTitle(for:with:)")));
- (void)resolveContentForCreateNote:(nonnull INCreateNoteIntent *)intent withCompletion:(nonnull void (^)(INNoteContentResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveContent(for:with:)")));
- (void)resolveGroupNameForCreateNote:(nonnull INCreateNoteIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGroupName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
