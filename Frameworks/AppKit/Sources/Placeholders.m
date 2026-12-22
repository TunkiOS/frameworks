// Placeholder bodies for AppKitPlaceholders.h. Written by Scripts/appkit-placeholders.py.
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <AppKit/AppKitPlaceholders.h>

__attribute__((noreturn)) static void AppKitPlaceholder(const char *name) {
    fprintf(stderr, "AppKit: %s is not implemented\n", name);
    abort();
}

void NSDrawWhiteBezel( NSRect rect, NSRect clipRect) { AppKitPlaceholder(__func__); }
void NSDrawButton( NSRect rect, NSRect clipRect) { AppKitPlaceholder(__func__); }
NSColor * _Nullable NSReadPixel( NSPoint passedPoint) { AppKitPlaceholder(__func__); }
void NSDrawBitmap( NSRect rect, NSInteger width, NSInteger height, NSInteger bps, NSInteger spp, NSInteger bpp, NSInteger bpr, BOOL isPlanar, BOOL hasAlpha, NSColorSpaceName _Nonnull colorSpaceName, const unsigned char *const _Nullable data[5]) { AppKitPlaceholder(__func__); }
void NSHighlightRect( NSRect rect) { AppKitPlaceholder(__func__); }
NSInteger NSGetWindowServerMemory( NSInteger context, NSInteger * _Nonnull virtualMemory, NSInteger * _Nonnull windowBackingMemory, NSString * _Nonnull __autoreleasing * _Nonnull windowDumpString) { AppKitPlaceholder(__func__); }
NSRect NSDrawColorTiledRects( NSRect boundsRect, NSRect clipRect, const NSRectEdge * _Nonnull sides, NSColor * _Nonnull __autoreleasing * _Nonnull colors, NSInteger count) { AppKitPlaceholder(__func__); }
void NSDrawDarkBezel( NSRect rect, NSRect clipRect) { AppKitPlaceholder(__func__); }
void NSDottedFrameRect( NSRect rect) { AppKitPlaceholder(__func__); }
void NSCountWindowsForContext( NSInteger context, NSInteger * _Nonnull count) { AppKitPlaceholder(__func__); }
void NSWindowListForContext( NSInteger context, NSInteger size, NSInteger list[]) { AppKitPlaceholder(__func__); }
void NSCopyBits( NSInteger srcGState, NSRect srcRect, NSPoint destPoint) { AppKitPlaceholder(__func__); }
NSPasteboardType _Nullable NSCreateFilenamePboardType( NSString * _Nonnull fileType) { AppKitPlaceholder(__func__); }
NSString * _Nullable NSGetFileType( NSPasteboardType _Nonnull pboardType) { AppKitPlaceholder(__func__); }
NSArray<NSString *> * _Nullable NSGetFileTypes( NSArray<NSPasteboardType> * _Nonnull pboardTypes) { AppKitPlaceholder(__func__); }
void NSDrawThreePartImage( NSRect frame, NSImage * _Nullable startCap, NSImage * _Nullable centerFill, NSImage * _Nullable endCap, BOOL vertical, NSCompositingOperation op, CGFloat alphaFraction, BOOL flipped) { AppKitPlaceholder(__func__); }
void NSDrawNinePartImage( NSRect frame, NSImage * _Nullable topLeftCorner, NSImage * _Nullable topEdgeFill, NSImage * _Nullable topRightCorner, NSImage * _Nullable leftEdgeFill, NSImage * _Nullable centerFill, NSImage * _Nullable rightEdgeFill, NSImage * _Nullable bottomLeftCorner, NSImage * _Nullable bottomEdgeFill, NSImage * _Nullable bottomRightCorner, NSCompositingOperation op, CGFloat alphaFraction, BOOL flipped) { AppKitPlaceholder(__func__); }
BOOL NSIsControllerMarker( id _Nullable object) { AppKitPlaceholder(__func__); }
BOOL NSShowsServicesMenuItem( NSString * _Nonnull itemName) { AppKitPlaceholder(__func__); }
NSInteger NSSetShowsServicesMenuItem( NSString * _Nonnull itemName, BOOL enabled) { AppKitPlaceholder(__func__); }
void NSRegisterServicesProvider( id _Nullable provider, NSServiceProviderName _Nonnull name) { AppKitPlaceholder(__func__); }
void NSUnregisterServicesProvider( NSServiceProviderName _Nonnull name) { AppKitPlaceholder(__func__); }
NSInteger NSConvertGlyphsToPackedGlyphs( NSGlyph * _Nonnull glBuf, NSInteger count, NSMultibyteGlyphPacking packing, char * _Nonnull packedGlyphs) { AppKitPlaceholder(__func__); }
NSDictionary<NSString *,id> * _Nonnull _NSDictionaryOfVariableBindings( NSString * _Nonnull commaSeparatedKeysString, id _Nullable firstValue, ...) { AppKitPlaceholder(__func__); }
NSInterfaceStyle NSInterfaceStyleForKey( NSString *key, NSResponder *responder) { AppKitPlaceholder(__func__); }

@implementation NSBindingSelectionMarker
+ (NSBindingSelectionMarker *)multipleValuesSelectionMarker { AppKitPlaceholder(__func__); }
+ (NSBindingSelectionMarker *)noSelectionMarker { AppKitPlaceholder(__func__); }
+ (NSBindingSelectionMarker *)notApplicableSelectionMarker { AppKitPlaceholder(__func__); }
+ (void)setDefaultPlaceholder:(nullable id)placeholder forMarker:(nullable NSBindingSelectionMarker *)marker onClass:(nonnull Class)objectClass withBinding:(nonnull NSBindingName)binding { AppKitPlaceholder(__func__); }
+ (nullable id)defaultPlaceholderForMarker:(nullable NSBindingSelectionMarker *)marker onClass:(nonnull Class)objectClass withBinding:(nonnull NSBindingName)binding { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSPreviewRepresentingActivityItem
- (nonnull instancetype)initWithItem:(nonnull id)item title:(nullable NSString *)title image:(nullable NSImage *)image icon:(nullable NSImage *)icon { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithItem:(nonnull id)item title:(nullable NSString *)title imageProvider:(nullable NSItemProvider *)imageProvider iconProvider:(nullable NSItemProvider *)iconProvider { AppKitPlaceholder(__func__); }
- (id)item { AppKitPlaceholder(__func__); }
@end

@implementation NSBackgroundExtensionView
@end

@implementation NSCollectionViewItem
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewUpdateItem
@end

@implementation NSCollectionViewLayoutInvalidationContext
- (void)invalidateItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)invalidateSupplementaryElementsOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)invalidateDecorationElementsOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind atIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewFlowLayoutInvalidationContext
@end

@implementation NSCollectionViewCompositionalLayoutConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewCompositionalLayout
- (nonnull instancetype)initWithSection:(nonnull NSCollectionLayoutSection *)section { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithSection:(nonnull NSCollectionLayoutSection *)section configuration:(nonnull NSCollectionViewCompositionalLayoutConfiguration *)configuration { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithSectionProvider:(nonnull NSCollectionViewCompositionalLayoutSectionProvider)sectionProvider { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithSectionProvider:(nonnull NSCollectionViewCompositionalLayoutSectionProvider)sectionProvider configuration:(nonnull NSCollectionViewCompositionalLayoutConfiguration *)configuration { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutSection
+ (nonnull instancetype)sectionWithGroup:(nonnull NSCollectionLayoutGroup *)group { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutItem
+ (nonnull instancetype)itemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)itemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize supplementaryItems:(nonnull NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutGroupCustomItem
+ (nonnull instancetype)customItemWithFrame:(NSRect)frame { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)customItemWithFrame:(NSRect)frame zIndex:(NSInteger)zIndex { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutGroup
+ (nonnull instancetype)horizontalGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize subitem:(nonnull NSCollectionLayoutItem *)subitem count:(NSInteger)count { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)horizontalGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize subitems:(nonnull NSArray<NSCollectionLayoutItem *> *)subitems { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)verticalGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize subitem:(nonnull NSCollectionLayoutItem *)subitem count:(NSInteger)count { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)verticalGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize subitems:(nonnull NSArray<NSCollectionLayoutItem *> *)subitems { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)customGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize itemProvider:(nonnull NSCollectionLayoutGroupCustomItemProvider)itemProvider { AppKitPlaceholder(__func__); }
- (nonnull NSString *)visualDescription { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutDimension
+ (nonnull instancetype)fractionalWidthDimension:(CGFloat)fractionalWidth { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)fractionalHeightDimension:(CGFloat)fractionalHeight { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)absoluteDimension:(CGFloat)absoluteDimension { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)estimatedDimension:(CGFloat)estimatedDimension { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutSize
+ (nonnull instancetype)sizeWithWidthDimension:(nonnull NSCollectionLayoutDimension *)width heightDimension:(nonnull NSCollectionLayoutDimension *)height { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutSpacing
+ (nonnull instancetype)flexibleSpacing:(CGFloat)flexibleSpacing { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)fixedSpacing:(CGFloat)fixedSpacing { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutEdgeSpacing
+ (nonnull instancetype)spacingForLeading:(nullable NSCollectionLayoutSpacing *)leading top:(nullable NSCollectionLayoutSpacing *)top trailing:(nullable NSCollectionLayoutSpacing *)trailing bottom:(nullable NSCollectionLayoutSpacing *)bottom { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutSupplementaryItem
+ (nonnull instancetype)supplementaryItemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize elementKind:(nonnull NSString *)elementKind containerAnchor:(nonnull NSCollectionLayoutAnchor *)containerAnchor { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)supplementaryItemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize elementKind:(nonnull NSString *)elementKind containerAnchor:(nonnull NSCollectionLayoutAnchor *)containerAnchor itemAnchor:(nonnull NSCollectionLayoutAnchor *)itemAnchor { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutBoundarySupplementaryItem
+ (nonnull instancetype)boundarySupplementaryItemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize elementKind:(nonnull NSString *)elementKind alignment:(NSRectAlignment)alignment { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)boundarySupplementaryItemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize elementKind:(nonnull NSString *)elementKind alignment:(NSRectAlignment)alignment absoluteOffset:(NSPoint)absoluteOffset { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutDecorationItem
+ (nonnull instancetype)backgroundDecorationItemWithElementKind:(nonnull NSString *)elementKind { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutAnchor
+ (nonnull instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges absoluteOffset:(NSPoint)absoluteOffset { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges fractionalOffset:(NSPoint)fractionalOffset { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewTransitionLayout
- (nonnull instancetype)initWithCurrentLayout:(nonnull NSCollectionViewLayout *)currentLayout nextLayout:(nonnull NSCollectionViewLayout *)newLayout { AppKitPlaceholder(__func__); }
- (void)updateValue:(CGFloat)value forAnimatedKey:(nonnull NSCollectionViewTransitionLayoutAnimatedKey)key { AppKitPlaceholder(__func__); }
- (CGFloat)valueForAnimatedKey:(nonnull NSCollectionViewTransitionLayoutAnimatedKey)key { AppKitPlaceholder(__func__); }
@end

@implementation NSColorSampler
- (void)showSamplerWithSelectionHandler:(nonnull void (^)(NSColor * _Nullable __strong))selectionHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSGlassEffectContainerView
@end

@implementation NSMenuItemBadge
+ (nonnull instancetype)updatesWithCount:(NSInteger)itemCount __attribute__((swift_name("updates(count:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)newItemsWithCount:(NSInteger)itemCount __attribute__((swift_name("newItems(count:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)alertsWithCount:(NSInteger)itemCount __attribute__((swift_name("alerts(count:)"))) { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCount:(NSInteger)itemCount type:(NSMenuItemBadgeType)type { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCount:(NSInteger)itemCount __attribute__((swift_name("init(count:)"))) { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithString:(nonnull NSString *)string __attribute__((swift_name("init(string:)"))) { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSColorPicker
- (nullable instancetype)initWithPickerMask:(NSUInteger)mask colorPanel:(nonnull NSColorPanel *)owningColorPanel { AppKitPlaceholder(__func__); }
- (void)insertNewButtonImage:(nonnull NSImage *)newButtonImage in:(nonnull NSButtonCell *)buttonCell { AppKitPlaceholder(__func__); }
- (void)viewSizeChanged:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)attachColorList:(nonnull NSColorList *)colorList { AppKitPlaceholder(__func__); }
- (void)detachColorList:(nonnull NSColorList *)colorList { AppKitPlaceholder(__func__); }
- (void)setMode:(NSColorPanelMode)mode { AppKitPlaceholder(__func__); }
- (void)alphaControlAddedOrRemoved:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSFilePromiseReceiver
+ (NSArray<NSString *> *)readableDraggedTypes { AppKitPlaceholder(__func__); }
- (void)receivePromisedFilesAtDestination:(nonnull NSURL *)destinationDir options:(nonnull NSDictionary *)options operationQueue:(nonnull NSOperationQueue *)operationQueue reader:(nonnull void (^)(NSURL * _Nonnull __strong, NSError * _Nullable __strong))reader { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)readableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
@end

@implementation NSPDFInfo
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSPDFPanel
+ (nonnull NSPDFPanel *)panel { AppKitPlaceholder(__func__); }
- (void)beginSheetWithPDFInfo:(nonnull NSPDFInfo *)pdfInfo modalForWindow:(nullable NSWindow *)docWindow completionHandler:(nonnull void (^)(NSInteger))completionHandler { AppKitPlaceholder(__func__); }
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

@implementation NSSharingCollaborationModeRestriction
- (nonnull instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(nonnull NSString *)alertTitle alertMessage:(nonnull NSString *)alertMessage { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(nonnull NSString *)alertTitle alertMessage:(nonnull NSString *)alertMessage alertDismissButtonTitle:(nonnull NSString *)alertDismissButtonTitle { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(nonnull NSString *)alertTitle alertMessage:(nonnull NSString *)alertMessage alertDismissButtonTitle:(nonnull NSString *)alertDismissButtonTitle alertRecoverySuggestionButtonTitle:(nonnull NSString *)alertRecoverySuggestionButtonTitle alertRecoverySuggestionButtonLaunchURL:(nonnull NSURL *)alertRecoverySuggestionButtonLaunchURL { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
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

@implementation NSTableViewRowAction
+ (nonnull instancetype)rowActionWithStyle:(NSTableViewRowActionStyle)style title:(nonnull NSString *)title handler:(nonnull void (^)(NSTableViewRowAction * _Nonnull __strong, NSInteger))handler { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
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

@implementation NSPICTImageRep
+ (nullable instancetype)imageRepWithData:(nonnull NSData *)pictData { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)pictData { AppKitPlaceholder(__func__); }
@end

@implementation NSStatusItemExpandedInterfaceSession
- (void)cancel { AppKitPlaceholder(__func__); }
@end

@implementation NSMovie
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithMovie:(nonnull QTMovie *)movie { AppKitPlaceholder(__func__); }
- (nullable QTMovie *)QTMovie { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLLayer
- (nonnull NSOpenGLPixelFormat *)openGLPixelFormatForDisplayMask:(uint32_t)mask { AppKitPlaceholder(__func__); }
- (nonnull NSOpenGLContext *)openGLContextForPixelFormat:(nonnull NSOpenGLPixelFormat *)pixelFormat { AppKitPlaceholder(__func__); }
- (BOOL)canDrawInOpenGLContext:(nonnull NSOpenGLContext *)context pixelFormat:(nonnull NSOpenGLPixelFormat *)pixelFormat forLayerTime:(CFTimeInterval)t displayTime:(nonnull const CVTimeStamp *)ts { AppKitPlaceholder(__func__); }
- (void)drawInOpenGLContext:(nonnull NSOpenGLContext *)context pixelFormat:(nonnull NSOpenGLPixelFormat *)pixelFormat forLayerTime:(CFTimeInterval)t displayTime:(nonnull const CVTimeStamp *)ts { AppKitPlaceholder(__func__); }
@end

@implementation NSSharingServicePickerToolbarItem
@end

@implementation NSDictionaryControllerKeyValuePair
@end

@implementation NSDictionaryController
@end

@implementation NSPersistentDocument
- (BOOL)configurePersistentStoreCoordinatorForURL:(nonnull NSURL *)url ofType:(nonnull NSString *)fileType modelConfiguration:(nullable NSString *)configuration storeOptions:(nullable NSDictionary<NSString *,id> *)storeOptions error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (nonnull NSString *)persistentStoreTypeForFileType:(nonnull NSString *)fileType { AppKitPlaceholder(__func__); }
@end

@implementation NSRuleEditor
- (void)reloadCriteria { AppKitPlaceholder(__func__); }
- (void)reloadPredicate { AppKitPlaceholder(__func__); }
- (nullable NSPredicate *)predicateForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (nonnull NSIndexSet *)subrowIndexesForRow:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (nonnull NSArray *)criteriaForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (nonnull NSArray *)displayValuesForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSInteger)rowForDisplayValue:(nonnull id)displayValue { AppKitPlaceholder(__func__); }
- (NSRuleEditorRowType)rowTypeForRow:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (NSInteger)parentRowForRow:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (void)addRow:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)insertRowAtIndex:(NSInteger)rowIndex withType:(NSRuleEditorRowType)rowType asSubrowOfRow:(NSInteger)parentRow animate:(BOOL)shouldAnimate { AppKitPlaceholder(__func__); }
- (void)setCriteria:(nonnull NSArray *)criteria andDisplayValues:(nonnull NSArray *)values forRowAtIndex:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (void)removeRowAtIndex:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (void)removeRowsAtIndexes:(nonnull NSIndexSet *)rowIndexes includeSubrows:(BOOL)includeSubrows { AppKitPlaceholder(__func__); }
- (void)selectRowIndexes:(nonnull NSIndexSet *)indexes byExtendingSelection:(BOOL)extend { AppKitPlaceholder(__func__); }
@end

@implementation NSPredicateEditor
@end

@implementation NSPredicateEditorRowTemplate
- (double)matchForPredicate:(nonnull NSPredicate *)predicate { AppKitPlaceholder(__func__); }
- (void)setPredicate:(nonnull NSPredicate *)predicate { AppKitPlaceholder(__func__); }
- (nonnull NSPredicate *)predicateWithSubpredicates:(nullable NSArray<NSPredicate *> *)subpredicates { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSPredicate *> *)displayableSubpredicatesOfPredicate:(nonnull NSPredicate *)predicate { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithLeftExpressions:(nonnull NSArray<NSExpression *> *)leftExpressions rightExpressions:(nonnull NSArray<NSExpression *> *)rightExpressions modifier:(NSComparisonPredicateModifier)modifier operators:(nonnull NSArray<NSNumber *> *)operators options:(NSUInteger)options { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithLeftExpressions:(nonnull NSArray<NSExpression *> *)leftExpressions rightExpressionAttributeType:(NSAttributeType)attributeType modifier:(NSComparisonPredicateModifier)modifier operators:(nonnull NSArray<NSNumber *> *)operators options:(NSUInteger)options { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCompoundTypes:(nonnull NSArray<NSNumber *> *)compoundTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPredicateEditorRowTemplate *> *)templatesWithAttributeKeyPaths:(nonnull NSArray<NSString *> *)keyPaths inEntityDescription:(nonnull NSEntityDescription *)entityDescription { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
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

@implementation CIColor (AppKitPlaceholders)
- (nullable instancetype)initWithColor:(nonnull NSColor *)color { AppKitPlaceholder(__func__); }
@end

@implementation CIImage (AppKitPlaceholders)
- (nullable instancetype)initWithBitmapImageRep:(nonnull NSBitmapImageRep *)bitmapImageRep { AppKitPlaceholder(__func__); }
- (void)drawInRect:(NSRect)rect fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta { AppKitPlaceholder(__func__); }
- (void)drawAtPoint:(NSPoint)point fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta { AppKitPlaceholder(__func__); }
@end

@implementation NSAppleScript (AppKitPlaceholders)
- (NSAttributedString *)richTextSource { AppKitPlaceholder(__func__); }
@end

@implementation NSBezierPath (AppKitPlaceholders)
+ (nonnull NSBezierPath *)bezierPathWithCGPath:(nonnull CGPathRef)cgPath { AppKitPlaceholder(__func__); }
+ (void)drawPackedGlyphs:(nonnull const char *)packedGlyphs atPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (void)relativeCurveToPoint:(NSPoint)endPoint controlPoint:(NSPoint)controlPoint { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithCGGlyph:(CGGlyph)glyph inFont:(nonnull NSFont *)font { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithCGGlyphs:(nonnull const CGGlyph *)glyphs count:(NSInteger)count inFont:(nonnull NSFont *)font { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithGlyph:(NSGlyph)glyph inFont:(nonnull NSFont *)font { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithGlyphs:(nonnull NSGlyph *)glyphs count:(NSInteger)count inFont:(nonnull NSFont *)font { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithPackedGlyphs:(nonnull const char *)packedGlyphs { AppKitPlaceholder(__func__); }
@end

@implementation NSBitmapImageRep (AppKitPlaceholders)
- (nonnull instancetype)initWithCIImage:(nonnull CIImage *)ciImage { AppKitPlaceholder(__func__); }
- (void)getCompression:(nullable NSTIFFCompression *)compression factor:(nullable float *)factor { AppKitPlaceholder(__func__); }
- (void)setCompression:(NSTIFFCompression)compression factor:(float)factor { AppKitPlaceholder(__func__); }
- (nullable NSData *)TIFFRepresentationUsingCompression:(NSTIFFCompression)comp factor:(float)factor { AppKitPlaceholder(__func__); }
+ (nullable NSData *)TIFFRepresentationOfImageRepsInArray:(nonnull NSArray<NSImageRep *> *)array { AppKitPlaceholder(__func__); }
+ (nullable NSData *)TIFFRepresentationOfImageRepsInArray:(nonnull NSArray<NSImageRep *> *)array usingCompression:(NSTIFFCompression)comp factor:(float)factor { AppKitPlaceholder(__func__); }
+ (void)getTIFFCompressionTypes:(const NSTIFFCompression * _Nullable * _Nonnull)list count:(nonnull NSInteger *)numTypes { AppKitPlaceholder(__func__); }
+ (nullable NSString *)localizedNameForTIFFCompressionType:(NSTIFFCompression)compression { AppKitPlaceholder(__func__); }
- (BOOL)canBeCompressedUsing:(NSTIFFCompression)compression { AppKitPlaceholder(__func__); }
- (void)colorizeByMappingGray:(CGFloat)midPoint toColor:(nullable NSColor *)midPointColor blackMapping:(nullable NSColor *)shadowColor whiteMapping:(nullable NSColor *)lightColor { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initForIncrementalLoad { AppKitPlaceholder(__func__); }
- (NSInteger)incrementalLoadFromData:(nonnull NSData *)data complete:(BOOL)complete { AppKitPlaceholder(__func__); }
- (nullable NSBitmapImageRep *)bitmapImageRepByConvertingToColorSpace:(nonnull NSColorSpace *)targetSpace renderingIntent:(NSColorRenderingIntent)renderingIntent { AppKitPlaceholder(__func__); }
- (nullable NSBitmapImageRep *)bitmapImageRepByRetaggingWithColorSpace:(nonnull NSColorSpace *)newSpace { AppKitPlaceholder(__func__); }
+ (nullable NSData *)representationOfImageRepsInArray:(nonnull NSArray<NSImageRep *> *)imageReps usingType:(NSBitmapImageFileType)storageType properties:(nonnull NSDictionary<NSBitmapImageRepPropertyKey,id> *)properties { AppKitPlaceholder(__func__); }
- (void)setProperty:(nonnull NSBitmapImageRepPropertyKey)property withValue:(nullable id)value { AppKitPlaceholder(__func__); }
- (nullable id)valueForProperty:(nonnull NSBitmapImageRepPropertyKey)property { AppKitPlaceholder(__func__); }
@end

@implementation NSBrowser (AppKitPlaceholders)
- (BOOL)isLoaded { AppKitPlaceholder(__func__); }
- (BOOL)reusesColumns { AppKitPlaceholder(__func__); }
- (void)setReusesColumns:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)autohidesScroller { AppKitPlaceholder(__func__); }
- (void)setAutohidesScroller:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsBranchSelection { AppKitPlaceholder(__func__); }
- (void)setAllowsBranchSelection:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)takesTitleFromPreviousColumn { AppKitPlaceholder(__func__); }
- (void)setTakesTitleFromPreviousColumn:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)sendsActionOnArrowKeys { AppKitPlaceholder(__func__); }
- (void)setSendsActionOnArrowKeys:(BOOL)value { AppKitPlaceholder(__func__); }
- (nullable id)itemAtIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nullable id)itemAtRow:(NSInteger)row inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (nonnull NSIndexPath *)indexPathForColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (BOOL)isLeafItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (void)reloadDataForRowIndexes:(nonnull NSIndexSet *)rowIndexes inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (nullable id)parentForItemsInColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)scrollRowToVisible:(NSInteger)row inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (nonnull NSString *)pathToColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (NSInteger)clickedColumn { AppKitPlaceholder(__func__); }
- (NSInteger)clickedRow { AppKitPlaceholder(__func__); }
- (nullable id)selectedCellInColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (NSArray<NSCell *> *)selectedCells { AppKitPlaceholder(__func__); }
- (NSIndexPath *)selectionIndexPath { AppKitPlaceholder(__func__); }
- (void)setSelectionIndexPath:(NSIndexPath *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSIndexPath *> *)selectionIndexPaths { AppKitPlaceholder(__func__); }
- (void)setSelectionIndexPaths:(NSArray<NSIndexPath *> *)value { AppKitPlaceholder(__func__); }
- (void)selectRowIndexes:(nonnull NSIndexSet *)indexes inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (nullable NSIndexSet *)selectedRowIndexesInColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)scrollColumnsRightBy:(NSInteger)shiftAmount { AppKitPlaceholder(__func__); }
- (void)scrollColumnsLeftBy:(NSInteger)shiftAmount { AppKitPlaceholder(__func__); }
- (void)addColumn { AppKitPlaceholder(__func__); }
- (nullable id)loadedCellAtRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (void)selectAll:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)doClick:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)doDoubleClick:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)sendAction { AppKitPlaceholder(__func__); }
- (NSRect)titleFrameOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)drawTitleOfColumn:(NSInteger)column inRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (CGFloat)titleHeight { AppKitPlaceholder(__func__); }
- (NSRect)frameOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (NSRect)frameOfInsideOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (NSRect)frameOfRow:(NSInteger)row inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (BOOL)getRow:(nullable NSInteger *)row column:(nullable NSInteger *)column forPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (CGFloat)columnWidthForColumnContentWidth:(CGFloat)columnContentWidth { AppKitPlaceholder(__func__); }
- (CGFloat)columnContentWidthForColumnWidth:(CGFloat)columnWidth { AppKitPlaceholder(__func__); }
- (NSBrowserColumnResizingType)columnResizingType { AppKitPlaceholder(__func__); }
- (void)setColumnResizingType:(NSBrowserColumnResizingType)value { AppKitPlaceholder(__func__); }
- (BOOL)prefersAllColumnUserResizing { AppKitPlaceholder(__func__); }
- (void)setPrefersAllColumnUserResizing:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)setWidth:(CGFloat)columnWidth ofColumn:(NSInteger)columnIndex { AppKitPlaceholder(__func__); }
- (CGFloat)widthOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (CGFloat)rowHeight { AppKitPlaceholder(__func__); }
- (void)setRowHeight:(CGFloat)value { AppKitPlaceholder(__func__); }
- (void)noteHeightOfRowsWithIndexesChanged:(nonnull NSIndexSet *)indexSet inColumn:(NSInteger)columnIndex { AppKitPlaceholder(__func__); }
- (void)setDefaultColumnWidth:(CGFloat)columnWidth { AppKitPlaceholder(__func__); }
- (CGFloat)defaultColumnWidth { AppKitPlaceholder(__func__); }
- (NSBrowserColumnsAutosaveName)columnsAutosaveName { AppKitPlaceholder(__func__); }
- (void)setColumnsAutosaveName:(NSBrowserColumnsAutosaveName)value { AppKitPlaceholder(__func__); }
+ (void)removeSavedColumnsWithAutosaveName:(nonnull NSBrowserColumnsAutosaveName)name { AppKitPlaceholder(__func__); }
- (BOOL)canDragRowsWithIndexes:(nonnull NSIndexSet *)rowIndexes inColumn:(NSInteger)column withEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (nullable NSImage *)draggingImageForRowsWithIndexes:(nonnull NSIndexSet *)rowIndexes inColumn:(NSInteger)column withEvent:(nonnull NSEvent *)event offset:(nullable NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
- (void)setDraggingSourceOperationMask:(NSDragOperation)mask forLocal:(BOOL)isLocal { AppKitPlaceholder(__func__); }
- (BOOL)allowsTypeSelect { AppKitPlaceholder(__func__); }
- (void)setAllowsTypeSelect:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSColor *)backgroundColor { AppKitPlaceholder(__func__); }
- (void)setBackgroundColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (void)editItemAtIndexPath:(nonnull NSIndexPath *)indexPath withEvent:(nullable NSEvent *)event select:(BOOL)select { AppKitPlaceholder(__func__); }
- (void)setAcceptsArrowKeys:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)acceptsArrowKeys { AppKitPlaceholder(__func__); }
- (void)displayColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)displayAllColumns { AppKitPlaceholder(__func__); }
- (void)scrollViaScroller:(null_unspecified NSScroller *)sender { AppKitPlaceholder(__func__); }
- (void)updateScroller { AppKitPlaceholder(__func__); }
- (void)setMatrixClass:(nonnull Class)factoryId { AppKitPlaceholder(__func__); }
- (nonnull Class)matrixClass { AppKitPlaceholder(__func__); }
- (NSInteger)columnOfMatrix:(nonnull NSMatrix *)matrix { AppKitPlaceholder(__func__); }
- (nullable NSMatrix *)matrixInColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
@end

@implementation NSBrowserCell (AppKitPlaceholders)
- (nullable NSColor *)highlightColorInView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
@end

@implementation NSBundle (AppKitPlaceholders)
- (nullable NSAttributedString *)contextHelpForKey:(nonnull NSHelpManagerContextHelpKey)key { AppKitPlaceholder(__func__); }
- (nullable NSString *)pathForImageResource:(nonnull NSImageName)name { AppKitPlaceholder(__func__); }
- (nullable NSURL *)URLForImageResource:(nonnull NSImageName)name { AppKitPlaceholder(__func__); }
@end

@implementation NSCoder (AppKitPlaceholders)
- (null_unspecified NSColor *)decodeNXColor { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionView (AppKitPlaceholders)
- (id<NSCollectionViewPrefetching>)prefetchDataSource { AppKitPlaceholder(__func__); }
- (void)setPrefetchDataSource:(id<NSCollectionViewPrefetching>)value { AppKitPlaceholder(__func__); }
- (BOOL)isFirstResponder { AppKitPlaceholder(__func__); }
- (void)registerNib:(nullable NSNib *)nib forSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)kind withIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (nullable NSView<NSCollectionViewElement> *)supplementaryViewForElementKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSView<NSCollectionViewElement> *> *)visibleSupplementaryViewsOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsForVisibleSupplementaryElementsOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind { AppKitPlaceholder(__func__); }
- (void)toggleSectionCollapse:(nonnull id)sender { AppKitPlaceholder(__func__); }
- (void)scrollToItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths scrollPosition:(NSCollectionViewScrollPosition)scrollPosition { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)draggingImageForItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths withEvent:(nonnull NSEvent *)event offset:(nonnull NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)draggingImageForItemsAtIndexes:(nonnull NSIndexSet *)indexes withEvent:(nonnull NSEvent *)event offset:(nonnull NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewLayout (AppKitPlaceholders)
- (void)invalidateLayoutWithContext:(nonnull NSCollectionViewLayoutInvalidationContext *)context { AppKitPlaceholder(__func__); }
- (void)registerClass:(nullable Class)viewClass forDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind { AppKitPlaceholder(__func__); }
- (void)registerNib:(nullable NSNib *)nib forDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind { AppKitPlaceholder(__func__); }
+ (Class)invalidationContextClass { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForDropTargetAtPoint:(NSPoint)pointInCollectionView { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForInterItemGapBeforeIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nonnull NSCollectionViewLayoutInvalidationContext *)invalidationContextForBoundsChange:(NSRect)newBounds { AppKitPlaceholder(__func__); }
- (BOOL)shouldInvalidateLayoutForPreferredLayoutAttributes:(nonnull NSCollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(nonnull NSCollectionViewLayoutAttributes *)originalAttributes { AppKitPlaceholder(__func__); }
- (nonnull NSCollectionViewLayoutInvalidationContext *)invalidationContextForPreferredLayoutAttributes:(nonnull NSCollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(nonnull NSCollectionViewLayoutAttributes *)originalAttributes { AppKitPlaceholder(__func__); }
- (NSPoint)targetContentOffsetForProposedContentOffset:(NSPoint)proposedContentOffset withScrollingVelocity:(NSPoint)velocity { AppKitPlaceholder(__func__); }
- (NSPoint)targetContentOffsetForProposedContentOffset:(NSPoint)proposedContentOffset { AppKitPlaceholder(__func__); }
- (void)prepareForCollectionViewUpdates:(nonnull NSArray<NSCollectionViewUpdateItem *> *)updateItems { AppKitPlaceholder(__func__); }
- (void)finalizeCollectionViewUpdates { AppKitPlaceholder(__func__); }
- (void)prepareForAnimatedBoundsChange:(NSRect)oldBounds { AppKitPlaceholder(__func__); }
- (void)finalizeAnimatedBoundsChange { AppKitPlaceholder(__func__); }
- (void)prepareForTransitionToLayout:(nonnull NSCollectionViewLayout *)newLayout { AppKitPlaceholder(__func__); }
- (void)prepareForTransitionFromLayout:(nonnull NSCollectionViewLayout *)oldLayout { AppKitPlaceholder(__func__); }
- (void)finalizeLayoutTransition { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingItemAtIndexPath:(nonnull NSIndexPath *)itemIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingItemAtIndexPath:(nonnull NSIndexPath *)itemIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingSupplementaryElementOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)elementIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingSupplementaryElementOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)elementIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingDecorationElementOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)decorationIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingDecorationElementOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)decorationIndexPath { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsToDeleteForSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsToDeleteForDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsToInsertForSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsToInsertForDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind { AppKitPlaceholder(__func__); }
@end

@implementation NSColor (AppKitPlaceholders)
+ (NSColor *)scrubberTexturedBackgroundColor { AppKitPlaceholder(__func__); }
+ (nullable NSColor *)colorFromPasteboard:(nonnull NSPasteboard *)pasteBoard { AppKitPlaceholder(__func__); }
- (void)writeToPasteboard:(nonnull NSPasteboard *)pasteBoard { AppKitPlaceholder(__func__); }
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

@implementation NSDocument (AppKitPlaceholders)
- (void)performActivityWithSynchronousWaiting:(BOOL)waitSynchronously usingBlock:(nonnull void (^)(void (^ _Nonnull __strong)(void)))block { AppKitPlaceholder(__func__); }
- (void)continueActivityUsingBlock:(nonnull void (^)(void))block { AppKitPlaceholder(__func__); }
- (void)continueAsynchronousWorkOnMainThreadUsingBlock:(nonnull void (^)(void))block { AppKitPlaceholder(__func__); }
- (void)performSynchronousFileAccessUsingBlock:(nonnull void (^)(void))block { AppKitPlaceholder(__func__); }
- (void)performAsynchronousFileAccessUsingBlock:(nonnull void (^)(void (^ _Nonnull __strong)(void)))block { AppKitPlaceholder(__func__); }
- (void)unblockUserInteraction { AppKitPlaceholder(__func__); }
- (BOOL)autosavingIsImplicitlyCancellable { AppKitPlaceholder(__func__); }
- (BOOL)savePanelShowsFileFormatsControl { AppKitPlaceholder(__func__); }
- (void)browseDocumentVersions:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isBrowsingVersions { AppKitPlaceholder(__func__); }
- (void)stopBrowsingVersionsWithCompletionHandler:(void (^ _Nullable __strong)(void))completionHandler { AppKitPlaceholder(__func__); }
- (void)duplicateDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)duplicateDocumentWithDelegate:(nullable id)delegate didDuplicateSelector:(nullable SEL)didDuplicateSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (nullable __kindof NSDocument *)duplicateAndReturnError:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)renameDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)moveDocumentToUbiquityContainer:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)moveDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)moveDocumentWithCompletionHandler:(void (^ _Nullable __strong)(BOOL))completionHandler { AppKitPlaceholder(__func__); }
- (void)moveToURL:(nonnull NSURL *)url completionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)lockDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)unlockDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)lockDocumentWithCompletionHandler:(void (^ _Nullable __strong)(BOOL))completionHandler { AppKitPlaceholder(__func__); }
- (void)lockWithCompletionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)unlockDocumentWithCompletionHandler:(void (^ _Nullable __strong)(BOOL))completionHandler { AppKitPlaceholder(__func__); }
- (void)unlockWithCompletionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)runModalPageLayoutWithPrintInfo:(nonnull NSPrintInfo *)printInfo delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (BOOL)preparePageLayout:(nonnull NSPageLayout *)pageLayout { AppKitPlaceholder(__func__); }
- (void)printDocumentWithSettings:(nonnull NSDictionary<NSPrintInfoAttributeKey,id> *)printSettings showPrintPanel:(BOOL)showPrintPanel delegate:(nullable id)delegate didPrintSelector:(nullable SEL)didPrintSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (nullable NSPrintOperation *)printOperationWithSettings:(nonnull NSDictionary<NSPrintInfoAttributeKey,id> *)printSettings error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)runModalPrintOperation:(nonnull NSPrintOperation *)printOperation delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)saveDocumentToPDF:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSPrintOperation *)PDFPrintOperation { AppKitPlaceholder(__func__); }
- (BOOL)allowsDocumentSharing { AppKitPlaceholder(__func__); }
- (void)shareDocumentWithSharingService:(nonnull NSSharingService *)sharingService completionHandler:(void (^ _Nullable __strong)(BOOL))completionHandler { AppKitPlaceholder(__func__); }
- (void)prepareSharingServicePicker:(nonnull NSSharingServicePicker *)sharingServicePicker { AppKitPlaceholder(__func__); }
- (NSArray<id<NSPreviewRepresentableActivityItem>> *)previewRepresentableActivityItems { AppKitPlaceholder(__func__); }
- (void)setPreviewRepresentableActivityItems:(NSArray<id<NSPreviewRepresentableActivityItem>> *)value { AppKitPlaceholder(__func__); }
- (void)presentError:(nonnull NSError *)error modalForWindow:(nonnull NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (NSSet<NSURLResourceKey> *)observedPresentedItemUbiquityAttributes { AppKitPlaceholder(__func__); }
- (void)relinquishPresentedItemToReader:(nonnull void (^)(void (^ _Nullable __strong)(void)))reader { AppKitPlaceholder(__func__); }
- (void)relinquishPresentedItemToWriter:(nonnull void (^)(void (^ _Nullable __strong)(void)))writer { AppKitPlaceholder(__func__); }
- (void)savePresentedItemChangesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)accommodatePresentedItemDeletionWithCompletionHandler:(nonnull void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)presentedItemDidMoveToURL:(nonnull NSURL *)newURL { AppKitPlaceholder(__func__); }
- (void)presentedItemDidChange { AppKitPlaceholder(__func__); }
- (void)presentedItemDidChangeUbiquityAttributes:(nonnull NSSet<NSURLResourceKey> *)attributes { AppKitPlaceholder(__func__); }
- (void)presentedItemDidGainVersion:(nonnull NSFileVersion *)version { AppKitPlaceholder(__func__); }
- (void)presentedItemDidLoseVersion:(nonnull NSFileVersion *)version { AppKitPlaceholder(__func__); }
- (void)presentedItemDidResolveConflictVersion:(nonnull NSFileVersion *)version { AppKitPlaceholder(__func__); }
- (NSUserActivity *)userActivity { AppKitPlaceholder(__func__); }
- (void)setUserActivity:(NSUserActivity *)value { AppKitPlaceholder(__func__); }
- (void)updateUserActivityState:(nonnull NSUserActivity *)activity { AppKitPlaceholder(__func__); }
- (NSString *)lastComponentOfFileName { AppKitPlaceholder(__func__); }
- (void)setLastComponentOfFileName:(NSString *)value { AppKitPlaceholder(__func__); }
- (nullable id)handleSaveScriptCommand:(nonnull NSScriptCommand *)command { AppKitPlaceholder(__func__); }
- (nullable id)handleCloseScriptCommand:(nonnull NSCloseCommand *)command { AppKitPlaceholder(__func__); }
- (nullable id)handlePrintScriptCommand:(nonnull NSScriptCommand *)command { AppKitPlaceholder(__func__); }
- (NSScriptObjectSpecifier *)objectSpecifier { AppKitPlaceholder(__func__); }
- (void)restoreDocumentWindowWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier state:(nonnull NSCoder *)state completionHandler:(nonnull void (^)(NSWindow * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)encodeRestorableStateWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)encodeRestorableStateWithCoder:(nonnull NSCoder *)coder backgroundQueue:(nonnull NSOperationQueue *)queue { AppKitPlaceholder(__func__); }
- (void)restoreStateWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)invalidateRestorableState { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)restorableStateKeyPaths { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<Class> *)allowedClassesForRestorableStateKeyPath:(nonnull NSString *)keyPath { AppKitPlaceholder(__func__); }
@end

@implementation NSDocumentController (AppKitPlaceholders)
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (BOOL)allowsAutomaticShareMenu { AppKitPlaceholder(__func__); }
- (nonnull NSMenuItem *)standardShareMenuItem { AppKitPlaceholder(__func__); }
- (void)presentError:(nonnull NSError *)error modalForWindow:(nonnull NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
@end

@implementation NSFileWrapper (AppKitPlaceholders)
- (NSImage *)icon { AppKitPlaceholder(__func__); }
- (void)setIcon:(NSImage *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSGraphicsContext (AppKitPlaceholders)
+ (nullable NSGraphicsContext *)graphicsContextWithAttributes:(nonnull NSDictionary<NSGraphicsContextAttributeKey,id> *)attributes { AppKitPlaceholder(__func__); }
- (NSColorRenderingIntent)colorRenderingIntent { AppKitPlaceholder(__func__); }
- (void)setColorRenderingIntent:(NSColorRenderingIntent)value { AppKitPlaceholder(__func__); }
+ (void)setGraphicsState:(NSInteger)gState { AppKitPlaceholder(__func__); }
@end

@implementation NSImage (AppKitPlaceholders)
+ (nullable instancetype)imageWithSymbolName:(nonnull NSString *)name bundle:(nullable NSBundle *)bundle variableValue:(double)value { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initByReferencingURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithDataIgnoringOrientation:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
- (NSColor *)backgroundColor { AppKitPlaceholder(__func__); }
- (void)setBackgroundColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (BOOL)usesEPSOnResolutionMismatch { AppKitPlaceholder(__func__); }
- (void)setUsesEPSOnResolutionMismatch:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)prefersColorMatch { AppKitPlaceholder(__func__); }
- (void)setPrefersColorMatch:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)matchesOnMultipleResolution { AppKitPlaceholder(__func__); }
- (void)setMatchesOnMultipleResolution:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)matchesOnlyOnBestFittingAxis { AppKitPlaceholder(__func__); }
- (void)setMatchesOnlyOnBestFittingAxis:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)drawRepresentation:(nonnull NSImageRep *)imageRep inRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)recache { AppKitPlaceholder(__func__); }
- (void)addRepresentations:(nonnull NSArray<NSImageRep *> *)imageReps { AppKitPlaceholder(__func__); }
- (id<NSImageDelegate>)delegate { AppKitPlaceholder(__func__); }
- (void)setDelegate:(id<NSImageDelegate>)value { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)imageTypes { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)imageUnfilteredTypes { AppKitPlaceholder(__func__); }
+ (BOOL)canInitWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (BOOL)hitTestRect:(NSRect)testRectDestSpace withImageDestinationRect:(NSRect)imageRectDestSpace context:(nullable NSGraphicsContext *)context hints:(nullable NSDictionary<NSImageHintKey,id> *)hints flipped:(BOOL)flipped { AppKitPlaceholder(__func__); }
- (CGFloat)recommendedLayerContentsScale:(CGFloat)preferredContentsScale { AppKitPlaceholder(__func__); }
- (nonnull id)layerContentsForContentsScale:(CGFloat)layerContentsScale { AppKitPlaceholder(__func__); }
- (NSEdgeInsets)capInsets { AppKitPlaceholder(__func__); }
- (void)setCapInsets:(NSEdgeInsets)value { AppKitPlaceholder(__func__); }
- (NSImageResizingMode)resizingMode { AppKitPlaceholder(__func__); }
- (void)setResizingMode:(NSImageResizingMode)value { AppKitPlaceholder(__func__); }
- (NSImageSymbolConfiguration *)symbolConfiguration { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)imageWithLocale:(nullable NSLocale *)locale __attribute__((swift_name("withLocale(_:)"))) { AppKitPlaceholder(__func__); }
- (NSLocale *)locale { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)imageUnfilteredPasteboardTypes { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithIconRef:(nonnull IconRef)iconRef { AppKitPlaceholder(__func__); }
- (void)lockFocusOnRepresentation:(null_unspecified NSImageRep *)imageRepresentation { AppKitPlaceholder(__func__); }
- (void)cancelIncrementalLoad { AppKitPlaceholder(__func__); }
@end

@implementation NSImageRep (AppKitPlaceholders)
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSImageLayoutDirection)layoutDirection { AppKitPlaceholder(__func__); }
- (void)setLayoutDirection:(NSImageLayoutDirection)value { AppKitPlaceholder(__func__); }
+ (void)registerImageRepClass:(nonnull Class)imageRepClass { AppKitPlaceholder(__func__); }
+ (void)unregisterImageRepClass:(nonnull Class)imageRepClass { AppKitPlaceholder(__func__); }
+ (NSArray<Class> *)registeredImageRepClasses { AppKitPlaceholder(__func__); }
+ (nullable Class)imageRepClassForFileType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
+ (nullable Class)imageRepClassForPasteboardType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
+ (nullable Class)imageRepClassForType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
+ (nullable Class)imageRepClassForData:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
+ (BOOL)canInitWithData:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSString *> *)imageUnfilteredFileTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)imageUnfilteredPasteboardTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSString *> *)imageFileTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)imagePasteboardTypes { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)imageUnfilteredTypes { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)imageTypes { AppKitPlaceholder(__func__); }
+ (BOOL)canInitWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
+ (nullable NSArray<NSImageRep *> *)imageRepsWithContentsOfFile:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
+ (nullable NSImageRep *)imageRepWithContentsOfFile:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
+ (nullable NSArray<NSImageRep *> *)imageRepsWithContentsOfURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
+ (nullable NSImageRep *)imageRepWithContentsOfURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
+ (nullable NSArray<NSImageRep *> *)imageRepsWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
+ (nullable NSImageRep *)imageRepWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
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

@implementation NSItemProvider (AppKitPlaceholders)
- (void)registerCloudKitShareWithPreparationHandler:(void (^ _Nonnull __strong)(void (^ _Nonnull __strong)(CKShare * _Nullable __strong, CKContainer * _Nullable __strong, NSError * _Nullable __strong)))preparationHandler { AppKitPlaceholder(__func__); }
- (void)registerCloudKitShare:(nonnull CKShare *)share container:(nonnull CKContainer *)container { AppKitPlaceholder(__func__); }
- (NSRect)sourceFrame { AppKitPlaceholder(__func__); }
- (NSRect)containerFrame { AppKitPlaceholder(__func__); }
- (NSSize)preferredPresentationSize { AppKitPlaceholder(__func__); }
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

@implementation NSMenu (AppKitPlaceholders)
- (BOOL)automaticallyInsertsWritingToolsItems { AppKitPlaceholder(__func__); }
- (void)setAutomaticallyInsertsWritingToolsItems:(BOOL)value { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)paletteMenuWithColors:(nonnull NSArray<NSColor *> *)colors titles:(nonnull NSArray<NSString *> *)itemTitles selectionHandler:(nullable void (^)(NSMenu * _Nonnull __strong))onSelectionChange { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)paletteMenuWithColors:(nonnull NSArray<NSColor *> *)colors titles:(nonnull NSArray<NSString *> *)itemTitles templateImage:(nonnull NSImage *)image selectionHandler:(nullable void (^)(NSMenu * _Nonnull __strong))onSelectionChange { AppKitPlaceholder(__func__); }
- (NSMenuPresentationStyle)presentationStyle { AppKitPlaceholder(__func__); }
- (void)setPresentationStyle:(NSMenuPresentationStyle)value { AppKitPlaceholder(__func__); }
- (NSMenuSelectionMode)selectionMode { AppKitPlaceholder(__func__); }
- (void)setSelectionMode:(NSMenuSelectionMode)value { AppKitPlaceholder(__func__); }
- (NSArray<NSMenuItem *> *)selectedItems { AppKitPlaceholder(__func__); }
- (void)setSelectedItems:(NSArray<NSMenuItem *> *)value { AppKitPlaceholder(__func__); }
- (NSMenuProperties)propertiesToUpdate { AppKitPlaceholder(__func__); }
- (void)setMenuRepresentation:(null_unspecified id)menuRep { AppKitPlaceholder(__func__); }
- (null_unspecified id)menuRepresentation { AppKitPlaceholder(__func__); }
- (void)setContextMenuRepresentation:(null_unspecified id)menuRep { AppKitPlaceholder(__func__); }
- (null_unspecified id)contextMenuRepresentation { AppKitPlaceholder(__func__); }
- (void)setTearOffMenuRepresentation:(null_unspecified id)menuRep { AppKitPlaceholder(__func__); }
- (null_unspecified id)tearOffMenuRepresentation { AppKitPlaceholder(__func__); }
+ (void)setMenuZone:(null_unspecified NSZone *)zone { AppKitPlaceholder(__func__); }
- (null_unspecified NSMenu *)attachedMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAttached { AppKitPlaceholder(__func__); }
- (NSPoint)locationForSubmenu:(null_unspecified NSMenu *)submenu { AppKitPlaceholder(__func__); }
- (void)helpRequested:(nonnull NSEvent *)eventPtr { AppKitPlaceholder(__func__); }
- (BOOL)isTornOff { AppKitPlaceholder(__func__); }
@end

@implementation NSMenuItem (AppKitPlaceholders)
+ (NSArray<NSMenuItem *> *)writingToolsItems { AppKitPlaceholder(__func__); }
- (NSMenuItemBadge *)badge { AppKitPlaceholder(__func__); }
- (void)setBadge:(NSMenuItemBadge *)value { AppKitPlaceholder(__func__); }
- (void)setMnemonicLocation:(NSUInteger)location { AppKitPlaceholder(__func__); }
- (NSUInteger)mnemonicLocation { AppKitPlaceholder(__func__); }
- (null_unspecified NSString *)mnemonic { AppKitPlaceholder(__func__); }
- (void)setTitleWithMnemonic:(nonnull NSString *)stringWithAmpersand { AppKitPlaceholder(__func__); }
@end

@implementation NSMenuItemCell (AppKitPlaceholders)
- (CGFloat)stateImageWidth { AppKitPlaceholder(__func__); }
- (CGFloat)imageWidth { AppKitPlaceholder(__func__); }
- (CGFloat)titleWidth { AppKitPlaceholder(__func__); }
- (CGFloat)keyEquivalentWidth { AppKitPlaceholder(__func__); }
- (NSRect)stateImageRectForBounds:(NSRect)cellFrame { AppKitPlaceholder(__func__); }
- (NSRect)keyEquivalentRectForBounds:(NSRect)cellFrame { AppKitPlaceholder(__func__); }
- (void)drawSeparatorItemWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawStateImageWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawImageWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawTitleWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawKeyEquivalentWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawBorderAndBackgroundWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
@end

@implementation NSNib (AppKitPlaceholders)
- (null_unspecified id)initWithContentsOfURL:(null_unspecified NSURL *)nibFileURL { AppKitPlaceholder(__func__); }
- (BOOL)instantiateNibWithExternalNameTable:(null_unspecified NSDictionary *)externalNameTable { AppKitPlaceholder(__func__); }
@end

@implementation NSObjectController (AppKitPlaceholders)
- (NSPredicate *)fetchPredicate { AppKitPlaceholder(__func__); }
- (void)setFetchPredicate:(NSPredicate *)value { AppKitPlaceholder(__func__); }
- (BOOL)fetchWithRequest:(nullable NSFetchRequest *)fetchRequest merge:(BOOL)merge error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (BOOL)usesLazyFetching { AppKitPlaceholder(__func__); }
- (void)setUsesLazyFetching:(BOOL)value { AppKitPlaceholder(__func__); }
- (nonnull NSFetchRequest *)defaultFetchRequest { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLContext (AppKitPlaceholders)
- (nullable NSOpenGLContext *)initWithCGLContextObj:(nonnull CGLContextObj)context { AppKitPlaceholder(__func__); }
- (void)setFullScreen { AppKitPlaceholder(__func__); }
- (void)setOffScreen:(nonnull void *)baseaddr width:(GLsizei)width height:(GLsizei)height rowbytes:(GLint)rowbytes { AppKitPlaceholder(__func__); }
- (void)copyAttributesFromContext:(nonnull NSOpenGLContext *)context withMask:(GLbitfield)mask { AppKitPlaceholder(__func__); }
- (void)createTexture:(GLenum)target fromView:(nonnull NSView *)view internalFormat:(GLenum)format { AppKitPlaceholder(__func__); }
- (nullable NSOpenGLPixelBuffer *)pixelBuffer { AppKitPlaceholder(__func__); }
- (GLenum)pixelBufferCubeMapFace { AppKitPlaceholder(__func__); }
- (GLint)pixelBufferMipMapLevel { AppKitPlaceholder(__func__); }
- (void)setTextureImageToPixelBuffer:(nonnull NSOpenGLPixelBuffer *)pixelBuffer colorBuffer:(GLenum)source { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLPixelBuffer (AppKitPlaceholders)
- (nullable NSOpenGLPixelBuffer *)initWithCGLPBufferObj:(nonnull CGLPBufferObj)pbuffer { AppKitPlaceholder(__func__); }
- (CGLPBufferObj)CGLPBufferObj { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLPixelFormat (AppKitPlaceholders)
- (nullable id)initWithData:(null_unspecified NSData *)attribs { AppKitPlaceholder(__func__); }
- (null_unspecified NSData *)attributes { AppKitPlaceholder(__func__); }
- (void)setAttributes:(null_unspecified NSData *)attribs { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLView (AppKitPlaceholders)
@end

@implementation NSOutlineView (AppKitPlaceholders)
@end

@implementation NSPageLayout (AppKitPlaceholders)
- (void)beginSheetWithPrintInfo:(nonnull NSPrintInfo *)printInfo modalForWindow:(nonnull NSWindow *)docWindow delegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)setAccessoryView:(null_unspecified NSView *)accessoryView { AppKitPlaceholder(__func__); }
- (null_unspecified NSView *)accessoryView { AppKitPlaceholder(__func__); }
- (void)readPrintInfo { AppKitPlaceholder(__func__); }
- (void)writePrintInfo { AppKitPlaceholder(__func__); }
@end

@implementation NSPasteboard (AppKitPlaceholders)
- (NSPasteboardAccessBehavior)accessBehavior { AppKitPlaceholder(__func__); }
- (void)detectPatternsForPatterns:(nonnull NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(nonnull void (^)(NSSet<NSPasteboardDetectionPattern> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)detectValuesForPatterns:(nonnull NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(nonnull void (^)(NSDictionary<NSPasteboardDetectionPattern,id> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)detectMetadataForTypes:(nonnull NSSet<NSPasteboardMetadataType> *)types completionHandler:(nonnull void (^)(NSDictionary<NSPasteboardMetadataType,id> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)typesFilterableTo:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
+ (nonnull NSPasteboard *)pasteboardByFilteringFile:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
+ (nonnull NSPasteboard *)pasteboardByFilteringData:(nonnull NSData *)data ofType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
+ (nonnull NSPasteboard *)pasteboardByFilteringTypesInPasteboard:(nonnull NSPasteboard *)pboard { AppKitPlaceholder(__func__); }
- (BOOL)writeFileContents:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
- (nullable NSString *)readFileContentsType:(nullable NSPasteboardType)type toFile:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
- (BOOL)writeFileWrapper:(nonnull NSFileWrapper *)wrapper { AppKitPlaceholder(__func__); }
- (nullable NSFileWrapper *)readFileWrapper { AppKitPlaceholder(__func__); }
@end

@implementation NSPasteboardItem (AppKitPlaceholders)
- (void)detectPatternsForPatterns:(nonnull NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(nonnull void (^)(NSSet<NSPasteboardDetectionPattern> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)detectValuesForPatterns:(nonnull NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(nonnull void (^)(NSDictionary<NSPasteboardDetectionPattern,id> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)detectMetadataForTypes:(nonnull NSSet<NSPasteboardMetadataType> *)types completionHandler:(nonnull void (^)(NSDictionary<NSPasteboardMetadataType,id> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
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

@implementation NSPersistentDocument (AppKitPlaceholders)
- (BOOL)configurePersistentStoreCoordinatorForURL:(null_unspecified NSURL *)url ofType:(null_unspecified NSString *)fileType error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
@end

@implementation NSPopUpButtonCell (AppKitPlaceholders)
@end

@implementation NSPrintInfo (AppKitPlaceholders)
- (NSPrinter *)printer { AppKitPlaceholder(__func__); }
- (void)setPrinter:(NSPrinter *)value { AppKitPlaceholder(__func__); }
+ (NSPrinter *)defaultPrinter { AppKitPlaceholder(__func__); }
- (NSMutableDictionary<NSPrintInfoSettingKey,id> *)printSettings { AppKitPlaceholder(__func__); }
- (void)takeSettingsFromPDFInfo:(nonnull NSPDFInfo *)inPDFInfo { AppKitPlaceholder(__func__); }
+ (void)setDefaultPrinter:(nullable NSPrinter *)printer { AppKitPlaceholder(__func__); }
+ (NSSize)sizeForPaperName:(nullable NSPrinterPaperName)name { AppKitPlaceholder(__func__); }
@end

@implementation NSPrintOperation (AppKitPlaceholders)
+ (nonnull NSPrintOperation *)EPSOperationWithView:(nonnull NSView *)view insideRect:(NSRect)rect toData:(nonnull NSMutableData *)data printInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
+ (nonnull NSPrintOperation *)EPSOperationWithView:(nonnull NSView *)view insideRect:(NSRect)rect toPath:(nonnull NSString *)path printInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
+ (nonnull NSPrintOperation *)EPSOperationWithView:(nonnull NSView *)view insideRect:(NSRect)rect toData:(nullable NSMutableData *)data { AppKitPlaceholder(__func__); }
- (NSPDFPanel *)PDFPanel { AppKitPlaceholder(__func__); }
- (void)setPDFPanel:(NSPDFPanel *)value { AppKitPlaceholder(__func__); }
- (void)setAccessoryView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
- (nullable NSView *)accessoryView { AppKitPlaceholder(__func__); }
- (void)setJobStyleHint:(nullable NSString *)hint { AppKitPlaceholder(__func__); }
- (nullable NSString *)jobStyleHint { AppKitPlaceholder(__func__); }
- (void)setShowPanels:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)showPanels { AppKitPlaceholder(__func__); }
@end

@implementation NSPrinter (AppKitPlaceholders)
- (BOOL)booleanForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (float)floatForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (int)intForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (NSRect)rectForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (NSSize)sizeForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (nullable NSString *)stringForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (nullable NSArray *)stringListForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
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

@implementation NSSound (AppKitPlaceholders)
- (void)setChannelMapping:(null_unspecified NSArray *)channelMapping { AppKitPlaceholder(__func__); }
- (null_unspecified NSArray *)channelMapping { AppKitPlaceholder(__func__); }
+ (null_unspecified NSArray *)soundUnfilteredFileTypes { AppKitPlaceholder(__func__); }
+ (null_unspecified NSArray *)soundUnfilteredPasteboardTypes { AppKitPlaceholder(__func__); }
@end

@implementation NSTableColumn (AppKitPlaceholders)
- (void)setResizable:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)isResizable { AppKitPlaceholder(__func__); }
@end

@implementation NSTableRowView (AppKitPlaceholders)
- (NSTableViewDraggingDestinationFeedbackStyle)draggingDestinationFeedbackStyle { AppKitPlaceholder(__func__); }
- (void)setDraggingDestinationFeedbackStyle:(NSTableViewDraggingDestinationFeedbackStyle)value { AppKitPlaceholder(__func__); }
@end

@implementation NSTableView (AppKitPlaceholders)
- (BOOL)canDragRowsWithIndexes:(nonnull NSIndexSet *)rowIndexes atPoint:(NSPoint)mouseDownPoint { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)dragImageForRowsWithIndexes:(nonnull NSIndexSet *)dragRows tableColumns:(nonnull NSArray<NSTableColumn *> *)tableColumns event:(nonnull NSEvent *)dragEvent offset:(nonnull NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
- (BOOL)rowActionsVisible { AppKitPlaceholder(__func__); }
- (void)setRowActionsVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)usesStaticContents { AppKitPlaceholder(__func__); }
- (void)setUsesStaticContents:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)selectColumn:(NSInteger)column byExtendingSelection:(BOOL)extend { AppKitPlaceholder(__func__); }
- (nonnull NSEnumerator *)selectedColumnEnumerator { AppKitPlaceholder(__func__); }
- (nullable NSImage *)dragImageForRows:(nonnull NSArray *)dragRows event:(nonnull NSEvent *)dragEvent dragImageOffset:(nonnull NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
- (void)setAutoresizesAllColumnsToFit:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)autoresizesAllColumnsToFit { AppKitPlaceholder(__func__); }
- (BOOL)textShouldBeginEditing:(nonnull NSText *)textObject { AppKitPlaceholder(__func__); }
- (BOOL)textShouldEndEditing:(nonnull NSText *)textObject { AppKitPlaceholder(__func__); }
- (void)textDidBeginEditing:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (void)textDidChange:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (BOOL)shouldFocusCell:(nonnull NSCell *)cell atColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSInteger)focusedColumn { AppKitPlaceholder(__func__); }
- (void)setFocusedColumn:(NSInteger)focusedColumn { AppKitPlaceholder(__func__); }
- (void)performClickOnCellAtColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
@end

@implementation NSToolbar (AppKitPlaceholders)
- (NSView *)fullScreenAccessoryView { AppKitPlaceholder(__func__); }
- (void)setFullScreenAccessoryView:(NSView *)value { AppKitPlaceholder(__func__); }
- (CGFloat)fullScreenAccessoryViewMinHeight { AppKitPlaceholder(__func__); }
- (void)setFullScreenAccessoryViewMinHeight:(CGFloat)value { AppKitPlaceholder(__func__); }
- (CGFloat)fullScreenAccessoryViewMaxHeight { AppKitPlaceholder(__func__); }
- (void)setFullScreenAccessoryViewMaxHeight:(CGFloat)value { AppKitPlaceholder(__func__); }
@end

@implementation NSTreeController (AppKitPlaceholders)
@end

@implementation NSURL (AppKitPlaceholders)
+ (nullable NSURL *)URLFromPasteboard:(nonnull NSPasteboard *)pasteBoard { AppKitPlaceholder(__func__); }
- (void)writeToPasteboard:(nonnull NSPasteboard *)pasteBoard { AppKitPlaceholder(__func__); }
@end

@implementation NSBezierPath (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSCell (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewLayout (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSColor (AppKitProtocolStubs)
+ (nonnull NSArray<NSPasteboardType> *)readableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
@end

@implementation NSDocument (AppKitProtocolStubs)
- (NSOperationQueue *)presentedItemOperationQueue { AppKitPlaceholder(__func__); }
- (void)restoreUserActivityState:(nonnull NSUserActivity *)userActivity { AppKitPlaceholder(__func__); }
@end

@implementation NSDocumentController (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (void)restoreWindowWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier state:(nonnull NSCoder *)state completionHandler:(nonnull void (^)(NSWindow * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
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

@implementation NSImage (AppKitProtocolStubs)
+ (NSArray<NSString *> *)readableTypeIdentifiersForItemProvider { AppKitPlaceholder(__func__); }
+ (nullable instancetype)objectWithItemProviderData:(nonnull NSData *)data typeIdentifier:(nonnull NSString *)typeIdentifier error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)writableTypeIdentifiersForItemProvider { AppKitPlaceholder(__func__); }
- (nullable NSProgress *)loadDataWithTypeIdentifier:(nonnull NSString *)typeIdentifier forItemProviderCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)readableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
@end

@implementation NSImageRep (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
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

@implementation NSOpenGLContext (AppKitProtocolStubs)
- (void)lock { AppKitPlaceholder(__func__); }
- (void)unlock { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLPixelFormat (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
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

@implementation NSTableColumn (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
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

@implementation NSBitmapImageRep (AppKitProtocolStubs)
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSTextContentStorage (AppKitProtocolStubs)
- (void)processEditingForTextStorage:(nonnull NSTextStorage *)textStorage edited:(NSTextStorageEditActions)editMask range:(NSRange)newCharRange changeInLength:(NSInteger)delta invalidatedRange:(NSRange)invalidatedCharRange { AppKitPlaceholder(__func__); }
- (void)performEditingTransactionForTextStorage:(nonnull NSTextStorage *)textStorage usingBlock:(nonnull void (^)(void))transaction { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionView (AppKitProtocolStubs)
- (NSDragOperation)draggingSession:(nonnull NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context { AppKitPlaceholder(__func__); }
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

@implementation NSTableView (AppKitProtocolStubs)
- (NSDragOperation)draggingSession:(nonnull NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context { AppKitPlaceholder(__func__); }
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
