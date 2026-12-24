#import <UIKit/UIView.h>

// The two protocols have no requirements: these categories exist only to put
// the adoptions in the class's protocol list, where conformsToProtocol: finds
// them, as it does on the system's UIKit (Tests/BodyIdentifiableTests.swift).

@implementation UIView (CLBodyIdentifiable)
@end

#if __has_include(<CoreMotion/CMBody.h>)
@implementation UIView (CMBodyIdentifiable)
@end
#endif
