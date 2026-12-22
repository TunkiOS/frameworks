#import "Bridge.h"

#if TARGET_OS_IOS

// Extensions that name and block callers. Nothing here has or runs any.

static NSError *DirectoryError(NSInteger code) { return [NSError errorWithDomain:CXErrorDomainCallDirectoryManager code:code userInfo:nil]; }

/// Handlers are called in the background.
static void Answer(dispatch_block_t body) { dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), body); }

@implementation CXCallDirectoryManager

+ (CXCallDirectoryManager *)sharedInstance {
    static CXCallDirectoryManager *manager;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ manager = [self new]; });
    return manager;
}

- (void)reloadExtensionWithIdentifier:(NSString *)identifier completionHandler:(void (^)(NSError *))completion {
    if (completion) Answer(^{ completion(DirectoryError(CXErrorCodeCallDirectoryManagerErrorNoExtensionFound)); });
}
- (void)getEnabledStatusForExtensionWithIdentifier:(NSString *)identifier completionHandler:(void (^)(CXCallDirectoryEnabledStatus, NSError *))completion {
    Answer(^{ completion(CXCallDirectoryEnabledStatusUnknown, DirectoryError(CXErrorCodeCallDirectoryManagerErrorNoExtensionFound)); });
}
/// There are no settings to open.
- (void)openSettingsWithCompletionHandler:(void (^)(NSError *))completion {
    if (completion) Answer(^{ completion(DirectoryError(CXErrorCodeCallDirectoryManagerErrorUnknown)); });
}
@end

@implementation CXCallDirectoryProvider
- (void)beginRequestWithExtensionContext:(CXCallDirectoryExtensionContext *)context { [context completeRequestWithCompletionHandler:nil]; }
@end

/// Checks the order of what an extension gives, and keeps none of it.
@implementation CXCallDirectoryExtensionContext {
    id _blocked, _identified;
    BOOL _hasFailed;
}

- (void)add:(CXCallDirectoryPhoneNumber)number to:(id __strong *)entries {
    if (!*entries) *entries = CXNewEntries();
    NSInteger code = CXAddEntry(*entries, number);
    if (!code || _hasFailed) return;
    _hasFailed = YES;
    [self.delegate requestFailedForExtensionContext:self withError:DirectoryError(code)];
}

- (BOOL)isIncremental { return NO; }
- (void)addBlockingEntryWithNextSequentialPhoneNumber:(CXCallDirectoryPhoneNumber)phoneNumber { [self add:phoneNumber to:&_blocked]; }
- (void)addIdentificationEntryWithNextSequentialPhoneNumber:(CXCallDirectoryPhoneNumber)phoneNumber label:(NSString *)label { [self add:phoneNumber to:&_identified]; }

// Only a request that is incremental has something to remove.
- (void)removeBlockingEntryWithPhoneNumber:(CXCallDirectoryPhoneNumber)phoneNumber {}
- (void)removeAllBlockingEntries {}
- (void)removeIdentificationEntryWithPhoneNumber:(CXCallDirectoryPhoneNumber)phoneNumber {}
- (void)removeAllIdentificationEntries {}

- (void)completeRequestWithCompletionHandler:(void (^)(BOOL))completion { [super completeRequestReturningItems:nil completionHandler:completion]; }
@end
#endif
