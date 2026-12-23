#import <Foundation/Foundation.h>
#import <UIKit/UIInputSuggestion.h>

NS_ASSUME_NONNULL_BEGIN

/// A suggestion for searching photos, split into who, what, where and when.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst) API_UNAVAILABLE(tvos, watchos, visionos)
@interface UIPhotoSearchSuggestion : UIInputSuggestion
- (instancetype)init NS_UNAVAILABLE;
/// The people the search is for.
@property (nonatomic, copy, readonly) NSArray<NSString *> *whoValues;
/// The things the search is for.
@property (nonatomic, copy, readonly) NSArray<NSString *> *whatValues;
/// The places the search is for.
@property (nonatomic, copy, readonly) NSArray<NSString *> *whereValues;
/// The times the search is for.
@property (nonatomic, copy, readonly) NSArray<NSString *> *whenValues;
@end

NS_ASSUME_NONNULL_END
