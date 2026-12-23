#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIInterface.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage, UIImageSymbolConfiguration, UIColor;

/// A view that shows an image, a highlighted image, or a sequence of images
/// one after another.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIImageView : UIView

/// A view the size of the image, showing it.
- (instancetype)initWithImage:(nullable UIImage *)image API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A view the size of the image, with an image for its highlighted state.
- (instancetype)initWithImage:(nullable UIImage *)image highlightedImage:(nullable UIImage *)highlightedImage API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// The image shown when the view is not highlighted and not animating.
@property (nullable, nonatomic, strong) UIImage *image API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The image shown while the view is highlighted.
@property (nullable, nonatomic, strong) UIImage *highlightedImage API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The symbol configuration applied to symbol images the view shows.
@property (nullable, nonatomic, strong) UIImageSymbolConfiguration *preferredSymbolConfiguration API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Whether touches reach the view; off for image views.
@property (nonatomic, getter=isUserInteractionEnabled) BOOL userInteractionEnabled API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Whether the view shows its highlighted image and animation.
@property (nonatomic, getter=isHighlighted) BOOL highlighted API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// The images an animation shows, in order.
@property (nullable, nonatomic, copy) NSArray<UIImage *> *animationImages API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The images an animation shows while the view is highlighted.
@property (nullable, nonatomic, copy) NSArray<UIImage *> *highlightedAnimationImages API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The length of one cycle of the animation; 0 shows each image for a
/// thirtieth of a second.
@property (nonatomic) NSTimeInterval animationDuration API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// How many cycles the animation runs; 0 runs it until it is stopped.
@property (nonatomic) NSInteger animationRepeatCount API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The color template images are drawn in; the superview's when not set.
@property (null_resettable, nonatomic, strong) UIColor *tintColor API_AVAILABLE(ios(7.0), macCatalyst(13.1));

/// Starts the animation, if there are images to show.
- (void)startAnimating API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Stops the animation and shows the image again.
- (void)stopAnimating API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Whether the animation is running.
@property (nonatomic, readonly, getter=isAnimating) BOOL animating API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The dynamic range the view would like images shown in.
@property (nonatomic, readwrite, assign) UIImageDynamicRange preferredImageDynamicRange API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// The dynamic range images are shown in.
@property (nonatomic, readonly, assign) UIImageDynamicRange imageDynamicRange API_AVAILABLE(ios(17.0), macCatalyst(17.0));

@end

/// Symbol effects and content transitions. Effects are not animated: adding or removing one only calls
/// the completion handler, and a content transition sets the image at once.
@interface UIImageView (UIImageViewSymbolEffects)
- (void)addSymbolEffect:(id)symbolEffect NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)addSymbolEffect:(id)symbolEffect options:(id)options NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)addSymbolEffect:(id)symbolEffect options:(id)options animated:(BOOL)animated NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)addSymbolEffect:(id)symbolEffect options:(id)options animated:(BOOL)animated completion:(nullable void (^)(void))completionHandler NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)removeSymbolEffectOfType:(id)symbolEffect NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)removeSymbolEffectOfType:(id)symbolEffect options:(id)options NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)removeSymbolEffectOfType:(id)symbolEffect options:(id)options animated:(BOOL)animated NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)removeSymbolEffectOfType:(id)symbolEffect options:(id)options animated:(BOOL)animated completion:(nullable void (^)(void))completionHandler NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)removeAllSymbolEffects NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)removeAllSymbolEffectsWithOptions:(id)options NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)removeAllSymbolEffectsWithOptions:(id)options animated:(BOOL)animated NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(id)transition NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(id)transition options:(id)options NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(id)transition options:(id)options completion:(nullable void (^)(void))completionHandler NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end


NS_ASSUME_NONNULL_END
