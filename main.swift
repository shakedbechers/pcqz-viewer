// PCQZ Viewer: opens .pcqz label files, shows the label with a barcode, and prints it.
// A .pcqz file is plain text, one "key: value" per line. No network access, nothing is written to disk.
import AppKit
import CoreImage.CIFilterBuiltins

func parse(_ text: String) -> [(String, String)] {
    text.split(whereSeparator: \.isNewline).compactMap { line in
        guard !line.hasPrefix("#"), let i = line.firstIndex(of: ":") else { return nil }
        let k = line[..<i].trimmingCharacters(in: .whitespaces), v = line[line.index(after: i)...].trimmingCharacters(in: .whitespaces)
        return k.isEmpty || v.isEmpty ? nil : (k, v)
    }
}

final class LabelView: NSView {
    var fields: [(String, String)] = [] { didSet { needsDisplay = true } }
    override var isFlipped: Bool { true }
    override func draw(_ r: NSRect) {
        NSColor.white.setFill(); bounds.fill()
        func put(_ s: String, _ y: CGFloat, _ size: CGFloat, _ w: NSFont.Weight = .regular) {
            (s as NSString).draw(in: NSRect(x: 28, y: y, width: bounds.width - 56, height: size * 1.4),
                withAttributes: [.font: NSFont.systemFont(ofSize: size, weight: w), .foregroundColor: NSColor.black])
        }
        if fields.isEmpty { put("Open a .pcqz file with File > Open", 28, 16); return }
        var y: CGFloat = 24
        for (k, v) in fields where k.lowercased() != "barcode" {
            if k.lowercased() == "title" { put(v, y, 26, .bold); y += 44 } else { put("\(k): \(v)", y, 15); y += 25 }
        }
        if let code = fields.first(where: { $0.0.lowercased() == "barcode" })?.1 {
            let f = CIFilter.code128BarcodeGenerator(); f.message = Data(code.utf8)
            if let img = f.outputImage {
                let rep = NSCIImageRep(ciImage: img.transformed(by: CGAffineTransform(scaleX: 2, y: 2)))
                let n = NSImage(size: rep.size); n.addRepresentation(rep)
                n.draw(in: NSRect(x: 28, y: y + 10, width: min(rep.size.width, bounds.width - 56), height: 60), from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
            }
            put(code, y + 74, 13)
        }
    }
}

final class App: NSObject, NSApplicationDelegate {
    let view = LabelView(frame: NSRect(x: 0, y: 0, width: 460, height: 320))
    var window: NSWindow!
    func applicationWillFinishLaunching(_ n: Notification) {
        let bar = NSMenu(), appItem = NSMenuItem(), fileItem = NSMenuItem(), appMenu = NSMenu(), file = NSMenu(title: "File")
        appMenu.addItem(withTitle: "Quit PCQZ Viewer", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        file.addItem(withTitle: "Open...", action: #selector(openFile), keyEquivalent: "o")
        file.addItem(withTitle: "Print...", action: #selector(printLabel), keyEquivalent: "p")
        appItem.submenu = appMenu; fileItem.submenu = file; bar.addItem(appItem); bar.addItem(fileItem); NSApp.mainMenu = bar
        window = NSWindow(contentRect: view.frame, styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "PCQZ Viewer"; window.contentView = view; window.center(); window.makeKeyAndOrderFront(nil)
    }
    func applicationDidFinishLaunching(_ n: Notification) { NSApp.activate(ignoringOtherApps: true) }
    func applicationShouldTerminateAfterLastWindowClosed(_ a: NSApplication) -> Bool { true }
    func application(_ a: NSApplication, open urls: [URL]) { if let u = urls.first { load(u) } }
    func load(_ u: URL) {
        guard let t = try? String(contentsOf: u, encoding: .utf8) else { NSAlert(error: CocoaError(.fileReadCorruptFile)).runModal(); return }
        view.fields = parse(t); window.title = u.lastPathComponent
    }
    @objc func openFile() { let p = NSOpenPanel(); if p.runModal() == .OK, let u = p.url { load(u) } }
    @objc func printLabel() { NSPrintOperation(view: view).run() }
}
let app = NSApplication.shared, delegate = App()
app.delegate = delegate; app.setActivationPolicy(.regular); app.run()
