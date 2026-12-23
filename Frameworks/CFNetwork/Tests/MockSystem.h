// What the test program and MockSystem.m share.
#import <Foundation/Foundation.h>

/// What was asked of the Bonjour daemon, a line for each request.
extern NSMutableArray<NSString *> *MockLog;
/// What the daemon is to answer:
/// - "register", "browse", "resolve": an error, given at once if it is -1 and else in the answer; "resolve" is 1 for no answer.
/// - "suffix": what a published name gets at its end.
/// - "host": the host of every service, instead of "host.local.", and "port": its port.
/// - "found": flags, an interface and a name for each service, and "domains": flags and a name for each domain.
/// - "text": the TXT records that monitoring sees.
extern NSMutableDictionary<NSString *, id> *MockAnswers;
