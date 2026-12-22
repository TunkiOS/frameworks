#import <Foundation/Foundation.h>
#import <AppKit/NSController.h>
#import <AppKit/NSUserInterfaceValidation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// A controller of one content object, which bound views read and change
/// through its selection.
@interface NSObjectController : NSController

/// Makes a controller with no content.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a controller of the object.
- (instancetype)initWithContent:(nullable id)content NS_DESIGNATED_INITIALIZER;
/// Makes a controller from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The object the controller holds.
@property (nullable, strong) id content;
/// The selected object, or an object that stands for several selected ones or none.
@property (readonly, strong) id selection;
/// The selected objects.
@property (readonly, copy) NSArray *selectedObjects;
/// Whether a new object is made as content when the controller is loaded from a nib.
@property BOOL automaticallyPreparesContent;
/// Makes a new object the content when there is none.
- (void)prepareContent;
/// The class new objects are made of; NSMutableDictionary unless set.
@property (null_resettable, assign) Class objectClass;
/// A new object of the object class, owned by the caller.
- (id)newObject;
/// Makes the object the content.
- (void)addObject:(id)object NS_SWIFT_NAME(addObject(_:));
/// Removes the object if it is the content.
- (void)removeObject:(id)object NS_SWIFT_NAME(removeObject(_:));
/// Whether objects can be added and removed.
@property (getter=isEditable) BOOL editable;
/// Adds a new object, once the current event is handled.
- (void)add:(nullable id)sender;
/// Whether -add: would add an object.
@property (readonly) BOOL canAdd;
/// Removes the selected objects.
- (void)remove:(nullable id)sender;
/// Whether there is a selection to remove.
@property (readonly) BOOL canRemove;
/// Whether the item's action is one the controller can perform now.
- (BOOL)validateUserInterfaceItem:(id<NSValidatedUserInterfaceItem>)item NS_SWIFT_NAME(validateUserInterfaceItem(_:));

@end

@class NSManagedObjectContext;
@class NSFetchRequest;
@class NSPredicate;

/// The managed object settings of a controller. No store is fetched from here.
@interface NSObjectController (NSManagedController)
/// The context objects would be fetched from; always nil.
@property (nullable, strong) NSManagedObjectContext *managedObjectContext;
/// The name of the entity of new objects.
@property (nullable, copy) NSString *entityName;
/// Fetches nothing: there is no context.
- (void)fetch:(nullable id)sender;
/// The predicate a fetch would filter by; nil until set.
@property(strong, nullable) NSPredicate *fetchPredicate API_UNAVAILABLE(macCatalyst);
/// Raises: a fetch needs a managed object context, and there is none.
- (BOOL)fetchWithRequest:(nullable NSFetchRequest *)fetchRequest merge:(BOOL)merge error:(NSError *__autoreleasing _Nullable * _Nullable)error API_UNAVAILABLE(macCatalyst);
/// Whether a fetch would bring in objects as faults; NO until set.
@property BOOL usesLazyFetching API_UNAVAILABLE(macCatalyst);
/// Raises: the request is made from the context's entity, and there is no context.
- (nonnull NSFetchRequest *)defaultFetchRequest API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
