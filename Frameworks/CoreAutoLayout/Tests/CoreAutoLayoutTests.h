#import <Foundation/Foundation.h>

@class NSLayoutConstraint;

/// Runs a block and gives the name of the Objective-C exception it raises, or nil when it raises none.
/// Swift has no way to catch one.
NSString * _Nullable CALTestCaughtExceptionName(void (NS_NOESCAPE ^ _Nonnull body)(void));

/// Asks for a constraint whose first item is nil, which Swift cannot write.
void CALTestMakeConstraintWithoutFirstItem(void);

/// A stand-in for a view, for the tests of this repository's framework alone, where neither AppKit nor UIKit
/// is loaded: it has a superview, holds constraints as their views do, and has an anchor for each attribute.
@interface CALTestView : NSObject
@property (nullable, weak, readonly) CALTestView *superview;
@property (nonnull, readonly) NSArray<NSLayoutConstraint *> *constraints;
- (void)addSubview:(nonnull CALTestView *)view;
- (void)addConstraint:(nonnull NSLayoutConstraint *)constraint;
- (void)removeConstraint:(nonnull NSLayoutConstraint *)constraint;
@end
