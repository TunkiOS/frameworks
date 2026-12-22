#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>
#import <AppKit/AppKit.h>

@class DOMCSSStyleDeclaration;
@class DOMDocument;
@class DOMElement;
@class DOMNode;
@class DOMRange;
@class WebArchive;
@class WebBackForwardList;
@class WebDataSource;
@class WebFrame;
@class WebFrameView;
@class WebHistoryItem;
@class WebPreferences;
@class WebScriptObject;
@class WebViewPrivate;
@protocol WebDownloadDelegate;
@protocol WebEditingDelegate;
@protocol WebFrameLoadDelegate;
@protocol WebPolicyDelegate;
@protocol WebResourceLoadDelegate;
@protocol WebUIDelegate;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *WebElementDOMNodeKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementFrameKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementImageAltStringKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementImageKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementImageRectKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementImageURLKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementIsSelectedKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementLinkURLKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementLinkTargetFrameKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementLinkTitleKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebElementLinkLabelKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebViewProgressStartedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebViewProgressEstimateChangedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebViewProgressFinishedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@interface WebView : NSView {
@private
    WebViewPrivate *_private;
}
+ (BOOL)canShowMIMEType:(NSString *)MIMEType;
+ (BOOL)canShowMIMETypeAsHTML:(NSString *)MIMEType;
+ (NSArray *)MIMETypesShownAsHTML;
+ (void)setMIMETypesShownAsHTML:(NSArray *)MIMETypes;
+ (NSURL *)URLFromPasteboard:(NSPasteboard *)pasteboard;
+ (NSString *)URLTitleFromPasteboard:(NSPasteboard *)pasteboard;
+ (void)registerURLSchemeAsLocal:(NSString *)scheme;
- (instancetype)initWithFrame:(NSRect)frame frameName:(NSString *)frameName groupName:(NSString *)groupName;
- (void)close;
@property (nonatomic) BOOL shouldCloseWithWindow;
@property (assign, nonatomic) id<WebUIDelegate> UIDelegate;
@property (assign, nonatomic) id<WebResourceLoadDelegate> resourceLoadDelegate;
@property (assign, nonatomic) id<WebDownloadDelegate> downloadDelegate;
@property (assign, nonatomic) id<WebFrameLoadDelegate> frameLoadDelegate;
@property (assign, nonatomic) id<WebPolicyDelegate> policyDelegate;
@property (readonly, nonatomic, strong) WebFrame *mainFrame;
@property (readonly, nonatomic, strong) WebFrame *selectedFrame;
@property (readonly, nonatomic, strong) WebBackForwardList *backForwardList;
- (void)setMaintainsBackForwardList:(BOOL)flag;
- (BOOL)goBack;
- (BOOL)goForward;
- (BOOL)goToBackForwardItem:(WebHistoryItem *)item;
@property (nonatomic) float textSizeMultiplier;
@property (copy, nonatomic) NSString *applicationNameForUserAgent;
@property (copy, nonatomic) NSString *customUserAgent;
- (NSString *)userAgentForURL:(NSURL *)URL;
@property (readonly, nonatomic) BOOL supportsTextEncoding;
@property (copy, nonatomic) NSString *customTextEncodingName;
@property (copy, nonatomic) NSString *mediaStyle;
- (NSString *)stringByEvaluatingJavaScriptFromString:(NSString *)script;
@property (readonly, nonatomic, strong) WebScriptObject *windowScriptObject;
@property (nonatomic, strong) WebPreferences *preferences;
@property (copy, nonatomic) NSString *preferencesIdentifier;
@property (nonatomic, strong) NSWindow *hostWindow;
- (BOOL)searchFor:(NSString *)string direction:(BOOL)forward caseSensitive:(BOOL)caseFlag wrap:(BOOL)wrapFlag;
+ (void)registerViewClass:(Class)viewClass representationClass:(Class)representationClass forMIMEType:(NSString *)MIMEType;
@property (copy, nonatomic) NSString *groupName;
@property (readonly, nonatomic) double estimatedProgress;
@property (readonly, getter=isLoading, nonatomic) BOOL loading;
- (NSDictionary *)elementAtPoint:(NSPoint)point;
@property (readonly, copy, nonatomic) NSArray *pasteboardTypesForSelection;
- (void)writeSelectionWithPasteboardTypes:(NSArray *)types toPasteboard:(NSPasteboard *)pasteboard;
- (NSArray *)pasteboardTypesForElement:(NSDictionary *)element;
- (void)writeElement:(NSDictionary *)element withPasteboardTypes:(NSArray *)types toPasteboard:(NSPasteboard *)pasteboard;
- (void)moveDragCaretToPoint:(NSPoint)point;
- (void)removeDragCaret;
@property (nonatomic) BOOL drawsBackground;
@property (nonatomic) BOOL shouldUpdateWhileOffscreen;
@property (copy, nonatomic) NSString *mainFrameURL;
@property (readonly, nonatomic, strong) DOMDocument *mainFrameDocument;
@property (readonly, copy, nonatomic) NSString *mainFrameTitle;
@property (readonly, nonatomic, strong) NSImage *mainFrameIcon;
@end

@interface WebView(WebIBActions) <NSUserInterfaceValidations>
- (void)takeStringURLFrom:(id)sender __attribute__((ibaction));
- (void)stopLoading:(id)sender __attribute__((ibaction));
- (void)reload:(id)sender __attribute__((ibaction));
- (void)reloadFromOrigin:(id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canGoBack;
- (void)goBack:(id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canGoForward;
- (void)goForward:(id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canMakeTextLarger;
- (void)makeTextLarger:(id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canMakeTextSmaller;
- (void)makeTextSmaller:(id)sender __attribute__((ibaction));
@property (readonly, nonatomic) BOOL canMakeTextStandardSize;
- (void)makeTextStandardSize:(id)sender __attribute__((ibaction));
- (void)toggleContinuousSpellChecking:(id)sender __attribute__((ibaction));
- (void)toggleSmartInsertDelete:(id)sender __attribute__((ibaction));
@end

extern NSString *const WebViewDidBeginEditingNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *const WebViewDidChangeNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *const WebViewDidEndEditingNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *const WebViewDidChangeTypingStyleNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *const WebViewDidChangeSelectionNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));

@interface WebView(WebViewCSS)
- (DOMCSSStyleDeclaration *)computedStyleForElement:(DOMElement *)element pseudoElement:(NSString *)pseudoElement;
@end

@interface WebView(WebViewEditing)
- (DOMRange *)editableDOMRangeForPoint:(NSPoint)point;
- (void)setSelectedDOMRange:(DOMRange *)range affinity:(NSSelectionAffinity)selectionAffinity;
@property (readonly, nonatomic, strong) DOMRange *selectedDOMRange;
@property (readonly, nonatomic) NSSelectionAffinity selectionAffinity;
@property (readonly, nonatomic) BOOL maintainsInactiveSelection;
@property (getter=isEditable, nonatomic) BOOL editable;
@property (nonatomic, strong) DOMCSSStyleDeclaration *typingStyle;
@property (nonatomic) BOOL smartInsertDeleteEnabled;
@property (getter=isContinuousSpellCheckingEnabled, nonatomic) BOOL continuousSpellCheckingEnabled;
@property (readonly, nonatomic) NSInteger spellCheckerDocumentTag;
@property (readonly, nonatomic, strong) NSUndoManager *undoManager;
@property (assign, nonatomic) id<WebEditingDelegate> editingDelegate;
- (DOMCSSStyleDeclaration *)styleDeclarationWithText:(NSString *)text;
@end

@interface WebView(WebViewUndoableEditing)
- (void)replaceSelectionWithNode:(DOMNode *)node;
- (void)replaceSelectionWithText:(NSString *)text;
- (void)replaceSelectionWithMarkupString:(NSString *)markupString;
- (void)replaceSelectionWithArchive:(WebArchive *)archive;
- (void)deleteSelection;
- (void)applyStyle:(DOMCSSStyleDeclaration *)style;
@end

@interface WebView(WebViewEditingActions)
- (void)copy:(id)sender;
- (void)cut:(id)sender;
- (void)paste:(id)sender;
- (void)copyFont:(id)sender;
- (void)pasteFont:(id)sender;
- (void)delete:(id)sender;
- (void)pasteAsPlainText:(id)sender;
- (void)pasteAsRichText:(id)sender;
- (void)changeFont:(id)sender;
- (void)changeAttributes:(id)sender;
- (void)changeDocumentBackgroundColor:(id)sender;
- (void)changeColor:(id)sender;
- (void)alignCenter:(id)sender;
- (void)alignJustified:(id)sender;
- (void)alignLeft:(id)sender;
- (void)alignRight:(id)sender;
- (void)checkSpelling:(id)sender;
- (void)showGuessPanel:(id)sender;
- (void)performFindPanelAction:(id)sender;
- (void)startSpeaking:(id)sender;
- (void)stopSpeaking:(id)sender;
- (void)moveToBeginningOfSentence:(id)sender;
- (void)moveToBeginningOfSentenceAndModifySelection:(id)sender;
- (void)moveToEndOfSentence:(id)sender;
- (void)moveToEndOfSentenceAndModifySelection:(id)sender;
- (void)selectSentence:(id)sender;
- (void)overWrite:(id)sender;
@end

#ifdef __cplusplus
}
#endif
