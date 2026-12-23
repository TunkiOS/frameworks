#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class NSSymbolContentTransition, NSSymbolEffectOptions;

/// A content transition of the Symbols framework with its options, for
/// changing a symbol image with an animation.
API_AVAILABLE(ios(26.0), macCatalyst(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_SENDABLE
@interface UISymbolContentTransition : NSObject <NSCopying, NSSecureCoding>
/// A copy of the transition given.
@property (nonatomic, strong, readonly) NSSymbolContentTransition *contentTransition NS_REFINED_FOR_SWIFT;
/// A copy of the options given, or the default options.
@property (nonatomic, strong, readonly) NSSymbolEffectOptions *options NS_REFINED_FOR_SWIFT;
/// A transition with the default options.
+ (instancetype)transitionWithContentTransition:(NSSymbolContentTransition *)contentTransition NS_REFINED_FOR_SWIFT;
/// A transition with options.
+ (instancetype)transitionWithContentTransition:(NSSymbolContentTransition *)contentTransition options:(NSSymbolEffectOptions *)options NS_REFINED_FOR_SWIFT;
/// A transition holding copies of the ones given; the Swift overlay makes its
/// transitions with this and keeps their Swift values beside them.
- (instancetype)initWithCompatTransition:(nullable NSSymbolContentTransition *)transition options:(nullable NSSymbolEffectOptions *)options NS_SWIFT_NAME(init(_compatTransition:options:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// A transition read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
@end

NS_ASSUME_NONNULL_END
