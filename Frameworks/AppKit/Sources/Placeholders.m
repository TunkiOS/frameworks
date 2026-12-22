// Placeholder bodies for AppKitPlaceholders.h. Written by Scripts/appkit-placeholders.py.
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <AppKit/AppKitPlaceholders.h>

__attribute__((noreturn)) static void AppKitPlaceholder(const char *name) {
    fprintf(stderr, "AppKit: %s is not implemented\n", name);
    abort();
}


@implementation NSBindingSelectionMarker
+ (NSBindingSelectionMarker *)multipleValuesSelectionMarker { AppKitPlaceholder(__func__); }
+ (NSBindingSelectionMarker *)noSelectionMarker { AppKitPlaceholder(__func__); }
+ (NSBindingSelectionMarker *)notApplicableSelectionMarker { AppKitPlaceholder(__func__); }
+ (void)setDefaultPlaceholder:(nullable id)placeholder forMarker:(nullable NSBindingSelectionMarker *)marker onClass:(nonnull Class)objectClass withBinding:(nonnull NSBindingName)binding { AppKitPlaceholder(__func__); }
+ (nullable id)defaultPlaceholderForMarker:(nullable NSBindingSelectionMarker *)marker onClass:(nonnull Class)objectClass withBinding:(nonnull NSBindingName)binding { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSBackgroundExtensionView
@end

@implementation NSGlassEffectContainerView
@end

@implementation NSMediaLibraryBrowserController
+ (NSMediaLibraryBrowserController *)sharedMediaLibraryBrowserController { AppKitPlaceholder(__func__); }
- (void)togglePanel:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSTextFinder
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)performAction:(NSTextFinderAction)op { AppKitPlaceholder(__func__); }
- (BOOL)validateAction:(NSTextFinderAction)op { AppKitPlaceholder(__func__); }
- (void)cancelFindIndicator { AppKitPlaceholder(__func__); }
+ (void)drawIncrementalMatchHighlightInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)noteClientStringWillChange { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSTextInsertionIndicator
@end

@implementation NSTokenFieldCell
+ (NSTimeInterval)defaultCompletionDelay { AppKitPlaceholder(__func__); }
+ (NSCharacterSet *)defaultTokenizingCharacterSet { AppKitPlaceholder(__func__); }
@end

@implementation NSTokenField
@dynamic delegate;
+ (NSTimeInterval)defaultCompletionDelay { AppKitPlaceholder(__func__); }
+ (NSCharacterSet *)defaultTokenizingCharacterSet { AppKitPlaceholder(__func__); }
@end

@implementation NSComboButton
+ (nonnull instancetype)comboButtonWithTitle:(nonnull NSString *)title menu:(nullable NSMenu *)menu target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)comboButtonWithImage:(nonnull NSImage *)image menu:(nullable NSMenu *)menu target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)comboButtonWithTitle:(nonnull NSString *)title image:(nonnull NSImage *)image menu:(nullable NSMenu *)menu target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
@dynamic menu;
@end

@implementation NSInputManager
+ (null_unspecified NSInputManager *)currentInputManager { AppKitPlaceholder(__func__); }
+ (void)cycleToNextInputLanguage:(nullable id)sender { AppKitPlaceholder(__func__); }
+ (void)cycleToNextInputServerInLanguage:(nullable id)sender { AppKitPlaceholder(__func__); }
- (null_unspecified NSInputManager *)initWithName:(null_unspecified NSString *)inputServerName host:(null_unspecified NSString *)hostName { AppKitPlaceholder(__func__); }
- (null_unspecified NSString *)localizedInputManagerName { AppKitPlaceholder(__func__); }
- (void)markedTextAbandoned:(null_unspecified id)cli { AppKitPlaceholder(__func__); }
- (void)markedTextSelectionChanged:(NSRange)newSel client:(null_unspecified id)cli { AppKitPlaceholder(__func__); }
- (BOOL)wantsToInterpretAllKeystrokes { AppKitPlaceholder(__func__); }
- (null_unspecified NSString *)language { AppKitPlaceholder(__func__); }
- (null_unspecified NSImage *)image { AppKitPlaceholder(__func__); }
- (null_unspecified NSInputServer *)server { AppKitPlaceholder(__func__); }
- (BOOL)wantsToHandleMouseEvents { AppKitPlaceholder(__func__); }
- (BOOL)handleMouseEvent:(null_unspecified NSEvent *)mouseEvent { AppKitPlaceholder(__func__); }
- (BOOL)wantsToDelayTextChangeNotifications { AppKitPlaceholder(__func__); }
- (void)insertText:(id)string { AppKitPlaceholder(__func__); }
- (void)doCommandBySelector:(SEL)selector { AppKitPlaceholder(__func__); }
- (void)setMarkedText:(id)string selectedRange:(NSRange)selRange { AppKitPlaceholder(__func__); }
- (void)unmarkText { AppKitPlaceholder(__func__); }
- (BOOL)hasMarkedText { AppKitPlaceholder(__func__); }
- (NSInteger)conversationIdentifier { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedSubstringFromRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)markedRange { AppKitPlaceholder(__func__); }
- (NSRange)selectedRange { AppKitPlaceholder(__func__); }
- (NSRect)firstRectForCharacterRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSUInteger)characterIndexForPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSArray *)validAttributesForMarkedText { AppKitPlaceholder(__func__); }
@end

@implementation NSTableViewDiffableDataSource
- (nonnull instancetype)initWithTableView:(nonnull NSTableView *)tableView cellProvider:(nonnull NSTableViewDiffableDataSourceCellProvider)cellProvider { AppKitPlaceholder(__func__); }
- (nonnull NSDiffableDataSourceSnapshot<id,id> *)snapshot { AppKitPlaceholder(__func__); }
- (void)applySnapshot:(nonnull NSDiffableDataSourceSnapshot<id,id> *)snapshot animatingDifferences:(BOOL)animatingDifferences { AppKitPlaceholder(__func__); }
- (void)applySnapshot:(nonnull NSDiffableDataSourceSnapshot<id,id> *)snapshot animatingDifferences:(BOOL)animatingDifferences completion:(void (^ _Nullable __strong)(void))completion { AppKitPlaceholder(__func__); }
- (nullable id)itemIdentifierForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSInteger)rowForItemIdentifier:(nonnull id)identifier { AppKitPlaceholder(__func__); }
- (nullable id)sectionIdentifierForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSInteger)rowForSectionIdentifier:(nonnull id)identifier { AppKitPlaceholder(__func__); }
@end

@implementation NSInputServer
- (nonnull instancetype)initWithDelegate:(null_unspecified id)delegate name:(null_unspecified NSString *)name { AppKitPlaceholder(__func__); }
- (BOOL)mouseDownOnCharacterIndex:(NSUInteger)index atCoordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender { AppKitPlaceholder(__func__); }
- (BOOL)mouseDraggedOnCharacterIndex:(NSUInteger)index atCoordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender { AppKitPlaceholder(__func__); }
- (void)mouseUpOnCharacterIndex:(NSUInteger)index atCoordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender { AppKitPlaceholder(__func__); }
- (void)insertText:(id)string client:(id)sender { AppKitPlaceholder(__func__); }
- (void)doCommandBySelector:(SEL)selector client:(id)sender { AppKitPlaceholder(__func__); }
- (void)markedTextAbandoned:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)markedTextSelectionChanged:(NSRange)newSel client:(id)sender { AppKitPlaceholder(__func__); }
- (void)terminate:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)canBeDisabled { AppKitPlaceholder(__func__); }
- (BOOL)wantsToInterpretAllKeystrokes { AppKitPlaceholder(__func__); }
- (BOOL)wantsToHandleMouseEvents { AppKitPlaceholder(__func__); }
- (BOOL)wantsToDelayTextChangeNotifications { AppKitPlaceholder(__func__); }
- (void)inputClientBecomeActive:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)inputClientResignActive:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)inputClientEnabled:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)inputClientDisabled:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)activeConversationWillChange:(id)sender fromOldConversation:(NSInteger)oldConversation { AppKitPlaceholder(__func__); }
- (void)activeConversationChanged:(id)sender toNewConversation:(NSInteger)newConversation { AppKitPlaceholder(__func__); }
@end

@implementation NSStatusItemExpandedInterfaceSession
- (void)cancel { AppKitPlaceholder(__func__); }
@end

@implementation NSSharingServicePickerToolbarItem
@end

@implementation NSPathControlItem
@end

@implementation NSItemBadge
+ (nonnull NSItemBadge *)badgeWithCount:(NSInteger)count { AppKitPlaceholder(__func__); }
+ (nonnull NSItemBadge *)badgeWithText:(nonnull NSString *)text { AppKitPlaceholder(__func__); }
+ (nonnull NSItemBadge *)indicatorBadge { AppKitPlaceholder(__func__); }
@end

@implementation NSTintConfiguration
+ (NSTintConfiguration *)defaultTintConfiguration { AppKitPlaceholder(__func__); }
+ (NSTintConfiguration *)monochromeTintConfiguration { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)tintConfigurationWithPreferredColor:(nonnull NSColor *)color { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)tintConfigurationWithFixedColor:(nonnull NSColor *)color { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSComboBox (AppKitPlaceholders)
@end

@implementation NSDatePicker (AppKitPlaceholders)
- (NSColor *)backgroundColor { AppKitPlaceholder(__func__); }
- (void)setBackgroundColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (NSColor *)textColor { AppKitPlaceholder(__func__); }
- (void)setTextColor:(NSColor *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSDatePickerCell (AppKitPlaceholders)
- (id<NSDatePickerCellDelegate>)delegate { AppKitPlaceholder(__func__); }
- (void)setDelegate:(id<NSDatePickerCellDelegate>)value { AppKitPlaceholder(__func__); }
@end

@implementation NSImageView (AppKitPlaceholders)
- (void)addSymbolEffect:(nonnull NSSymbolEffect *)symbolEffect { AppKitPlaceholder(__func__); }
- (void)addSymbolEffect:(nonnull NSSymbolEffect *)symbolEffect options:(nonnull NSSymbolEffectOptions *)options { AppKitPlaceholder(__func__); }
- (void)addSymbolEffect:(nonnull NSSymbolEffect *)symbolEffect options:(nonnull NSSymbolEffectOptions *)options animated:(BOOL)animated { AppKitPlaceholder(__func__); }
- (void)removeSymbolEffectOfType:(nonnull NSSymbolEffect *)symbolEffect { AppKitPlaceholder(__func__); }
- (void)removeSymbolEffectOfType:(nonnull NSSymbolEffect *)symbolEffect options:(nonnull NSSymbolEffectOptions *)options { AppKitPlaceholder(__func__); }
- (void)removeSymbolEffectOfType:(nonnull NSSymbolEffect *)symbolEffect options:(nonnull NSSymbolEffectOptions *)options animated:(BOOL)animated { AppKitPlaceholder(__func__); }
- (void)removeAllSymbolEffects { AppKitPlaceholder(__func__); }
- (void)removeAllSymbolEffectsWithOptions:(nonnull NSSymbolEffectOptions *)options { AppKitPlaceholder(__func__); }
- (void)removeAllSymbolEffectsWithOptions:(nonnull NSSymbolEffectOptions *)options animated:(BOOL)animated { AppKitPlaceholder(__func__); }
- (void)setSymbolImage:(nonnull NSImage *)symbolImage withContentTransition:(nonnull NSSymbolContentTransition *)transition { AppKitPlaceholder(__func__); }
- (void)setSymbolImage:(nonnull NSImage *)symbolImage withContentTransition:(nonnull NSSymbolContentTransition *)transition options:(nonnull NSSymbolEffectOptions *)options { AppKitPlaceholder(__func__); }
@end

@implementation NSLevelIndicator (AppKitPlaceholders)
- (NSColor *)fillColor { AppKitPlaceholder(__func__); }
- (void)setFillColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (NSColor *)warningFillColor { AppKitPlaceholder(__func__); }
- (void)setWarningFillColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (NSColor *)criticalFillColor { AppKitPlaceholder(__func__); }
- (void)setCriticalFillColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (BOOL)drawsTieredCapacityLevels { AppKitPlaceholder(__func__); }
- (void)setDrawsTieredCapacityLevels:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSLevelIndicatorPlaceholderVisibility)placeholderVisibility { AppKitPlaceholder(__func__); }
- (void)setPlaceholderVisibility:(NSLevelIndicatorPlaceholderVisibility)value { AppKitPlaceholder(__func__); }
- (NSImage *)ratingImage { AppKitPlaceholder(__func__); }
- (void)setRatingImage:(NSImage *)value { AppKitPlaceholder(__func__); }
- (NSImage *)ratingPlaceholderImage { AppKitPlaceholder(__func__); }
- (void)setRatingPlaceholderImage:(NSImage *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLView (AppKitPlaceholders)
@end

@implementation NSPathCell (AppKitPlaceholders)
- (NSArray<NSString *> *)allowedTypes { AppKitPlaceholder(__func__); }
- (void)setAllowedTypes:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSRect)rectOfPathComponentCell:(nonnull NSPathComponentCell *)cell withFrame:(NSRect)frame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (nullable NSPathComponentCell *)pathComponentCellAtPoint:(NSPoint)point withFrame:(NSRect)frame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)mouseEntered:(nonnull NSEvent *)event withFrame:(NSRect)frame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)mouseExited:(nonnull NSEvent *)event withFrame:(NSRect)frame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
@end

@implementation NSPathComponentCell (AppKitPlaceholders)
@end

@implementation NSPathControl (AppKitPlaceholders)
- (BOOL)isEditable { AppKitPlaceholder(__func__); }
- (void)setEditable:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)allowedTypes { AppKitPlaceholder(__func__); }
- (void)setAllowedTypes:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSString *)placeholderString { AppKitPlaceholder(__func__); }
- (void)setPlaceholderString:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAttributedString *)placeholderAttributedString { AppKitPlaceholder(__func__); }
- (void)setPlaceholderAttributedString:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (NSPathControlItem *)clickedPathItem { AppKitPlaceholder(__func__); }
- (NSArray<NSPathControlItem *> *)pathItems { AppKitPlaceholder(__func__); }
- (void)setPathItems:(NSArray<NSPathControlItem *> *)value { AppKitPlaceholder(__func__); }
- (void)setDraggingSourceOperationMask:(NSDragOperation)mask forLocal:(BOOL)isLocal { AppKitPlaceholder(__func__); }
@end

@implementation NSPopUpButtonCell (AppKitPlaceholders)
@end

@implementation NSProgressIndicator (AppKitPlaceholders)
- (NSTimeInterval)animationDelay { AppKitPlaceholder(__func__); }
- (void)setAnimationDelay:(NSTimeInterval)delay { AppKitPlaceholder(__func__); }
- (void)animate:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSControlTint)controlTint { AppKitPlaceholder(__func__); }
- (void)setControlTint:(NSControlTint)value { AppKitPlaceholder(__func__); }
@end

@implementation NSSavePanel (AppKitPlaceholders)
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
@end

@implementation NSSearchField (AppKitPlaceholders)
- (NSRect)rectForSearchTextWhenCentered:(BOOL)isCentered { AppKitPlaceholder(__func__); }
- (NSRect)rectForSearchButtonWhenCentered:(BOOL)isCentered { AppKitPlaceholder(__func__); }
- (NSRect)rectForCancelButtonWhenCentered:(BOOL)isCentered { AppKitPlaceholder(__func__); }
- (BOOL)centersPlaceholder { AppKitPlaceholder(__func__); }
- (void)setCentersPlaceholder:(BOOL)value { AppKitPlaceholder(__func__); }
@end

@implementation NSSearchFieldCell (AppKitPlaceholders)
- (void)resetSearchButtonCell { AppKitPlaceholder(__func__); }
- (void)resetCancelButtonCell { AppKitPlaceholder(__func__); }
@end

@implementation NSSet (AppKitPlaceholders)
+ (nonnull instancetype)setWithCollectionViewIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)setWithCollectionViewIndexPaths:(nonnull NSArray<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)enumerateIndexPathsWithOptions:(NSEnumerationOptions)opts usingBlock:(nonnull void (^)(NSIndexPath * _Nonnull __strong, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
@end

@implementation NSCell (AppKitProtocolStubs)
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
@end

@implementation NSFont (AppKitProtocolStubs)
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSGridCell (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSGridColumn (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSGridRow (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSLayoutManager (AppKitProtocolStubs)
- (nonnull NSAttributedString *)attributedString { AppKitPlaceholder(__func__); }
- (NSUInteger)layoutOptions { AppKitPlaceholder(__func__); }
@end

@implementation NSMenu (AppKitProtocolStubs)
- (NSAppearance *)appearance { AppKitPlaceholder(__func__); }
- (void)setAppearance:(NSAppearance *)value { AppKitPlaceholder(__func__); }
- (NSAppearance *)effectiveAppearance { AppKitPlaceholder(__func__); }
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
@end

@implementation NSParagraphStyle (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSSplitViewItem (AppKitProtocolStubs)
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSTabViewItem (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSTextAttachment (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
- (nullable NSImage *)imageForBounds:(CGRect)imageBounds textContainer:(nullable NSTextContainer *)textContainer characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (CGRect)attachmentBoundsForTextContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)lineFrag glyphPosition:(CGPoint)position characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (nullable NSImage *)imageForBounds:(CGRect)bounds attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes location:(nonnull id<NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer { AppKitPlaceholder(__func__); }
- (CGRect)attachmentBoundsForAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes location:(nonnull id<NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)proposedLineFragment position:(CGPoint)position { AppKitPlaceholder(__func__); }
- (nullable NSTextAttachmentViewProvider *)viewProviderForParentView:(nullable NSView *)parentView location:(nonnull id<NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer { AppKitPlaceholder(__func__); }
@end

@implementation NSTextContainer (AppKitProtocolStubs)
- (NSTextLayoutOrientation)layoutOrientation { AppKitPlaceholder(__func__); }
@end

@implementation NSTextContentManager (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
- (nullable id<NSTextLocation>)enumerateTextElementsFromLocation:(nullable id<NSTextLocation>)textLocation options:(NSTextContentManagerEnumerationOptions)options usingBlock:(nonnull BOOL (^)(NSTextElement * _Nonnull __strong))block { AppKitPlaceholder(__func__); }
- (void)replaceContentsInRange:(nonnull NSTextRange *)range withTextElements:(nullable NSArray<NSTextElement *> *)textElements { AppKitPlaceholder(__func__); }
- (void)synchronizeToBackingStore:(nullable void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSTextLayoutManager (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
- (void)enumerateSubstringsFromLocation:(nonnull id<NSTextLocation>)location options:(NSStringEnumerationOptions)options usingBlock:(nonnull void (^)(NSString * _Nullable __strong, NSTextRange * _Nonnull __strong, NSTextRange * _Nullable __strong, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
- (nullable NSTextRange *)textRangeForSelectionGranularity:(NSTextSelectionGranularity)selectionGranularity enclosingLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (nullable id<NSTextLocation>)locationFromLocation:(nonnull id<NSTextLocation>)location withOffset:(NSInteger)offset { AppKitPlaceholder(__func__); }
- (NSInteger)offsetFromLocation:(nonnull id<NSTextLocation>)from toLocation:(nonnull id<NSTextLocation>)to { AppKitPlaceholder(__func__); }
- (NSTextSelectionNavigationWritingDirection)baseWritingDirectionAtLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (void)enumerateCaretOffsetsInLineFragmentAtLocation:(nonnull id<NSTextLocation>)location usingBlock:(nonnull void (^)(CGFloat, id<NSTextLocation> _Nonnull __strong, BOOL, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
- (nullable NSTextRange *)lineFragmentRangeForPoint:(CGPoint)point inContainerAtLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
@end

@implementation NSTextTab (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSTrackingArea (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSTextContentStorage (AppKitProtocolStubs)
- (void)processEditingForTextStorage:(nonnull NSTextStorage *)textStorage edited:(NSTextStorageEditActions)editMask range:(NSRange)newCharRange changeInLength:(NSInteger)delta invalidatedRange:(NSRange)invalidatedCharRange { AppKitPlaceholder(__func__); }
- (void)performEditingTransactionForTextStorage:(nonnull NSTextStorage *)textStorage usingBlock:(nonnull void (^)(void))transaction { AppKitPlaceholder(__func__); }
@end

@implementation NSPageController (AppKitProtocolStubs)
- (nonnull instancetype)animator { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
@end

@implementation NSSplitViewItemAccessoryViewController (AppKitProtocolStubs)
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
@end

@implementation NSText (AppKitProtocolStubs)
- (void)changeSpelling:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)ignoreSpelling:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSButton (AppKitProtocolStubs)
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

@implementation NSMatrix (AppKitProtocolStubs)
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

@implementation NSTextField (AppKitProtocolStubs)
- (NSTextContentType)contentType { AppKitPlaceholder(__func__); }
- (void)setContentType:(NSTextContentType)value { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

@implementation NSTextView (AppKitProtocolStubs)
- (NSDragOperation)draggingSession:(nonnull NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context { AppKitPlaceholder(__func__); }
- (NSTextContentType)contentType { AppKitPlaceholder(__func__); }
- (void)setContentType:(NSTextContentType)value { AppKitPlaceholder(__func__); }
- (void)setMarkedText:(id)string selectedRange:(NSRange)selRange { AppKitPlaceholder(__func__); }
- (NSInteger)conversationIdentifier { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedSubstringFromRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRect)firstRectForCharacterRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

#endif
