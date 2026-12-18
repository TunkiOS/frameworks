import Foundation

runEventTests()
runCursorTests()
runResponderTests()
runViewTests()
runWindowTests()
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)
