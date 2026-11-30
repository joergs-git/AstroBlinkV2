// v6.13.1
import XCTest
import Metal
import AVFoundation
import ImageIO
@testable import AstroTriage

/// CPU read-back of GPU textures (`TextureReadback`) — the path behind the blink movie export,
/// the VLM-Check mosaic, the AIsaac thumbnail and the PNG saves of the stack / preview /
/// Color Combine windows.
///
/// Background: 6.13.0 read the preview back through a `.shared` staging texture + getBytes.
/// That works on Apple silicon only. On an Intel Mac with an Intel/AMD GPU it returns zeros,
/// and the exported GIF / MOV was pure black in every frame.
///
/// The failure itself CANNOT be reproduced on Apple silicon — the old and the new path both
/// return the right bytes there, and `.managed` behaves like `.shared`. These tests therefore
/// pin the contract of the replacement as far as Apple silicon can: exact bytes for the
/// storage modes and sizes the app uses, the real preview pipeline and the real GIF / MOV
/// writers end in an opaque image of the right colour, and an unreadable texture yields nil
/// or a failed export instead of zeros. Negative control (2026-11-30): with the helper
/// returning zeros — what the Intel GPU delivered — 6 of the 7 image tests fail with the
/// reported symptom (right frame count, every frame 0/0/0).
final class TextureReadbackTests: XCTestCase {

    private var device: MTLDevice!
    private var queue: MTLCommandQueue!

    override func setUpWithError() throws {
        guard let dev = MTLCreateSystemDefaultDevice(), let q = dev.makeCommandQueue() else {
            throw XCTSkip("No Metal device")
        }
        device = dev
        queue = q
    }

    // MARK: - Helpers

    /// Deterministic four-channel test pattern with alpha 255.
    private func pattern(width: Int, height: Int) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        var state: UInt32 = 12345
        for i in 0..<(width * height) {
            state = state &* 1664525 &+ 1013904223
            bytes[i * 4] = UInt8(truncatingIfNeeded: state >> 8)
            bytes[i * 4 + 1] = UInt8(truncatingIfNeeded: state >> 16)
            bytes[i * 4 + 2] = UInt8(truncatingIfNeeded: state >> 24)
            bytes[i * 4 + 3] = 255
        }
        return bytes
    }

    /// Creates a texture and fills level 0 ON THE GPU (buffer → texture blit), the way a
    /// compute kernel fills a preview: the CPU never touches the texture's own storage.
    private func makeGPUFilledTexture(width: Int, height: Int, format: MTLPixelFormat,
                                      storage: MTLStorageMode?, mipmapped: Bool,
                                      data: [UInt8]) throws -> MTLTexture {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: format, width: width, height: height, mipmapped: mipmapped)
        desc.usage = [.shaderRead, .shaderWrite]
        if let storage { desc.storageMode = storage }
        let texture = try XCTUnwrap(device.makeTexture(descriptor: desc))
        let source = try XCTUnwrap(device.makeBuffer(bytes: data, length: data.count,
                                                     options: .storageModeShared))
        let commandBuffer = try XCTUnwrap(queue.makeCommandBuffer())
        let blit = try XCTUnwrap(commandBuffer.makeBlitCommandEncoder())
        blit.copy(from: source, sourceOffset: 0, sourceBytesPerRow: width * 4,
                  sourceBytesPerImage: width * height * 4,
                  sourceSize: MTLSize(width: width, height: height, depth: 1),
                  to: texture, destinationSlice: 0, destinationLevel: 0,
                  destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0))
        if mipmapped { blit.generateMipmaps(for: texture) }
        blit.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        return texture
    }

    /// A flat-colour OSC frame as the decoder hands it over: three uint16 planes,
    /// 3840×2160 (ASI585MC), R = 25 %, G = 50 %, B = 75 % of full scale. With the identity
    /// stretch below this becomes 8-bit RGB (64, 128, 191) in the 1920×1080 preview.
    private func makeOSCImage() throws -> DecodedImage {
        let width = 3840, height = 2160
        let planeSize = width * height
        let buffer = try XCTUnwrap(device.makeBuffer(length: planeSize * 3 * MemoryLayout<UInt16>.size,
                                                     options: .storageModeShared))
        let pixels = buffer.contents().bindMemory(to: UInt16.self, capacity: planeSize * 3)
        let levels: [UInt16] = [16384, 32768, 49151]
        for plane in 0..<3 {
            for i in 0..<planeSize { pixels[plane * planeSize + i] = levels[plane] }
        }
        return DecodedImage(buffer: buffer, width: width, height: height, channelCount: 3)
    }

    /// c0 = 0, mb = 0.5 → the stretch is the identity, so the expected bytes are known.
    private let identityStretch = [STFParams](repeating: STFParams(c0: 0.0, mb: 0.5), count: 3)

    // MARK: - Exact bytes per storage mode

    /// The cached preview as PreviewGenerator makes it: .private, mipmapped, BGRA8.
    /// 1920×1080 = the bin2x preview of the ASI585MC frames from the bug report.
    func testPrivateMipmappedPreviewTextureReadsBackExactly() throws {
        let expected = pattern(width: 1920, height: 1080)
        let texture = try makeGPUFilledTexture(width: 1920, height: 1080, format: .bgra8Unorm,
                                               storage: .private, mipmapped: true, data: expected)
        XCTAssertEqual(TextureReadback.bytes(of: texture), expected)
    }

    /// Default storage mode (what the stack / preview-window display textures use): .managed
    /// on macOS, which on Intel needs an explicit synchronize before getBytes sees GPU writes.
    func testDefaultStorageTextureWrittenOnGPUReadsBackExactly() throws {
        let expected = pattern(width: 640, height: 480)
        let texture = try makeGPUFilledTexture(width: 640, height: 480, format: .rgba8Unorm,
                                               storage: nil, mipmapped: false, data: expected)
        XCTAssertEqual(TextureReadback.bytes(of: texture), expected)
    }

    /// Row length that is no multiple of 16 or 64 bytes — the result must be tightly packed.
    func testOddDimensionsAreTightlyPacked() throws {
        let expected = pattern(width: 37, height: 13)
        let texture = try makeGPUFilledTexture(width: 37, height: 13, format: .bgra8Unorm,
                                               storage: .private, mipmapped: true, data: expected)
        let bytes = try XCTUnwrap(TextureReadback.bytes(of: texture))
        XCTAssertEqual(bytes.count, 37 * 13 * 4)
        XCTAssertEqual(bytes, expected)
    }

    /// A texture the helper cannot read must give nil — never a buffer of zeros that a caller
    /// would write out as a black frame.
    func testUnsupportedFormatReturnsNil() throws {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r16Unorm, width: 8, height: 8, mipmapped: false)
        desc.storageMode = .private
        let texture = try XCTUnwrap(device.makeTexture(descriptor: desc))
        XCTAssertNil(TextureReadback.bytes(of: texture))
    }

    // MARK: - Real preview pipeline

    /// OSC frame (three planes, 3840×2160 like the ASI585MC) through the real
    /// PreviewGenerator, with and without the post-process pass. The read-back must be the
    /// stretched colour, fully opaque: the export builds a premultiplied-alpha CGImage from
    /// these bytes, so zeros — or alpha 0 — would mean a black movie.
    func testRealOSCPreviewReadsBackOpaqueAndNotBlack() throws {
        let generator = try XCTUnwrap(PreviewGenerator(device: device))
        let image = try makeOSCImage()
        let width = image.width, height = image.height

        // Plain STF preview
        let plain = try XCTUnwrap(generator.generatePreview(from: image, stfParams: identityStretch))
        let plainBytes = try XCTUnwrap(TextureReadback.bytes(of: plain.texture))
        XCTAssertEqual(plainBytes.count, (width / 2) * (height / 2) * 4)
        // Centre pixel, BGRA order
        let centre = ((height / 4) * (width / 2) + width / 4) * 4
        XCTAssertEqual(Int(plainBytes[centre]), 191, accuracy: 2, "blue")
        XCTAssertEqual(Int(plainBytes[centre + 1]), 128, accuracy: 2, "green")
        XCTAssertEqual(Int(plainBytes[centre + 2]), 64, accuracy: 2, "red")
        XCTAssertTrue(stride(from: 3, to: plainBytes.count, by: 4).allSatisfy { plainBytes[$0] == 255 },
                      "every pixel must be opaque")

        // Preview with the post-process pass baked in (second output texture)
        let processed = try XCTUnwrap(generator.generatePreview(
            from: image, stfParams: identityStretch,
            postProcessParams: (sharpening: 0.5, contrast: 0.2, darkLevel: 0.05)))
        let processedBytes = try XCTUnwrap(TextureReadback.bytes(of: processed.texture))
        XCTAssertGreaterThan(Int(processedBytes[centre + 1]), 0, "post-processed preview must not be black")
        XCTAssertTrue(stride(from: 3, to: processedBytes.count, by: 4).allSatisfy { processedBytes[$0] == 255 },
                      "every post-processed pixel must be opaque")
    }

    // MARK: - Movie export end to end (the reported symptom: every frame pure black)

    /// The cached preview of the flat-colour OSC frame, made by the real pipeline.
    private func makeOSCPreviewTexture() throws -> MTLTexture {
        let generator = try XCTUnwrap(PreviewGenerator(device: device))
        return try XCTUnwrap(generator.generatePreview(from: try makeOSCImage(),
                                                       stfParams: identityStretch)).texture
    }

    /// Centre pixel of a decoded export frame as 8-bit RGB.
    private func centreRGB(of image: CGImage) throws -> (r: Int, g: Int, b: Int) {
        let width = image.width, height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let context = try XCTUnwrap(CGContext(
            data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        let centre = ((height / 2) * width + width / 2) * 4
        return (Int(bytes[centre]), Int(bytes[centre + 1]), Int(bytes[centre + 2]))
    }

    private func temporaryURL(_ ext: String) -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent("AstroBlinkExportTest-\(UUID().uuidString).\(ext)")
    }

    /// The real GIF writer on a real preview, at 50 % (scaled) and 100 % (unscaled path):
    /// the right number of frames, and every frame carries the preview's colour.
    func testBlinkGIFExportCarriesTheImage() throws {
        let texture = try makeOSCPreviewTexture()
        for (width, height) in [(960, 540), (1920, 1080)] {
            let url = temporaryURL("gif")
            defer { try? FileManager.default.removeItem(at: url) }
            try TriageViewModel.writeBlinkGIF(textures: [texture, texture], loops: 1, outputURL: url,
                                              width: width, height: height, fps: 10, maxSizeMB: 0,
                                              onProgress: { _ in })
            let source = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL, nil))
            XCTAssertEqual(CGImageSourceGetCount(source), 2, "\(width)x\(height): frame count")
            for index in 0..<2 {
                let frame = try XCTUnwrap(CGImageSourceCreateImageAtIndex(source, index, nil))
                XCTAssertEqual(frame.width, width)
                XCTAssertEqual(frame.height, height)
                let rgb = try centreRGB(of: frame)
                XCTAssertEqual(rgb.r, 64, accuracy: 16, "\(width)x\(height) frame \(index): red")
                XCTAssertEqual(rgb.g, 128, accuracy: 16, "\(width)x\(height) frame \(index): green")
                XCTAssertEqual(rgb.b, 191, accuracy: 16, "\(width)x\(height) frame \(index): blue")
            }
        }
    }

    /// The real HEVC writer on a real preview: the first decoded frame carries the preview's
    /// colour (wider tolerance: lossy codec and a YCbCr round trip).
    func testBlinkMOVExportCarriesTheImage() async throws {
        let texture = try makeOSCPreviewTexture()
        let url = temporaryURL("mov")
        defer { try? FileManager.default.removeItem(at: url) }
        try await TriageViewModel.writeBlinkMOV(textures: [texture, texture, texture], loops: 1,
                                                outputURL: url, width: 960, height: 540, fps: 10,
                                                onProgress: { _ in })
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        XCTAssertEqual(duration.seconds, 0.3, accuracy: 0.05, "three frames at 10 fps")
        let frames = AVAssetImageGenerator(asset: asset)
        frames.requestedTimeToleranceBefore = .zero
        frames.requestedTimeToleranceAfter = .zero
        let first = try await frames.image(at: .zero).image
        let rgb = try centreRGB(of: first)
        XCTAssertEqual(rgb.r, 64, accuracy: 30, "red")
        XCTAssertEqual(rgb.g, 128, accuracy: 30, "green")
        XCTAssertEqual(rgb.b, 191, accuracy: 30, "blue")
    }

    /// When no frame can be read back, both writers must fail and leave no file — a black
    /// or empty movie reported as "saved" is exactly what the user must never get again.
    func testExportOfUnreadableTexturesFailsWithoutWritingAFile() async throws {
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r16Unorm, width: 64, height: 64, mipmapped: false)
        desc.storageMode = .private
        let unreadable = try XCTUnwrap(device.makeTexture(descriptor: desc))

        let gifURL = temporaryURL("gif")
        XCTAssertThrowsError(try TriageViewModel.writeBlinkGIF(
            textures: [unreadable], loops: 1, outputURL: gifURL, width: 64, height: 64,
            fps: 10, maxSizeMB: 0, onProgress: { _ in }))
        XCTAssertFalse(FileManager.default.fileExists(atPath: gifURL.path))

        let movURL = temporaryURL("mov")
        do {
            try await TriageViewModel.writeBlinkMOV(textures: [unreadable], loops: 1, outputURL: movURL,
                                                    width: 64, height: 64, fps: 10, onProgress: { _ in })
            XCTFail("the MOV writer must throw when no frame could be read")
        } catch {
            XCTAssertFalse(FileManager.default.fileExists(atPath: movURL.path))
        }
    }
}
