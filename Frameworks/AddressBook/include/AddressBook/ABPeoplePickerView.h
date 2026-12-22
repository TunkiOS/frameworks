#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

typedef enum {
    ABNoValueSelection = 0,
    ABSingleValueSelection = 1,
    ABMultipleValueSelection = 2
} ABPeoplePickerSelectionBehavior;
@class ABRecord;
@class ABPerson;
@class ABGroup;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(macCatalyst)
@interface ABPeoplePickerView : NSView
@property (retain, nonatomic) NSView *accessoryView;
@property (assign, nonatomic) ABPeoplePickerSelectionBehavior valueSelectionBehavior;
@property (assign, nonatomic) BOOL allowsGroupSelection;
@property (assign, nonatomic) BOOL allowsMultipleSelection;
- (void)addProperty:(NSString *)property;
- (void)removeProperty:(NSString *)property;
- (NSArray *)properties;
- (void)setColumnTitle:(NSString *)title forProperty:(NSString *)property;
- (NSString *)columnTitleForProperty:(NSString *)property;
@property (retain, nonatomic) NSString *displayedProperty;
@property (retain, nonatomic) NSString *autosaveName;
@property (readonly) NSArray *selectedGroups;
@property (readonly) NSArray *selectedRecords;
- (NSArray *)selectedIdentifiersForPerson:(ABPerson *)person;
- (void)selectGroup:(ABGroup *)group byExtendingSelection:(BOOL)extend;
- (void)selectRecord:(ABRecord *)record byExtendingSelection:(BOOL)extend;
- (void)selectIdentifier:(NSString *)identifier forPerson:(ABPerson *)person byExtendingSelection:(BOOL)extend;
- (void)deselectGroup:(ABGroup *)group;
- (void)deselectRecord:(ABRecord *)record;
- (void)deselectIdentifier:(NSString *)identifier forPerson:(ABPerson *)person;
- (void)deselectAll:(id)sender;
- (void)clearSearchField:(id)sender;
@property (assign, nonatomic) id target;
@property (assign, nonatomic) SEL groupDoubleAction;
@property (assign, nonatomic) SEL nameDoubleAction;
@end

extern NSString *const ABPeoplePickerGroupSelectionDidChangeNotification API_AVAILABLE(macos(10.3));
extern NSString *const ABPeoplePickerNameSelectionDidChangeNotification API_AVAILABLE(macos(10.3));
extern NSString *const ABPeoplePickerValueSelectionDidChangeNotification API_AVAILABLE(macos(10.3));
extern NSString *const ABPeoplePickerDisplayedPropertyDidChangeNotification API_AVAILABLE(macos(10.3));

@interface ABPeoplePickerView(ABPeoplePickerConvenience)
- (NSArray *)selectedValues;
- (void)editInAddressBook:(id)sender;
- (void)selectInAddressBook:(id)sender;
@end

#ifdef __cplusplus
}
#endif
