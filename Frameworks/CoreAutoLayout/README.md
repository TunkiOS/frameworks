# CoreAutoLayout

The constraint classes AppKit and UIKit share, in one framework under both:
`NSLayoutConstraint`, `NSLayoutAnchor`, `NSLayoutXAxisAnchor`,
`NSLayoutYAxisAnchor` and `NSLayoutDimension`. On the system neither
AppKit's nor UIKit's own binary has them. They are CoreAutoLayout's, a
private framework
(`/System/Library/PrivateFrameworks/CoreAutoLayout.framework/Versions/A/CoreAutoLayout`),
and the SDK's stubs list them under Foundation, which is where programs bind
them. This framework is that layer here, beside
[UIFoundation](../UIFoundation/README.md) and
[CollectionViewCore](../CollectionViewCore/README.md), so that a process with
this repository's AppKit and UIKit both loaded holds one implementation of
each class.

It is a clean-room implementation in Objective-C (`Sources`), with headers of
its own (`include/CoreAutoLayout`): the anchor is a generic class, which an
implementation in Swift cannot declare. CoreAutoLayout has no public header
and no documentation. What is taken from the system is its name, its install
name and the classes it exports, read from the SDK's `.tbd` stubs; the
classes themselves are public API of AppKit and UIKit, written from their
documentation, the SDK's headers and observation through that public API.

## What is in it

| Class | Notes |
|---|---|
| `NSLayoutConstraint` | the two items and attributes, relation, multiplier, constant, priority, name, archiving flag, the anchors of its sides, activation, what a constraint is refused for |
| `NSLayoutAnchor` | the constraints to another anchor, its item and name, equality, the constraints that name it |
| `NSLayoutXAxisAnchor`, `NSLayoutYAxisAnchor` | the distance to another anchor, the standard space after or below one |
| `NSLayoutDimension` | the constraints to a constant, and to another dimension times a multiplier |

A constraint keeps what it is made with. Solving constraints is not here:
each of AppKit and UIKit lays its views out with its own solver, and a view
of theirs holds the constraints added to it.

The same program tests this framework and the system's
(`Scripts/test-shared-framework.sh CoreAutoLayout`, as a macOS and as a Mac
Catalyst program), so every behavior the tests pin is one the system has on
macOS 27.0 and Mac Catalyst 27.0, where the classes behaved the same. The
system's are tested with AppKit's or UIKit's views as the items. This
framework's are tested with neither loaded, with a stand-in for a view
(`Tests/TestItems.m`); AppKit's and UIKit's own layout tests cover them with
real views. Among what the tests pin: a constraint to a constant reports no
second attribute and a multiplier of 1; a constraint is refused
(`NSInvalidArgumentException`) without a first item, for an item without an
attribute, for a place set equal to a constant, for a length paired with a
place and for a leading or trailing attribute paired with a left or right
one; a priority must be above 0 and at most 1000; a constraint reports the
anchors it was made from, or its items' own anchors; activating adds the
constraint to the closest view above all its items and raises
`NSGenericException` when there is none; the constraint of a distance has no
first item; the standard space is 8 points.

## How AppKit and UIKit use it

Both list it in `Dependencies` and `Reexports`. Neither imports this
framework's headers: each declares the classes in its own public headers,
with its own enumerations and priority type, and this framework's headers
declare the same members with plain numbers
(`Scripts/check-shared-class-headers.py` compares the three).

What a framework reads beyond the public members goes through selectors
named `_compat…`, declared in its own headers:

- `-[NSLayoutConstraint _compatFirstItem]`, `_compatSecondItem`,
  `_compatFirstAttribute` and `_compatSecondAttribute`: a constraint's sides
  as a solver reads them, with the two anchors of a distance (under the
  attribute number `NSIntegerMin`), which the public properties leave out.
- `-[NSLayoutConstraint _compatInstalledView]` and
  `_compatSetInstalledView:`: the view that holds a constraint, which is
  active while there is one. A view sets it in `addConstraint:` and clears it
  in `removeConstraint:`.
- `+[NSLayoutAnchor _compatAnchorWithItem:attribute:]`, `_compatAttribute`
  and `_compatItem`: how views and guides make their anchors, and how a
  solver reads them.

This framework links neither AppKit nor UIKit. What only a framework of views
can do it asks of the items themselves, at run time:

- the public `superview`, `owningView`, `constraints`, `addConstraint:` and
  `removeConstraint:`, to find the view that holds a constraint;
- `+_compatConstraintsWithVisualFormat:options:metrics:views:`, which each
  of `NSView` and `UIView` implements: the visual format language is read by
  the framework of the views it names, since the standard spaces and UIKit's
  margins are that framework's;
- `+_compatSpacingFromItem:attribute:toItem:attribute:multiplier:`, which
  `UIView` implements: the space of a constraint made with the system's
  spacing, which follows the fonts of the texts beside it. It is asked for
  again at every reading of the constant, until a program sets one; views that
  do not answer it get 8 points a time;
- `-_compatConstraintChanged:`, by which a view lays out again when the
  constant or the priority of a constraint it holds changes.

AppKit adds to `NSLayoutConstraint` what the SDK gives it on macOS alone: the
animator (`NSLayoutConstraintAnimation.m`) and archiving
(`NibCodingControls.swift`).

## Not here yet

- A program built against the SDK binds these classes to Foundation, as the
  SDK's stubs say. On a Mac that is the system's Foundation, so such a
  program gets the system's classes whatever AppKit or UIKit it loads; this
  repository's are reached by code compiled against this repository's
  frameworks.
- The system refuses an item that is neither a view nor a layout guide; here
  any object is taken.
- `_NSDictionaryOfVariableBindings`, which the system's CoreAutoLayout
  exports, is still AppKit's and UIKit's, each with its own.
- `hasAmbiguousLayout` is always false, and `constraintsAffectingLayout`
  lists the held constraints that name the anchor, whatever the layout made
  of them.
- The text of a constraint's or an anchor's description, and of an
  exception's reason, is this framework's own.
- As with UIFoundation, in a test process on a Mac the system's
  CoreAutoLayout is loaded as well, and the Objective-C runtime then names
  both for each class. Swift finds a generic Objective-C class, and the
  element class of a conditional cast to an array, by name; AppKit's and
  UIKit's layout code therefore never casts to `NSLayoutAnchor`
  conditionally.
