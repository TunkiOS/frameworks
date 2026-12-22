#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <ImageKit/ImageKitBase.h>

@class IKFilterBrowserView;

@interface IKFilterBrowserPanel : NSPanel {
@protected
    id _filterBrowserView;
}
+ (id)filterBrowserPanelWithStyleMask:(unsigned int)styleMask;
- (NSString *)filterName;
@end

@interface IKFilterBrowserPanel(IKFilterBrowserPanelRuntime)
- (void)beginWithOptions:(NSDictionary *)inOptions modelessDelegate:(id)modelessDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo;
- (void)beginSheetWithOptions:(NSDictionary *)inOptions modalForWindow:(NSWindow *)docWindow modalDelegate:(id)modalDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo;
- (int)runModalWithOptions:(NSDictionary *)inOptions;
- (IKFilterBrowserView *)filterBrowserViewWithOptions:(NSDictionary *)inOptions;
- (void)finish:(id)sender;
@end

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const IKFilterBrowserFilterSelectedNotification;
extern NSString *const IKFilterBrowserFilterDoubleClickNotification;
extern NSString *const IKFilterBrowserWillPreviewFilterNotification;
extern NSString *const IKFilterBrowserShowCategories;
extern NSString *const IKFilterBrowserShowPreview;
extern NSString *const IKFilterBrowserExcludeCategories;
extern NSString *const IKFilterBrowserExcludeFilters;
extern NSString *const IKFilterBrowserDefaultInputImage;

#ifdef __cplusplus
}
#endif
