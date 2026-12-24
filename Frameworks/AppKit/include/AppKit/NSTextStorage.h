#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

@protocol NSTextStorageDelegate;
@protocol NSTextStorageObserving;

/// The text of a text system: a mutable attributed string that tells its
/// layout managers, its delegate and observers when it changes. Changes made
/// between `beginEditing` and `endEditing` are gathered and reported once, by
/// `processEditing`, with the range they touched. Characters that have no
/// font get the default font, Helvetica 12, when the editing is processed.
@interface NSTextStorage : NSMutableAttributedString <NSSecureCoding>

/// The kinds of change not yet processed: attributes, characters, or both; zero when none is pending.
@property (readonly) NSTextStorageEditActions editedMask;
/// The range, in the text as it is now, that the pending changes touched. Its location is NSNotFound when none is pending.
@property (readonly) NSRange editedRange;
/// How much the length changed since the editing began.
@property (readonly) NSInteger changeInLength;
/// The delegate, not retained.
@property (weak, nullable) id<NSTextStorageDelegate> delegate;
/// Records a change. Outside of `beginEditing` and `endEditing` the editing is processed at once.
- (void)edited:(NSTextStorageEditActions)editedMask range:(NSRange)editedRange changeInLength:(NSInteger)delta;
/// Reports the pending changes to the delegate, the notification center and the layout managers, then clears them.
- (void)processEditing;
/// Yes: attributes are fixed when editing is processed.
@property (readonly) BOOL fixesAttributesLazily;
/// Marks the attributes of the range as in need of fixing.
- (void)invalidateAttributesInRange:(NSRange)range;
/// Fixes the attributes of the range now.
- (void)ensureAttributesAreFixedInRange:(NSRange)range;

/// Makes an empty text.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a text with the string and no attributes.
- (instancetype)initWithString:(NSString *)str;
/// Makes a text with the string and attributes.
- (instancetype)initWithString:(NSString *)str attributes:(nullable NSDictionary<NSAttributedStringKey, id> *)attrs NS_DESIGNATED_INITIALIZER;
/// Makes a text with the contents of the attributed string.
- (instancetype)initWithAttributedString:(NSAttributedString *)attrStr;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The layout managers that show this text, in the order they were added.
@property (readonly, copy) NSArray<NSLayoutManager *> *layoutManagers;
/// Adds a layout manager, which then hears of every change.
- (void)addLayoutManager:(NSLayoutManager *)aLayoutManager;
/// Removes a layout manager.
- (void)removeLayoutManager:(NSLayoutManager *)aLayoutManager;

/// The object that hears of editing besides the layout managers, not retained.
@property(weak, nullable) id<NSTextStorageObserving> textStorageObserver API_UNAVAILABLE(macCatalyst);
/// Copies of the runs of equal attributes; setting it changes nothing.
@property(copy) NSArray<NSTextStorage *> * _Nonnull attributeRuns API_UNAVAILABLE(macCatalyst);
/// Copies of the paragraphs; setting it changes nothing.
@property(copy) NSArray<NSTextStorage *> * _Nonnull paragraphs API_UNAVAILABLE(macCatalyst);
/// Copies of the words, without the spaces and punctuation between them; setting it changes nothing.
@property(copy) NSArray<NSTextStorage *> * _Nonnull words API_UNAVAILABLE(macCatalyst);
/// Copies of the characters; setting it changes nothing.
@property(copy) NSArray<NSTextStorage *> * _Nonnull characters API_UNAVAILABLE(macCatalyst);
/// The font of the first character; setting it sets the font of the whole text.
@property(strong, nullable) NSFont *font API_UNAVAILABLE(macCatalyst);
/// The color of the first character; setting it sets the color of the whole text.
@property(strong, nullable) NSColor *foregroundColor API_UNAVAILABLE(macCatalyst);

@end

/// What a text storage's delegate hears of editing. Both methods are optional.
@protocol NSTextStorageDelegate <NSObject>
@optional
/// Editing is about to be processed; attributes may still be changed.
- (void)textStorage:(NSTextStorage *)textStorage willProcessEditing:(NSTextStorageEditActions)editedMask range:(NSRange)editedRange changeInLength:(NSInteger)delta;
/// Editing was processed.
- (void)textStorage:(NSTextStorage *)textStorage didProcessEditing:(NSTextStorageEditActions)editedMask range:(NSRange)editedRange changeInLength:(NSInteger)delta;
@end

#endif

NS_ASSUME_NONNULL_END
