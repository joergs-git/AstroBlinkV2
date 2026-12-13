// v6.14.0
import XCTest
import AppKit
import Metal
@testable import AstroTriage

/// Two-frame Compare (6.14.0): with exactly two highlighted frames the Compare window shows
/// those two next to each other instead of "selected vs best of the group".
///
/// Pinned here: which selection counts as a pair, which frame goes on which side, how the
/// sides are labelled, that "Compare with Best" still picks its reference as before, and that
/// the real window opens for two real files in both modes.
final class ComparePairTests: XCTestCase {

    // MARK: - Helpers

    private func entry(_ name: String, tier: QualityTier?, z: Double = 0, sessionIndex: Int = 0) -> ImageEntry {
        var entry = ImageEntry(url: URL(fileURLWithPath: "/tmp/\(name).fits"))
        entry.sessionIndex = sessionIndex
        if let tier {
            entry.qualityBreakdown = QualityBreakdown(
                tier: tier, combinedZScore: z, starsZ: nil, fwhmZ: nil, hfrZ: nil, noiseZ: nil,
                trailingZ: nil, psfFluxZ: nil, snrContribution: nil, snrSquared: nil,
                garbageReasons: [], isLockedKeep: false, reasoningText: nil)
        }
        return entry
    }

    // MARK: - Side order

    /// The better tier is the reference and goes left — whether it is the upper or the lower
    /// row of the two.
    func testBetterTierGoesLeftWhateverTheListOrder() {
        let good = entry("good", tier: .good)
        let trash = entry("trash", tier: .trash)

        var order = ImageEntry.comparePairOrder(upper: good, lower: trash)
        XCTAssertEqual(order.left.url, good.url)
        XCTAssertEqual(order.right.url, trash.url)

        order = ImageEntry.comparePairOrder(upper: trash, lower: good)
        XCTAssertEqual(order.left.url, good.url, "the better frame is left even as the lower row")
        XCTAssertEqual(order.right.url, trash.url)
    }

    /// Same tier: the file list decides (upper row left). The z-score must not — it moves a
    /// little between runs, and two frames of one tier would swap sides.
    func testEqualTiersKeepTheListOrderEvenAgainstTheZScore() {
        let upper = entry("upper", tier: .good, z: -0.4)
        let lower = entry("lower", tier: .good, z: 0.9)
        let order = ImageEntry.comparePairOrder(upper: upper, lower: lower)
        XCTAssertEqual(order.left.url, upper.url)
        XCTAssertEqual(order.right.url, lower.url)
    }

    /// Borderline and uncertain are one rank, as in "Compare with Best".
    func testBorderlineAndUncertainCountAsTheSameRank() {
        let upper = entry("upper", tier: .uncertain)
        let lower = entry("lower", tier: .borderline)
        XCTAssertEqual(ImageEntry.comparePairOrder(upper: upper, lower: lower).left.url, upper.url)
    }

    /// A pair needs no rating: two unrated frames keep the list order, a rated frame is the
    /// reference against an unrated one.
    func testUnratedFrames() {
        let a = entry("a", tier: nil)
        let b = entry("b", tier: nil)
        XCTAssertEqual(ImageEntry.comparePairOrder(upper: a, lower: b).left.url, a.url)

        let rated = entry("rated", tier: .trash)
        XCTAssertEqual(ImageEntry.comparePairOrder(upper: a, lower: rated).left.url, rated.url)
    }

    // MARK: - Which selection is a pair

    func testOnlyExactlyTwoDifferentFramesAreAPair() {
        let a = entry("a", tier: .good), b = entry("b", tier: .borderline), c = entry("c", tier: .good)
        XCTAssertNil(TriageViewModel.comparePair(in: []))
        XCTAssertNil(TriageViewModel.comparePair(in: [a]), "one frame → Compare with Best, as before")
        XCTAssertNil(TriageViewModel.comparePair(in: [a, b, c]), "three frames are not a pair")
        XCTAssertNil(TriageViewModel.comparePair(in: [a, a]), "the same frame twice is not a pair")

        let pair = TriageViewModel.comparePair(in: [b, a])
        XCTAssertEqual(pair?.left.url, a.url, "ordered by tier: the good frame is left")
        XCTAssertEqual(pair?.right.url, b.url)
    }

    // MARK: - Labels

    /// The sides carry the running session number of the file list's "#" column.
    func testPairLabelIsTheSessionNumber() {
        XCTAssertEqual(CompareWindowController.pairLabel(for: entry("a", tier: nil, sessionIndex: 166), fallback: "LEFT"), "#0166")
        XCTAssertEqual(CompareWindowController.pairLabel(for: entry("a", tier: nil, sessionIndex: 0), fallback: "LEFT"), "LEFT")
    }

    // MARK: - Compare with Best is unchanged

    /// The reference of "Compare with Best": tier first, the z-score inside a tier (the
    /// ranking moved into `compareTierRank`, the result must be the same).
    func testBestReferenceIsStillTierFirstThenZScore() {
        let excellentLowZ = entry("excellent", tier: .excellent, z: -1.0)
        let goodHighZ = entry("good-high", tier: .good, z: 2.0)
        let goodLowZ = entry("good-low", tier: .good, z: 0.1)
        let unrated = entry("unrated", tier: nil, z: 5.0)

        let best = [goodLowZ, unrated, goodHighZ, excellentLowZ].max(by: ImageEntry.isWorseCompareReference)
        XCTAssertEqual(best?.url, excellentLowZ.url)
        let bestOfGood = [goodLowZ, unrated, goodHighZ].max(by: ImageEntry.isWorseCompareReference)
        XCTAssertEqual(bestOfGood?.url, goodHighZ.url)
    }

    // MARK: - The real window

    /// A decodable FITS: one header block and a 128 × 96 16-bit image with a soft gradient.
    private func writeFITS(to url: URL, offset: Int) throws {
        func card(_ text: String) -> String { text.padding(toLength: 80, withPad: " ", startingAt: 0) }
        func number(_ key: String, _ value: String) -> String {
            card(key.padding(toLength: 8, withPad: " ", startingAt: 0) + "= "
                 + String(repeating: " ", count: max(0, 20 - value.count)) + value)
        }
        let width = 128, height = 96
        var header = [
            number("SIMPLE", "T"), number("BITPIX", "16"), number("NAXIS", "2"),
            number("NAXIS1", "\(width)"), number("NAXIS2", "\(height)"), card("END"),
        ].joined()
        header = header.padding(toLength: 2880, withPad: " ", startingAt: 0)
        var data = Data(header.utf8)
        var pixels = Data(capacity: width * height * 2)
        for y in 0..<height {
            for x in 0..<width {
                let value = UInt16(offset + x * 7 + y * 5)      // big-endian, well below 32768
                pixels.append(UInt8(value >> 8))
                pixels.append(UInt8(value & 0xFF))
            }
        }
        pixels.append(Data(count: (2880 - pixels.count % 2880) % 2880))
        data.append(pixels)
        try data.write(to: url)
    }

    @MainActor
    private func waitForWindow(titled title: String, seconds: TimeInterval = 20) async -> NSWindow? {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline {
            if let window = NSApp.windows.first(where: { $0.title == title }) { return window }
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        return nil
    }

    /// Both modes open the real window from two real files: pair mode names both frames in the
    /// title, "with Best" keeps its title. The "Compare:" prefix is what the key handler and
    /// the loading panel look for.
    @MainActor
    func testCompareWindowOpensForTwoFilesInBothModes() async throws {
        guard let device = MTLCreateSystemDefaultDevice() else { throw XCTSkip("No Metal device") }
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("AstroBlinkCompareTest-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        let urlA = folder.appendingPathComponent("first.fits")
        let urlB = folder.appendingPathComponent("second.fits")
        try writeFITS(to: urlA, offset: 500)
        try writeFITS(to: urlB, offset: 900)
        var first = ImageEntry(url: urlA); first.sessionIndex = 166
        var second = ImageEntry(url: urlB); second.sessionIndex = 167

        // Pair mode: `bestEntry` is the left frame, `selectedEntry` the right one.
        CompareWindowController.open(selectedEntry: second, bestEntry: first, device: device,
                                     nightMode: false, debayerEnabled: false, pair: true)
        let pairWindow = await waitForWindow(titled: "Compare: first.fits vs second.fits")
        XCTAssertNotNil(pairWindow, "the pair window must open and name both frames")
        pairWindow?.close()

        // "With Best" mode is untouched.
        CompareWindowController.open(selectedEntry: second, bestEntry: first, device: device,
                                     nightMode: false, debayerEnabled: false)
        let bestWindow = await waitForWindow(titled: "Compare: second.fits vs Best")
        XCTAssertNotNil(bestWindow, "Compare with Best keeps its window title")
        bestWindow?.close()
    }
}
