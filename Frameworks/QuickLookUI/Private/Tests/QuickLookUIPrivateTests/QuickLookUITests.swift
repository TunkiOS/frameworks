import QuickLookUIPrivate
import Testing

@Test func kinds() {
    func kind(_ types: String...) -> PreviewKind { PreviewKind { types.contains($0) } }
    #expect(kind("com.adobe.pdf") == .pdf && kind("public.png", "public.image") == .image && kind("public.rtf", "public.text") == .richText)
    #expect(kind("public.plain-text", "public.text") == .text && kind("public.folder") == .icon)
}

@Test func selections() {
    var selection = PreviewSelection()
    #expect(selection.current == nil && selection.step(1) == nil)
    selection.reload(count: 3)
    #expect(selection.current == 0 && selection.step(1) == 1 && selection.step(-1) == 2)
    selection.index = 9
    #expect(selection.current == nil && selection.index == 9 && selection.step(1) == nil)
    selection.reload(count: 1)
    #expect(selection.index == 0 && selection.step(1) == nil)
    selection.setCount(-1)
    #expect(selection.count == 0 && selection.current == nil)
}

@Test func sizes() {
    #expect(PreviewSize.fitted(width: 400, height: 300, screenWidth: 1000, screenHeight: 1000) == (400, 300))
    #expect(PreviewSize.fitted(width: 4000, height: 2000, screenWidth: 1000, screenHeight: 1000) == (800, 400))
    #expect(PreviewSize.fitted(width: 10, height: 10, screenWidth: 1000, screenHeight: 1000) == (200, 150))
    #expect(PreviewSize.fitted(width: 0, height: 10, screenWidth: 1000, screenHeight: 1000) == (800, 500))
}
