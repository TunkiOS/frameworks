#import <GameKit/GameKit.h>

// What the classes share. Nobody can sign in, so that everything that asks Game Center for something fails later, on the
// main queue.

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
// Which initializers of the headers are designated isn't how these classes are made.
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

#if TARGET_OS_OSX
typedef NSImage GKPicture;
typedef NSViewController GKController;
typedef NSViewController GKScreen;
#else
typedef UIImage GKPicture;
typedef UIViewController GKController;
typedef UINavigationController GKScreen;
#endif

/// Runs a block on the main queue, after the caller has returned.
extern HIDDEN void GKLater(void (^block)(void));
/// An error of GameKit's, with its description.
extern HIDDEN NSError *GKFailure(GKErrorCode code);
/// GKErrorNotAuthenticated.
extern HIDDEN NSError *GKUnauthenticated(void);
/// GKGameSessionErrorNotAuthenticated.
extern HIDDEN NSError *GKSessionUnauthenticated(void);

/// The body of a view controller of Game Center's, which has nothing to show: once it is on screen, it runs `-finish`.
#if TARGET_OS_OSX
#define GK_NOTHING_TO_SHOW \
    - (void)loadView { self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 480, 360)]; } \
    - (void)viewDidAppear { \
        [super viewDidAppear]; \
        GKLater(^{ [self finish]; }); \
    }
#else
#define GK_NOTHING_TO_SHOW \
    - (void)viewDidAppear:(BOOL)animated { \
        [super viewDidAppear:animated]; \
        GKLater(^{ [self finish]; }); \
    }
#endif

/// The view controller for a challenge to other players. It tells its handler that none was sent.
HIDDEN @interface GKChallengeComposer : GKController
- (instancetype)initWithHandler:(void (^)(GKController *controller))handler;
@end

@interface GKGameCenterViewController (Internal)
/// Tells the delegate that the player is done.
- (void)finish;
@end

@interface GKLeaderboardScore (Internal)
- (instancetype)initWithValue:(NSInteger)value context:(NSUInteger)context leaderboard:(NSString *)leaderboard;
@end

// The functions of Bridge.swift.

extern HIDDEN NSArray<NSString *> *GKPartyCodeCharacters(void) NS_RETURNS_RETAINED;
extern HIDDEN BOOL GKIsPartyCode(NSString *text);
extern HIDDEN NSString *GKNewPartyCode(void) NS_RETURNS_RETAINED;
extern HIDDEN NSInteger GKMostPlayers(NSInteger kind);
/// Why a leaderboard can't have a range, or nil.
extern HIDDEN NSString *GKRangeProblem(NSRange range) NS_RETURNS_RETAINED;
extern HIDDEN BOOL GKIsComplete(double percent);
extern HIDDEN NSString *GKScopedIdentifier(NSString *name, BOOL team) NS_RETURNS_RETAINED;

/// The course of a game activity.
extern HIDDEN NSObject *GKNewProgress(void) NS_RETURNS_RETAINED;
extern HIDDEN NSUInteger GKProgressState(NSObject *progress);
extern HIDDEN void GKStartProgress(NSObject *progress);
extern HIDDEN void GKPauseProgress(NSObject *progress);
extern HIDDEN void GKResumeProgress(NSObject *progress);
extern HIDDEN BOOL GKEndProgress(NSObject *progress);
extern HIDDEN double GKProgressDuration(NSObject *progress);
/// When it was started (0), resumed (1) or ended (2).
extern HIDDEN NSDate *GKProgressDate(NSObject *progress, NSInteger which) NS_RETURNS_RETAINED;
extern HIDDEN void GKSetProgressScore(NSObject *progress, NSString *leaderboard, NSInteger value, NSUInteger context);
extern HIDDEN BOOL GKGetProgressScore(NSObject *progress, NSString *leaderboard, NSInteger *value, NSUInteger *context);
extern HIDDEN void GKRemoveProgressScore(NSObject *progress, NSString *leaderboard);
extern HIDDEN NSArray<NSString *> *GKProgressLeaderboards(NSObject *progress) NS_RETURNS_RETAINED;
extern HIDDEN void GKSetProgressPercent(NSObject *progress, NSString *achievement, double percent);
extern HIDDEN void GKRemoveProgressPercent(NSObject *progress, NSString *achievement);
extern HIDDEN NSDictionary<NSString *, NSNumber *> *GKProgressPercents(NSObject *progress) NS_RETURNS_RETAINED;
