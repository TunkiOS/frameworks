// The constants CoreSpotlight exports, with the values the installed library holds.
#import <CoreSpotlight/CoreSpotlight.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

NSString *const _Nonnull CSIndexErrorDomain = @"CSIndexErrorDomain";
NSString *const _Nonnull CSMailboxArchive = @"mailbox.archive";
NSString *const _Nonnull CSMailboxDrafts = @"mailbox.drafts";
NSString *const _Nonnull CSMailboxInbox = @"mailbox.inbox";
NSString *const _Nonnull CSMailboxJunk = @"mailbox.junk";
NSString *const _Nonnull CSMailboxSent = @"mailbox.sent";
NSString *const _Nonnull CSMailboxTrash = @"mailbox.trash";
NSString *const _Nonnull CSQueryContinuationActionType = @"com.apple.corespotlightquerycontinuation";
const NSErrorDomain _Nonnull CSSearchQueryErrorDomain = @"CSSearchQueryErrorDomain";
NSString *const _Nonnull CSSearchQueryString = @"kCSSearchQueryString";
NSString *const _Nonnull CSSearchableItemActionType = @"com.apple.corespotlightitem";
// Only iOS declares it. The Mac's library has this value for it on macOS 27.0.
#if !TARGET_OS_OSX
NSString *const _Nonnull CSActionIdentifier = @"CoreSpotlightActionIdentifier";
#endif
NSString *const _Nonnull CSSearchableItemActivityIdentifier = @"kCSSearchableItemActivityIdentifier";
const NSAttributedStringKey _Nonnull CSSuggestionHighlightAttributeName = @"CSSuggestionHighlightAttribute";
double CoreSpotlightVersionNumber = 2459.4050000000002;
const unsigned char CoreSpotlightVersionString[];
