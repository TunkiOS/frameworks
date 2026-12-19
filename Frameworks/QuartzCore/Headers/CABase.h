#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// The time the layers run on, in seconds: the machine's uptime clock,
/// which counts from start-up and does not run while the machine sleeps.
/// Begin times of animations are on this clock.
CG_EXTERN CFTimeInterval CACurrentMediaTime(void);

NS_ASSUME_NONNULL_END
