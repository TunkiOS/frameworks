import Foundation

runEventTests()
runEventFactoryTests()
runCursorTests()
runResponderTests()
runViewTests()
runWindowTests()
runAppTests()
runMenuTests()
runColorTests()
runImageTests()
runControlTests()
runTextFieldTests()
runDrawingTests()
runBezierPathTests()
runFontDescriptorTests()
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
