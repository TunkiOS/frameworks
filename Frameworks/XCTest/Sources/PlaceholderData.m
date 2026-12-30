// The constants XCTest exports that the Swift overlay reads, with the values Xcode 27.3's library holds.
// Written by hand, in the form Scripts/scaffold-framework.py gives the frameworks of the SDK.
#import <XCTest/XCTest.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSErrorDomain const XCTestErrorDomain = @"com.apple.XCTestErrorDomain";

// Exported, and declared by no header: keys of the user info of the error that skips a test.
extern NSString *const XCTestErrorUserInfoKeyShouldIgnore;
extern NSString *const XCTestErrorUserInfoKeySkippedTestContext;
NSString *const XCTestErrorUserInfoKeyShouldIgnore = @"XCTestErrorUserInfoKeyShouldIgnore";
NSString *const XCTestErrorUserInfoKeySkippedTestContext = @"XCTestErrorUserInfoKeySkippedTestContext";
