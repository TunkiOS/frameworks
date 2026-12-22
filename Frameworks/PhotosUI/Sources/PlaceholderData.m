// The constants PhotosUI exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <PhotosUI/PhotosUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"MapKit\"");
__asm__(".linker_option \"-framework\", \"Photos\"");

const NSErrorDomain _Nonnull PHPhotosUIErrorDomain = @"PHPhotosUIErrorDomain";
const PHProjectCategory PHProjectCategoryBook = @"book";
const PHProjectCategory PHProjectCategoryCalendar = @"calendar";
const PHProjectCategory PHProjectCategoryCard = @"card";
const PHProjectCategory PHProjectCategoryOther = @"other";
const PHProjectCategory PHProjectCategoryPrints = @"prints";
const PHProjectCategory PHProjectCategorySlideshow = @"slideshow";
const PHProjectCategory PHProjectCategoryUndefined = @"undefined";
const PHProjectCategory PHProjectCategoryWallDecor = @"walldecor";
const PHProjectType PHProjectTypeUndefined = @"PHProjectTypeUndefined";
