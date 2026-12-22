// Placeholder bodies for what QuartzFilters declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <QuartzFilters/QuartzFilters.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "QuartzFilters: %s is not implemented\n", name);
    abort();
}


@implementation QuartzFilter
+ (QuartzFilter *)quartzFilterWithURL:(NSURL *)aURL { Stop(__func__); }
+ (QuartzFilter *)quartzFilterWithProperties:(NSDictionary *)properties { Stop(__func__); }
+ (QuartzFilter *)quartzFilterWithOutputIntents:(NSArray *)outputIntents { Stop(__func__); }
- (NSDictionary *)properties { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (BOOL)applyToContext:(CGContextRef)aContext { Stop(__func__); }
- (void)removeFromContext:(CGContextRef)aContext { Stop(__func__); }
@end

@implementation QuartzFilterManager
+ (QuartzFilterManager *)filterManager { Stop(__func__); }
+ (NSArray *)filtersInDomains:(NSArray *)domains { Stop(__func__); }
- (NSPanel *)filterPanel { Stop(__func__); }
- (QuartzFilterView *)filterView { Stop(__func__); }
- (QuartzFilter *)selectedFilter { Stop(__func__); }
- (BOOL)selectFilter:(QuartzFilter *)filter { Stop(__func__); }
- (void)setDelegate:(id)aDelegate { Stop(__func__); }
- (id)delegate { Stop(__func__); }
- (QuartzFilter *)importFilter:(NSDictionary *)filterProperties { Stop(__func__); }
@end

@implementation QuartzFilterView
- (void)sizeToFit { Stop(__func__); }
@end
