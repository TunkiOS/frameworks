#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A node of a tree: an object it stands for, its parent and its children.
@interface NSTreeNode : NSObject

/// A node standing for the object, with no children.
+ (instancetype)treeNodeWithRepresentedObject:(nullable id)modelObject NS_SWIFT_NAME(treeNode(representedObject:));
/// Makes a node standing for the object, with no children.
- (instancetype)initWithRepresentedObject:(nullable id)modelObject NS_DESIGNATED_INITIALIZER;
/// Makes a node standing for nothing.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// The object the node stands for.
@property (nullable, readonly, strong) id representedObject;
/// Where the node is from the top of its tree.
@property (readonly, strong) NSIndexPath *indexPath;
/// Whether the node has no children.
@property (readonly, getter=isLeaf) BOOL leaf;
/// The children.
@property (nullable, readonly, copy) NSArray<NSTreeNode *> *childNodes NS_SWIFT_NAME(children);
/// The children, changeable in place; nodes put in get this node as parent.
@property (readonly, strong) NSMutableArray<NSTreeNode *> *mutableChildNodes NS_SWIFT_NAME(mutableChildren);
/// The node at the index path below this one, or nil.
- (nullable NSTreeNode *)descendantNodeAtIndexPath:(NSIndexPath *)indexPath NS_SWIFT_NAME(descendant(at:));
/// The node whose child this is.
@property (nullable, readonly, weak) NSTreeNode *parentNode NS_SWIFT_NAME(parent);
/// Sorts the children, and theirs too if asked.
- (void)sortWithSortDescriptors:(NSArray<NSSortDescriptor *> *)sortDescriptors recursively:(BOOL)recursively;

@end

NS_ASSUME_NONNULL_END
