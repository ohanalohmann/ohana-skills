// Fallback frame extractor (used when ffmpeg is not installed).
// Usage: swift extract_frames.swift <videoPath> <outDir> <numFrames>
//
// Prefer `ffmpeg -i video.mp4 -vf "fps=1/6" -q:v 3 out_%03d.jpg` when available.
// This Swift fallback exists so the skill works even on machines without Homebrew.

import Foundation
import AVFoundation
import AppKit

let args = CommandLine.arguments
guard args.count == 4 else {
    print("Usage: extract_frames <videoPath> <outDir> <numFrames>")
    exit(1)
}

let videoURL = URL(fileURLWithPath: args[1])
let outDir = args[2]
let n = Int(args[3]) ?? 16

let asset = AVAsset(url: videoURL)
let durationSeconds = CMTimeGetSeconds(asset.duration)
print("Duration: \(durationSeconds)s")

let generator = AVAssetImageGenerator(asset: asset)
generator.appliesPreferredTrackTransform = true
generator.requestedTimeToleranceBefore = .zero
generator.requestedTimeToleranceAfter = .zero
generator.maximumSize = CGSize(width: 1080, height: 1920)

let fm = FileManager.default
try? fm.createDirectory(atPath: outDir, withIntermediateDirectories: true)

let baseName = videoURL.deletingPathExtension().lastPathComponent
    .replacingOccurrences(of: " ", with: "_")

for i in 0..<n {
    let t = durationSeconds * Double(i + 1) / Double(n + 1)
    let cmTime = CMTime(seconds: t, preferredTimescale: 600)
    do {
        let cgImg = try generator.copyCGImage(at: cmTime, actualTime: nil)
        let bitmap = NSBitmapImageRep(cgImage: cgImg)
        guard let jpgData = bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.85]) else { continue }
        let outPath = "\(outDir)/\(baseName)_t\(String(format: "%05.1f", t))s.jpg"
        try jpgData.write(to: URL(fileURLWithPath: outPath))
        print("wrote \(outPath)")
    } catch {
        print("frame \(i) at t=\(t): error \(error)")
    }
}
