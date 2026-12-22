#import <Foundation/Foundation.h>
#import <AppKit/NSObjectController.h>
#import <AppKit/NSTreeNode.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A controller of a tree of objects, each object's children found by a
/// key path: it arranges them into nodes and keeps a selection of index paths.
@interface NSTreeController : NSObjectController

/// Builds the nodes again from the content.
- (void)rearrangeObjects;
/// The node above the top-level nodes.
@property (readonly, strong) NSTreeNode *arrangedObjects;
/// The key path of an object's children.
@property (nullable, copy) NSString *childrenKeyPath;
/// The key path of an object's number of children.
@property (nullable, copy) NSString *countKeyPath;
/// The key path saying whether an object has no children.
@property (nullable, copy) NSString *leafKeyPath;
/// The order of each node's children.
@property (copy) NSArray<NSSortDescriptor *> *sortDescriptors;
/// Inserts a new object after the selection, once the current event is handled.
- (void)insert:(nullable id)sender;
/// Inserts a new object as the first child of the selection, once the current event is handled.
- (void)insertChild:(nullable id)sender;
/// Adds a new object as the last child of the selection, once the current event is handled.
- (void)addChild:(nullable id)sender;
/// Whether -insert: would insert an object.
@property (readonly) BOOL canInsert;
/// Whether -insertChild: would insert an object.
@property (readonly) BOOL canInsertChild;
/// Whether -addChild: would add an object.
@property (readonly) BOOL canAddChild;
/// Puts the object in the tree at the index path.
- (void)insertObject:(nullable id)object atArrangedObjectIndexPath:(NSIndexPath *)indexPath;
/// Puts the objects in the tree at the index paths.
- (void)insertObjects:(NSArray *)objects atArrangedObjectIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
/// Takes the object at the index path out of the tree.
- (void)removeObjectAtArrangedObjectIndexPath:(NSIndexPath *)indexPath;
/// Takes the objects at the index paths out of the tree.
- (void)removeObjectsAtArrangedObjectIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
/// Whether new content selects its first node when nothing is selected.
@property BOOL avoidsEmptySelection;
/// Whether arranging again keeps the same objects selected.
@property BOOL preservesSelection;
/// Whether inserted objects become the selection.
@property BOOL selectsInsertedObjects;
/// Whether several selected objects always read as several values, even when equal.
@property BOOL alwaysUsesMultipleValuesMarker;
/// Selects the nodes at the index paths.
- (BOOL)setSelectionIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
/// The index paths of the selected nodes.
@property (readonly, copy) NSArray<NSIndexPath *> *selectionIndexPaths;
/// Selects the node at the index path alone, or nothing for nil.
- (BOOL)setSelectionIndexPath:(nullable NSIndexPath *)indexPath;
/// The first selected index path, or nil.
@property (nullable, readonly, copy) NSIndexPath *selectionIndexPath;
/// Adds the index paths to the selection.
- (BOOL)addSelectionIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
/// Takes the index paths out of the selection.
- (BOOL)removeSelectionIndexPaths:(NSArray<NSIndexPath *> *)indexPaths;
/// The selected nodes.
@property (readonly, copy) NSArray<NSTreeNode *> *selectedNodes;
/// Moves the node to the index path.
- (void)moveNode:(NSTreeNode *)node toIndexPath:(NSIndexPath *)indexPath;
/// Moves the nodes, in order, to start at the index path.
- (void)moveNodes:(NSArray<NSTreeNode *> *)nodes toIndexPath:(NSIndexPath *)startingIndexPath;
/// The children key path for the node's object.
- (nullable NSString *)childrenKeyPathForNode:(NSTreeNode *)node;
/// The count key path for the node's object.
- (nullable NSString *)countKeyPathForNode:(NSTreeNode *)node;
/// The leaf key path for the node's object.
- (nullable NSString *)leafKeyPathForNode:(NSTreeNode *)node;
/// The top-level objects; setting them builds the nodes again.
@property(strong, nullable) id content API_UNAVAILABLE(macCatalyst);
/// Adds a new top-level object after the others, once the current event is handled.
- (void)add:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// Removes the selected objects from their parents at once.
- (void)remove:(nullable id)sender API_UNAVAILABLE(macCatalyst);
/// The objects of the selected nodes.
@property(readonly, copy) NSArray * _Nonnull selectedObjects API_UNAVAILABLE(macCatalyst);

@end

NS_ASSUME_NONNULL_END
