#import <Foundation/Foundation.h>
#import <CoreData/NSAttributeDescription.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSPredicate, NSEntityDescription, NSView;

NS_ASSUME_NONNULL_BEGIN

/// One kind of row in a predicate editor: a comparison of a key path with a
/// value, or a compound of other rows, shown by a few views.
API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(macCatalyst)
@interface NSPredicateEditorRowTemplate : NSObject <NSCoding, NSCopying>
/// How well the template can show the predicate, from 0 (not at all) to 1.
- (double)matchForPredicate:(NSPredicate *)predicate;
/// The views the template is shown with.
@property (readonly, copy) NSArray<NSView *> *templateViews;
/// Sets the views to show the predicate.
- (void)setPredicate:(NSPredicate *)predicate;
/// The predicate the views show, with the subpredicates for a compound template.
- (NSPredicate *)predicateWithSubpredicates:(nullable NSArray<NSPredicate *> *)subpredicates;
/// The parts of a compound predicate that are shown as subrows, or nil.
- (nullable NSArray<NSPredicate *> *)displayableSubpredicatesOfPredicate:(NSPredicate *)predicate;
/// A comparison template choosing among the left expressions, the operators and the right expressions.
- (instancetype)initWithLeftExpressions:(NSArray<NSExpression *> *)leftExpressions rightExpressions:(NSArray<NSExpression *> *)rightExpressions modifier:(NSComparisonPredicateModifier)modifier operators:(NSArray<NSNumber *> *)operators options:(NSUInteger)options;
/// A comparison template whose right side is a value of the attribute type, typed by the user.
- (instancetype)initWithLeftExpressions:(NSArray<NSExpression *> *)leftExpressions rightExpressionAttributeType:(NSAttributeType)attributeType modifier:(NSComparisonPredicateModifier)modifier operators:(NSArray<NSNumber *> *)operators options:(NSUInteger)options;
/// A compound template choosing among the compound types.
- (instancetype)initWithCompoundTypes:(NSArray<NSNumber *> *)compoundTypes;
/// The left expressions, or nil.
@property (nullable, readonly, copy) NSArray<NSExpression *> *leftExpressions;
/// The right expressions, or nil.
@property (nullable, readonly, copy) NSArray<NSExpression *> *rightExpressions;
/// The type of a typed right side.
@property (readonly) NSAttributeType rightExpressionAttributeType;
/// The modifier of the predicates made.
@property (readonly) NSComparisonPredicateModifier modifier;
/// The operators, or nil.
@property (nullable, readonly, copy) NSArray<NSNumber *> *operators;
/// The comparison options of the predicates made.
@property (readonly) NSUInteger options;
/// The compound types, or nil.
@property (nullable, readonly, copy) NSArray<NSNumber *> *compoundTypes;
/// A template for each key path, typed by the entity's attribute and offered the operators that suit it.
+ (NSArray<NSPredicateEditorRowTemplate *> *)templatesWithAttributeKeyPaths:(NSArray<NSString *> *)keyPaths inEntityDescription:(NSEntityDescription *)entityDescription;
@end

NS_ASSUME_NONNULL_END
