/// Image, icon and image well views.
#ifndef __HIIMAGEVIEWS__
#define __HIIMAGEVIEWS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The HIObject class identifier of the HI image view.
#define kHIImageViewClassID CFSTR ("com.apple.HIImageView")

/// Constants.
enum {
    /// Control kind HI image view.
    kControlKindHIImageView = 'imag'
};

/// The HI image view auto transform options type.
typedef UInt32 HIImageViewAutoTransformOptions;

/// HI image view auto transform values.
enum {
    /// HI image view auto transform: none.
    kHIImageViewAutoTransformNone = 0,
    /// HI image view auto transform: on disable.
    kHIImageViewAutoTransformOnDisable = 1 << 0,
    /// HI image view auto transform: on deactivate.
    kHIImageViewAutoTransformOnDeactivate = 1 << 1
};

/// Constants.
enum {
    /// HI image view image tag.
    kHIImageViewImageTag = 'imag'
};

/// Control icon values.
enum {
    /// Control icon: proc.
    kControlIconProc = 320,
    /// Control icon: no track proc.
    kControlIconNoTrackProc = 321,
    /// Control icon: suite proc.
    kControlIconSuiteProc = 322,
    /// Control icon: suite no track proc.
    kControlIconSuiteNoTrackProc = 323
};

/// Control icon ref values.
enum {
    /// Control icon ref: proc.
    kControlIconRefProc = 324,
    /// Control icon ref: no track proc.
    kControlIconRefNoTrackProc = 325
};

/// Constants.
enum {
    /// Control kind icon.
    kControlKindIcon = 'icon'
};

/// The HIObject class identifier of the HI icon view.
#define kHIIconViewClassID CFSTR ("com.apple.HIIconView")

/// Control icon values.
enum {
    /// Control icon: transform tag.
    kControlIconTransformTag = 'trfm',
    /// Control icon: alignment tag.
    kControlIconAlignmentTag = 'algn'
};

/// Control icon values.
enum {
    /// Control icon: resource ID tag.
    kControlIconResourceIDTag = 'ires',
    /// Control icon: content tag.
    kControlIconContentTag = kControlContentTag
};

/// Constants.
enum {
    /// Control image well proc.
    kControlImageWellProc = 176
};

/// Constants.
enum {
    /// Control kind image well.
    kControlKindImageWell = 'well'
};

/// The HIObject class identifier of the HI image well.
#define kHIImageWellClassID CFSTR ("com.apple.HIImageWell")

/// Control image well values.
enum {
    /// Control image well: content tag.
    kControlImageWellContentTag = kControlContentTag,
    /// Control image well: transform tag.
    kControlImageWellTransformTag = 'tran',
    /// Control image well: is drag destination tag.
    kControlImageWellIsDragDestinationTag = 'drag'
};

#if !__LP64__

/// Makes an image view in no window and hidden. The image can be NULL.
extern OSStatus HIImageViewCreate(CGImageRef inImage, HIViewRef *outView);

/// Sets whether the image covers what is behind it, whatever its alpha.
extern OSStatus HIImageViewSetOpaque(HIViewRef inView, Boolean inOpaque);

/// Answers whether the image covers what is behind it.
extern Boolean HIImageViewIsOpaque(HIViewRef inView);

/// Sets how much the image hides, from 0 to 1.
extern OSStatus HIImageViewSetAlpha(HIViewRef inView, CGFloat inAlpha);

/// Answers how much the image hides, from 0 to 1.
extern CGFloat HIImageViewGetAlpha(HIViewRef inView);

/// Sets whether the image is sized to the view, not cut off by it.
extern OSStatus HIImageViewSetScaleToFit(HIViewRef inView, Boolean inScaleToFit);

/// Answers whether the image is sized to the view.
extern Boolean HIImageViewGetScaleToFit(HIViewRef inView);

/// Gives the view an image, which it retains, or none.
extern OSStatus HIImageViewSetImage(HIViewRef inView, CGImageRef inImage);

/// Gives the view's image, retained for the caller, or NULL.
extern CGImageRef HIImageViewCopyImage(HIViewRef inView);

/// Sets when the image is dimmed.
extern OSStatus HIImageViewSetAutoTransform(HIViewRef inView, HIImageViewAutoTransformOptions inOptions);

/// Answers when the image is dimmed.
extern HIImageViewAutoTransformOptions HIImageViewGetAutoTransform(HIViewRef inView);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __HIIMAGEVIEWS__ */
