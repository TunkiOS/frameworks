#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Foundation/NSURLRequest.h>
#import <WebKit/WebKitAvailability.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.3, 10.14)) {
    WebMenuItemTagOpenLinkInNewWindow = 1,
    WebMenuItemTagDownloadLinkToDisk,
    WebMenuItemTagCopyLinkToClipboard,
    WebMenuItemTagOpenImageInNewWindow,
    WebMenuItemTagDownloadImageToDisk,
    WebMenuItemTagCopyImageToClipboard,
    WebMenuItemTagOpenFrameInNewWindow,
    WebMenuItemTagCopy,
    WebMenuItemTagGoBack,
    WebMenuItemTagGoForward,
    WebMenuItemTagStop,
    WebMenuItemTagReload,
    WebMenuItemTagCut,
    WebMenuItemTagPaste,
    WebMenuItemTagSpellingGuess,
    WebMenuItemTagNoGuessesFound,
    WebMenuItemTagIgnoreSpelling,
    WebMenuItemTagLearnSpelling,
    WebMenuItemTagOther,
    WebMenuItemTagSearchInSpotlight,
    WebMenuItemTagSearchWeb,
    WebMenuItemTagLookUpInDictionary,
    WebMenuItemTagOpenWithDefaultApplication,
    WebMenuItemPDFActualSize,
    WebMenuItemPDFZoomIn,
    WebMenuItemPDFZoomOut,
    WebMenuItemPDFAutoSize,
    WebMenuItemPDFSinglePage,
    WebMenuItemPDFFacingPages,
    WebMenuItemPDFContinuous,
    WebMenuItemPDFNextPage,
    WebMenuItemPDFPreviousPage
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) WebDragDestinationAction : NSUInteger;
typedef enum WebDragDestinationAction WebDragDestinationAction;

enum API_DEPRECATED("No longer supported.", macos(10.3, 10.14)) WebDragDestinationAction : NSUInteger {
    WebDragDestinationActionNone = 0,
    WebDragDestinationActionDHTML = 1,
    WebDragDestinationActionEdit = 2,
    WebDragDestinationActionLoad = 4,
    WebDragDestinationActionAny = (2147483647 * 2U + 1U)
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) WebDragSourceAction : NSUInteger;
typedef enum WebDragSourceAction WebDragSourceAction;

enum API_DEPRECATED("No longer supported.", macos(10.3, 10.14)) WebDragSourceAction : NSUInteger {
    WebDragSourceActionNone = 0,
    WebDragSourceActionDHTML = 1,
    WebDragSourceActionImage = 2,
    WebDragSourceActionLink = 4,
    WebDragSourceActionSelection = 8,
    WebDragSourceActionAny = (2147483647 * 2U + 1U)
};

API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@protocol WebOpenPanelResultListener <NSObject>
- (void)chooseFilename:(NSString *)fileName;
- (void)chooseFilenames:(NSArray *)fileNames API_AVAILABLE(macos(10.6));
- (void)cancel;
@end

@class WebFrame;
@class WebFrameView;
@class WebView;

API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@protocol WebUIDelegate <NSObject>
@optional
- (WebView *)webView:(WebView *)sender createWebViewWithRequest:(NSURLRequest *)request;
- (void)webViewShow:(WebView *)sender;
- (WebView *)webView:(WebView *)sender createWebViewModalDialogWithRequest:(NSURLRequest *)request;
- (void)webViewRunModal:(WebView *)sender;
- (void)webViewClose:(WebView *)sender;
- (void)webViewFocus:(WebView *)sender;
- (void)webViewUnfocus:(WebView *)sender;
- (NSResponder *)webViewFirstResponder:(WebView *)sender;
- (void)webView:(WebView *)sender makeFirstResponder:(NSResponder *)responder;
- (void)webView:(WebView *)sender setStatusText:(NSString *)text;
- (NSString *)webViewStatusText:(WebView *)sender;
- (BOOL)webViewAreToolbarsVisible:(WebView *)sender;
- (void)webView:(WebView *)sender setToolbarsVisible:(BOOL)visible;
- (BOOL)webViewIsStatusBarVisible:(WebView *)sender;
- (void)webView:(WebView *)sender setStatusBarVisible:(BOOL)visible;
- (BOOL)webViewIsResizable:(WebView *)sender;
- (void)webView:(WebView *)sender setResizable:(BOOL)resizable;
- (void)webView:(WebView *)sender setFrame:(NSRect)frame;
- (NSRect)webViewFrame:(WebView *)sender;
- (void)webView:(WebView *)sender runJavaScriptAlertPanelWithMessage:(NSString *)message initiatedByFrame:(WebFrame *)frame;
- (BOOL)webView:(WebView *)sender runJavaScriptConfirmPanelWithMessage:(NSString *)message initiatedByFrame:(WebFrame *)frame;
- (NSString *)webView:(WebView *)sender runJavaScriptTextInputPanelWithPrompt:(NSString *)prompt defaultText:(NSString *)defaultText initiatedByFrame:(WebFrame *)frame;
- (BOOL)webView:(WebView *)sender runBeforeUnloadConfirmPanelWithMessage:(NSString *)message initiatedByFrame:(WebFrame *)frame;
- (void)webView:(WebView *)sender runOpenPanelForFileButtonWithResultListener:(id<WebOpenPanelResultListener>)resultListener;
- (void)webView:(WebView *)sender runOpenPanelForFileButtonWithResultListener:(id<WebOpenPanelResultListener>)resultListener allowMultipleFiles:(BOOL)allowMultipleFiles API_AVAILABLE(macos(10.6));
- (void)webView:(WebView *)sender mouseDidMoveOverElement:(NSDictionary *)elementInformation modifierFlags:(NSUInteger)modifierFlags;
- (NSArray *)webView:(WebView *)sender contextMenuItemsForElement:(NSDictionary *)element defaultMenuItems:(NSArray *)defaultMenuItems;
- (BOOL)webView:(WebView *)webView validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)item defaultValidation:(BOOL)defaultValidation;
- (BOOL)webView:(WebView *)webView shouldPerformAction:(SEL)action fromSender:(id)sender;
- (NSUInteger)webView:(WebView *)webView dragDestinationActionMaskForDraggingInfo:(id<NSDraggingInfo>)draggingInfo;
- (void)webView:(WebView *)webView willPerformDragDestinationAction:(WebDragDestinationAction)action forDraggingInfo:(id<NSDraggingInfo>)draggingInfo;
- (NSUInteger)webView:(WebView *)webView dragSourceActionMaskForPoint:(NSPoint)point;
- (void)webView:(WebView *)webView willPerformDragSourceAction:(WebDragSourceAction)action fromPoint:(NSPoint)point withPasteboard:(NSPasteboard *)pasteboard;
- (void)webView:(WebView *)sender printFrameView:(WebFrameView *)frameView;
- (float)webViewHeaderHeight:(WebView *)sender;
- (float)webViewFooterHeight:(WebView *)sender;
- (void)webView:(WebView *)sender drawHeaderInRect:(NSRect)rect;
- (void)webView:(WebView *)sender drawFooterInRect:(NSRect)rect;
- (void)webView:(WebView *)sender runJavaScriptAlertPanelWithMessage:(NSString *)message API_DEPRECATED("No longer supported.", macos(10.3, 10.5));
- (BOOL)webView:(WebView *)sender runJavaScriptConfirmPanelWithMessage:(NSString *)message API_DEPRECATED("No longer supported.", macos(10.3, 10.5));
- (NSString *)webView:(WebView *)sender runJavaScriptTextInputPanelWithPrompt:(NSString *)prompt defaultText:(NSString *)defaultText API_DEPRECATED("No longer supported.", macos(10.3, 10.5));
- (void)webView:(WebView *)sender setContentRect:(NSRect)frame API_DEPRECATED("No longer supported.", macos(10.3, 10.5));
- (NSRect)webViewContentRect:(WebView *)sender API_DEPRECATED("No longer supported.", macos(10.3, 10.5));
@end

#ifdef __cplusplus
}
#endif
