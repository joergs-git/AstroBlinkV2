// v6.13.3
import Metal

// Thread-group sizing for compute kernels that respects the limit of the GPU the app runs on.
//
// Every kernel used to be dispatched with a hard-coded 32 × 32 thread group (1024 threads) —
// the optimum on Apple GPUs, where all 20 kernels of the app allow 1024 (measured on an
// M3 Ultra). Metal only guarantees `pipeline.maxTotalThreadsPerThreadgroup`, and that limit
// belongs to the kernel AND the GPU: Intel graphics report less than 1024 for some kernels.
// A dispatch above the limit is undefined in a release build (the kernel does not run, or
// writes garbage) — the same "works on Apple silicon only" class as the texture read-back
// fixed in 6.13.1, and the binary is universal.
//
// The rule here: prefer the Apple optimum, never exceed what the pipeline and the device
// allow. Where the limit is 1024 or more — every kernel on Apple silicon — the result is
// exactly the former 32 × 32 dispatch, so nothing changes there, including the measured
// star metrics. A smaller thread group only changes how the same pixels are batched: every
// kernel returns early outside its image bounds and none uses thread-group-local state.
//
// Rule: no `dispatchThreadgroups` with literal sizes anywhere else — use `dispatchGrid` /
// `dispatchLinear`.
enum ComputeDispatch {

    /// Preferred edge of a 2D thread group (32 × 32 = 1024 threads, SIMD width 32).
    static let preferredEdge = 32

    /// Preferred width of a 1D thread group (one thread per star in the PSF fits).
    static let preferredLinearWidth = 64

    /// Thread group for a 2D kernel: 32 × 32 where allowed, otherwise the widest group of
    /// at most `maxTotalThreads` threads that fits the device's per-dimension limits
    /// (896 → 32 × 28, 512 → 32 × 16, 16 → 16 × 1).
    static func threadgroup2D(maxTotalThreads: Int, deviceLimit: MTLSize) -> MTLSize {
        let total = max(1, maxTotalThreads)
        let width = max(1, min(preferredEdge, deviceLimit.width, total))
        let height = max(1, min(preferredEdge, deviceLimit.height, total / width))
        return MTLSize(width: width, height: height, depth: 1)
    }

    /// Thread group for a 1D kernel over `count` items: up to 64 wide, never wider than the
    /// item count (as before) or than the pipeline / device allows.
    static func threadgroupLinear(count: Int, maxTotalThreads: Int, deviceLimit: MTLSize) -> MTLSize {
        let width = max(1, min(preferredLinearWidth, count, deviceLimit.width, max(1, maxTotalThreads)))
        return MTLSize(width: width, height: 1, depth: 1)
    }

    /// Number of thread groups needed to cover `extent` items with groups of `groupExtent`.
    static func groupCount(covering extent: Int, groupExtent: Int) -> Int {
        (max(0, extent) + groupExtent - 1) / groupExtent
    }
}

extension MTLComputeCommandEncoder {

    /// Runs the current 2D kernel once per pixel of a `width` × `height` image. `pipeline`
    /// must be the pipeline state set on this encoder — its thread limit sizes the groups.
    func dispatchGrid(width: Int, height: Int, pipeline: MTLComputePipelineState) {
        dispatchGrid(width: width, height: height,
                     maxTotalThreads: pipeline.maxTotalThreadsPerThreadgroup,
                     deviceLimit: pipeline.device.maxThreadsPerThreadgroup)
    }

    /// Same with explicit limits — lets the tests dispatch the way a GPU with a smaller
    /// limit would and compare the output with the 32 × 32 dispatch.
    func dispatchGrid(width: Int, height: Int, maxTotalThreads: Int, deviceLimit: MTLSize) {
        let group = ComputeDispatch.threadgroup2D(maxTotalThreads: maxTotalThreads, deviceLimit: deviceLimit)
        let grid = MTLSize(width: ComputeDispatch.groupCount(covering: width, groupExtent: group.width),
                           height: ComputeDispatch.groupCount(covering: height, groupExtent: group.height),
                           depth: 1)
        dispatchThreadgroups(grid, threadsPerThreadgroup: group)
    }

    /// Runs the current 1D kernel once per item (`count` items, e.g. one PSF fit per star).
    /// `pipeline` must be the pipeline state set on this encoder.
    func dispatchLinear(count: Int, pipeline: MTLComputePipelineState) {
        dispatchLinear(count: count,
                       maxTotalThreads: pipeline.maxTotalThreadsPerThreadgroup,
                       deviceLimit: pipeline.device.maxThreadsPerThreadgroup)
    }

    /// Same with explicit limits (tests).
    func dispatchLinear(count: Int, maxTotalThreads: Int, deviceLimit: MTLSize) {
        let group = ComputeDispatch.threadgroupLinear(count: count, maxTotalThreads: maxTotalThreads,
                                                      deviceLimit: deviceLimit)
        let grid = MTLSize(width: ComputeDispatch.groupCount(covering: count, groupExtent: group.width),
                           height: 1, depth: 1)
        dispatchThreadgroups(grid, threadsPerThreadgroup: group)
    }
}
