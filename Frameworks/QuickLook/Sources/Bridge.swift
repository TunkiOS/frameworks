import CoreGraphics
import QuickLookPrivate

/// The longest side of an image in a thumbnail, or 0 if there is no room for one.
@_cdecl("QLLongestSide") func longestSide(_ width: Int, _ height: Int, _ room: CGSize, _ scale: Double) -> Int {
    ThumbnailSize.longestSide(ofWidth: width, height: height, inWidth: room.width, height: room.height, scale: scale) ?? 0
}
