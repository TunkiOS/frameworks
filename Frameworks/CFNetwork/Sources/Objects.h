// What the C interface's objects share.
#import "Internal.h"

NS_ASSUME_NONNULL_BEGIN

/// A new Core Foundation type. The name has to be there for good.
extern HIDDEN CFTypeID CFNMakeType(const char *name);
/// Defines a function that gives a type, made when it is first asked for.
#define TYPE_FUNCTION(function, name) \
    CFTypeID function(void) { \
        static CFTypeID type; \
        static dispatch_once_t once; \
        dispatch_once(&once, ^{ type = CFNMakeType(name); }); \
        return type; \
    }

/// What a program wants its callbacks to be given. The structures that say so are all laid out as CFStreamClientContext is.
HIDDEN @interface CFNClient : NSObject
- (instancetype)initWithContext:(nullable const void *)context;
@property (readonly, nullable) void *info;
@end

/// Runs blocks in the run loops that something is scheduled in.
HIDDEN @interface CFNMailbox : NSObject
- (void)addTo:(CFRunLoopRef)loop mode:(CFRunLoopMode)mode;
- (void)removeFrom:(CFRunLoopRef)loop mode:(CFRunLoopMode)mode;
/// Takes the run loop of the thread, if none was chosen yet.
- (void)scheduleIfNeeded;
- (void)post:(dispatch_block_t)block;
/// To be called when nothing more is to come: until then it is kept.
- (void)close;
@end

extern HIDDEN NSArray<NSArray *> *CFNProxyRoutes(NSURL *url, NSDictionary *settings);
extern HIDDEN NSArray<NSArray *> *CFNProxyAnswer(NSString *answer);
extern HIDDEN NSString *CFNProxyFunctions(void);
extern HIDDEN NSString *CFNProxyURL(NSURL *url);

extern HIDDEN void CFNMessageSetOrigin(CFHTTPMessageRef message, NSURL *url);

NS_ASSUME_NONNULL_END
