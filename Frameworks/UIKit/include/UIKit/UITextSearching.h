#import <Foundation/Foundation.h>
#import <UIKit/UITextInput.h>

NS_ASSUME_NONNULL_BEGIN

@class UITextSearchOptions;

/// Names one document of a searchable object that holds several; nil for an object with one.
typedef id<NSObject, NSCopying> UITextSearchDocumentIdentifier API_UNAVAILABLE(watchos);

/// How found text is marked.
typedef NS_ENUM(NSInteger, UITextSearchFoundTextStyle) {
    /// Not marked.
    UITextSearchFoundTextStyleNormal,
    /// Marked as a match.
    UITextSearchFoundTextStyleFound,
    /// Marked as the match the person is on.
    UITextSearchFoundTextStyleHighlighted,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos);

/// Collects the matches a searchable object reports.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@protocol UITextSearchAggregator <NSObject>
/// The matches reported so far.
@property (nonatomic, readonly) NSOrderedSet<UITextRange *> *allFoundRanges;
/// Reports a match.
- (void)foundRange:(UITextRange *)range forSearchString:(NSString *)string inDocument:(nullable UITextSearchDocumentIdentifier)document NS_SWIFT_NAME(foundRange(_:forSearchString:inDocument:));
/// Withdraws a match.
- (void)invalidateFoundRange:(UITextRange *)range inDocument:(nullable UITextSearchDocumentIdentifier)document NS_SWIFT_NAME(invalidateFoundRange(_:inDocument:));
/// Withdraws every match.
- (void)invalidate;
/// Says the search is over.
- (void)finishedSearching;
@end

/// An object a text searching find session can search, mark and replace text in.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@protocol UITextSearching <NSObject>
/// The selection, which a search starts from.
@property (nullable, readonly) UITextRange *selectedTextRange;
/// The order of two matches.
- (NSComparisonResult)compareFoundRange:(UITextRange *)foundRange toRange:(UITextRange *)toRange inDocument:(nullable UITextSearchDocumentIdentifier)document NS_SWIFT_NAME(compareFoundRange(_:toRange:inDocument:));
/// Searches for a string, reporting each match to the aggregator, then that it is done.
- (void)performTextSearchWithQueryString:(NSString *)string usingOptions:(UITextSearchOptions *)options resultAggregator:(id<UITextSearchAggregator>)aggregator NS_SWIFT_NAME(performTextSearch(queryString:usingOptions:resultAggregator:));
/// Marks a match.
- (void)decorateFoundTextRange:(UITextRange *)range inDocument:(nullable UITextSearchDocumentIdentifier)document usingStyle:(UITextSearchFoundTextStyle)style NS_SWIFT_NAME(decorateFoundTextRange(_:inDocument:usingStyle:));
/// Takes away every mark.
- (void)clearAllDecoratedFoundText;
@optional
/// Whether matches may be replaced.
@property (nonatomic, readonly) BOOL supportsTextReplacement;
/// Whether one match may be replaced.
- (BOOL)shouldReplaceFoundTextInRange:(UITextRange *)range inDocument:(nullable UITextSearchDocumentIdentifier)document withText:(NSString *)replacementText NS_SWIFT_NAME(shouldReplaceFoundText(in:inDocument:withText:));
/// Replaces one match.
- (void)replaceFoundTextInRange:(UITextRange *)range inDocument:(nullable UITextSearchDocumentIdentifier)document withText:(NSString *)replacementText NS_SWIFT_NAME(replaceFoundText(in:inDocument:withText:));
/// Replaces every match of a string.
- (void)replaceAllOccurrencesOfQueryString:(NSString *)queryString usingOptions:(UITextSearchOptions *)options withText:(NSString *)replacementText NS_SWIFT_NAME(replaceAllOccurrences(ofQueryString:usingOptions:withText:));
/// Called before a match is highlighted.
- (void)willHighlightFoundTextRange:(UITextRange *)range inDocument:(nullable UITextSearchDocumentIdentifier)document NS_SWIFT_NAME(willHighlightFoundTextRange(_:inDocument:));
/// Brings a match into view.
- (void)scrollRangeToVisible:(UITextRange *)range inDocument:(nullable UITextSearchDocumentIdentifier)document NS_SWIFT_NAME(scrollRangeToVisible(_:inDocument:));
/// The document the selection is in.
@property (nullable, readonly) UITextSearchDocumentIdentifier selectedTextSearchDocument;
/// The order of two documents.
- (NSComparisonResult)compareOrderFromDocument:(UITextSearchDocumentIdentifier)fromDocument toDocument:(UITextSearchDocumentIdentifier)toDocument NS_SWIFT_NAME(compareOrder(fromDocument:toDocument:));
@end

NS_ASSUME_NONNULL_END
