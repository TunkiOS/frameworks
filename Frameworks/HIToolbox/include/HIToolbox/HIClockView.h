/// The clock and date view.
#ifndef __HICLOCKVIEW__
#define __HICLOCKVIEW__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Constants.
enum {
    /// Event class clock view.
    kEventClassClockView = 'cloc'
};

/// Constants.
enum {
    /// Event clock date or time changed.
    kEventClockDateOrTimeChanged = 1
};

/// Control clock values.
enum {
    /// Control clock: time proc.
    kControlClockTimeProc = 240,
    /// Control clock: time seconds proc.
    kControlClockTimeSecondsProc = 241,
    /// Control clock: date proc.
    kControlClockDateProc = 242,
    /// Control clock: month year proc.
    kControlClockMonthYearProc = 243
};

/// The control clock type type.
typedef UInt16 ControlClockType;

/// Control clock type values.
enum {
    /// Control clock type: hour minute.
    kControlClockTypeHourMinute = 0,
    /// Control clock type: hour minute second.
    kControlClockTypeHourMinuteSecond = 1,
    /// Control clock type: month day year.
    kControlClockTypeMonthDayYear = 2,
    /// Control clock type: month year.
    kControlClockTypeMonthYear = 3
};

/// The control clock flags type.
typedef UInt32 ControlClockFlags;

/// Control clock values.
enum {
    /// Control clock: flag standard.
    kControlClockFlagStandard = 0,
    /// Control clock: no flags.
    kControlClockNoFlags = 0,
    /// Control clock: flag display only.
    kControlClockFlagDisplayOnly = 1,
    /// Control clock: is display only.
    kControlClockIsDisplayOnly = 1,
    /// Control clock: flag live.
    kControlClockFlagLive = 2,
    /// Control clock: is live.
    kControlClockIsLive = 2
};

/// Constants.
enum {
    /// Control kind clock.
    kControlKindClock = 'clck'
};

/// The HIObject class identifier of the HI clock view.
#define kHIClockViewClassID CFSTR ("com.apple.HIClock")

/// Control clock values.
enum {
    /// Control clock: long date tag.
    kControlClockLongDateTag = 'date',
    /// Control clock: absolute time tag.
    kControlClockAbsoluteTimeTag = 'abst',
    /// Control clock: font style tag.
    kControlClockFontStyleTag = kControlFontStyleTag,
    /// Control clock: animating tag.
    kControlClockAnimatingTag = 'anim'
};

#if !__LP64__

/// Makes a control that shows a time or a date, and lets it be changed unless the flags say otherwise.
extern OSStatus CreateClockControl(WindowRef window, const Rect *boundsRect, ControlClockType clockType, ControlClockFlags clockFlags, ControlRef *outControl);

#endif

#ifdef __cplusplus
}
#endif

#endif /* __HICLOCKVIEW__ */
