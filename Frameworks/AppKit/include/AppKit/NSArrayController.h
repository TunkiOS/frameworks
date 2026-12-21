#import <Foundation/Foundation.h>
#import <AppKit/NSObjectController.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A controller of an array of objects: it arranges them by its sort
/// descriptors and filter predicate and keeps a selection among them.
@interface NSArrayController : NSObjectController

/// Filters and sorts the content again.
- (void)rearrangeObjects;
/// Whether the objects are arranged again when a key they are sorted or filtered by changes.
@property BOOL automaticallyRearrangesObjects;
/// The keys whose changes arrange the objects again, or nil when that is off.
@property (nullable, readonly, copy) NSArray<NSString *> *automaticRearrangementKeyPaths;
/// Tells the controller that what it arranges by has changed.
- (void)didChangeArrangementCriteria;
/// The order of the arranged objects.
@property (copy) NSArray<NSSortDescriptor *> *sortDescriptors;
/// Which content objects are arranged, or nil for all.
@property (nullable, strong) NSPredicate *filterPredicate;
/// Whether adding an object removes the filter predicate.
@property BOOL clearsFilterPredicateOnInsertion;
/// The objects filtered and sorted as the controller arranges its own.
- (NSArray *)arrangeObjects:(NSArray *)objects;
/// The content, filtered and sorted.
@property (readonly, strong) id arrangedObjects;
/// Whether new content selects its first object when nothing is selected.
@property BOOL avoidsEmptySelection;
/// Whether arranging again keeps the same objects selected.
@property BOOL preservesSelection;
/// Whether added objects become the selection.
@property BOOL selectsInsertedObjects;
/// Whether several selected objects always read as several values, even when equal.
@property BOOL alwaysUsesMultipleValuesMarker;
/// Selects the arranged objects at the indexes; whether the selection was taken.
- (BOOL)setSelectionIndexes:(NSIndexSet *)indexes;
/// The indexes of the selected arranged objects.
@property (readonly, copy) NSIndexSet *selectionIndexes;
/// Selects the arranged object at the index alone.
- (BOOL)setSelectionIndex:(NSUInteger)index;
/// The first selected index, or NSNotFound.
@property (readonly) NSUInteger selectionIndex;
/// Adds the indexes to the selection.
- (BOOL)addSelectionIndexes:(NSIndexSet *)indexes;
/// Takes the indexes out of the selection.
- (BOOL)removeSelectionIndexes:(NSIndexSet *)indexes;
/// Selects the arranged objects among those given.
- (BOOL)setSelectedObjects:(NSArray *)objects;
/// Adds the objects to the selection.
- (BOOL)addSelectedObjects:(NSArray *)objects;
/// Takes the objects out of the selection.
- (BOOL)removeSelectedObjects:(NSArray *)objects;
/// Adds a new object, once the current event is handled.
- (void)insert:(nullable id)sender;
/// Whether -insert: would add an object.
@property (readonly) BOOL canInsert;
/// Moves the selection on by one, once the current event is handled.
- (void)selectNext:(nullable id)sender;
/// Moves the selection back by one, once the current event is handled.
- (void)selectPrevious:(nullable id)sender;
/// Whether the selection can move on.
@property (readonly) BOOL canSelectNext;
/// Whether the selection can move back.
@property (readonly) BOOL canSelectPrevious;
/// Adds the object to the content, at the end of the arranged objects.
- (void)addObject:(id)object NS_SWIFT_NAME(addObject(_:));
/// Adds the objects to the content, at the end of the arranged objects.
- (void)addObjects:(NSArray *)objects NS_SWIFT_NAME(add(contentsOf:));
/// Adds the object to the content and puts it at the index of the arranged objects.
- (void)insertObject:(id)object atArrangedObjectIndex:(NSUInteger)index;
/// Adds the objects to the content and puts them at the indexes of the arranged objects.
- (void)insertObjects:(NSArray *)objects atArrangedObjectIndexes:(NSIndexSet *)indexes NS_SWIFT_NAME(insert(contentsOf:atArrangedObjectIndexes:));
/// Removes the arranged object at the index from the content.
- (void)removeObjectAtArrangedObjectIndex:(NSUInteger)index NS_SWIFT_NAME(remove(atArrangedObjectIndex:));
/// Removes the arranged objects at the indexes from the content.
- (void)removeObjectsAtArrangedObjectIndexes:(NSIndexSet *)indexes NS_SWIFT_NAME(remove(atArrangedObjectIndexes:));
/// Removes the object from the content.
- (void)removeObject:(id)object NS_SWIFT_NAME(removeObject(_:));
/// Removes the objects from the content.
- (void)removeObjects:(NSArray *)objects NS_SWIFT_NAME(remove(contentsOf:));
/// The arranged objects at the selection indexes.
@property (readonly, copy, null_unspecified) NSArray *selectedObjects;
/// Adds a new object once the current event is handled.
- (void)add:(nullable id)sender;
/// Removes the selected objects.
- (void)remove:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
