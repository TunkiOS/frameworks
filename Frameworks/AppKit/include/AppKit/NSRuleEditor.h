#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSIndexSet, NSView, NSPredicate, NSString;
@protocol NSRuleEditorDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A list of rules, each row a path of criteria through a tree its delegate
/// describes. Compound rows hold other rows, and the rows together can form a
/// predicate from the parts the delegate gives for each criterion.
API_UNAVAILABLE(macCatalyst)
@interface NSRuleEditor : NSControl

/// The object that describes the criteria and the predicate parts; not retained.
@property (nullable, weak) id<NSRuleEditorDelegate> delegate;
/// The name of the strings file, in the main bundle, that the formatting dictionary is read from.
@property (nullable, copy) NSString *formattingStringsFilename;
/// Strings that say how rows are worded, by their unformatted wording.
@property (nullable, copy) NSDictionary<NSString *, NSString *> *formattingDictionary;
/// Asks the delegate for the criteria again, keeping each row's path where it is still valid.
- (void)reloadCriteria;
/// How rows may nest: one row, a flat list, compound rows at any depth, or one compound row over the others.
@property NSRuleEditorNestingMode nestingMode;
/// The height of each row.
@property CGFloat rowHeight;
/// Whether the user can change the rows.
@property (getter=isEditable) BOOL editable;
/// Whether the user can remove the last row.
@property BOOL canRemoveAllRows;
/// The predicate the rows form, or nil when they form none.
@property (nullable, readonly, strong) NSPredicate *predicate;
/// Builds the predicate from the rows again.
- (void)reloadPredicate;
/// The predicate of a row and its subrows, or nil.
- (nullable NSPredicate *)predicateForRow:(NSInteger)row;
/// The number of rows, nested rows included.
@property (readonly) NSInteger numberOfRows;
/// The indexes of a row's direct subrows; -1 gives the rows at the top level.
- (NSIndexSet *)subrowIndexesForRow:(NSInteger)rowIndex;
/// The path of criteria a row follows.
- (NSArray *)criteriaForRow:(NSInteger)row;
/// The values shown for a row's criteria.
- (NSArray *)displayValuesForRow:(NSInteger)row;
/// The row that shows the value, or NSNotFound.
- (NSInteger)rowForDisplayValue:(id)displayValue;
/// Whether a row is simple or compound.
- (NSRuleEditorRowType)rowTypeForRow:(NSInteger)rowIndex;
/// The row a row is nested in, or -1 at the top level.
- (NSInteger)parentRowForRow:(NSInteger)rowIndex;
/// Adds a row at the end, as the nesting mode allows.
- (void)addRow:(nullable id)sender;
/// Inserts a row of the type under the parent row (-1 for the top level), with criteria not used yet where there are some.
- (void)insertRowAtIndex:(NSInteger)rowIndex withType:(NSRuleEditorRowType)rowType asSubrowOfRow:(NSInteger)parentRow animate:(BOOL)shouldAnimate;
/// Sets a row's criteria and the values shown for them.
- (void)setCriteria:(NSArray *)criteria andDisplayValues:(NSArray *)values forRowAtIndex:(NSInteger)rowIndex;
/// Removes a row and its subrows.
- (void)removeRowAtIndex:(NSInteger)rowIndex;
/// Removes rows; their subrows go too, or move up to the removed rows' parents.
- (void)removeRowsAtIndexes:(NSIndexSet *)rowIndexes includeSubrows:(BOOL)includeSubrows;
/// The selected rows.
@property (readonly, copy) NSIndexSet *selectedRowIndexes;
/// Selects rows, adding to the selection or replacing it.
- (void)selectRowIndexes:(NSIndexSet *)indexes byExtendingSelection:(BOOL)extend;
/// The class of the row objects; NSMutableDictionary unless set.
@property (assign) Class rowClass;
/// The key path of a row object's type.
@property (copy) NSString *rowTypeKeyPath;
/// The key path of a row object's subrows.
@property (copy) NSString *subrowsKeyPath;
/// The key path of a row object's criteria.
@property (copy) NSString *criteriaKeyPath;
/// The key path of a row object's display values.
@property (copy) NSString *displayValuesKeyPath;

@end

NS_ASSUME_NONNULL_END
