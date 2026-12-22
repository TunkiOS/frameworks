/// Rez definitions for HIDataBrowser.h: its constants and resource templates.

#ifndef __HIDATABROWSER_R__
#define __HIDATABROWSER_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Control kind data browser.
#define kControlKindDataBrowser 'datb'
/// Data browser no view.
#define kDataBrowserNoView '????'
/// Data browser list view.
#define kDataBrowserListView 'lstv'
/// Data browser column view.
#define kDataBrowserColumnView 'clmv'

/// Data browser drag select.
#define kDataBrowserDragSelect 0x01
/// Data browser select only one.
#define kDataBrowserSelectOnlyOne 0x02
/// Data browser reset selection.
#define kDataBrowserResetSelection 0x04
/// Data browser cmd toggles selection.
#define kDataBrowserCmdTogglesSelection 0x08
/// Data browser no disjoint selection.
#define kDataBrowserNoDisjointSelection 0x10
/// Data browser always extend selection.
#define kDataBrowserAlwaysExtendSelection 0x20
/// Data browser never empty selection set.
#define kDataBrowserNeverEmptySelectionSet 0x40

/// Data browser order undefined.
#define kDataBrowserOrderUndefined 0
/// Data browser order increasing.
#define kDataBrowserOrderIncreasing 1
/// Data browser order decreasing.
#define kDataBrowserOrderDecreasing 2

/// Data browser custom type.
#define kDataBrowserCustomType '????'
/// Data browser icon type.
#define kDataBrowserIconType 'icnr'
/// Data browser text type.
#define kDataBrowserTextType 'text'
/// Data browser date time type.
#define kDataBrowserDateTimeType 'date'
/// Data browser slider type.
#define kDataBrowserSliderType 'sldr'
/// Data browser checkbox type.
#define kDataBrowserCheckboxType 'chbx'
/// Data browser progress bar type.
#define kDataBrowserProgressBarType 'prog'
/// Data browser relevance rank type.
#define kDataBrowserRelevanceRankType 'rank'
/// Data browser popup menu type.
#define kDataBrowserPopupMenuType 'menu'
/// Data browser icon and text type.
#define kDataBrowserIconAndTextType 'ticn'

/// Data browser property enclosing part.
#define kDataBrowserPropertyEnclosingPart 0
/// Data browser property content part.
#define kDataBrowserPropertyContentPart '----'
/// Data browser property disclosure part.
#define kDataBrowserPropertyDisclosurePart 'disc'
/// Data browser property text part.
#define kDataBrowserPropertyTextPart 'text'
/// Data browser property icon part.
#define kDataBrowserPropertyIconPart 'icnr'
/// Data browser property slider part.
#define kDataBrowserPropertySliderPart 'sldr'
/// Data browser property checkbox part.
#define kDataBrowserPropertyCheckboxPart 'chbx'
/// Data browser property progress bar part.
#define kDataBrowserPropertyProgressBarPart 'prog'
/// Data browser property relevance rank part.
#define kDataBrowserPropertyRelevanceRankPart 'rank'

/// Data browser universal property flags mask.
#define kDataBrowserUniversalPropertyFlagsMask 0xFF
/// Data browser property is mutable.
#define kDataBrowserPropertyIsMutable 0x01
/// Data browser default property flags.
#define kDataBrowserDefaultPropertyFlags 0x00
/// Data browser universal property flags.
#define kDataBrowserUniversalPropertyFlags 0xFF
/// Data browser property is editable.
#define kDataBrowserPropertyIsEditable 0x01

/// Data browser property flags offset.
#define kDataBrowserPropertyFlagsOffset 8
/// Data browser property flags mask.
#define kDataBrowserPropertyFlagsMask 0xFF00
/// Data browser checkbox tri state.
#define kDataBrowserCheckboxTriState 0x0100
/// Data browser date time relative.
#define kDataBrowserDateTimeRelative 0x0100
/// Data browser date time date only.
#define kDataBrowserDateTimeDateOnly 0x0200
/// Data browser date time time only.
#define kDataBrowserDateTimeTimeOnly 0x0400
/// Data browser date time seconds too.
#define kDataBrowserDateTimeSecondsToo 0x0800
/// Data browser slider plain thumb.
#define kDataBrowserSliderPlainThumb 0x00
/// Data browser slider upward thumb.
#define kDataBrowserSliderUpwardThumb 0x0100
/// Data browser slider downward thumb.
#define kDataBrowserSliderDownwardThumb 0x0200
/// Data browser do not truncate text.
#define kDataBrowserDoNotTruncateText 0x0300
/// Data browser truncate text at end.
#define kDataBrowserTruncateTextAtEnd 0x0200
/// Data browser truncate text middle.
#define kDataBrowserTruncateTextMiddle 0x00
/// Data browser truncate text at start.
#define kDataBrowserTruncateTextAtStart 0x0100
/// Data browser popup menu buttonless.
#define kDataBrowserPopupMenuButtonless 0x0100
/// Data browser property modification flags.
#define kDataBrowserPropertyModificationFlags 0xFF00
/// Data browser relative date time.
#define kDataBrowserRelativeDateTime 0x0100

/// Data browser view specific flags offset.
#define kDataBrowserViewSpecificFlagsOffset 16
/// Data browser view specific flags mask.
#define kDataBrowserViewSpecificFlagsMask 0x00FF0000
/// Data browser view specific property flags.
#define kDataBrowserViewSpecificPropertyFlags 0x00FF0000

/// Data browser client property flags offset.
#define kDataBrowserClientPropertyFlagsOffset 24
/// Data browser client property flags mask.
#define kDataBrowserClientPropertyFlagsMask 0xFF000000

/// Data browser table view selection column.
#define kDataBrowserTableViewSelectionColumn 0x00010000
/// Data browser list view selection column.
#define kDataBrowserListViewSelectionColumn 0x00010000
/// Data browser list view movable column.
#define kDataBrowserListViewMovableColumn 0x00020000
/// Data browser list view sortable column.
#define kDataBrowserListViewSortableColumn 0x00040000
/// Data browser list view type select column.
#define kDataBrowserListViewTypeSelectColumn 0x00080000
/// Data browser list view no gap for icon in header button.
#define kDataBrowserListViewNoGapForIconInHeaderButton 0x00100000
/// Data browser list view default column flags.
#define kDataBrowserListViewDefaultColumnFlags 0x00060000

#endif
