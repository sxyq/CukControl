import AppKit
import Foundation

// 将正式品牌 PNG 转成 macOS 标准十尺寸 iconset；保留源图的构图与透明度。
// 用法：make-icon <输出目录> <源图.png>
let outDir = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
let block = 1024 * 1024
let source = try FileHandle(forReadingFrom: URL(fileURLWithPath: CommandLine.arguments[2]))
var imageData = Data()
while let chunk = try source.read(upToCount: block), !chunk.isEmpty {
    Thread.sleep(forTimeInterval: Double(chunk.count) / Double(16 * block))
    imageData.append(chunk)
}
try source.close()
guard let image = NSImage(data: imageData) else { throw CocoaError(.fileReadCorruptFile) }

struct Spec {
    let points: Int
    let scale: Int
    var name: String {
        scale == 1 ? "icon_\(points)x\(points).png" : "icon_\(points)x\(points)@2x.png"
    }
    var pixels: Int { points * scale }
}

/// iconset 要求的十个尺寸（16/32/128/256/512 各 @1x @2x）。
let specs: [Spec] = [
    Spec(points: 16, scale: 1), Spec(points: 16, scale: 2),
    Spec(points: 32, scale: 1), Spec(points: 32, scale: 2),
    Spec(points: 128, scale: 1), Spec(points: 128, scale: 2),
    Spec(points: 256, scale: 1), Spec(points: 256, scale: 2),
    Spec(points: 512, scale: 1), Spec(points: 512, scale: 2),
]

func draw(pixels: Int) throws -> Data {
    let size = CGFloat(pixels)
    guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil,
                                     pixelsWide: pixels, pixelsHigh: pixels,
                                     bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                     isPlanar: false, colorSpaceName: .deviceRGB,
                                     bytesPerRow: 0, bitsPerPixel: 0),
          let ctx = NSGraphicsContext(bitmapImageRep: rep) else { throw CocoaError(.fileWriteUnknown) }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = ctx
    ctx.imageInterpolation = .high
    NSBezierPath(roundedRect: NSRect(x: 0, y: 0, width: size, height: size),
                 xRadius: size * 0.22, yRadius: size * 0.22).addClip()

    image.draw(in: NSRect(x: 0, y: 0, width: size, height: size),
               from: .zero, operation: .copy, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()
    guard let data = rep.representation(using: .png, properties: [:]) else { throw CocoaError(.fileWriteUnknown) }
    return data
}

for spec in specs {
    let data = try draw(pixels: spec.pixels)
    let url = outDir.appendingPathComponent(spec.name)
    FileManager.default.createFile(atPath: url.path, contents: nil)
    let target = try FileHandle(forWritingTo: url)
    try target.truncate(atOffset: 0)
    for offset in stride(from: 0, to: data.count, by: block) {
        let chunk = data.subdata(in: offset..<min(offset + block, data.count))
        Thread.sleep(forTimeInterval: Double(chunk.count) / Double(8 * block))
        try target.write(contentsOf: chunk)
    }
    try target.close()
}
