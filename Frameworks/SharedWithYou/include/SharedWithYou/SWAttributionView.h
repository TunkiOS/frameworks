#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AppKit/NSView.h>
#import <AppKit/NSMenu.h>
#import <SharedWithYouCore/SWDefines.h>
#import <SharedWithYou/SWHighlight.h>

@class SWAttributionView;
@class SWHighlight;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SWAttributionViewDisplayContext : NSInteger;
typedef enum SWAttributionViewDisplayContext SWAttributionViewDisplayContext;

enum __attribute__((swift_name("SWAttributionView.DisplayContext"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) SWAttributionViewDisplayContext : NSInteger {
    SWAttributionViewDisplayContextSummary = 0,
    SWAttributionViewDisplayContextDetail
};
enum __attribute__((enum_extensibility(open))) SWAttributionViewHorizontalAlignment : NSInteger;
typedef enum SWAttributionViewHorizontalAlignment SWAttributionViewHorizontalAlignment;

enum __attribute__((swift_name("SWAttributionView.HorizontalAlignment"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) SWAttributionViewHorizontalAlignment : NSInteger {
    SWAttributionViewHorizontalAlignmentDefault = 0,
    SWAttributionViewHorizontalAlignmentLeading,
    SWAttributionViewHorizontalAlignmentCenter,
    SWAttributionViewHorizontalAlignmentTrailing
};
enum __attribute__((enum_extensibility(open))) SWAttributionViewBackgroundStyle : NSInteger;
typedef enum SWAttributionViewBackgroundStyle SWAttributionViewBackgroundStyle;

enum __attribute__((swift_name("SWAttributionView.BackgroundStyle"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) SWAttributionViewBackgroundStyle : NSInteger {
    SWAttributionViewBackgroundStyleDefault = 0,
    SWAttributionViewBackgroundStyleColor,
    SWAttributionViewBackgroundStyleMaterial
};

API_AVAILABLE(macos(13.0)) __attribute__((visibility("default")))
@interface SWAttributionView : NSView
@property (readwrite, nonatomic, strong, nullable) SWHighlight *highlight;
@property (assign, readwrite, nonatomic) SWAttributionViewDisplayContext displayContext;
@property (assign, readwrite, nonatomic) SWAttributionViewHorizontalAlignment horizontalAlignment;
@property (assign, readwrite, nonatomic) SWAttributionViewBackgroundStyle backgroundStyle;
@property (assign, readwrite, nonatomic) CGFloat preferredMaxLayoutWidth;
@property (readonly, nonatomic, strong) NSMenu * _Nonnull highlightMenu;
@property (readwrite, nonatomic, strong, nullable) NSString *menuTitleForHideAction;
@property (readwrite, nonatomic, strong, nullable) NSMenuItem *supplementalMenu;
@property (assign, readwrite, nonatomic) BOOL enablesMarquee API_UNAVAILABLE(ios, macos);
@end

#ifdef __cplusplus
}
#endif
