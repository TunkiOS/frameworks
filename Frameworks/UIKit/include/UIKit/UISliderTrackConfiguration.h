#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage;

/// A mark on a slider's track, at a position from 0 (the minimum) to 1 (the maximum).
API_AVAILABLE(ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UISliderTick : NSObject <NSCopying, NSCoding>

/// Where the tick is along the track, as a fraction of it.
@property (nonatomic, readonly) float position;
/// A title for the tick; kept, not drawn.
@property (nonatomic, readwrite, copy, nullable) NSString *title;
/// An image for the tick; kept, not drawn.
@property (nonatomic, readwrite, copy, nullable) UIImage *image;

/// The initializer the factory calls; not in the SDK's interface.
- (instancetype)initWithCompatPosition:(float)position title:(nullable NSString *)title image:(nullable UIImage *)image NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatPosition:title:image:));
/// Reads a tick from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

@end

/// The ticks of a slider's track, whether the value stops only at them, its neutral value and the part
/// of the track the value may reach.
API_AVAILABLE(ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT NS_SWIFT_UI_ACTOR
@interface UISliderTrackConfiguration : NSObject <NSCopying, NSCoding>

/// Whether the value moves to the nearest tick; true by default.
@property (nonatomic, readwrite) BOOL allowsTickValuesOnly;
/// The fraction of the track the filled part starts from.
@property (nonatomic, readwrite) float neutralValue;
/// The lowest fraction of the track the value is meant to reach.
@property (nonatomic, readwrite) float minimumEnabledValue;
/// The highest fraction of the track the value may reach; never below the minimum.
@property (nonatomic, readwrite) float maximumEnabledValue;
/// The ticks, in order of position.
@property (nonatomic, readonly, copy) NSArray<UISliderTick *> *ticks;

/// The initializer the factories call, with ticks in any order; not in the SDK's interface.
- (instancetype)initWithCompatTicks:(NSArray<UISliderTick *> *)ticks NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatTicks:));
/// Reads a configuration from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

@end

@interface UISliderTick (UISliderTickFactories)
/// Makes a tick at a position.
+ (instancetype)tickWithPosition:(float)position title:(nullable NSString *)title image:(nullable UIImage *)image NS_SWIFT_NAME(tick(position:title:image:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@end

@interface UISliderTrackConfiguration (UISliderTrackConfigurationFactories)
/// A configuration with these ticks.
+ (instancetype)configurationWithTicks:(NSArray<UISliderTick *> *)ticks NS_SWIFT_NAME(configuration(ticks:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// A configuration with a number of ticks spread evenly from one end to the other; one tick is in the middle.
+ (instancetype)configurationWithNumberOfTicks:(NSInteger)ticks NS_SWIFT_NAME(configuration(numberOfTicks:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@end

NS_ASSUME_NONNULL_END
