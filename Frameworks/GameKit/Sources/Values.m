#import "Values.h"

void GKLater(void (^block)(void)) { dispatch_async(dispatch_get_main_queue(), block); }

NSError *GKFailure(GKErrorCode code) {
    NSString *reason;
    switch (code) {
        case GKErrorCancelled: reason = @"The operation was cancelled."; break;
        case GKErrorNotAuthenticated: reason = @"The local player isn't signed in to Game Center."; break;
        case GKErrorInvalidParameter: reason = @"A parameter isn't valid."; break;
        case GKErrorMatchNotConnected: reason = @"The match has no connected players."; break;
        default: reason = @"Game Center isn't available."; break;
    }
    return [NSError errorWithDomain:GKErrorDomain code:code userInfo:@{NSLocalizedDescriptionKey: reason}];
}

NSError *GKUnauthenticated(void) { return GKFailure(GKErrorNotAuthenticated); }

NSError *GKSessionUnauthenticated(void) {
    return [NSError errorWithDomain:GKGameSessionErrorDomain code:GKGameSessionErrorNotAuthenticated
                           userInfo:@{NSLocalizedDescriptionKey: @"No iCloud account is signed in."}];
}
