import CoreFoundation
import VideoToolbox

runSessionTests()
runDecompressionTests()
runUtilityTests()
runCompressionTests()
runFrameSiloTests()
runPixelTransferTests()
runPixelRotationTests()
runMotionEstimationTests()
runMotionEstimationStateTests()
runMetadataTests()
runMissingEngineTests()
runFrameProcessorTests()
await runUnavailableProcessorTests()
print("VideoToolbox tests passed")
