/// Rez definitions for HITabbedView.h: its constants and resource templates.

#ifndef __HITABBEDVIEW_R__
#define __HITABBEDVIEW_R__

#ifndef __CORESERVICES_R__
#include <CoreServices/CoreServices.r>
#endif

/// Control tab large proc.
#define kControlTabLargeProc 128
/// Control tab small proc.
#define kControlTabSmallProc 129
/// Control tab large north proc.
#define kControlTabLargeNorthProc 128
/// Control tab small north proc.
#define kControlTabSmallNorthProc 129
/// Control tab large south proc.
#define kControlTabLargeSouthProc 130
/// Control tab small south proc.
#define kControlTabSmallSouthProc 131
/// Control tab large east proc.
#define kControlTabLargeEastProc 132
/// Control tab small east proc.
#define kControlTabSmallEastProc 133
/// Control tab large west proc.
#define kControlTabLargeWestProc 134
/// Control tab small west proc.
#define kControlTabSmallWestProc 135

/// Control tab direction north.
#define kControlTabDirectionNorth 0
/// Control tab direction south.
#define kControlTabDirectionSouth 1
/// Control tab direction east.
#define kControlTabDirectionEast 2
/// Control tab direction west.
#define kControlTabDirectionWest 3

/// Control kind tabs.
#define kControlKindTabs 'tabs'
/// Control tab content rect tag.
#define kControlTabContentRectTag 'rect'
/// Control tab enabled flag tag.
#define kControlTabEnabledFlagTag 'enab'
/// Control tab font style tag.
#define kControlTabFontStyleTag 'font'
/// Control tab info tag.
#define kControlTabInfoTag 'tabi'
/// Control tab image content tag.
#define kControlTabImageContentTag 'cont'

/// Control tab info version zero.
#define kControlTabInfoVersionZero 0
/// Control tab info version one.
#define kControlTabInfoVersionOne 1

/// Control tab list res type.
#define kControlTabListResType 'tab#'

/// The resource template of type 'tab#'.
type 'tab#'
{
 switch
 {
      case versionZero:
          key integer = 0;

         integer = $$Countof(TabInfo);
          array TabInfo
          {
              integer;
             pstring;
             fill long;
             fill word;
         };
 };
};

#endif
