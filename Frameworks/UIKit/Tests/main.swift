import Foundation

runResponderTests()
runEventTests()
runTouchTests()
runViewTests()
runWindowTests()
runColorTests()
runAppTests()
runControllerTests()
runGestureTests()
runGestureTests2()
runContainerTests()
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
