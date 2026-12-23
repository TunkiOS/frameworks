# MobileTimer

The private framework behind Clock: timers, alarms, stopwatches and the cities of the world clock. It has no public header or documentation.

## Layout

- `include/MobileTimer`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Private/Sources/MobileTimerPrivate`: how a timer runs, when an alarm is next, what is saved and due, and the parts of a time of day. It
  builds on Linux.
- `Sources`: the classes.
- `Tests`: a program. With `ONLY_VALUES=1` it leaves out the managers, and then also passes on Apple's framework.

It is built on `NetAppsUtilities` for futures, `AppSupport` for cities, and `ToneLibrary` for sounds.

## Where timers and alarms live

Apple's managers talk to a service that keeps the person's timers and alarms, and rings even when Clock isn't open. There is no such service
here. All managers of a program share its timers and alarms, which are saved in the program's own preferences.

- They ring while the program runs its main run loop. What was due while it didn't run rings when a manager is first made.
- A sound goes on until the timer or alarm is dismissed, snoozed, changed so that it runs again, or removed. Showing it is the program's
  part: `MTTimerManagerTimerFired` and `MTAlarmManagerAlarmFired` tell when.
- Stopwatches are kept while the program runs, and aren't saved.
- A timer that is added while it runs becomes the latest and a recent duration.
- The first two cities, and how long a new timer takes (15 minutes) and which durations are offered to everyone, are fixed.

## Differences

- Names such as "Timer" and "Alarm" are in English.
- Rows that don't exist are nil. Apple's data sources raise an exception.
- `WorldClockCity` keeps the names it was saved with, also when the language is another.

## Not implemented

Alarms for sleep, the timer of Siri and Control Center ("the current timer"), archives (`NSCoding`), the blocks of
`registerRefreshBlock:forObserver:` and its kind, whose arguments are unknown, the C functions other than `FormatTime` and
`MTCurrentDateProvider`, and all other classes.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh MobileTimer
swift test --filter MobileTimerPrivateTests
```
