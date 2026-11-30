// v6.13.1
import Foundation
import Metal

// CPU read-back of a GPU texture that works on every Mac the universal binary runs on.
//
// Why this exists: `MTLTexture.getBytes` reads the CPU-visible copy of a texture. On Apple
// silicon (unified memory) that copy IS the texture, so reading a `.shared` or a default
// (`.managed`) texture after the GPU wrote it just works. On an Intel Mac with an Intel or
// AMD GPU it does not:
//   - `.shared` textures do not exist there (Apple: "On non-Apple family GPUs, the shared
//     storage mode isn't available for MTLTexture instances"), so the former pattern
//     "blit the .private preview into a .shared staging texture, then getBytes" has
//     undefined results;
//   - `.managed` textures keep a separate system-memory copy that is refreshed only by an
//     explicit `synchronize(resource:)`; without it getBytes returns the stale copy.
// Either way the caller got zeros: the blink movie export wrote pure black frames (GIF and
// MOV, reported 2026-11 against 6.13.0), and the same pattern sat in the VLM-Check mosaic,
// the AIsaac thumbnail and the PNG saves of the stack / preview / Color Combine windows.
//
// A blit from the texture into a `.storageModeShared` MTLBuffer has neither problem: shared
// BUFFERS exist on every Mac (the decode and compute pipeline already relies on them), the
// blit always reads the GPU's copy, and the bytes are valid on the CPU as soon as the
// command buffer has completed.
//
// Rule: every CPU read-back of a texture goes through `TextureReadback.bytes(of:)`. Do not
// call `getBytes` on a texture the GPU has written, and do not create `.shared` textures.
enum TextureReadback {

    /// One command queue per GPU, created on first use. Read-backs come in bursts (one per
    /// exported frame), so the queue is kept instead of being created for every texture.
    private final class QueueCache: @unchecked Sendable {
        private let lock = NSLock()
        private var queues: [UInt64: MTLCommandQueue] = [:]

        func queue(for device: MTLDevice) -> MTLCommandQueue? {
            lock.lock()
            defer { lock.unlock() }
            if let existing = queues[device.registryID] { return existing }
            guard let created = device.makeCommandQueue() else { return nil }
            queues[device.registryID] = created
            return created
        }
    }

    private static let queueCache = QueueCache()

    /// The formats the app reads back: four 8-bit channels per pixel.
    private static func isFourByteFormat(_ format: MTLPixelFormat) -> Bool {
        switch format {
        case .bgra8Unorm, .bgra8Unorm_srgb, .rgba8Unorm, .rgba8Unorm_srgb: return true
        default: return false
        }
    }

    /// Returns mip level 0 of a 2D BGRA8 / RGBA8 texture as tightly packed bytes
    /// (`width * 4` bytes per row, channel order as stored in the texture), or nil when the
    /// texture has another format or the GPU copy did not complete. Any storage mode
    /// (.private, .managed, .shared) is accepted. Blocks until the copy has finished, so
    /// call it off the main thread for large batches.
    static func bytes(of texture: MTLTexture) -> [UInt8]? {
        // The command buffer is an autoreleased object and keeps the staging buffer alive as
        // long as it lives. An export loop runs hundreds of read-backs inside one task, so
        // each read drains its own pool — otherwise the staging buffers (61 MB for a 50 MP
        // preview) pile up until the whole export has finished.
        autoreleasepool { readBytes(of: texture) }
    }

    private static func readBytes(of texture: MTLTexture) -> [UInt8]? {
        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0,
              texture.textureType == .type2D,
              isFourByteFormat(texture.pixelFormat) else { return nil }

        let bytesPerRow = width * 4
        let length = bytesPerRow * height
        let device = texture.device

        guard let queue = queueCache.queue(for: device),
              let staging = device.makeBuffer(length: length, options: .storageModeShared),
              let commandBuffer = queue.makeCommandBuffer(),
              let blit = commandBuffer.makeBlitCommandEncoder() else { return nil }

        blit.copy(from: texture, sourceSlice: 0, sourceLevel: 0,
                  sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
                  sourceSize: MTLSize(width: width, height: height, depth: 1),
                  to: staging, destinationOffset: 0,
                  destinationBytesPerRow: bytesPerRow,
                  destinationBytesPerImage: length)
        blit.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()

        // A failed copy must surface as "no image", never as a buffer of zeros that the
        // caller would write out as a black frame.
        guard commandBuffer.status == .completed else { return nil }

        let pointer = staging.contents().assumingMemoryBound(to: UInt8.self)
        return Array(UnsafeBufferPointer(start: pointer, count: length))
    }
}
