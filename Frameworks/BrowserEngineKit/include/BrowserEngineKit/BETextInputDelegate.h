#pragma once
#include <os/availability.h>
#import <BrowserEngineKit/BETextInput.h>

@class BEKeyEntryContext;
@class BETextSuggestion;
@protocol BETextInput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos)
@protocol BETextInputDelegate
- (BOOL)shouldDeferEventHandlingToSystemForTextInput:(nonnull id<BETextInput>)textInput context:(nonnull BEKeyEntryContext *)keyEventContext;
- (void)textInput:(nonnull id<BETextInput>)textInput setCandidateSuggestions:(NSArray<BETextSuggestion *> * _Nullable)suggestions;
- (void)selectionWillChangeForTextInput:(nonnull id<BETextInput>)textInput;
- (void)selectionDidChangeForTextInput:(nonnull id<BETextInput>)textInput;
- (void)textInput:(nonnull id<BETextInput>)textInput deferReplaceTextActionToSystem:(nonnull id)sender;
- (void)invalidateTextEntryContextForTextInput:(nonnull id<BETextInput>)textInput;
@end

#ifdef __cplusplus
}
#endif
