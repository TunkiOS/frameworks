// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0. LaunchServices.h doesn't include this header.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What is known about a type of data.
__attribute__((visibility("default")))
@interface UTTypeRecord : NSObject

/// The record of a type, or nil if nobody declares it. An identifier that begins with `dyn.` has one without that.
+ (nullable UTTypeRecord *)typeRecordWithIdentifier:(nullable NSString *)identifier;

/// The type, such as `public.jpeg`.
@property (readonly) NSString *identifier;
/// Whether the system or the program declares it.
@property (readonly, getter=isDeclared) BOOL declared;
/// Whether it was made up for something that no type is declared for.
@property (readonly, getter=isDynamic) BOOL dynamic;

@end

NS_ASSUME_NONNULL_END
