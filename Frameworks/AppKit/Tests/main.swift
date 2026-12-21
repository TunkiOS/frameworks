import Foundation

runEventTests()
runEventFactoryTests()
runCursorTests()
runResponderTests()
runViewTests()
runWindowTests()
runLayoutTests()
runAppTests()
runMenuTests()
runColorTests()
runImageTests()
runControlTests()
runTextFieldTests()
runDrawingTests()
runBezierPathTests()
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
