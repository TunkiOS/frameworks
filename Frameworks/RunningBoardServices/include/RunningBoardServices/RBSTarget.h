// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>
#import <sys/types.h>

NS_ASSUME_NONNULL_BEGIN

/// What an assertion is about: one process, or the whole system. Two targets are equal when they name the same process and
/// environment.
__attribute__((visibility("default")))
@interface RBSTarget : NSObject <NSCopying>

/// Raises an exception: targets come from the class methods.
- (instancetype)init;
/// The process with a number, which must be above zero. Other numbers raise an exception.
+ (instancetype)targetWithPid:(pid_t)pid NS_SWIFT_NAME(target(pid:));
/// The process with a number, and a part of it that an identifier names.
+ (instancetype)targetWithPid:(pid_t)pid environmentIdentifier:(nullable NSString *)environment NS_SWIFT_NAME(target(pid:environmentIdentifier:));
/// The process that asks. It is the same object every time.
+ (instancetype)currentProcess NS_SWIFT_NAME(currentProcess());
/// The system as a whole. It is the same object every time.
+ (instancetype)systemTarget NS_SWIFT_NAME(system());

/// Whether this is the system and not a process.
@property (nonatomic, readonly, getter=isSystem) BOOL system;
/// The part of the process that the target names, if it names one.
@property (nonatomic, readonly, copy, nullable) NSString *environment;
/// The process number, followed by the environment in angle brackets if there is one; or the word for the system.
@property (nonatomic, readonly) NSString *shortDescription;

@end

NS_ASSUME_NONNULL_END
