#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <stdint.h>
#include <CoreFoundation/CFAvailability.h>
#include <CoreFoundation/CFBase.h>

#define COREVIDEO_TRUE (1 && 1)
#define COREVIDEO_FALSE (0 && 1)
#define COREVIDEO_SUPPORTS_DIRECT3D COREVIDEO_FALSE
#define COREVIDEO_SUPPORTS_OPENGL COREVIDEO_TRUE
#define COREVIDEO_SUPPORTS_OPENGLES COREVIDEO_FALSE
#define COREVIDEO_SUPPORTS_COLORSPACE COREVIDEO_TRUE
#define COREVIDEO_SUPPORTS_DISPLAYLINK COREVIDEO_TRUE
#define COREVIDEO_SUPPORTS_IOSURFACE COREVIDEO_TRUE
#define COREVIDEO_SUPPORTS_PREFETCH COREVIDEO_TRUE
#define COREVIDEO_SUPPORTS_IOSURFACE_PREFETCH COREVIDEO_TRUE
#define COREVIDEO_SUPPORTS_GLES_TEX_IMAGE_IOSURFACE COREVIDEO_SUPPORTS_IOSURFACE
#define COREVIDEO_SUPPORTS_METAL COREVIDEO_TRUE
#define COREVIDEO_SUPPORTS_PERMANENT_ALLOCATOR COREVIDEO_FALSE
#ifdef __OBJC__
#define COREVIDEO_USE_DERIVED_ENUMS_FOR_CONSTANTS COREVIDEO_TRUE
#else
#define COREVIDEO_USE_DERIVED_ENUMS_FOR_CONSTANTS COREVIDEO_FALSE
#endif
#define COREVIDEO_DECLARE_NULLABILITY COREVIDEO_TRUE

/// A set of options, one bit each.
typedef uint64_t CVOptionFlags;

#ifdef __cplusplus
extern "C" {
#endif

/// A moment as a SMPTE time code.
struct CVSMPTETime {
    SInt16 subframes;
    SInt16 subframeDivisor;
    UInt32 counter;
    UInt32 type;
    UInt32 flags;
    SInt16 hours;
    SInt16 minutes;
    SInt16 seconds;
    SInt16 frames;
};
typedef struct CVSMPTETime CVSMPTETime;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CVSMPTETimeType : uint32_t;
/// How many frames a second a time code counts, and whether it drops some numbers.
typedef enum CVSMPTETimeType CVSMPTETimeType;

enum CVSMPTETimeType : uint32_t {
    /// 24 frames a second.
    kCVSMPTETimeType24 = 0,
    /// 25 frames a second.
    kCVSMPTETimeType25 = 1,
    /// 30 frames a second, dropping numbers.
    kCVSMPTETimeType30Drop = 2,
    /// 30 frames a second.
    kCVSMPTETimeType30 = 3,
    /// 29.97 frames a second.
    kCVSMPTETimeType2997 = 4,
    /// 29.97 frames a second, dropping numbers.
    kCVSMPTETimeType2997Drop = 5,
    /// 60 frames a second.
    kCVSMPTETimeType60 = 6,
    /// 59.94 frames a second.
    kCVSMPTETimeType5994 = 7
};
#else
typedef uint32_t CVSMPTETimeType;

enum {
    /// 24 frames a second.
    kCVSMPTETimeType24 = 0,
    /// 25 frames a second.
    kCVSMPTETimeType25 = 1,
    /// 30 frames a second, dropping numbers.
    kCVSMPTETimeType30Drop = 2,
    /// 30 frames a second.
    kCVSMPTETimeType30 = 3,
    /// 29.97 frames a second.
    kCVSMPTETimeType2997 = 4,
    /// 29.97 frames a second, dropping numbers.
    kCVSMPTETimeType2997Drop = 5,
    /// 60 frames a second.
    kCVSMPTETimeType60 = 6,
    /// 59.94 frames a second.
    kCVSMPTETimeType5994 = 7
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CVSMPTETimeFlags : uint32_t;
/// What is known of a time code.
typedef enum CVSMPTETimeFlags CVSMPTETimeFlags;

enum CVSMPTETimeFlags : uint32_t {
    /// The whole time code is meaningful.
    kCVSMPTETimeValid = (1L << 0),
    /// The time code is advancing.
    kCVSMPTETimeRunning = (1L << 1)
};
#else
typedef uint32_t CVSMPTETimeFlags;

enum {
    /// The whole time code is meaningful.
    kCVSMPTETimeValid = (1L << 0),
    /// The time code is advancing.
    kCVSMPTETimeRunning = (1L << 1)
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CVTimeFlags : int32_t;
/// What is special about a time.
typedef enum CVTimeFlags CVTimeFlags;

enum CVTimeFlags : int32_t {
    /// The time isn't known.
    kCVTimeIsIndefinite = 1 << 0
};
#else
typedef int32_t CVTimeFlags;

enum {
    /// The time isn't known.
    kCVTimeIsIndefinite = 1 << 0
};
#endif

/// A time as a fraction: a number of units, and how many of them a second has.
typedef struct {
    int64_t timeValue;
    int32_t timeScale;
    int32_t flags;
} CVTime;
/// No time at all.
__attribute__((visibility("default"))) extern const CVTime kCVZeroTime;
/// A time that isn't known.
__attribute__((visibility("default"))) extern const CVTime kCVIndefiniteTime;

/// A moment of a display, on its own clock and on the host's.
typedef struct {
    uint32_t version;
    int32_t videoTimeScale;
    int64_t videoTime;
    uint64_t hostTime;
    double rateScalar;
    int64_t videoRefreshPeriod;
    CVSMPTETime smpteTime;
    uint64_t flags;
    uint64_t reserved;
} CVTimeStamp;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CVTimeStampFlags : uint64_t;
/// Which parts of a time stamp are filled in, and which field it is for.
typedef enum CVTimeStampFlags CVTimeStampFlags;

enum CVTimeStampFlags : uint64_t {
    /// `videoTime` is filled in.
    kCVTimeStampVideoTimeValid = (1L << 0),
    /// `hostTime` is filled in.
    kCVTimeStampHostTimeValid = (1L << 1),
    /// `smpteTime` is filled in.
    kCVTimeStampSMPTETimeValid = (1L << 2),
    /// `videoRefreshPeriod` is filled in.
    kCVTimeStampVideoRefreshPeriodValid = (1L << 3),
    /// `rateScalar` is filled in.
    kCVTimeStampRateScalarValid = (1L << 4),
    /// The moment is that of the top field.
    kCVTimeStampTopField = (1L << 16),
    /// The moment is that of the bottom field.
    kCVTimeStampBottomField = (1L << 17),
    /// Both the display's and the host's time are filled in.
    kCVTimeStampVideoHostTimeValid = (kCVTimeStampVideoTimeValid | kCVTimeStampHostTimeValid),
    /// The moment is that of either field.
    kCVTimeStampIsInterlaced = (kCVTimeStampTopField | kCVTimeStampBottomField)
};
#else
typedef uint64_t CVTimeStampFlags;

enum {
    /// `videoTime` is filled in.
    kCVTimeStampVideoTimeValid = (1L << 0),
    /// `hostTime` is filled in.
    kCVTimeStampHostTimeValid = (1L << 1),
    /// `smpteTime` is filled in.
    kCVTimeStampSMPTETimeValid = (1L << 2),
    /// `videoRefreshPeriod` is filled in.
    kCVTimeStampVideoRefreshPeriodValid = (1L << 3),
    /// `rateScalar` is filled in.
    kCVTimeStampRateScalarValid = (1L << 4),
    /// The moment is that of the top field.
    kCVTimeStampTopField = (1L << 16),
    /// The moment is that of the bottom field.
    kCVTimeStampBottomField = (1L << 17),
    /// Both the display's and the host's time are filled in.
    kCVTimeStampVideoHostTimeValid = (kCVTimeStampVideoTimeValid | kCVTimeStampHostTimeValid),
    /// The moment is that of either field.
    kCVTimeStampIsInterlaced = (kCVTimeStampTopField | kCVTimeStampBottomField)
};
#endif

#ifdef __cplusplus
}
#endif
