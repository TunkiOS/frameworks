#pragma once
#include <os/availability.h>
#import <QuartzFilters/QuartzFilter.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) extern Boolean globalUpdateOK;

API_UNAVAILABLE(ios)
@interface QuartzFilterView : NSView
- (void)sizeToFit API_UNAVAILABLE(ios);
@end

API_UNAVAILABLE(ios)
@interface QuartzFilterManager : NSObject {
@protected
    id _privateData;
}
+ (QuartzFilterManager *)filterManager API_UNAVAILABLE(ios);
+ (NSArray *)filtersInDomains:(NSArray *)domains API_UNAVAILABLE(ios);
- (NSPanel *)filterPanel API_UNAVAILABLE(ios);
- (QuartzFilterView *)filterView API_UNAVAILABLE(ios);
- (QuartzFilter *)selectedFilter API_UNAVAILABLE(ios);
- (BOOL)selectFilter:(QuartzFilter *)filter API_UNAVAILABLE(ios);
- (void)setDelegate:(id)aDelegate API_UNAVAILABLE(ios);
- (id)delegate API_UNAVAILABLE(ios);
- (QuartzFilter *)importFilter:(NSDictionary *)filterProperties API_UNAVAILABLE(ios);
@end

@interface NSObject(QuartzFilterManagerDelegate)
- (void)quartzFilterManager:(QuartzFilterManager *)sender didAddFilter:(QuartzFilter *)filter API_UNAVAILABLE(ios);
- (void)quartzFilterManager:(QuartzFilterManager *)sender didRemoveFilter:(QuartzFilter *)filter API_UNAVAILABLE(ios);
- (void)quartzFilterManager:(QuartzFilterManager *)sender didModifyFilter:(QuartzFilter *)filter API_UNAVAILABLE(ios);
- (void)quartzFilterManager:(QuartzFilterManager *)sender didSelectFilter:(QuartzFilter *)filter API_UNAVAILABLE(ios);
@end

API_UNAVAILABLE(ios) extern NSString *kQuartzFilterApplicationDomain;
API_UNAVAILABLE(ios) extern NSString *kQuartzFilterPDFWorkflowDomain;
API_UNAVAILABLE(ios) extern NSString *kQuartzFilterPrintingDomain;
API_UNAVAILABLE(ios) extern NSString *kQuartzFilterManagerDidAddFilterNotification;
API_UNAVAILABLE(ios) extern NSString *kQuartzFilterManagerDidRemoveFilterNotification;
API_UNAVAILABLE(ios) extern NSString *kQuartzFilterManagerDidModifyFilterNotification;
API_UNAVAILABLE(ios) extern NSString *kQuartzFilterManagerDidSelectFilterNotification;

#ifdef __cplusplus
}
#endif
