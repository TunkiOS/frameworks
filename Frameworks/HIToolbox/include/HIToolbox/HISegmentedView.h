/// The segmented view.
#ifndef __HISEGMENTEDVIEW__
#define __HISEGMENTEDVIEW__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The HIObject class identifier of the HI segmented view.
#define kHISegmentedViewClassID CFSTR ("com.apple.HISegmentedView")

/// Constants.
enum {
    /// HI segmented view kind.
    kHISegmentedViewKind = 'sgmt'
};

/// HI segment behavior values.
enum {
    /// HI segment behavior: momentary.
    kHISegmentBehaviorMomentary = 1,
    /// HI segment behavior: radio.
    kHISegmentBehaviorRadio = 2,
    /// HI segment behavior: toggles.
    kHISegmentBehaviorToggles = 3,
    /// HI segment behavior: sticky.
    kHISegmentBehaviorSticky = 4
};

/// The HI segment behavior type.
typedef UInt32 HISegmentBehavior;

/// HI segment values.
enum {
    /// HI segment: no attributes.
    kHISegmentNoAttributes = 0,
    /// HI segment: send cmd to user focus.
    kHISegmentSendCmdToUserFocus = (1 << 0)
};

#if !__LP64__

/// Makes a segmented view with no segments, in no window and hidden. NULL bounds are empty.
extern OSStatus HISegmentedViewCreate(const HIRect *inBounds, HIViewRef *outRef);

/// Sets how many segments the view has. New ones are momentary and have nothing set.
extern OSStatus HISegmentedViewSetSegmentCount(HIViewRef inSegmentedView, UInt32 inSegmentCount);

/// Answers how many segments the view has.
extern UInt32 HISegmentedViewGetSegmentCount(HIViewRef inSegmentedView);

/// Sets what a click in a segment does.
extern OSStatus HISegmentedViewSetSegmentBehavior(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, HISegmentBehavior inBehavior);

/// Answers what a click in a segment does.
extern HISegmentBehavior HISegmentedViewGetSegmentBehavior(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);

/// Sets some of a segment's attributes and clears others.
extern OSStatus HISegmentedViewChangeSegmentAttributes(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, OptionBits inAttributesToSet, OptionBits inAttributesToClear);

/// Answers a segment's attributes.
extern OptionBits HISegmentedViewGetSegmentAttributes(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);

/// Sets a segment's value. It doesn't change the other segments.
extern OSStatus HISegmentedViewSetSegmentValue(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, SInt32 inValue);

/// Answers a segment's value.
extern SInt32 HISegmentedViewGetSegmentValue(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);

/// Sets whether a segment can be clicked.
extern OSStatus HISegmentedViewSetSegmentEnabled(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, Boolean inEnabled);

/// Answers whether a segment can be clicked.
extern Boolean HISegmentedViewIsSegmentEnabled(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);

/// Sets the command a click in a segment sends. 0 is none.
extern OSStatus HISegmentedViewSetSegmentCommand(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, UInt32 inCommand);

/// Answers the command a click in a segment sends.
extern UInt32 HISegmentedViewGetSegmentCommand(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);

/// Sets a segment's label. NULL is none.
extern OSStatus HISegmentedViewSetSegmentLabel(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, CFStringRef inLabel);

/// Gives a copy of a segment's label, which the caller releases, or NULL if it has none.
extern OSStatus HISegmentedViewCopySegmentLabel(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, CFStringRef *outLabel);

/// Sets how wide a segment's content is, or that it is as wide as its label.
extern OSStatus HISegmentedViewSetSegmentContentWidth(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, Boolean inAutoCalculateWidth, CGFloat inWidth);

/// Answers how wide a segment's content is, and whether that comes from its label.
extern CGFloat HISegmentedViewGetSegmentContentWidth(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, Boolean *outAutoCalculated);

/// Sets a segment's image, an IconRef or a CGImageRef. NULL or no content is none.
extern OSStatus HISegmentedViewSetSegmentImage(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, const HIViewImageContentInfo *inImage);

/// Answers what type of image a segment has.
extern HIViewImageContentType HISegmentedViewGetSegmentImageContentType(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased);

/// Gives a segment's image, retained, if it is of the type the record asks for.
extern OSStatus HISegmentedViewCopySegmentImage(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, HIViewImageContentInfo *ioImage);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HISEGMENTEDVIEW__ */
