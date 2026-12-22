/// Rez definitions for HIClockView.h: its constants and resource templates.

#ifndef __HICLOCKVIEW_R__
#define __HICLOCKVIEW_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Control clock time proc.
#define kControlClockTimeProc 240
/// Control clock time seconds proc.
#define kControlClockTimeSecondsProc 241
/// Control clock date proc.
#define kControlClockDateProc 242
/// Control clock month year proc.
#define kControlClockMonthYearProc 243

/// Control clock type hour minute.
#define kControlClockTypeHourMinute 0
/// Control clock type hour minute second.
#define kControlClockTypeHourMinuteSecond 1
/// Control clock type month day year.
#define kControlClockTypeMonthDayYear 2
/// Control clock type month year.
#define kControlClockTypeMonthYear 3

/// Control clock flag standard.
#define kControlClockFlagStandard 0
/// Control clock no flags.
#define kControlClockNoFlags 0
/// Control clock flag display only.
#define kControlClockFlagDisplayOnly 1
/// Control clock is display only.
#define kControlClockIsDisplayOnly 1
/// Control clock flag live.
#define kControlClockFlagLive 2
/// Control clock is live.
#define kControlClockIsLive 2

/// Control kind clock.
#define kControlKindClock 'clck'
/// Control clock long date tag.
#define kControlClockLongDateTag 'date'
/// Control clock absolute time tag.
#define kControlClockAbsoluteTimeTag 'abst'
/// Control clock font style tag.
#define kControlClockFontStyleTag 'font'
/// Control clock animating tag.
#define kControlClockAnimatingTag 'anim'

#endif
