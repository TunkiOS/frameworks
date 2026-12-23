// The constants WebKitLegacy exports, with the values the installed library holds.
#import <WebKit/WebKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"JavaScriptCore\"");
__asm__(".linker_option \"-framework\", \"Network\"");

NSString *const DOMEventException = @"DOMEventException";
NSString *const DOMException = @"DOMException";
NSString *const DOMRangeException = @"DOMRangeException";
NSString *const DOMXPathException = @"DOMXPathException";
NSString *WebActionButtonKey = @"WebActionButtonKey";
NSString *WebActionElementKey = @"WebActionElementKey";
NSString *WebActionModifierFlagsKey = @"WebActionModifierFlagsKey";
NSString *WebActionNavigationTypeKey = @"WebActionNavigationTypeKey";
NSString *WebActionOriginalURLKey = @"WebActionOriginalURLKey";
NSString *WebArchivePboardType = @"Apple Web Archive pasteboard type";
NSString *WebElementDOMNodeKey = @"WebElementDOMNode";
NSString *WebElementFrameKey = @"WebElementFrame";
NSString *WebElementImageAltStringKey = @"WebElementImageAltString";
NSString *WebElementImageKey = @"WebElementImage";
NSString *WebElementImageRectKey = @"WebElementImageRect";
NSString *WebElementImageURLKey = @"WebElementImageURL";
NSString *WebElementIsSelectedKey = @"WebElementIsSelected";
NSString *WebElementLinkLabelKey = @"WebElementLinkLabel";
NSString *WebElementLinkTargetFrameKey = @"WebElementTargetFrame";
NSString *WebElementLinkTitleKey = @"WebElementLinkTitle";
NSString *WebElementLinkURLKey = @"WebElementLinkURL";
NSString *WebHistoryAllItemsRemovedNotification = @"WebHistoryAllItemsRemovedNotification";
NSString *WebHistoryItemChangedNotification = @"WebHistoryItemChangedNotification";
NSString *WebHistoryItemsAddedNotification = @"WebHistoryItemsAddedNotification";
NSString *WebHistoryItemsKey = @"WebHistoryItems";
NSString *WebHistoryItemsRemovedNotification = @"WebHistoryItemsRemovedNotification";
NSString *WebHistoryLoadedNotification = @"WebHistoryLoadedNotification";
NSString *WebHistorySavedNotification = @"WebHistorySavedNotification";
NSString *WebKitErrorDomain = @"WebKitErrorDomain";
NSString *const WebKitErrorMIMETypeKey = @"WebKitErrorMIMETypeKey";
NSString *const WebKitErrorPlugInNameKey = @"WebKitErrorPlugInNameKey";
NSString *const WebKitErrorPlugInPageURLStringKey = @"WebKitErrorPlugInPageURLStringKey";
NSString *WebPlugInAttributesKey = @"WebPlugInAttributesKey";
NSString *WebPlugInBaseURLKey = @"WebPlugInBaseURLKey";
NSString *WebPlugInContainerKey = @"WebPlugInContainerKey";
NSString *WebPlugInContainingElementKey = @"WebPlugInContainingElementKey";
NSString *WebPlugInShouldLoadMainResourceKey = @"WebPlugInShouldLoadMainResourceKey";
NSString *WebPreferencesChangedNotification = @"WebPreferencesChangedNotification";
NSString *const WebViewDidBeginEditingNotification = @"WebViewDidBeginEditingNotification";
NSString *const WebViewDidChangeNotification = @"WebViewDidChangeNotification";
NSString *const WebViewDidChangeSelectionNotification = @"WebViewDidChangeSelectionNotification";
NSString *const WebViewDidChangeTypingStyleNotification = @"WebViewDidChangeTypingStyleNotification";
NSString *const WebViewDidEndEditingNotification = @"WebViewDidEndEditingNotification";
NSString *WebViewProgressEstimateChangedNotification = @"WebProgressEstimateChangedNotification";
NSString *WebViewProgressFinishedNotification = @"WebProgressFinishedNotification";
NSString *WebViewProgressStartedNotification = @"WebProgressStartedNotification";
