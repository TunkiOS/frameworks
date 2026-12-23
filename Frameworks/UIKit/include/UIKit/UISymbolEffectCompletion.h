#import <Foundation/Foundation.h>

@class UISymbolEffectCompletionContext;

NS_ASSUME_NONNULL_BEGIN

/// Called when a symbol effect ends, with what ended.
typedef void (^UISymbolEffectCompletion)(UISymbolEffectCompletionContext *context) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

NS_ASSUME_NONNULL_END
