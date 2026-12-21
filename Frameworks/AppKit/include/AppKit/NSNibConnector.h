#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A connection between two of a nib's objects, named by a label.
@interface NSNibConnector : NSObject <NSCoding>
/// A connector with no objects and an empty label.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A connector read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Writes the objects and the label into an archive.
- (void)encodeWithCoder:(NSCoder *)coder;
/// The object the connection starts from.
@property (nullable, weak) id source;
/// The object the connection goes to.
@property (nullable, weak) id destination;
/// The connection's name: an outlet's or an action's.
@property (copy) NSString *label;
/// Puts the new object in place of the old one, wherever the connector has it.
- (void)replaceObject:(id)oldObject withObject:(id)newObject;
/// Makes the connection; a plain connector has none to make.
- (void)establishConnection;
@end

NS_ASSUME_NONNULL_END
