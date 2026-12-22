#import <Foundation/Foundation.h>
#import <AppKit/NSRuleEditor.h>

@class NSPredicateEditorRowTemplate;

NS_ASSUME_NONNULL_BEGIN

/// A rule editor whose rows come from row templates instead of a delegate:
/// setting its object value to a predicate builds the rows that show it.
API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(macCatalyst)
@interface NSPredicateEditor : NSRuleEditor
/// The templates rows are made from; one compound template of all, any and none unless set.
@property (copy) NSArray<NSPredicateEditorRowTemplate *> *rowTemplates;
@end

NS_ASSUME_NONNULL_END
