// Written for this project: Apple publishes no header for these functions. The names are those the library exports, and the types were found
// by calling them on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The text of a length of time, as in "05:09" or "1:02:03", with hundredths of a second if asked. `hasHours` receives whether there are hours in it.
FOUNDATION_EXPORT NSString *FormatTime(NSTimeInterval seconds, BOOL *_Nullable hasHours, BOOL showsHundredths);

/// Says what time it is.
typedef NSDate *_Nonnull (^MTDateProvider)(void);

/// The block that says what time it is now. It is always the same one.
FOUNDATION_EXPORT MTDateProvider MTCurrentDateProvider(void);

NS_ASSUME_NONNULL_END
