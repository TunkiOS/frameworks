#import <UIKit/UISliderTrackConfiguration.h>
#import <UIKit/UIImage.h>

// Factories returning instancetype are written here, over the Swift initializers.

@implementation UISliderTick (UISliderTickFactories)

+ (instancetype)tickWithPosition:(float)position title:(NSString *)title image:(UIImage *)image {
    return [[self alloc] initWithCompatPosition:position title:title image:image];
}

@end

@implementation UISliderTrackConfiguration (UISliderTrackConfigurationFactories)

+ (instancetype)configurationWithTicks:(NSArray<UISliderTick *> *)ticks {
    return [[self alloc] initWithCompatTicks:ticks];
}

// QUIRK: one tick sits at 0.5, and no ticks or fewer give none; observed on Mac Catalyst 27.0,
// pinned by runSliderTrackTests.
+ (instancetype)configurationWithNumberOfTicks:(NSInteger)count {
    NSMutableArray<UISliderTick *> *ticks = [NSMutableArray array];
    if (count == 1) {
        [ticks addObject:[UISliderTick tickWithPosition:0.5f title:nil image:nil]];
    } else {
        for (NSInteger i = 0; i < count; i++)
            [ticks addObject:[UISliderTick tickWithPosition:(float)i / (float)(count - 1) title:nil image:nil]];
    }
    return [[self alloc] initWithCompatTicks:ticks];
}

@end
