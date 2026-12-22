if #available(macOS 26.0, *) {
    checkLineHeights()
    checkAttributeNames()
}
checkFonts()
checkLines()
checkTypesetters()
checkDrawing()
checkTextMatrix()
checkGlyphInfoAndDelegates()
checkParagraphStyles()
checkRubyAnnotations()
checkFrames()
checkCollections()
checkManager()
checkRegistering()
if #available(macOS 15.0, *) {
    checkAdaptiveImages()
    checkAdaptiveImageNames()
    checkAdaptiveImageValues()
    checkAdaptiveImageObjects()
}
finishChecks()
