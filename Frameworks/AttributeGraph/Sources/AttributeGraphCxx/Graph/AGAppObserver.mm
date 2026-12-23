#include "AGAppObserver.h"

#if TARGET_OS_MAC

#import <Foundation/Foundation.h>

#include "Graph/Graph.h"

@interface AGAppObserver : NSObject

+ (void)foreground:(IAG::Graph *)graph;
+ (void)background:(IAG::Graph *)graph;

@end

@implementation AGAppObserver

+ (void)foreground:(IAG::Graph *)graph {
    graph->all_mark_profile("app/foreground");
}

+ (void)background:(IAG::Graph *)graph {
    graph->all_mark_profile("app/background");
}

@end

void AGAppObserverStartObserving() {
    if (NSClassFromString(@"UIApplication")) {
        [[NSNotificationCenter defaultCenter] addObserver:[AGAppObserver class]
                                                 selector:@selector(foreground:)
                                                     name:@"UIApplicationWillEnterForegroundNotification"
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:[AGAppObserver class]
                                                 selector:@selector(background:)
                                                     name:@"UIApplicationDidEnterBackgroundNotification"
                                                   object:nil];
    }
}

#endif
