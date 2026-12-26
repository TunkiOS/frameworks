/* Walking a collection: object by object, or many at a time as for-in does.
 * See NSEnumerator and NSFastEnumeration in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_ENUMERATOR_H
#define _SYSROOT_NS_ENUMERATOR_H

#include <Foundation/NSObject.h>

@class NSArray<ObjectType>;

NS_ASSUME_NONNULL_BEGIN

/* What a collection keeps between the calls of one loop: where it is, the
 * objects it gave, and a word that changes when the collection does. */
typedef struct {
    unsigned long state;
    id __unsafe_unretained _Nullable *_Nullable itemsPtr;
    unsigned long *_Nullable mutationsPtr;
    unsigned long extra[5];
} NSFastEnumerationState;

@protocol NSFastEnumeration
/* How many objects came next, none at the end. They are in the caller's
 * buffer or in the collection's own memory. */
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state
                                  objects:(id __unsafe_unretained _Nullable[_Nonnull])buffer
                                    count:(NSUInteger)count;
@end

FOUNDATION_EXPORT
@interface NSEnumerator<ObjectType> : NSObject <NSFastEnumeration>
- (nullable ObjectType)nextObject;
@end

@interface NSEnumerator<ObjectType> (NSExtendedEnumerator)
/* Those not yet given. */
@property (readonly, copy) NSArray<ObjectType> *allObjects;
@end

NS_ASSUME_NONNULL_END

#endif
