#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextContentManager, NSTextContentStorage;
@protocol NSTextContentManagerDelegate, NSTextContentStorageDelegate, NSTextElementProvider;
@class NSTextElement, NSTextLayoutManager, NSTextParagraph, NSTextRange;
@protocol NSTextLocation, NSTextStorageObserving;

/// How the elements of a content manager are walked.
typedef NS_OPTIONS(NSUInteger, NSTextContentManagerEnumerationOptions) {
    /// From start to end.
    NSTextContentManagerEnumerationOptionsNone = 0,
    /// From end to start.
    NSTextContentManagerEnumerationOptionsReverse = (1 << 0),
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextContentManager.EnumerationOptions);

/// The model of a TextKit 2 document: its elements, and the layout managers showing them.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol NSTextElementProvider <NSObject>
/// The range of the whole document.
@property (strong, readonly) NSTextRange *documentRange;
/// Calls the block for each element from the location on, until it returns false; returns where the walk stopped.
- (nullable id <NSTextLocation>)enumerateTextElementsFromLocation:(nullable id <NSTextLocation>)textLocation options:(NSTextContentManagerEnumerationOptions)options usingBlock:(BOOL (NS_NOESCAPE ^)(NSTextElement *element))block;
/// Replaces the elements in the range with others, or removes them when nil.
- (void)replaceContentsInRange:(NSTextRange *)range withTextElements:(nullable NSArray<NSTextElement *> *)textElements;
/// Writes pending changes to the backing store, then calls the handler with any error.
- (void)synchronizeToBackingStore:(nullable void (^)(NSError * _Nullable error))completionHandler;
@optional
/// The location the offset away from another, or nil when it is outside the document.
- (nullable id <NSTextLocation>)locationFromLocation:(id <NSTextLocation>)location withOffset:(NSInteger)offset NS_SWIFT_NAME(location(_:offsetBy:));
/// The number of characters from one location to another.
- (NSInteger)offsetFromLocation:(id <NSTextLocation>)from toLocation:(id <NSTextLocation>)to;
/// A range adjusted so an edit or a selection does not split an element; nil keeps the range given.
- (nullable NSTextRange *)adjustedRangeFromRange:(NSTextRange *)textRange forEditingTextSelection:(BOOL)forEditingTextSelection;
@end

/// The keeper of a document's content for the layout managers that show it.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextContentManager : NSObject <NSTextElementProvider, NSSecureCoding>
/// Makes a content manager with no layout managers.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a content manager; it has no layout managers.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The delegate, not retained.
@property (weak, nullable) id <NSTextContentManagerDelegate> delegate;
/// The layout managers showing the content.
@property (copy, readonly) NSArray<NSTextLayoutManager *> *textLayoutManagers;
/// Adds a layout manager; it leaves the content manager it had.
- (void)addTextLayoutManager:(NSTextLayoutManager *)textLayoutManager;
/// Removes a layout manager.
- (void)removeTextLayoutManager:(NSTextLayoutManager *)textLayoutManager;
/// The layout manager whose selection is the one edited; nil until set.
@property (nullable, strong) NSTextLayoutManager *primaryTextLayoutManager;
/// Brings the layout managers up to date with the content, then calls the handler with no error.
- (void)synchronizeTextLayoutManagers:(nullable void (^)(NSError * _Nullable error))completionHandler;
/// The elements that share a stretch with the range.
- (NSArray<NSTextElement *> *)textElementsForRange:(NSTextRange *)range;
/// Whether an editing transaction is running.
@property (readonly) BOOL hasEditingTransaction;
/// Runs the block as one change of the content.
- (void)performEditingTransactionUsingBlock:(void (NS_NOESCAPE ^) (void))transaction NS_SWIFT_DISABLE_ASYNC;
/// Records that the range changed into the new range: the layout managers lay it out again.
- (void)recordEditActionInRange:(NSTextRange *)originalTextRange newTextRange:(NSTextRange *)newTextRange;
/// Whether layout managers follow edits as they are made; yes to begin with.
@property BOOL automaticallySynchronizesTextLayoutManagers;
/// Whether edits made through elements go to the backing store at once; no to begin with.
@property BOOL automaticallySynchronizesToBackingStore;
@end

/// What a content manager's delegate can decide.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol NSTextContentManagerDelegate <NSObject>
@optional
/// Gives the element at a location in place of the content manager's own.
- (nullable NSTextElement *)textContentManager:(NSTextContentManager *)textContentManager textElementAtLocation:(id <NSTextLocation>)location;
/// Whether the element is included in a walk over the elements.
- (BOOL)textContentManager:(NSTextContentManager *)textContentManager shouldEnumerateTextElement:(NSTextElement *)textElement options:(NSTextContentManagerEnumerationOptions)options;
@end

/// What a content storage's delegate can decide.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol NSTextContentStorageDelegate <NSTextContentManagerDelegate>
@optional
/// Gives the paragraph for a range of the text storage in place of the one the content storage makes.
- (nullable NSTextParagraph *)textContentStorage:(NSTextContentStorage *)textContentStorage textParagraphWithRange:(NSRange)range;
@end

/// A content manager over a text storage; a location is an offset in its string.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextContentStorage : NSTextContentManager <NSTextStorageObserving>
/// The delegate, not retained.
@property (weak, nullable) id <NSTextContentStorageDelegate> delegate;
/// Whether the markers of text lists are part of the content; no by default.
@property BOOL includesTextListMarkers API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// A copy of the text storage's contents; setting it replaces them.
@property (nullable, copy) NSAttributedString *attributedString;
/// The text of a paragraph element.
- (nullable NSAttributedString *)attributedStringForTextElement:(NSTextElement *)textElement;
/// A paragraph element of the text, not placed in the document.
- (nullable NSTextElement *)textElementForAttributedString:(NSAttributedString *)attributedString;
/// The location the offset away from the location, or nil outside the document.
- (nullable id <NSTextLocation>)locationFromLocation:(id <NSTextLocation>)location withOffset:(NSInteger)offset NS_SWIFT_NAME(location(_:offsetBy:));
/// The number of characters from one location to the other.
- (NSInteger)offsetFromLocation:(id <NSTextLocation>)from toLocation:(id <NSTextLocation>)to;
/// The range grown so it does not split a composed character; nil when it needs no change.
- (nullable NSTextRange *)adjustedRangeFromRange:(NSTextRange *)textRange forEditingTextSelection:(BOOL)forEditingTextSelection;
@end
/// Posted when attributes the content storage cannot show are added to its text.
extern NSNotificationName NSTextContentStorageUnsupportedAttributeAddedNotification API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(unsupportedAttributeAddedNotification);

NS_ASSUME_NONNULL_END
