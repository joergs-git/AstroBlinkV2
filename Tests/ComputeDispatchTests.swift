// v6.13.3
import XCTest
import Metal
@testable import AstroTriage

/// Thread-group sizing for the compute kernels (`ComputeDispatch`).
///
/// Background: every kernel was dispatched with a literal 32 × 32 thread group. Metal only
/// guarantees `maxTotalThreadsPerThreadgroup`, which is 1024 for every kernel on Apple
/// silicon but can be lower on Intel graphics; a dispatch above the limit is undefined.
///
/// A GPU with a lower limit is not available here, so the tests pin two things instead:
/// the sizing never exceeds a limit and equals the former 32 × 32 where 1024 are allowed,
/// and real kernels produce byte-identical output when they are dispatched the way a GPU
/// with a smaller limit would dispatch them.
final class ComputeDispatchTests: XCTestCase {

    private let generous = MTLSize(width: 1024, height: 1024, depth: 1024)

    // MARK: - Sizing (pure)

    func testFullLimitKeepsTheFormer32x32Group() {
        for total in [1024, 1536, 4096] {
            let group = ComputeDispatch.threadgroup2D(maxTotalThreads: total, deviceLimit: generous)
            XCTAssertEqual(group.width, 32, "limit \(total)")
            XCTAssertEqual(group.height, 32, "limit \(total)")
            XCTAssertEqual(group.depth, 1)
        }
    }

    func testSmallerLimitsShrinkTheGroupInsteadOfExceedingThem() {
        let expected: [(limit: Int, width: Int, height: Int)] = [
            (896, 32, 28), (512, 32, 16), (256, 32, 8), (48, 32, 1), (32, 32, 1), (16, 16, 1), (1, 1, 1), (0, 1, 1)
        ]
        for row in expected {
            let group = ComputeDispatch.threadgroup2D(maxTotalThreads: row.limit, deviceLimit: generous)
            XCTAssertEqual(group.width, row.width, "limit \(row.limit): width")
            XCTAssertEqual(group.height, row.height, "limit \(row.limit): height")
        }
    }

    /// Whatever the pipeline and the device report: the group has at least one thread, at
    /// most the pipeline's total, and respects the per-dimension limits.
    func testGroupNeverExceedsAnyLimit() {
        for total in 1...1100 {
            for edge in [1, 7, 16, 32, 1024] {
                let limit = MTLSize(width: edge, height: edge, depth: 1)
                let group = ComputeDispatch.threadgroup2D(maxTotalThreads: total, deviceLimit: limit)
                XCTAssertGreaterThanOrEqual(group.width, 1)
                XCTAssertGreaterThanOrEqual(group.height, 1)
                XCTAssertLessThanOrEqual(group.width * group.height, total, "total \(total), edge \(edge)")
                XCTAssertLessThanOrEqual(group.width, edge)
                XCTAssertLessThanOrEqual(group.height, edge)
            }
        }
    }

    func testGroupCountCoversTheExtentWithoutASpareGroup() {
        for extent in 1...300 {
            for groupExtent in [1, 7, 16, 28, 32, 64] {
                let count = ComputeDispatch.groupCount(covering: extent, groupExtent: groupExtent)
                XCTAssertGreaterThanOrEqual(count * groupExtent, extent)
                XCTAssertLessThan((count - 1) * groupExtent, extent)
            }
        }
        XCTAssertEqual(ComputeDispatch.groupCount(covering: 0, groupExtent: 32), 0)
    }

    /// The 1D dispatch of the PSF fits: as before (min(64, count)) where the limit allows,
    /// narrower where it does not.
    func testLinearGroup() {
        XCTAssertEqual(ComputeDispatch.threadgroupLinear(count: 50, maxTotalThreads: 1024, deviceLimit: generous).width, 50)
        XCTAssertEqual(ComputeDispatch.threadgroupLinear(count: 64, maxTotalThreads: 1024, deviceLimit: generous).width, 64)
        XCTAssertEqual(ComputeDispatch.threadgroupLinear(count: 200, maxTotalThreads: 1024, deviceLimit: generous).width, 64)
        XCTAssertEqual(ComputeDispatch.threadgroupLinear(count: 200, maxTotalThreads: 16, deviceLimit: generous).width, 16)
        XCTAssertEqual(ComputeDispatch.threadgroupLinear(count: 200, maxTotalThreads: 1024,
                                                         deviceLimit: MTLSize(width: 8, height: 1, depth: 1)).width, 8)
        let single = ComputeDispatch.threadgroupLinear(count: 0, maxTotalThreads: 1024, deviceLimit: generous)
        XCTAssertEqual(single.width, 1, "never a zero-sized group")
        XCTAssertEqual(single.height, 1)
    }

    // MARK: - Real kernels under a smaller limit

    /// Deterministic uint16 noise.
    private func noise(count: Int, seed: UInt32) -> [UInt16] {
        var state = seed
        return (0..<count).map { _ in
            state = state &* 1664525 &+ 1013904223
            return UInt16(truncatingIfNeeded: state >> 12)
        }
    }

    /// Runs one kernel over an odd-sized image with the thread group a GPU with the given
    /// limit would get, and returns what the kernel wrote.
    private func run(kernel name: String, limit: Int, device: MTLDevice, library: MTLLibrary,
                     queue: MTLCommandQueue) throws -> [UInt8] {
        let function = try XCTUnwrap(library.makeFunction(name: name), name)
        let pipeline = try device.makeComputePipelineState(function: function)
        let commandBuffer = try XCTUnwrap(queue.makeCommandBuffer())
        let encoder = try XCTUnwrap(commandBuffer.makeComputeCommandEncoder())
        encoder.setComputePipelineState(pipeline)

        // 203 × 131: no multiple of 32, 28, 16 or 7 — every group shape overshoots the image.
        let width = 203, height = 131
        var w = Int32(width), h = Int32(height)
        let deviceLimit = device.maxThreadsPerThreadgroup
        var result: () -> [UInt8] = { [] }

        switch name {
        case "bin2x":
            // device const uint16* src (0), uint16* dst (1), srcW (2), srcH (3), channelCount (4)
            let channels = 3
            let source = noise(count: width * height * channels, seed: 7)
            let input = try XCTUnwrap(device.makeBuffer(bytes: source, length: source.count * 2,
                                                        options: .storageModeShared))
            let outW = width / 2, outH = height / 2
            let output = try XCTUnwrap(device.makeBuffer(length: outW * outH * channels * 2,
                                                         options: .storageModeShared))
            var cc = Int32(channels)
            encoder.setBuffer(input, offset: 0, index: 0)
            encoder.setBuffer(output, offset: 0, index: 1)
            encoder.setBytes(&w, length: 4, index: 2)
            encoder.setBytes(&h, length: 4, index: 3)
            encoder.setBytes(&cc, length: 4, index: 4)
            encoder.dispatchGrid(width: outW, height: outH, maxTotalThreads: limit, deviceLimit: deviceLimit)
            result = {
                let pointer = output.contents().assumingMemoryBound(to: UInt8.self)
                return Array(UnsafeBufferPointer(start: pointer, count: output.length))
            }

        case "debayer_bilinear":
            // device const uint16* cfa (0), uint16* rgb (1), width (2), height (3), pattern (4)
            let source = noise(count: width * height, seed: 11)
            let input = try XCTUnwrap(device.makeBuffer(bytes: source, length: source.count * 2,
                                                        options: .storageModeShared))
            let output = try XCTUnwrap(device.makeBuffer(length: width * height * 3 * 2,
                                                         options: .storageModeShared))
            var pattern = Int32(0)   // RGGB
            encoder.setBuffer(input, offset: 0, index: 0)
            encoder.setBuffer(output, offset: 0, index: 1)
            encoder.setBytes(&w, length: 4, index: 2)
            encoder.setBytes(&h, length: 4, index: 3)
            encoder.setBytes(&pattern, length: 4, index: 4)
            encoder.dispatchGrid(width: width, height: height, maxTotalThreads: limit, deviceLimit: deviceLimit)
            result = {
                let pointer = output.contents().assumingMemoryBound(to: UInt8.self)
                return Array(UnsafeBufferPointer(start: pointer, count: output.length))
            }

        case "normalize_uint16":
            // uint16* pixels (0), width (1), height (2), channelCount (3), STFParams* (4), texture out (0)
            let source = noise(count: width * height, seed: 13)
            let input = try XCTUnwrap(device.makeBuffer(bytes: source, length: source.count * 2,
                                                        options: .storageModeShared))
            var stf: [Float] = [0.02, 0.25, 0.02, 0.25, 0.02, 0.25]
            let stfBuffer = try XCTUnwrap(device.makeBuffer(bytes: &stf, length: stf.count * 4,
                                                            options: .storageModeShared))
            let desc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: width,
                                                                height: height, mipmapped: false)
            desc.usage = [.shaderRead, .shaderWrite]
            desc.storageMode = .private
            let texture = try XCTUnwrap(device.makeTexture(descriptor: desc))
            var cc = Int32(1)
            encoder.setBuffer(input, offset: 0, index: 0)
            encoder.setBytes(&w, length: 4, index: 1)
            encoder.setBytes(&h, length: 4, index: 2)
            encoder.setBytes(&cc, length: 4, index: 3)
            encoder.setBuffer(stfBuffer, offset: 0, index: 4)
            encoder.setTexture(texture, index: 0)
            encoder.dispatchGrid(width: width, height: height, maxTotalThreads: limit, deviceLimit: deviceLimit)
            result = { TextureReadback.bytes(of: texture) ?? [] }

        default:
            XCTFail("no test wiring for kernel \(name)")
        }

        encoder.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        XCTAssertEqual(commandBuffer.status, .completed, "\(name), limit \(limit)")
        return result()
    }

    /// bin2x, debayer and the STF stretch write exactly the same bytes whether they run in
    /// 32 × 32 groups or in the smaller groups a lower limit forces (down to one thread).
    func testKernelsProduceIdenticalOutputUnderSmallerLimits() throws {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else {
            throw XCTSkip("No Metal device")
        }
        let library = try XCTUnwrap(device.makeDefaultLibrary())

        for kernel in ["bin2x", "debayer_bilinear", "normalize_uint16"] {
            let reference = try run(kernel: kernel, limit: 1024, device: device, library: library, queue: queue)
            XCTAssertFalse(reference.isEmpty, kernel)
            XCTAssertTrue(reference.contains { $0 != 0 }, "\(kernel): the reference must carry data")
            for limit in [896, 512, 100, 17, 1] {
                let output = try run(kernel: kernel, limit: limit, device: device, library: library, queue: queue)
                XCTAssertTrue(output == reference, "\(kernel) differs with a thread limit of \(limit)")
            }
        }
    }
}
