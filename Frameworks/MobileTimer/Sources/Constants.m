// The constants MobileTimer exports, with the values Apple's has on macOS 27.0.
#import <MobileTimer/MobileTimer.h>

NSNotificationName const MTAlarmManagerAlarmsAdded = @"MTAlarmManagerAlarmsAdded";
NSNotificationName const MTAlarmManagerAlarmsUpdated = @"MTAlarmManagerAlarmsUpdated";
NSNotificationName const MTAlarmManagerAlarmsRemoved = @"MTAlarmManagerAlarmsRemoved";
NSNotificationName const MTAlarmManagerAlarmsChanged = @"MTAlarmManagerAlarmsChanged";
NSNotificationName const MTAlarmManagerAlarmFired = @"MTAlarmManagerAlarmFired";
NSNotificationName const MTAlarmManagerFiringAlarmChanged = @"MTAlarmManagerFiringAlarmChanged";
NSNotificationName const MTAlarmManagerFiringAlarmDismissed = @"MTAlarmManagerFiringAlarmDismissed";
NSNotificationName const MTAlarmManagerNextAlarmChanged = @"MTAlarmManagerNextAlarmChanged";
NSNotificationName const MTAlarmManagerStateReset = @"MTAlarmManagerStateReset";
NSString *const MTAlarmManagerAlarmsKey = @"Alarms";
NSString *const MTAlarmManagerNextAlarmKey = @"NextAlarm";
NSErrorDomain const MTAlarmManagerErrorDomain = @"com.apple.mobiletimer.MTAlarmManager";

NSNotificationName const MTTimerManagerTimersAdded = @"MTTimerManagerTimersAdded";
NSNotificationName const MTTimerManagerTimersUpdated = @"MTTimerManagerTimersUpdated";
NSNotificationName const MTTimerManagerTimersRemoved = @"MTTimerManagerTimersRemoved";
NSNotificationName const MTTimerManagerTimersChanged = @"MTTimerManagerTimersChanged";
NSNotificationName const MTTimerManagerTimerFired = @"MTTimerManagerTimerFired";
NSNotificationName const MTTimerManagerFiringTimerChanged = @"MTTimerManagerFiringTimerChanged";
NSNotificationName const MTTimerManagerFiringTimerDismissed = @"MTTimerManagerFiringTimerDismissed";
NSNotificationName const MTTimerManagerNextTimerChanged = @"MTTimerManagerNextTimerChanged";
NSNotificationName const MTTimerManagerStateReset = @"MTTimerManagerStateReset";
NSNotificationName const MTTimerManagerRecentDurationsUpdated = @"MTTimerManagerRecentDurationsUpdated";
NSNotificationName const MTTimerManagerFavoriteDurationsUpdated = @"MTTimerManagerFavoriteDurationsUpdated";
NSNotificationName const MTTimerManagerLatestDurationUpdated = @"MTTimerManagerLatestDurationUpdated";
NSString *const MTTimerManagerTimersKey = @"Timers";
NSString *const MTTimerManagerNextTimerKey = @"NextTimer";
NSString *const MTTimerManagerDurationsKey = @"Durations";

NSNotificationName const MTStopwatchManagerStopwatchCreated = @"MTStopwatchManagerStopwatchCreated";
NSNotificationName const MTStopwatchManagerStopwatchUpdated = @"MTStopwatchManagerStopwatchUpdated";
NSNotificationName const MTStopwatchManagerStopwatchDeleted = @"MTStopwatchManagerStopwatchDeleted";
NSNotificationName const MTStopwatchManagerDidStartLapTimer = @"MTStopwatchManagerDidStartLapTimer";
NSNotificationName const MTStopwatchManagerDidPauseLapTimer = @"MTStopwatchManagerDidPauseLapTimer";
NSNotificationName const MTStopwatchManagerDidResumeLapTimer = @"MTStopwatchManagerDidResumeLapTimer";
NSNotificationName const MTStopwatchManagerDidLapLapTimer = @"MTStopwatchManagerDidLapLapTimer";
NSNotificationName const MTStopwatchManagerDidResetLapTimer = @"MTStopwatchManagerDidResetLapTimer";
NSNotificationName const MTStopwatchManagerDidClearAllLaps = @"MTStopwatchManagerDidClearAllLaps";
NSNotificationName const MTStopwatchManagerLapAdded = @"MTStopwatchManagerLapAdded";
NSString *const MTStopwatchManagerStopwatchKey = @"Stopwatch";

NSInteger const WorldClockMaximumCount = 24;
