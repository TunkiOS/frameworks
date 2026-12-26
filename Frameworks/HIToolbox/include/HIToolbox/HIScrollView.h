/// Scroll bars and the scroll view.
#ifndef __HISCROLLVIEW__
#define __HISCROLLVIEW__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Appearance.h>
#include <HIToolbox/CarbonEvents.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/HIView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Control scroll bar values.
enum {
    /// Control scroll bar: proc.
    kControlScrollBarProc = 384,
    /// Control scroll bar: live proc.
    kControlScrollBarLiveProc = 386
};

/// Constants.
enum {
    /// Control kind scroll bar.
    kControlKindScrollBar = 'sbar'
};

/// The HIObject class identifier of the HI scroll bar.
#define kHIScrollBarClassID CFSTR ("com.apple.HIScrollBar")

/// Constants.
enum {
    /// Control scroll bar shows arrows tag.
    kControlScrollBarShowsArrowsTag = 'arro'
};

/// The HIObject class identifier of the HI scroll view.
#define kHIScrollViewClassID CFSTR ("com.apple.HIScrollView")

/// Constants.
enum {
    /// Control kind HI scroll view.
    kControlKindHIScrollView = 'scrl'
};

/// Constants.
enum {
    /// Event class scrollable.
    kEventClassScrollable = 'scrl'
};

/// Event param values.
enum {
    /// Event param: image size.
    kEventParamImageSize = 'imsz',
    /// Event param: view size.
    kEventParamViewSize = 'vwsz',
    /// Event param: line size.
    kEventParamLineSize = 'lnsz',
    /// Event param: origin.
    kEventParamOrigin = 'orgn'
};

/// Constants.
enum {
    /// Event scrollable get info.
    kEventScrollableGetInfo = 1
};

/// Constants.
enum {
    /// Event scrollable info changed.
    kEventScrollableInfoChanged = 2
};

/// Constants.
enum {
    /// Event scrollable scroll to.
    kEventScrollableScrollTo = 10
};

/// HI scroll view values.
enum {
    /// HI scroll view: options vert scroll.
    kHIScrollViewOptionsVertScroll = (1 << 0),
    /// HI scroll view: options horiz scroll.
    kHIScrollViewOptionsHorizScroll = (1 << 1),
    /// HI scroll view: options allow grow.
    kHIScrollViewOptionsAllowGrow = (1 << 2),
    /// HI scroll view: options fill grow area.
    kHIScrollViewOptionsFillGrowArea = (1 << 3),
    /// HI scroll view: options disable smooth scrolling.
    kHIScrollViewOptionsDisableSmoothScrolling = 1 << 4,
    /// HI scroll view: valid options.
    kHIScrollViewValidOptions = (kHIScrollViewOptionsVertScroll | kHIScrollViewOptionsHorizScroll | kHIScrollViewOptionsAllowGrow | kHIScrollViewOptionsFillGrowArea | kHIScrollViewOptionsDisableSmoothScrolling)
};

/// The HI scroll view action type.
typedef UInt32 HIScrollViewAction;

/// HI scroll view values.
enum {
    /// HI scroll view: scroll to top.
    kHIScrollViewScrollToTop = (1 << 0),
    /// HI scroll view: scroll to bottom.
    kHIScrollViewScrollToBottom = (1 << 1),
    /// HI scroll view: scroll to left.
    kHIScrollViewScrollToLeft = (1 << 2),
    /// HI scroll view: scroll to right.
    kHIScrollViewScrollToRight = (1 << 3),
    /// HI scroll view: page up.
    kHIScrollViewPageUp = (1 << 4),
    /// HI scroll view: page down.
    kHIScrollViewPageDown = (1 << 5),
    /// HI scroll view: page left.
    kHIScrollViewPageLeft = (1 << 6),
    /// HI scroll view: page right.
    kHIScrollViewPageRight = (1 << 7)
};

#if !__LP64__

/// Makes a scroll view in no window and hidden, with the scroll bars its options ask for; one is needed.
extern OSStatus HIScrollViewCreate(OptionBits inOptions, HIViewRef *outView);

/// Sets whether the scroll bars hide when all of the scrolled view is seen.
extern OSStatus HIScrollViewSetScrollBarAutoHide(HIViewRef inView, Boolean inAutoHide);

/// Answers whether the scroll bars hide when all of the scrolled view is seen.
extern Boolean HIScrollViewGetScrollBarAutoHide(HIViewRef inView);

/// Scrolls to an edge or by a page, as the user would.
extern OSStatus HIScrollViewNavigate(HIViewRef inView, HIScrollViewAction inAction);

/// Answers whether an action would scroll anywhere.
extern Boolean HIScrollViewCanNavigate(HIViewRef inView, HIScrollViewAction inAction);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HISCROLLVIEW__ */
