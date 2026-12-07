// Renders docs/images/demo.gif, the click demo shown in README.md.
//
// Usage, from the root of the repository:
//
//     swift scripts/make_demo_gif.swift [wallpaper.png]
//
// Without an argument the script captures the current desktop wallpaper with
// screencapture(1), taking only the wallpaper window, so the menu bar, the
// Dock, desktop icons, widgets and other windows never appear. The first run
// may ask for Screen Recording permission for the app that runs the script;
// pass an image instead to skip the capture.
//
// The GIF shows the center of the wallpaper at one pixel per point, with the
// arrow cursor gliding to the center, clicking once and gliding back, so the
// animation loops without a jump. The ring is drawn frame by frame with the
// same constants and timing as iclick.swift; keep the two in sync.

import AppKit
import ImageIO
import UniformTypeIdentifiers

// Copied from iclick.swift.
let ringDiameter: CGFloat = 43
let ringWidth: CGFloat = 2
let ringStroke = NSColor(white: 0.5, alpha: 1)
let ringStartScale = 18.0 / 43
let ringDuration = 0.27

// Output size in points (and pixels) and timing in seconds.
let width = 838  // the width of the text column in a GitHub README
let height = 500
let frameDelay = 0.03
let glideIn = 0.0..<0.6
let click = 0.75
let glideOut = 1.5..<2.1
let loopDuration = 2.4
let cursorStart = CGPoint(x: 150, y: -90)  // offset from the center, y up
let output = "docs/images/demo.gif"

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("make_demo_gif: \(message)\n".utf8))
    exit(1)
}

// The window that WindowManager draws the wallpaper in, on the main display.
func captureWallpaper() -> CGImage {
    let windows = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as? [[String: Any]] ?? []
    guard let info = windows.first(where: {
        $0[kCGWindowOwnerName as String] as? String == "WindowManager"
            && $0[kCGWindowName as String] as? String == "Wallpaper"
    }), let number = info[kCGWindowNumber as String] as? Int else {
        fail("cannot find the wallpaper window; pass an image instead")
    }
    let path = NSTemporaryDirectory() + "iclick-wallpaper.png"
    let capture = Process()
    capture.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    capture.arguments = ["-x", "-o", "-l\(number)", path]
    try? capture.run()
    capture.waitUntilExit()
    defer { try? FileManager.default.removeItem(atPath: path) }
    guard capture.terminationStatus == 0, let image = loadImage(path) else {
        fail("screencapture failed; grant Screen Recording permission or pass an image")
    }
    return image
}

func loadImage(_ path: String) -> CGImage? {
    // Decode at once: the captured file is deleted right after loading.
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil) else { return nil }
    return CGImageSourceCreateImageAtIndex(source, 0, [kCGImageSourceShouldCacheImmediately: true] as CFDictionary)
}

// The center of the wallpaper, scaled to one pixel per point.
func centerCrop(_ image: CGImage) -> CGImage {
    let pointsWide = NSScreen.main?.frame.width ?? CGFloat(image.width)
    let scale = CGFloat(image.width) / pointsWide
    let crop = CGRect(
        x: (CGFloat(image.width) - CGFloat(width) * scale) / 2,
        y: (CGFloat(image.height) - CGFloat(height) * scale) / 2,
        width: CGFloat(width) * scale, height: CGFloat(height) * scale
    ).integral
    guard let cropped = image.cropping(to: crop) else { fail("the wallpaper is smaller than the GIF") }
    let context = makeContext()
    context.interpolationQuality = .high
    context.draw(cropped, in: CGRect(x: 0, y: 0, width: width, height: height))
    return context.makeImage()!
}

func makeContext() -> CGContext {
    CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue)!
}

// Core Animation's ease-out curve, the cubic Bezier (0, 0, 0.58, 1).
func easeOut(_ t: Double) -> Double {
    bezier(t, x1: 0, y1: 0, x2: 0.58, y2: 1)
}

func easeInOut(_ t: Double) -> Double {
    bezier(t, x1: 0.42, y1: 0, x2: 0.58, y2: 1)
}

func bezier(_ x: Double, x1: Double, y1: Double, x2: Double, y2: Double) -> Double {
    func curve(_ s: Double, _ p1: Double, _ p2: Double) -> Double {
        3 * (1 - s) * (1 - s) * s * p1 + 3 * (1 - s) * s * s * p2 + s * s * s
    }
    var low = 0.0, high = 1.0
    for _ in 0..<40 {
        let mid = (low + high) / 2
        if curve(mid, x1, x2) < x { low = mid } else { high = mid }
    }
    return curve((low + high) / 2, y1, y2)
}

func progress(_ t: Double, in range: Range<Double>) -> Double {
    min(max((t - range.lowerBound) / (range.upperBound - range.lowerBound), 0), 1)
}

func wallpaper() -> CGImage {
    guard CommandLine.arguments.count > 1 else { return captureWallpaper() }
    guard let image = loadImage(CommandLine.arguments[1]) else { fail("cannot read \(CommandLine.arguments[1])") }
    return image
}

let background = centerCrop(wallpaper())
let center = CGPoint(x: width / 2, y: height / 2)
_ = NSApplication.shared  // NSCursor.arrow has no image until AppKit is set up
let cursor = NSCursor.arrow
var cursorRect = CGRect(origin: .zero, size: cursor.image.size)

let url = URL(fileURLWithPath: output)
try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
let frameCount = Int((loopDuration / frameDelay).rounded())
guard let gif = CGImageDestinationCreateWithURL(url as CFURL, UTType.gif.identifier as CFString, frameCount, nil)
else { fail("cannot write \(output)") }
CGImageDestinationSetProperties(gif, [
    kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0],
] as CFDictionary)
let frameProperties = [
    kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: frameDelay],
] as CFDictionary

for frame in 0..<frameCount {
    let t = Double(frame) * frameDelay
    let context = makeContext()
    context.draw(background, in: CGRect(x: 0, y: 0, width: width, height: height))

    // The ring as Core Animation draws it: the layer is scaled about its
    // center, so the stroke width scales with the diameter.
    let ringTime = (t - click) / ringDuration
    if ringTime >= 0 && ringTime < 1 {
        let scale = ringStartScale + (1 - ringStartScale) * easeOut(ringTime)
        let diameter = (ringDiameter - ringWidth) * scale
        context.setStrokeColor(ringStroke.withAlphaComponent(1 - ringTime).cgColor)
        context.setLineWidth(ringWidth * scale)
        context.strokeEllipse(in: CGRect(
            x: center.x - diameter / 2, y: center.y - diameter / 2, width: diameter, height: diameter))
    }

    // The cursor glides in, rests while it clicks and glides back out.
    let away = 1 - easeInOut(progress(t, in: glideIn)) + easeInOut(progress(t, in: glideOut))
    let tip = CGPoint(x: center.x + cursorStart.x * away, y: center.y + cursorStart.y * away)
    cursorRect.origin = CGPoint(
        x: tip.x - cursor.hotSpot.x, y: tip.y - (cursorRect.height - cursor.hotSpot.y))
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    cursor.image.draw(in: cursorRect)
    NSGraphicsContext.current = nil

    CGImageDestinationAddImage(gif, context.makeImage()!, frameProperties)
}

guard CGImageDestinationFinalize(gif) else { fail("cannot write \(output)") }
print("wrote \(output): \(frameCount) frames, \(width)x\(height)")
