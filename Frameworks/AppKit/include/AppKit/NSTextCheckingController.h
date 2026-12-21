#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSMenu;

NS_ASSUME_NONNULL_BEGIN

/// Spelling, grammar and substitution checking for a text client that is
/// not a text view. The spell checker finds nothing to annotate in a
/// client here, so checking changes nothing and there are no panels; the
/// controller keeps its client and its spelling document tag.
NS_SWIFT_UI_ACTOR
@interface NSTextCheckingController : NSObject
/// Makes a controller for the client, which is not retained.
- (instancetype)initWithClient:(id<NSTextCheckingClient>)client NS_DESIGNATED_INITIALIZER;
/// Not offered: a controller needs a client.
- (instancetype)init NS_UNAVAILABLE;
/// The client.
@property (readonly) id<NSTextCheckingClient> client;
/// The client is done with: its spelling document is closed.
- (void)invalidate;
/// The client's text changed in the range.
- (void)didChangeTextInRange:(NSRange)range;
/// Text was typed in the range.
- (void)insertedTextInRange:(NSRange)range;
/// The client's selection changed.
- (void)didChangeSelectedRange;
/// The range may be checked when there is time.
- (void)considerTextCheckingForRange:(NSRange)range;
/// Checks the range for the kinds of checking.
- (void)checkTextInRange:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(NSDictionary<NSTextCheckingOptionKey, id> *)options;
/// Checks the selection: the Edit menu's command.
- (void)checkTextInSelection:(nullable id)sender;
/// Checks the whole text: the Edit menu's command.
- (void)checkTextInDocument:(nullable id)sender;
/// Shows the substitutions panel; there is none shown here.
- (void)orderFrontSubstitutionsPanel:(nullable id)sender;
/// Finds the next misspelled word.
- (void)checkSpelling:(nullable id)sender;
/// Shows the spelling panel; there is none shown here.
- (void)showGuessPanel:(nullable id)sender;
/// Takes the spelling panel's choice.
- (void)changeSpelling:(nullable id)sender;
/// Ignores the misspelled word.
- (void)ignoreSpelling:(nullable id)sender;
/// Brings the candidate list up to date.
- (void)updateCandidates;
/// The annotations the controller sets: none here.
- (NSArray<NSAttributedStringKey> *)validAnnotations;
/// The menu of suggestions for the text at the location: none here.
- (nullable NSMenu *)menuAtIndex:(NSUInteger)location clickedOnSelection:(BOOL)clickedOnSelection effectiveRange:(NSRangePointer)effectiveRange;
/// The tag of the client's spelling document, made when first asked for.
@property NSInteger spellCheckerDocumentTag;
@end

NS_ASSUME_NONNULL_END
