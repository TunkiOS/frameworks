import Foundation

runResponderTests()
runEventTests()
runTouchTests()
runViewTests()
runWindowTests()
runColorTests()
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
