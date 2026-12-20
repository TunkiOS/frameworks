#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// The time the layers run on, in seconds: the machine's uptime clock,
/// which counts from start-up and does not run while the machine sleeps.
/// Begin times of animations are on this clock.
CG_EXTERN CFTimeInterval CACurrentMediaTime(void);

/// A range of frame rates, in frames per second: the lowest and highest an
/// animation can use, and the one it prefers. All zeros mean no preference.
typedef struct CAFrameRateRange {
    /// The lowest rate the animation looks right at.
    float minimum;
    /// The highest rate it can use.
    float maximum;
    /// The rate it prefers.
    float preferred;
} CAFrameRateRange;

/// The range that states no preference.
extern const CAFrameRateRange CAFrameRateRangeDefault;

/// Makes a range.
static inline CAFrameRateRange CAFrameRateRangeMake(float minimum, float maximum, float preferred) {
    CAFrameRateRange range = { minimum, maximum, preferred };
    return range;
}

/// Whether two ranges have the same three rates.
CG_EXTERN bool CAFrameRateRangeIsEqualToRange(CAFrameRateRange range, CAFrameRateRange other);

NS_ASSUME_NONNULL_END
