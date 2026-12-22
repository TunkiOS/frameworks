// The constants WidgetKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <WidgetKit/WidgetKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const NSUserActivityTypeLiveActivity = @"NSUserActivityTypeLiveActivity";
NSString *const WGWidgetUserInfoKeyActivityID = @"WGWidgetUserInfoKeyActivityID";
NSString *const WGWidgetUserInfoKeyFamily = @"WGWidgetUserInfoKeyFamily";
NSString *const WGWidgetUserInfoKeyKind = @"WGWidgetUserInfoKeyKind";
