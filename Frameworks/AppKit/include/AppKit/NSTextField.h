#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSControl.h>
#import <AppKit/NSTextFieldCell.h>
#import <AppKit/NSTextView.h>

@class NSColor;
@protocol NSTextFieldDelegate;

NS_ASSUME_NONNULL_BEGIN

/// What a control's delegate hears of editing. Every method is optional.
@protocol NSControlTextEditingDelegate <NSObject>
@optional
/// Editing began: the first change was made.
- (void)controlTextDidBeginEditing:(NSNotification *)obj;
/// Editing ended: the field gave up the keyboard focus.
- (void)controlTextDidEndEditing:(NSNotification *)obj;
/// The text changed.
- (void)controlTextDidChange:(NSNotification *)obj;
/// Asked when editing ends after a change, whether the value is acceptable.
- (BOOL)control:(NSControl *)control isValidObject:(nullable id)obj;
@optional
- (BOOL)control:(nonnull NSControl *)control textShouldBeginEditing:(nonnull NSText *)fieldEditor;
- (BOOL)control:(nonnull NSControl *)control textShouldEndEditing:(nonnull NSText *)fieldEditor;
- (BOOL)control:(nonnull NSControl *)control didFailToFormatString:(nonnull NSString *)string errorDescription:(nullable NSString *)error;
- (void)control:(nonnull NSControl *)control didFailToValidatePartialString:(nonnull NSString *)string errorDescription:(nullable NSString *)error;
- (BOOL)control:(nonnull NSControl *)control textView:(nonnull NSTextView *)textView doCommandBySelector:(nonnull SEL)commandSelector;
- (nonnull NSArray<NSString *> *)control:(nonnull NSControl *)control textView:(nonnull NSTextView *)textView completions:(nonnull NSArray<NSString *> *)words forPartialWordRange:(NSRange)charRange indexOfSelectedItem:(nonnull NSInteger *)index;
@end

/// What a text field's delegate hears of editing. It adds nothing to a control's.
@protocol NSTextFieldDelegate <NSControlTextEditingDelegate>
@optional
- (nullable NSArray *)textField:(nonnull NSTextField *)textField textView:(nonnull NSTextView *)textView candidatesForSelectedRange:(NSRange)selectedRange;
- (nonnull NSArray<NSTextCheckingResult *> *)textField:(nonnull NSTextField *)textField textView:(nonnull NSTextView *)textView candidates:(nonnull NSArray<NSTextCheckingResult *> *)candidates forSelectedRange:(NSRange)selectedRange;
- (BOOL)textField:(nonnull NSTextField *)textField textView:(nonnull NSTextView *)textView shouldSelectCandidateAtIndex:(NSUInteger)index;
@end

/// A control that shows a line of text, a label, or lets the user edit it. A
/// field is a label, a selectable label or an editable box by its flags. An
/// editable field edits through its window's field editor: when it becomes
/// first responder the editor covers its text and takes the focus, with the
/// field as its delegate, and the field's delegate hears of the editing.
NS_SWIFT_UI_ACTOR
@interface NSTextField : NSControl

/// Makes an editable field with the frame.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes an editable field with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a field from an archive, with the text field cell it was archived with.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// A label: not editable or selectable, without a border or background, aligned by the reading direction.
+ (NSTextField *)labelWithString:(NSString *)stringValue NS_SWIFT_NAME(label(string:));
/// A label that wraps, and whose text can be selected.
+ (NSTextField *)wrappingLabelWithString:(NSString *)stringValue NS_SWIFT_NAME(wrappingLabel(string:));
/// An editable field holding the string, which sends its action when editing ends.
+ (NSTextField *)textFieldWithString:(NSString *)stringValue NS_SWIFT_NAME(textField(string:));

/// Whether the user can edit the text. A field made with a frame is editable.
@property (getter=isEditable) BOOL editable NS_SWIFT_NAME(isEditable);
/// Whether the user can select the text.
@property (getter=isSelectable) BOOL selectable NS_SWIFT_NAME(isSelectable);
/// Text shown while the field is empty, or nil.
@property (nullable, copy) NSString *placeholderString;
/// The color of the text.
@property (nullable, copy) NSColor *textColor API_UNAVAILABLE(macCatalyst);
/// The color of the background.
@property (nullable, copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Whether the background is drawn.
@property BOOL drawsBackground;
/// Whether the field has a bezel.
@property (getter=isBezeled) BOOL bezeled NS_SWIFT_NAME(isBezeled);
/// Whether the field has a plain border. Giving it one takes the bezel off, and taking it off does too.
@property (getter=isBordered) BOOL bordered NS_SWIFT_NAME(isBordered);
/// The shape of the bezel.
@property NSTextFieldBezelStyle bezelStyle;
/// The delegate, not retained.
@property (nullable, weak) id<NSTextFieldDelegate> delegate;
/// The most lines shown, or 0 for no limit.
@property NSInteger maximumNumberOfLines;
/// The width at which a wrapping field breaks its lines, or 0.
@property CGFloat preferredMaxLayoutWidth;
/// Makes the field the first responder and selects all its text.
- (void)selectText:(nullable id)sender;
/// Yes: a field's coordinates start at the top.
@property (readonly, getter=isFlipped) BOOL flipped NS_SWIFT_NAME(isFlipped);
/// Whether the field takes the keyboard focus: if it is enabled and editable.
@property (readonly) BOOL acceptsFirstResponder;
/// Begins editing through the window's field editor, with all the text selected, if the field is selectable.
- (BOOL)becomeFirstResponder;
/// Ends editing and puts the text back as it was when editing began; whether the field was editing.
- (BOOL)abortEditing;
/// Takes the field editor's text as the value.
- (void)validateEditing;
/// Whether the field editor may begin a change; the delegate is asked.
- (BOOL)textShouldBeginEditing:(NSText *)textObject;
/// Whether editing may end; the delegate is asked about the value and the end.
- (BOOL)textShouldEndEditing:(NSText *)textObject;
/// The first change was made.
- (void)textDidBeginEditing:(NSNotification *)notification;
/// Editing ended, with the movement that ended it.
- (void)textDidEndEditing:(NSNotification *)notification;
/// The text changed.
- (void)textDidChange:(NSNotification *)notification;
/// Lets the delegate handle the field editor's command first.
- (BOOL)textView:(NSTextView *)textView doCommandBySelector:(SEL)commandSelector;

/// Whether the field is editing: the window's field editor edits for it.
@property (readonly) BOOL _compatIsEditing;
/// The field editor's selected range while editing.
@property (readonly) NSRange _compatSelectedRange;

/// Text shown while the field is empty, with its own attributes; kept by the cell.
@property (nullable, copy) NSAttributedString *placeholderAttributedString;
/// Whether the text may be squeezed a little before it is truncated.
@property BOOL allowsDefaultTighteningForTruncation;
/// How lines are broken when the text wraps.
@property NSLineBreakStrategy lineBreakStrategy;
/// Whether completions are offered while typing.
@property (getter=isAutomaticTextCompletionEnabled) BOOL automaticTextCompletionEnabled;
/// Whether the touch bar shows a character picker while editing.
@property BOOL allowsCharacterPickerTouchBarItem;
/// Whether the user may change the attributes of the text; kept by the cell.
@property BOOL allowsEditingTextAttributes;
/// Whether images may be dropped or pasted into the text; kept by the cell.
@property BOOL importsGraphics;
/// A label showing the attributed string: not editable, not selectable, no bezel or background, sized to fit.
+ (NSTextField *)labelWithAttributedString:(NSAttributedString *)attributedStringValue NS_SWIFT_NAME(label(attributedString:));
/// The shape of the border; automatic to begin with.
@property NSControlBorderShape borderShape API_AVAILABLE(macos(26.1));
/// Whether the field's editor offers Writing Tools; yes to begin with.
@property BOOL allowsWritingTools API_AVAILABLE(macos(15.2));
/// Whether the field shows the Writing Tools button; no to begin with.
@property BOOL allowsWritingToolsAffordance API_AVAILABLE(macos(15.4));
/// Placeholders to cycle through while the field is being edited; setting them shows the first as the placeholder string.
@property (copy) NSArray<NSString *> *placeholderStrings API_AVAILABLE(macos(26.0));
/// Attributed placeholders to cycle through while the field is being edited; setting them shows the first as the attributed placeholder.
@property (copy) NSArray<NSAttributedString *> *placeholderAttributedStrings API_AVAILABLE(macos(26.0));
/// Whether natural alignment follows the base writing direction rather than the language of the text; no to begin with.
@property BOOL resolvesNaturalAlignmentWithBaseWritingDirection API_AVAILABLE(macos(26.0));
@end

/// Members the SDK deprecated before Swift could call them; written in Objective-C.
@interface NSTextField (NSTextFieldDeprecated)
/// Sets the text as given.
/// QUIRK: ampersands are kept, as on the system (macOS 27.0.1), pinned by TextKitMoreTests.
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand API_DEPRECATED("Use `-setTitle:` instead", macos(10.0, 10.8));
@end

NS_ASSUME_NONNULL_END
