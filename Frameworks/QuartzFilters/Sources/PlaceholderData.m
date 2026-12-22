// The constants QuartzFilters exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <QuartzFilters/QuartzFilters.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

Boolean globalUpdateOK = 1;
NSString *kQuartzFilterApplicationDomain = @"QuartzFilterApplicationDomain";
NSString *kQuartzFilterManagerDidAddFilterNotification = @"QuartzFilterManagerDidAddFilterNotification";
NSString *kQuartzFilterManagerDidModifyFilterNotification = @"QuartzFilterManagerDidModifyFilterNotification";
NSString *kQuartzFilterManagerDidRemoveFilterNotification = @"QuartzFilterManagerDidRemoveFilterNotification";
NSString *kQuartzFilterManagerDidSelectFilterNotification = @"QuartzFilterManagerDidSelectFilterNotification";
NSString *kQuartzFilterPDFWorkflowDomain = @"QuartzFilterPDFWorkflowDomain";
NSString *kQuartzFilterPrintingDomain = @"QuartzFilterPrintingDomain";
