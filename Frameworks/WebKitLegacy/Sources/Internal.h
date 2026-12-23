#import <WebKit/WebKit.h>

// What the classes share, and the functions of Bridge.swift.

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

@interface WebPreferences ()
/// The one with an identifier, which is made if there is none.
+ (WebPreferences *)preferencesWithIdentifier:(NSString *)identifier;
@end

@interface WebScriptObject ()
/// What a view gives for the window of its page.
- (instancetype)initForWindow;
- (void)removeAllValues;
@end

@interface WebDataSource ()
- (instancetype)initWithRequest:(NSURLRequest *)request frame:(WebFrame *)frame unreachableURL:(NSURL *)url;
@property (nonatomic, getter=isLoading) BOOL loading;
@end

@interface WebFrame ()
/// Loads something, if the policy delegate lets it.
- (void)load:(NSURLRequest *)request type:(WebNavigationType)type unreachableURL:(NSURL *)unreachable;
@end

@interface WebFrameView ()
- (void)attachToFrame:(WebFrame *)frame;
@end

@interface WebView ()
/// Tells of a change of the progress with a notification.
- (void)setProgress:(double)progress notification:(NSString *)name;
/// Calls the block now, or once callbacks are no longer deferred.
- (void)whenCallbacksAreAllowed:(dispatch_block_t)callback;
/// How the view calls itself, with the name of a program or without.
+ (NSString *)_standardUserAgentWithApplicationName:(NSString *)name;
@end

/// The picture for pages without one.
extern HIDDEN NSImage *WLPageIcon(void);

// Bridge.swift: the list of the pages a view was on, which is what WLListMake gives.

extern HIDDEN id WLListMake(void);
extern HIDDEN void WLListAdd(id list, id item);
extern HIDDEN id WLListItem(id list, NSInteger offset);
extern HIDDEN void WLListMove(id list, NSInteger offset);
extern HIDDEN void WLListMoveTo(id list, id item);
extern HIDDEN NSArray *WLListItems(id list, BOOL isForward, NSInteger limit);
extern HIDDEN NSInteger WLListCount(id list, BOOL isForward);
extern HIDDEN BOOL WLListContains(id list, id item);
extern HIDDEN NSInteger WLListCapacity(id list);
extern HIDDEN void WLListSetCapacity(id list, NSInteger capacity);

// The pages of a history, which are what WLVisitedMake gives.

extern HIDDEN id WLVisitedMake(void);
extern HIDDEN void WLVisitedAdd(id history, id item, NSString *address, NSTimeInterval time);
extern HIDDEN void WLVisitedRemove(id history, NSString *address);
extern HIDDEN void WLVisitedRemoveAll(id history);
extern HIDDEN id WLVisitedItem(id history, NSString *address);
/// The newest come first, here and below.
extern HIDDEN NSArray *WLVisitedItems(id history);
extern HIDDEN NSArray<NSDate *> *WLVisitedDays(id history);
extern HIDDEN NSArray *WLVisitedItemsOnDay(id history, NSDate *day);
/// The indices of the pages to keep, by the times when they were seen.
extern HIDDEN NSArray<NSNumber *> *WLVisitedKept(NSArray<NSNumber *> *times, NSInteger days, NSInteger limit);

/// The next size of text, or 0.
extern HIDDEN float WLLargerText(float scale);
extern HIDDEN float WLSmallerText(float scale);
extern HIDDEN NSArray<NSString *> *WLPageTypes(void);
extern HIDDEN BOOL WLIsShown(NSString *type, NSArray<NSString *> *pageTypes);
extern HIDDEN BOOL WLIsPage(NSString *type, NSArray<NSString *> *pageTypes);
