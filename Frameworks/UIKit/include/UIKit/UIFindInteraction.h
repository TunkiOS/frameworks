#import <Foundation/Foundation.h>
#import <UIKit/UIInteraction.h>
#import <UIKit/UITextInput.h>
#import <UIKit/UITextSearching.h>

NS_ASSUME_NONNULL_BEGIN

@class UIFindInteraction, UIFindSession, UIMenu, UIMenuElement, UIView;

/// How the find bar shows the count of matches.
typedef NS_ENUM(NSInteger, UIFindSessionSearchResultDisplayStyle) {
    /// The match the person is on and the total.
    UIFindSessionSearchResultDisplayStyleCurrentAndTotal,
    /// The total only.
    UIFindSessionSearchResultDisplayStyleTotal,
    /// No count.
    UIFindSessionSearchResultDisplayStyleNone,
} NS_SWIFT_NAME(UIFindSession.SearchResultDisplayStyle) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos);

/// Where a match may lie relative to words.
typedef NS_ENUM(NSInteger, UITextSearchMatchMethod) {
    /// Anywhere.
    UITextSearchMatchMethodContains,
    /// At the start of a word.
    UITextSearchMatchMethodStartsWith,
    /// Only a whole word.
    UITextSearchMatchMethodFullWord,
} NS_SWIFT_NAME(UITextSearchOptions.WordMatchMethod) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos);

/// Gives a find interaction its sessions.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIFindInteractionDelegate <NSObject>
/// The session for a search in a view; nil when the view cannot be searched.
- (nullable UIFindSession *)findInteraction:(UIFindInteraction *)interaction sessionForView:(UIView *)view;
@optional
/// Called when a session begins.
- (void)findInteraction:(UIFindInteraction *)interaction didBeginFindSession:(UIFindSession *)session;
/// Called when a session ends.
- (void)findInteraction:(UIFindInteraction *)interaction didEndFindSession:(UIFindSession *)session;
@end

/// Finds and replaces text in a view through the find bar. No bar is drawn here; showing the navigator begins a
/// session, and searching, moving between matches and replacing go through it.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIFindInteraction : NSObject <UIInteraction>
/// Whether the find navigator is showing.
@property (nonatomic, readonly, getter=isFindNavigatorVisible) BOOL findNavigatorVisible;
/// The session of the navigator showing, if any.
@property (nonatomic, readonly, nullable) UIFindSession *activeFindSession;
/// The text to find; setting it while a session is active searches for it.
@property (nonatomic, copy, nullable) NSString *searchText;
/// The text to replace matches with.
@property (nonatomic, copy, nullable) NSString *replacementText;
/// Makes the menu of search options from the default ones.
@property (nonatomic, readwrite, copy, nullable) UIMenu *_Nullable (^optionsMenuProvider)(NSArray<UIMenuElement *> *defaultOptions);
/// The object that gives sessions; not retained.
@property (nonatomic, weak, readonly) id<UIFindInteractionDelegate> delegate;
/// The view the interaction was added to; not retained. Declared again here, without the protocol's weak, so that
/// Swift can give it as a computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
/// Makes an interaction whose delegate gives the sessions.
- (instancetype)initWithSessionDelegate:(id<UIFindInteractionDelegate>)sessionDelegate NS_DESIGNATED_INITIALIZER;
/// Shows the find navigator, beginning a session; with the replace field when asked and the session allows it.
- (void)presentFindNavigatorShowingReplace:(BOOL)showingReplace NS_SWIFT_NAME(presentFindNavigator(showingReplace:));
/// Hides the find navigator, ending the session.
- (void)dismissFindNavigator;
/// Moves to the next match, showing the navigator first if it is not.
- (void)findNext;
/// Moves to the previous match, showing the navigator first if it is not.
- (void)findPrevious;
/// Shows the session's result count again.
- (void)updateResultCount;
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

/// How a search compares text.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UITextSearchOptions : NSObject
/// Where a match may lie relative to words.
@property (nonatomic, readonly) UITextSearchMatchMethod wordMatchMethod;
/// How strings compare.
@property (nonatomic, readonly) NSStringCompareOptions stringCompareOptions;
@end

/// The state of one search. The base class finds nothing; subclass it, or use UITextSearchingFindSession.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIFindSession : NSObject
/// How many matches there are.
@property (nonatomic, readonly) NSInteger resultCount;
/// The match the person is on, or NSNotFound.
@property (nonatomic, readonly) NSInteger highlightedResultIndex;
/// How the count is shown.
@property (nonatomic, readwrite) UIFindSessionSearchResultDisplayStyle searchResultDisplayStyle;
/// Whether matches may be replaced.
@property (nonatomic, readonly) BOOL supportsReplacement;
/// Whether the match the person is on may be replaced.
@property (nonatomic, readonly) BOOL allowsReplacementForCurrentlyHighlightedResult;
/// Searches for a query.
- (void)performSearchWithQuery:(NSString *)query options:(nullable UITextSearchOptions *)options NS_SWIFT_NAME(performSearch(query:options:));
/// Replaces the match the person is on.
- (void)performSingleReplacementWithSearchQuery:(NSString *)searchQuery replacementString:(NSString *)replacementString options:(nullable UITextSearchOptions *)options NS_SWIFT_NAME(performSingleReplacement(query:replacementString:options:));
/// Replaces every match.
- (void)replaceAllInstancesOfSearchQuery:(NSString *)searchQuery withReplacementString:(NSString *)replacementString options:(nullable UITextSearchOptions *)options NS_SWIFT_NAME(replaceAll(searchQuery:replacementString:options:));
/// Moves to the next or previous match, wrapping around.
- (void)highlightNextResultInDirection:(UITextStorageDirection)direction;
/// Forgets the matches.
- (void)invalidateFoundResults;
/// The same as supportsReplacement.
@property (nonatomic, readonly) BOOL allowsReplacement API_DEPRECATED_WITH_REPLACEMENT("supportsReplacement", ios(16.0, 16.0), visionos(1.0, 1.0));
@end

/// A find session over an object that adopts UITextSearching, such as a text view.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UITextSearchingFindSession : UIFindSession
/// The object searched; not retained.
@property (nonatomic, readonly, weak) id<UITextSearching> searchableObject;
/// Makes a session over an object.
- (instancetype)initWithSearchableObject:(id<UITextSearching>)searchableObject NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
