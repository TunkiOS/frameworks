#import <Foundation/Foundation.h>

@class NSSymbolEffect, NSSymbolContentTransition;
@class UISymbolEffectCompletionContext;

NS_ASSUME_NONNULL_BEGIN

/// Called when a symbol effect ends, with what ended.
typedef void (^UISymbolEffectCompletion)(UISymbolEffectCompletionContext *context) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// What a symbol effect's completion handler is told: whether the effect ran
/// to its end, what it was on, and the effect or transition itself.
NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UISymbolEffectCompletionContext : NSObject

/// Whether the effect played to its end; NO when it was cut short.
@property (nonatomic, readonly, getter=isFinished) BOOL finished;
/// The view or bar item the effect was on, while it still exists.
@property (nonatomic, weak, nullable, readonly) id sender;
/// The effect that ended, or nil for a content transition.
@property (nonatomic, nullable, readonly) NSSymbolEffect *effect;
/// The content transition that ended, or nil for an effect.
@property (nonatomic, nullable, readonly) NSSymbolContentTransition *contentTransition;

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
