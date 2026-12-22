#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextStorage;
@protocol NSTextStorageDelegate, NSTextStorageObserving;
@class NSLayoutManager;

/// What an edit of text storage changed.
typedef NS_OPTIONS(NSUInteger, NSTextStorageEditActions) {
    /// The attributes of some characters changed.
    NSTextStorageEditedAttributes API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) = (1 << 0),
    /// The characters themselves changed.
    NSTextStorageEditedCharacters API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) = (1 << 1),
} API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextStorage.EditActions) ;

/// The text of a text system: a mutable attributed string that tells its
/// layout managers, its delegate and observers when it changes. Changes made
/// between `beginEditing` and `endEditing` are gathered and reported once, by
/// `processEditing`, with the range they touched. Characters that have no
/// font get the default font, Helvetica 12, when the editing is processed.
API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextStorage : NSMutableAttributedString <NSSecureCoding>
/// The kinds of change not yet processed: attributes, characters, or both; zero when none is pending.
@property (readonly, NS_NONATOMIC_IOSONLY) NSTextStorageEditActions editedMask;
/// The range, in the text as it is now, that the pending changes touched. Its location is NSNotFound when none is pending.
@property (readonly, NS_NONATOMIC_IOSONLY) NSRange editedRange;
/// How much the length changed since the editing began.
@property (readonly, NS_NONATOMIC_IOSONLY) NSInteger changeInLength;
/// The delegate, not retained.
@property (nullable, weak, NS_NONATOMIC_IOSONLY) id <NSTextStorageDelegate> delegate;
/// Records a change. Outside of `beginEditing` and `endEditing` the editing is processed at once.
- (void)edited:(NSTextStorageEditActions)editedMask range:(NSRange)editedRange changeInLength:(NSInteger)delta;
/// Reports the pending changes to the delegate, the notification center and the layout managers, then clears them.
- (void)processEditing;
/// Yes: attributes are fixed when editing is processed.
@property (readonly, NS_NONATOMIC_IOSONLY) BOOL fixesAttributesLazily;
/// Marks the attributes of the range as in need of fixing.
- (void)invalidateAttributesInRange:(NSRange)range;
/// Fixes the attributes of the range now.
- (void)ensureAttributesAreFixedInRange:(NSRange)range;
/// The object that hears of editing besides the layout managers, not retained.
@property (nullable, weak, NS_NONATOMIC_IOSONLY) id <NSTextStorageObserving> textStorageObserver API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
@end

/// What a text storage's delegate hears of editing. Both methods are optional.
API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol NSTextStorageDelegate <NSObject>
@optional
/// Editing is about to be processed; attributes may still be changed.
- (void)textStorage:(NSTextStorage *)textStorage willProcessEditing:(NSTextStorageEditActions)editedMask range:(NSRange)editedRange changeInLength:(NSInteger)delta API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Editing was processed.
- (void)textStorage:(NSTextStorage *)textStorage didProcessEditing:(NSTextStorageEditActions)editedMask range:(NSRange)editedRange changeInLength:(NSInteger)delta API_AVAILABLE(macos(10.11), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end
/// Posted before the text storage processes an edit, while the delegate may still change it.
extern NSNotificationName const NSTextStorageWillProcessEditingNotification API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextStorage.willProcessEditingNotification);
/// Posted after the text storage has processed an edit, before the layout managers hear of it.
extern NSNotificationName const NSTextStorageDidProcessEditingNotification API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextStorage.didProcessEditingNotification);

/// An object, such as a TextKit 2 content storage, that follows the edits of a text storage.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos)
@protocol NSTextStorageObserving <NSObject>
/// The text storage being followed.
@property (nullable, strong, NS_NONATOMIC_IOSONLY) NSTextStorage *textStorage;
/// Takes in an edit the text storage processed: what changed, the range it affects now, and how much the length changed.
- (void)processEditingForTextStorage:(NSTextStorage *)textStorage edited:(NSTextStorageEditActions)editMask range:(NSRange)newCharRange changeInLength:(NSInteger)delta invalidatedRange:(NSRange)invalidatedCharRange;
/// Runs the block as one editing transaction of the text storage.
- (void)performEditingTransactionForTextStorage:(NSTextStorage *)textStorage usingBlock:(void (NS_NOESCAPE ^) (void))transaction;
@end

/// Attributed text that tells its layout managers when it changes, and gathers edits between beginning and ending editing.
API_AVAILABLE(macos(10.0), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextStorage (NSTextStorage_NSLayoutManagerInterface)
/// The layout managers that show this text, in the order they were added.
@property (readonly, copy, NS_NONATOMIC_IOSONLY) NSArray<NSLayoutManager *> *layoutManagers;
/// Adds a layout manager, which then hears of every change.
- (void)addLayoutManager:(NSLayoutManager *)aLayoutManager;
/// Removes a layout manager.
- (void)removeLayoutManager:(NSLayoutManager *)aLayoutManager;
@end

NS_ASSUME_NONNULL_END
