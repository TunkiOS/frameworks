#import <Foundation/Foundation.h>

/// The name of the exception that a block raises, or nil. Swift can't catch those.
NSString *QTKitTestRaised(NS_NOESCAPE void (^block)(void)) {
    @try { block(); } @catch (NSException *exception) { return exception.name; }
    return nil;
}
