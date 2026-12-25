#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

// The constraint classes AppKit and UIKit share: a constraint and the anchors
// constraints are made from. Programs see them through those two frameworks'
// headers, which declare them with each framework's own types; these headers
// are what this framework's implementation is written against, and no
// program includes them. Enumerations and option sets are given by their
// numbers.

#import <CoreAutoLayout/NSLayoutConstraint.h>
#import <CoreAutoLayout/NSLayoutAnchor.h>
