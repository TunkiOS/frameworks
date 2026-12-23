#import <Foundation/Foundation.h>
#import <UIKit/UITextField.h>
#import <UIKit/UISearchBar.h>

NS_ASSUME_NONNULL_BEGIN

@class UISearchToken, UIImage, UIColor, UITextRange, UITextPosition;
@protocol UISearchSuggestion;

/// A text field for search queries: tokens, each standing for one character, come first, then the text.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UISearchTextField : UITextField
/// The tokens, in order.
@property (nonatomic, copy) NSArray<UISearchToken *> *tokens;
/// Puts a token in at an index.
- (void)insertToken:(UISearchToken *)token atIndex:(NSInteger)tokenIndex;
/// Takes out the token at an index.
- (void)removeTokenAtIndex:(NSInteger)tokenIndex;
/// Where the token at an index stands in the text.
- (UITextPosition *)positionOfTokenAtIndex:(NSInteger)tokenIndex;
/// The tokens a range takes in.
- (NSArray<UISearchToken *> *)tokensInRange:(UITextRange *)textRange;
/// The range of the text after the tokens.
@property (readonly, nonatomic) UITextRange *textualRange;
/// Replaces the text a range takes in with a token put in at an index.
- (void)replaceTextualPortionOfRange:(UITextRange *)textRange withToken:(UISearchToken *)token atIndex:(NSUInteger)tokenIndex;
/// The color behind the tokens; nil restores the system gray.
@property (nonatomic, strong, null_resettable) UIColor *tokenBackgroundColor;
/// Whether the person may delete tokens; YES at first.
@property (nonatomic) BOOL allowsDeletingTokens;
/// Whether the person may copy tokens; YES at first.
@property (nonatomic) BOOL allowsCopyingTokens;
/// Suggestions offered for the query; empty at first.
@property (nonatomic, copy, nullable) NSArray<id<UISearchSuggestion>> *searchSuggestions API_AVAILABLE(ios(16.0));
@end

/// A token standing for part of a search query.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UISearchToken : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// A token showing an icon and a text.
- (instancetype)initWithCompatIcon:(nullable UIImage *)icon text:(NSString *)text NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatIcon:text:));
/// Any object the app keeps with the token.
@property (strong, nullable, nonatomic) id representedObject;
@end

/// The factory of search tokens.
@interface UISearchToken (UISearchTokenFactories)
/// A token showing an icon and a text.
+ (UISearchToken *)tokenWithIcon:(nullable UIImage *)icon text:(NSString *)text API_AVAILABLE(ios(13.0), macCatalyst(13.1));
@end

/// The search field of a search bar.
@interface UISearchBar (UISearchBarTextField)
/// The field the bar edits its text in; the same one each time.
@property (nonatomic, readonly) UISearchTextField *searchTextField API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether looking at the field starts dictation; NO here.
@property (nonatomic, getter=isLookToDictateEnabled) BOOL lookToDictateEnabled API_AVAILABLE(visionos(1.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos);
@end

NS_ASSUME_NONNULL_END
