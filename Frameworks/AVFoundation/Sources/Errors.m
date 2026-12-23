#import "Internal.h"

/// What the errors of the framework say, as far as a program shows them to people.
static NSArray<NSString *> *Words(AVError code) {
    switch (code) {
        case AVErrorFileFailedToParse: return @[@"Cannot Open", @"This media may be damaged."];
        case AVErrorNoImageAtTime: return @[@"Cannot Open", @"This media cannot be used."];
        case AVErrorFileAlreadyExists: return @[@"Cannot Save", @"The destination file already exists.", @"Try a different file name, or remove the file."];
        case AVErrorInvalidSourceMedia: return @[@"Cannot Open", @"This media cannot be used."];
        case AVErrorNoDataCaptured: return @[@"Recording Failed", @"No data was captured."];
        case AVErrorDiskFull: return @[@"Cannot Save", @"There is not enough space."];
        case AVErrorOperationNotSupportedForAsset: return @[@"Operation Stopped", @"This media cannot be used for it."];
        case AVErrorOperationCancelled: return @[@"Operation Cancelled", @"The operation was cancelled."];
        default: return @[@"The operation could not be completed"];
    }
}
NSError *AVFXError(AVError code, OSStatus status, NSDictionary *more) {
    NSArray<NSString *> *words = Words(code);
    NSMutableDictionary *info = [NSMutableDictionary dictionaryWithObject:words[0] forKey:NSLocalizedDescriptionKey];
    if (words.count > 1) info[NSLocalizedFailureReasonErrorKey] = words[1];
    else info[NSLocalizedFailureReasonErrorKey] = [NSString stringWithFormat:@"An unknown error occurred (%d)", (int)(status ?: code)];
    if (words.count > 2) info[NSLocalizedRecoverySuggestionErrorKey] = words[2];
    if (status) info[NSUnderlyingErrorKey] = [NSError errorWithDomain:NSOSStatusErrorDomain code:status userInfo:nil];
    if (more) [info addEntriesFromDictionary:more];
    return [NSError errorWithDomain:AVFoundationErrorDomain code:code userInfo:info];
}
BOOL AVFXFail(NSError **error, AVError code, OSStatus status) {
    if (error) *error = AVFXError(code, status, nil);
    return NO;
}
void AVFXAsync(dispatch_block_t body) { dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), body); }
