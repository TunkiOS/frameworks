# CarPlay

The provider exposes the three CarPlay scene-session role constants.
A device has no car connection and no CarPlay classes are supplied.

The public declarations use UIKit's UISceneSessionRole type. The constants
are exported from Constants.m because Swift cannot define these Objective-C
data symbols directly. There is no portable behavior to extract from this
provider yet.

The declarations were checked against installed SDK headers and the values
come from the existing MIT-licensed provider. No Apple implementation source
was used.
