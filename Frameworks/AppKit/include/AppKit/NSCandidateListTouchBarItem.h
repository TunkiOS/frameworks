#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTouchBarItem.h>

@class NSView;
@protocol NSCandidateListTouchBarItemDelegate, NSTextInputClient;

NS_ASSUME_NONNULL_BEGIN

/// A touch bar item that shows the candidates a text view offers for the
/// text being typed, such as completions and corrections.
API_AVAILABLE(macos(10.12.2)) API_UNAVAILABLE(macCatalyst)
@interface NSCandidateListTouchBarItem<CandidateType> : NSTouchBarItem
/// The view the candidates are for; not kept alive by the item.
@property (nullable, weak) NSView <NSTextInputClient> *client API_UNAVAILABLE(macCatalyst);
/// The object told about the user's choices; not kept alive by the item.
@property (nullable, weak) id <NSCandidateListTouchBarItemDelegate> delegate API_UNAVAILABLE(macCatalyst);
/// Whether the list is folded away behind a button.
@property (getter=isCollapsed) BOOL collapsed API_UNAVAILABLE(macCatalyst);
/// Whether the user may fold the list away.
@property BOOL allowsCollapsing API_UNAVAILABLE(macCatalyst);
/// Whether the list is showing.
@property (readonly, getter=isCandidateListVisible) BOOL candidateListVisible API_UNAVAILABLE(macCatalyst);
/// Tells the item whether the client's insertion point can be seen; the
/// list shows only while it can.
- (void)updateWithInsertionPointVisibility:(BOOL)isVisible API_UNAVAILABLE(macCatalyst);
/// Whether the input method's own candidates may be shown in place of the
/// item's.
@property BOOL allowsTextInputContextCandidates API_UNAVAILABLE(macCatalyst);
/// Turns a candidate into the text shown for it; candidates are shown as
/// themselves when nil.
@property (nullable, copy) NSAttributedString * (^attributedStringForCandidate)(CandidateType candidate, NSInteger index) API_UNAVAILABLE(macCatalyst);
/// The candidates shown.
@property (readonly, copy) NSArray<CandidateType> *candidates API_UNAVAILABLE(macCatalyst);
/// Shows candidates for a range of the text given.
- (void)setCandidates:(NSArray<CandidateType> *)candidates forSelectedRange:(NSRange)selectedRange inString:(nullable NSString *)originalString API_UNAVAILABLE(macCatalyst);
/// The name the customization palette shows; empty until set, and set back
/// to empty by nil.
@property (readwrite, copy, null_resettable) NSString *customizationLabel API_UNAVAILABLE(macCatalyst);
@end

/// What a candidate list item tells its delegate.
API_UNAVAILABLE(macCatalyst)
@protocol NSCandidateListTouchBarItemDelegate <NSObject>
@optional
/// The user started choosing, at a candidate.
- (void)candidateListTouchBarItem:(NSCandidateListTouchBarItem *)anItem beginSelectingCandidateAtIndex:(NSInteger)index NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2)) API_UNAVAILABLE(macCatalyst);
/// The user moved from one candidate to another.
- (void)candidateListTouchBarItem:(NSCandidateListTouchBarItem *)anItem changeSelectionFromCandidateAtIndex:(NSInteger)previousIndex toIndex:(NSInteger)index NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2)) API_UNAVAILABLE(macCatalyst);
/// The user finished choosing, at a candidate, or at NSNotFound for none.
- (void)candidateListTouchBarItem:(NSCandidateListTouchBarItem *)anItem endSelectingCandidateAtIndex:(NSInteger)index NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2)) API_UNAVAILABLE(macCatalyst);
/// The list was shown or hidden.
- (void)candidateListTouchBarItem:(NSCandidateListTouchBarItem *)anItem changedCandidateListVisibility:(BOOL)isVisible NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.12.2)) API_UNAVAILABLE(macCatalyst);
@end

/// The identifier of the candidate list item a text view offers.
extern NSTouchBarItemIdentifier const NSTouchBarItemIdentifierCandidateList API_AVAILABLE(macos(10.12.2)) API_UNAVAILABLE(macCatalyst);

NS_ASSUME_NONNULL_END
