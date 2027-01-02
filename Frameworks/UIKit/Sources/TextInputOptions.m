#import <objc/message.h>
#import <UIKit/UIKit.h>

// The optional members of UITextInput and UITextInputTraits for text fields and
// text views, as programs call them. They are not in TextInputOptions.swift, as
// it says there; those that do something hand on to the Swift bodies behind the
// private selectors declared here.

#pragma clang diagnostic ignored "-Wunguarded-availability-new"

NS_ASSUME_NONNULL_BEGIN

@interface UITextField (TextInputBodies)
@property (nonatomic) UITextInlinePredictionType _compatInlinePredictionType;
@property (nonatomic) UITextMathExpressionCompletionType _compatMathExpressionCompletionType;
@property (nonatomic) UITextGrammarCheckingType _compatGrammarCheckingType;
@property (nonatomic) BOOL _compatAllowsNumberPadPopover;
@property (nonatomic, copy, nullable) UITextInputPasswordRules *_compatPasswordRules;
@property (nonatomic, strong, nullable) NSObject *_compatConversationContext;
@property (nonatomic) BOOL _compatSupportsAdaptiveImageGlyph;
- (NSAttributedString *)_compatAttributedTextInRange:(UITextRange *)range;
- (nullable NSDictionary<NSAttributedStringKey, id> *)_compatTextStylingAtPosition:(UITextPosition *)position inDirection:(UITextStorageDirection)direction;
- (void)_compatInsertAttributedText:(NSAttributedString *)string;
- (void)_compatReplaceRange:(UITextRange *)range withAttributedText:(NSAttributedString *)attributedText;
- (void)_compatInsertAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)glyph replacementRange:(UITextRange *)range;
- (UITextPlaceholder *)_compatInsertTextPlaceholderWithSize:(CGSize)size;
- (void)_compatRemoveTextPlaceholder:(UITextPlaceholder *)textPlaceholder;
@property (nonatomic) UIWritingToolsBehavior _compatWritingToolsBehavior;
@property (nonatomic) UIWritingToolsResultOptions _compatAllowedWritingToolsResultOptions;
@end

@interface UITextView (TextInputBodies)
@property (nonatomic) UITextInlinePredictionType _compatInlinePredictionType;
@property (nonatomic) UITextMathExpressionCompletionType _compatMathExpressionCompletionType;
@property (nonatomic) UITextGrammarCheckingType _compatGrammarCheckingType;
@property (nonatomic) BOOL _compatAllowsNumberPadPopover;
@property (nonatomic, copy, nullable) UITextInputPasswordRules *_compatPasswordRules;
@property (nonatomic, strong, nullable) NSObject *_compatConversationContext;
@property (nonatomic) BOOL _compatSupportsAdaptiveImageGlyph;
- (NSAttributedString *)_compatAttributedTextInRange:(UITextRange *)range;
- (nullable NSDictionary<NSAttributedStringKey, id> *)_compatTextStylingAtPosition:(UITextPosition *)position inDirection:(UITextStorageDirection)direction;
- (void)_compatInsertText:(NSString *)text alternatives:(NSArray<NSString *> *)alternatives lowConfidence:(BOOL)lowConfidence;
- (void)_compatInsertAttributedText:(NSAttributedString *)string;
- (void)_compatReplaceRange:(UITextRange *)range withAttributedText:(NSAttributedString *)attributedText;
- (void)_compatInsertAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)glyph replacementRange:(UITextRange *)range;
- (UITextPlaceholder *)_compatInsertTextPlaceholderWithSize:(CGSize)size;
- (void)_compatRemoveTextPlaceholder:(UITextPlaceholder *)textPlaceholder;
@end

@implementation UITextField (TextInputOptions)

// MARK: Traits

- (UITextInlinePredictionType)inlinePredictionType { return self._compatInlinePredictionType; }
- (void)setInlinePredictionType:(UITextInlinePredictionType)inlinePredictionType { self._compatInlinePredictionType = inlinePredictionType; }
- (UITextMathExpressionCompletionType)mathExpressionCompletionType { return self._compatMathExpressionCompletionType; }
- (void)setMathExpressionCompletionType:(UITextMathExpressionCompletionType)mathExpressionCompletionType { self._compatMathExpressionCompletionType = mathExpressionCompletionType; }
- (UITextGrammarCheckingType)grammarCheckingType { return self._compatGrammarCheckingType; }
- (void)setGrammarCheckingType:(UITextGrammarCheckingType)grammarCheckingType { self._compatGrammarCheckingType = grammarCheckingType; }
- (BOOL)allowsNumberPadPopover { return self._compatAllowsNumberPadPopover; }
- (void)setAllowsNumberPadPopover:(BOOL)allowsNumberPadPopover { self._compatAllowsNumberPadPopover = allowsNumberPadPopover; }
- (nullable UITextInputPasswordRules *)passwordRules { return self._compatPasswordRules; }
- (void)setPasswordRules:(nullable UITextInputPasswordRules *)passwordRules { self._compatPasswordRules = passwordRules; }
- (nullable id)conversationContext { return self._compatConversationContext; }
- (void)setConversationContext:(nullable id)conversationContext { self._compatConversationContext = conversationContext; }
- (BOOL)supportsAdaptiveImageGlyph { return self._compatSupportsAdaptiveImageGlyph; }
- (void)setSupportsAdaptiveImageGlyph:(BOOL)supportsAdaptiveImageGlyph { self._compatSupportsAdaptiveImageGlyph = supportsAdaptiveImageGlyph; }

// MARK: Where the text is

/// The view the text's rectangles and points are in: this one.
- (UIView *)textInputView { return self; }

/// The upstream side: an insertion point at the end of a line is drawn there.
- (UITextStorageDirection)selectionAffinity { return UITextStorageDirectionForward; }

/// Nothing is known to cover the text, which the null rectangle says.
/// QUIRK: observed on Mac Catalyst 27.0 in and out of a window, pinned by runTextInputOptionTests.
- (CGRect)unobscuredContentRect { return CGRectNull; }

// MARK: Attributed text

- (NSAttributedString *)attributedTextInRange:(UITextRange *)range { return [self _compatAttributedTextInRange:range]; }

- (nullable NSDictionary<NSAttributedStringKey, id> *)textStylingAtPosition:(UITextPosition *)position inDirection:(UITextStorageDirection)direction {
    return [self _compatTextStylingAtPosition:position inDirection:direction];
}

- (void)insertAttributedText:(NSAttributedString *)string { [self _compatInsertAttributedText:string]; }

- (void)replaceRange:(UITextRange *)range withAttributedText:(NSAttributedString *)attributedText {
    [self _compatReplaceRange:range withAttributedText:attributedText];
}

- (void)insertAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)adaptiveImageGlyph replacementRange:(UITextRange *)replacementRange {
    [self _compatInsertAdaptiveImageGlyph:adaptiveImageGlyph replacementRange:replacementRange];
}

/// Tells the delegate of a suggestion; the text stays as it is, for the delegate to change.
/// Documented for iOS 18.4 alone. On Mac Catalyst 27.0, where the SDK does not offer it, the system's tells nobody.
- (void)insertInputSuggestion:(NSObject *)inputSuggestion {
    SEL tells = NSSelectorFromString(@"textField:insertInputSuggestion:");
    id delegate = self.delegate;
    if ([delegate respondsToSelector:tells]) ((void (*)(id, SEL, id, id))objc_msgSend)(delegate, tells, self, inputSuggestion);
}

/// Marks attributed text, which is shown as other marked text is.
/// QUIRK: no text at all raises NSInvalidArgumentException, though plain marked text may be nil; observed on Mac
/// Catalyst 27.0, pinned by runTextInputOptionTests.
- (void)setAttributedMarkedText:(nullable NSAttributedString *)markedText selectedRange:(NSRange)selectedRange {
    if (markedText == nil) {
        [NSException raise:NSInvalidArgumentException format:@"The marked text of a text input is nil."];
    }
    [self setMarkedText:markedText.string selectedRange:selectedRange];
}

// MARK: Dictation and placeholders

/// Types text. A field keeps no other readings of it, as the system's does not.
- (void)insertText:(NSString *)text alternatives:(NSArray<NSString *> *)alternatives style:(UITextAlternativeStyle)style {
    [self insertText:text];
}

/// No placeholder is made for dictation, so there is none to give back.
- (id)insertDictationResultPlaceholder { return (id _Nonnull)nil; }

/// The insertion point's rectangle, where dictated text would go.
- (CGRect)frameForDictationResultPlaceholder:(id)placeholder {
    UITextRange *selection = self.selectedTextRange;
    CGRect caret = selection == nil ? CGRectZero : [self caretRectForPosition:selection.start];
    caret.size.width = 0;
    return caret;
}

- (void)removeDictationResultPlaceholder:(id)placeholder willInsertResult:(BOOL)willInsertResult {}
- (UITextPlaceholder *)insertTextPlaceholderWithSize:(CGSize)size { return [self _compatInsertTextPlaceholderWithSize:size]; }
- (void)removeTextPlaceholder:(UITextPlaceholder *)textPlaceholder { [self _compatRemoveTextPlaceholder:textPlaceholder]; }

// MARK: The floating cursor and the edit menu

/// The keyboard that floats the insertion point moves it itself; the text does nothing.
- (void)beginFloatingCursorAtPoint:(CGPoint)point {}
- (void)updateFloatingCursorAtPoint:(CGPoint)point {}
- (void)endFloatingCursor {}

/// The edit menu is the system's, unless a subclass or the delegate makes one.
- (nullable UIMenu *)editMenuForTextRange:(UITextRange *)textRange suggestedActions:(NSArray<UIMenuElement *> *)suggestedActions { return nil; }
- (void)willPresentEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator {}
- (void)willDismissEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator {}

// MARK: Only a field's

/// Whether the field takes typed text, which it does even when it is disabled.
/// QUIRK: observed on Mac Catalyst 27.0, pinned by runTextInputOptionTests.
- (BOOL)isEditable { return YES; }

- (UIWritingToolsBehavior)writingToolsBehavior { return self._compatWritingToolsBehavior; }
- (void)setWritingToolsBehavior:(UIWritingToolsBehavior)writingToolsBehavior { self._compatWritingToolsBehavior = writingToolsBehavior; }
- (UIWritingToolsResultOptions)allowedWritingToolsResultOptions { return self._compatAllowedWritingToolsResultOptions; }
- (void)setAllowedWritingToolsResultOptions:(UIWritingToolsResultOptions)allowedWritingToolsResultOptions { self._compatAllowedWritingToolsResultOptions = allowedWritingToolsResultOptions; }

@end

@implementation UITextView (TextInputOptions)

// MARK: Traits

- (UITextInlinePredictionType)inlinePredictionType { return self._compatInlinePredictionType; }
- (void)setInlinePredictionType:(UITextInlinePredictionType)inlinePredictionType { self._compatInlinePredictionType = inlinePredictionType; }
- (UITextMathExpressionCompletionType)mathExpressionCompletionType { return self._compatMathExpressionCompletionType; }
- (void)setMathExpressionCompletionType:(UITextMathExpressionCompletionType)mathExpressionCompletionType { self._compatMathExpressionCompletionType = mathExpressionCompletionType; }
- (UITextGrammarCheckingType)grammarCheckingType { return self._compatGrammarCheckingType; }
- (void)setGrammarCheckingType:(UITextGrammarCheckingType)grammarCheckingType { self._compatGrammarCheckingType = grammarCheckingType; }
- (BOOL)allowsNumberPadPopover { return self._compatAllowsNumberPadPopover; }
- (void)setAllowsNumberPadPopover:(BOOL)allowsNumberPadPopover { self._compatAllowsNumberPadPopover = allowsNumberPadPopover; }
- (nullable UITextInputPasswordRules *)passwordRules { return self._compatPasswordRules; }
- (void)setPasswordRules:(nullable UITextInputPasswordRules *)passwordRules { self._compatPasswordRules = passwordRules; }
- (nullable id)conversationContext { return self._compatConversationContext; }
- (void)setConversationContext:(nullable id)conversationContext { self._compatConversationContext = conversationContext; }
- (BOOL)supportsAdaptiveImageGlyph { return self._compatSupportsAdaptiveImageGlyph; }
- (void)setSupportsAdaptiveImageGlyph:(BOOL)supportsAdaptiveImageGlyph { self._compatSupportsAdaptiveImageGlyph = supportsAdaptiveImageGlyph; }

// MARK: Where the text is

/// The view the text's rectangles and points are in: this one.
- (UIView *)textInputView { return self; }

/// The upstream side: an insertion point at the end of a line is drawn there.
- (UITextStorageDirection)selectionAffinity { return UITextStorageDirectionForward; }

/// Nothing is known to cover the text, which the null rectangle says.
/// QUIRK: observed on Mac Catalyst 27.0 in and out of a window, pinned by runTextInputOptionTests.
- (CGRect)unobscuredContentRect { return CGRectNull; }

// MARK: Attributed text

- (NSAttributedString *)attributedTextInRange:(UITextRange *)range { return [self _compatAttributedTextInRange:range]; }

- (nullable NSDictionary<NSAttributedStringKey, id> *)textStylingAtPosition:(UITextPosition *)position inDirection:(UITextStorageDirection)direction {
    return [self _compatTextStylingAtPosition:position inDirection:direction];
}

- (void)insertAttributedText:(NSAttributedString *)string { [self _compatInsertAttributedText:string]; }

- (void)replaceRange:(UITextRange *)range withAttributedText:(NSAttributedString *)attributedText {
    [self _compatReplaceRange:range withAttributedText:attributedText];
}

- (void)insertAdaptiveImageGlyph:(NSAdaptiveImageGlyph *)adaptiveImageGlyph replacementRange:(UITextRange *)replacementRange {
    [self _compatInsertAdaptiveImageGlyph:adaptiveImageGlyph replacementRange:replacementRange];
}

/// Tells the delegate of a suggestion; the text stays as it is, for the delegate to change.
/// Documented for iOS 18.4 alone. On Mac Catalyst 27.0, where the SDK does not offer it, the system's tells nobody.
- (void)insertInputSuggestion:(NSObject *)inputSuggestion {
    SEL tells = NSSelectorFromString(@"textView:insertInputSuggestion:");
    id delegate = self.delegate;
    if ([delegate respondsToSelector:tells]) ((void (*)(id, SEL, id, id))objc_msgSend)(delegate, tells, self, inputSuggestion);
}

/// Marks attributed text, which is shown as other marked text is.
/// QUIRK: no text at all raises NSInvalidArgumentException, though plain marked text may be nil; observed on Mac
/// Catalyst 27.0, pinned by runTextInputOptionTests.
- (void)setAttributedMarkedText:(nullable NSAttributedString *)markedText selectedRange:(NSRange)selectedRange {
    if (markedText == nil) {
        [NSException raise:NSInvalidArgumentException format:@"The marked text of a text input is nil."];
    }
    [self setMarkedText:markedText.string selectedRange:selectedRange];
}

// MARK: Dictation and placeholders

/// Types text and keeps the other readings of it with it; how they would be shown is not kept.
- (void)insertText:(NSString *)text alternatives:(NSArray<NSString *> *)alternatives style:(UITextAlternativeStyle)style {
    [self _compatInsertText:text alternatives:alternatives lowConfidence:style == UITextAlternativeStyleLowConfidence];
}

/// No placeholder is made for dictation, so there is none to give back.
- (id)insertDictationResultPlaceholder { return (id _Nonnull)nil; }

/// The insertion point's rectangle, where dictated text would go.
- (CGRect)frameForDictationResultPlaceholder:(id)placeholder {
    UITextRange *selection = self.selectedTextRange;
    CGRect caret = selection == nil ? CGRectZero : [self caretRectForPosition:selection.start];
    caret.size.width = 0;
    return caret;
}

- (void)removeDictationResultPlaceholder:(id)placeholder willInsertResult:(BOOL)willInsertResult {}
- (UITextPlaceholder *)insertTextPlaceholderWithSize:(CGSize)size { return [self _compatInsertTextPlaceholderWithSize:size]; }
- (void)removeTextPlaceholder:(UITextPlaceholder *)textPlaceholder { [self _compatRemoveTextPlaceholder:textPlaceholder]; }

// MARK: The floating cursor and the edit menu

/// The keyboard that floats the insertion point moves it itself; the text does nothing.
- (void)beginFloatingCursorAtPoint:(CGPoint)point {}
- (void)updateFloatingCursorAtPoint:(CGPoint)point {}
- (void)endFloatingCursor {}

/// The edit menu is the system's, unless a subclass or the delegate makes one.
- (nullable UIMenu *)editMenuForTextRange:(UITextRange *)textRange suggestedActions:(NSArray<UIMenuElement *> *)suggestedActions { return nil; }
- (void)willPresentEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator {}
- (void)willDismissEditMenuWithAnimator:(id<UIEditMenuInteractionAnimating>)animator {}

@end

NS_ASSUME_NONNULL_END
