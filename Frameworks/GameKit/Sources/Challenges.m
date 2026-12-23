#import "Values.h"

// The local player never receives a challenge, so that these hold no values.

@implementation GKChallenge
- (void)decline {}
- (NSString *)issuingPlayerID { return GKPlayerIDNoLongerAvailable; }
- (NSString *)receivingPlayerID { return GKPlayerIDNoLongerAvailable; }
+ (void)loadReceivedChallengesWithCompletionHandler:(void (^)(NSArray<GKChallenge *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:self.message forKey:@"message"]; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) _message = [coder decodeObjectOfClass:NSString.class forKey:@"message"];
    return self;
}
@end

@implementation GKScoreChallenge
+ (BOOL)supportsSecureCoding { return YES; }
@end

@implementation GKAchievementChallenge
+ (BOOL)supportsSecureCoding { return YES; }
@end

@implementation GKChallengeDefinition
- (void)loadImageWithCompletionHandler:(void (^)(GKPicture *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)loadChallengeDefinitionsWithCompletionHandler:(void (^)(NSArray<GKChallengeDefinition *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)hasActiveChallengesWithCompletionHandler:(void (^)(BOOL, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(NO, GKUnauthenticated()); });
}
@end

@implementation GKChallengeEventHandler
+ (GKChallengeEventHandler *)challengeEventHandler {
    static GKChallengeEventHandler *handler;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ handler = [GKChallengeEventHandler new]; });
    return handler;
}
@end
