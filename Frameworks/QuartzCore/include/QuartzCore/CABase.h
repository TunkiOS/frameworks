// C includes this too: the classes of Foundation are for Objective-C alone.
#ifdef __OBJC__
#import <Foundation/Foundation.h>
#endif
#import <CoreGraphics/CoreGraphics.h>

// Public Core Animation declaration and attribute macros.
#ifdef __cplusplus
#define CA_EXTERN_C_BEGIN extern "C" {
#define CA_EXTERN_C_END }
#else
#define CA_EXTERN_C_BEGIN
#define CA_EXTERN_C_END
#endif

#if defined(__GNUC__)
#define CA_GNUC(major, minor) (__GNUC__ > (major) || (__GNUC__ == (major) && __GNUC_MINOR__ >= (minor)))
#else
#define CA_GNUC(major, minor) 0
#endif

#ifndef CA_EXTERN
#define CA_EXTERN extern __attribute__((visibility("default")))
#endif
#ifndef CA_INLINE
#define CA_INLINE static inline
#endif
#ifndef CA_PURE
#define CA_PURE __attribute__((pure))
#endif
#ifndef CA_CONST
#define CA_CONST __attribute__((const))
#endif
#ifndef CA_NORETURN
#define CA_NORETURN __attribute__((noreturn))
#endif
#ifndef CA_MALLOC
#define CA_MALLOC __attribute__((malloc))
#endif
#ifndef CA_WARN_UNUSED
#define CA_WARN_UNUSED __attribute__((warn_unused_result))
#endif
#ifndef CA_NOINLINE
#define CA_NOINLINE __attribute__((noinline))
#endif
#ifndef CA_WARN_DEPRECATED
#define CA_WARN_DEPRECATED 1
#endif
#ifndef CA_DEPRECATED
#if CA_WARN_DEPRECATED
#define CA_DEPRECATED __attribute__((deprecated))
#else
#define CA_DEPRECATED
#endif
#endif
#if __has_attribute(objc_boxable)
#define CA_BOXABLE __attribute__((objc_boxable))
#else
#define CA_BOXABLE
#endif

CF_ASSUME_NONNULL_BEGIN

/// The time the layers run on, in seconds: the machine's uptime clock,
/// which counts from start-up and does not run while the machine sleeps.
/// Begin times of animations are on this clock.
CA_EXTERN CFTimeInterval CACurrentMediaTime(void) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// A range of frame rates, in frames per second: the lowest and highest an
/// animation can use, and the one it prefers. All zeros mean no preference.
struct CAFrameRateRange {
    /// The lowest rate the animation looks right at.
    float minimum;
    /// The highest rate it can use.
    float maximum;
    /// The rate it prefers.
    float preferred CF_REFINED_FOR_SWIFT;
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);

typedef struct CAFrameRateRange CAFrameRateRange
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);

/// The range that states no preference.
CA_EXTERN const CAFrameRateRange CAFrameRateRangeDefault API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));

/// Makes a range.
CA_EXTERN CAFrameRateRange CAFrameRateRangeMake(float minimum, float maximum, float preferred)
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));

/// Whether two ranges have the same three rates.
CA_EXTERN bool CAFrameRateRangeIsEqualToRange(CAFrameRateRange range, CAFrameRateRange other) API_AVAILABLE(macos(12.0), ios(15.0), macCatalyst(15.0));

CF_ASSUME_NONNULL_END
