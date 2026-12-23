// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime
// lists on macOS 27.0. LaunchServices.h doesn't include this header.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// How a program wants a link to be opened. All of it is only kept.
__attribute__((visibility("default")))
@interface _LSOpenConfiguration : NSObject <NSCopying>

/// What the system's window manager is told.
@property (copy, nullable) NSDictionary *frontBoardOptions;
/// The page that the link is on.
@property (copy, nullable) NSURL *referrerURL;
/// Whether the link is to stay out of logs.
@property (getter=isSensitive) BOOL sensitive;
/// Whether another link may be opened in its place.
@property BOOL allowURLOverrides;
/// Whether to go without what is set for how links are opened.
@property BOOL ignoreOpenStrategy;
/// Whether an app may open a web link though the user has turned that off for it.
@property BOOL ignoreAppLinkEnabledProperty;
/// Whether the program itself may be the one that opens a web link.
@property BOOL includeAppLinksForCallingApplication;
/// Whether the program that opens a document becomes the one for its kind.
@property BOOL shouldSetHandlerOnDocumentOpen;
/// Whether a document is opened with a single tap.
@property BOOL useOneTapOpenBehavior;
/// What tells an advertiser of the click. A copy has none.
@property (strong, nullable) id clickAttribution;
/// What lets the program that opens the link read the pasteboard. A copy has none.
@property (strong, nullable) id pasteSharingToken;
/// Where the program is reached that is to open the link. A copy has none.
@property (strong, nullable) id targetConnectionEndpoint;

@end

/// Knows the programs on this computer, and opens links with them.
__attribute__((visibility("default")))
@interface LSApplicationWorkspace : NSObject

/// The one that the whole program uses.
+ (LSApplicationWorkspace *)defaultWorkspace;

/// Whether there is a program with a bundle identifier. Only the running one is known here.
- (BOOL)applicationIsInstalled:(nullable NSString *)identifier;

/// Opens a link or a file with the program that the system picks, and says whether that worked. The block isn't called on the main thread.
- (void)openURL:(nullable NSURL *)url
          configuration:(nullable _LSOpenConfiguration *)configuration
      completionHandler:(nullable void (^)(NSDictionary *_Nullable result, NSError *_Nullable error))completionHandler;

@end

NS_ASSUME_NONNULL_END
