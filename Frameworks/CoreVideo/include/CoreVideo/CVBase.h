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

typedef uint64_t CVOptionFlags;

#ifdef __cplusplus
extern "C" {
#endif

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
typedef enum CVSMPTETimeType CVSMPTETimeType;

enum CVSMPTETimeType : uint32_t {
    kCVSMPTETimeType24 = 0,
    kCVSMPTETimeType25 = 1,
    kCVSMPTETimeType30Drop = 2,
    kCVSMPTETimeType30 = 3,
    kCVSMPTETimeType2997 = 4,
    kCVSMPTETimeType2997Drop = 5,
    kCVSMPTETimeType60 = 6,
    kCVSMPTETimeType5994 = 7
};
#else
typedef uint32_t CVSMPTETimeType;

enum {
    kCVSMPTETimeType24 = 0,
    kCVSMPTETimeType25 = 1,
    kCVSMPTETimeType30Drop = 2,
    kCVSMPTETimeType30 = 3,
    kCVSMPTETimeType2997 = 4,
    kCVSMPTETimeType2997Drop = 5,
    kCVSMPTETimeType60 = 6,
    kCVSMPTETimeType5994 = 7
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CVSMPTETimeFlags : uint32_t;
typedef enum CVSMPTETimeFlags CVSMPTETimeFlags;

enum CVSMPTETimeFlags : uint32_t {
    kCVSMPTETimeValid = (1L << 0),
    kCVSMPTETimeRunning = (1L << 1)
};
#else
typedef uint32_t CVSMPTETimeFlags;

enum {
    kCVSMPTETimeValid = (1L << 0),
    kCVSMPTETimeRunning = (1L << 1)
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CVTimeFlags : int32_t;
typedef enum CVTimeFlags CVTimeFlags;

enum CVTimeFlags : int32_t {
    kCVTimeIsIndefinite = 1 << 0
};
#else
typedef int32_t CVTimeFlags;

enum {
    kCVTimeIsIndefinite = 1 << 0
};
#endif

typedef struct {
    int64_t timeValue;
    int32_t timeScale;
    int32_t flags;
} CVTime;
__attribute__((visibility("default"))) extern const CVTime kCVZeroTime;
__attribute__((visibility("default"))) extern const CVTime kCVIndefiniteTime;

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
typedef enum CVTimeStampFlags CVTimeStampFlags;

enum CVTimeStampFlags : uint64_t {
    kCVTimeStampVideoTimeValid = (1L << 0),
    kCVTimeStampHostTimeValid = (1L << 1),
    kCVTimeStampSMPTETimeValid = (1L << 2),
    kCVTimeStampVideoRefreshPeriodValid = (1L << 3),
    kCVTimeStampRateScalarValid = (1L << 4),
    kCVTimeStampTopField = (1L << 16),
    kCVTimeStampBottomField = (1L << 17),
    kCVTimeStampVideoHostTimeValid = (kCVTimeStampVideoTimeValid | kCVTimeStampHostTimeValid),
    kCVTimeStampIsInterlaced = (kCVTimeStampTopField | kCVTimeStampBottomField)
};
#else
typedef uint64_t CVTimeStampFlags;

enum {
    kCVTimeStampVideoTimeValid = (1L << 0),
    kCVTimeStampHostTimeValid = (1L << 1),
    kCVTimeStampSMPTETimeValid = (1L << 2),
    kCVTimeStampVideoRefreshPeriodValid = (1L << 3),
    kCVTimeStampRateScalarValid = (1L << 4),
    kCVTimeStampTopField = (1L << 16),
    kCVTimeStampBottomField = (1L << 17),
    kCVTimeStampVideoHostTimeValid = (kCVTimeStampVideoTimeValid | kCVTimeStampHostTimeValid),
    kCVTimeStampIsInterlaced = (kCVTimeStampTopField | kCVTimeStampBottomField)
};
#endif

#ifdef __cplusplus
}
#endif
