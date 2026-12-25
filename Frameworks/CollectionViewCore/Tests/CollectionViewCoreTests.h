#import <Foundation/Foundation.h>

/// Runs a block and gives the name of the Objective-C exception it raises, or nil when it raises none.
/// Swift has no way to catch one.
NSString * _Nullable CVCTestCaughtExceptionName(void (NS_NOESCAPE ^ _Nonnull body)(void));
