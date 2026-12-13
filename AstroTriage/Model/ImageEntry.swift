// v4.0.0
import Foundation

// Per-star quality data for problem visualization and trailing consensus analysis
struct StarDetail: Hashable {
    let x: Float          // Full-res pixel X coordinate
    let y: Float          // Full-res pixel Y coordinate
    let eccentricity: Double  // 0 = round, >0.5 = elongated
    let hfr: Double?      // Half-flux radius (nil if not measured)
    let fwhm: Double?     // Full width at half max (nil if not measured)
    // Trailing-specific metrics (from eigenvalue decomposition of 2D image moments)
    let positionAngle: Double?  // PA of elongation axis in degrees [0..180), nil if not measurable
    let axisRatio: Double?      // Minor/major eigenvalue ratio [0..1], 1 = perfectly round
}

// User feedback on algorithm's quality tier assessment
enum QualityFeedback: Int, Codable, Hashable {
    case none     = 0  // No feedback given
    case agree    = 1  // User agrees with quality tier
    case disagree = 2  // User disagrees with quality tier
    case partly   = 3  // User partially agrees

    /// Next state in the A-key cycling sequence: none→agree→disagree→partly→none
    var next: QualityFeedback {
        switch self {
        case .none:     return .agree
        case .agree:    return .disagree
        case .disagree: return .partly
        case .partly:   return .none
        }
    }
}

// Golden-set curation label — the user's ground-truth verdict on a frame, used to build a
// curated good/bad calibration set for tuning the auto-mark pipeline (see GoldenSetExporter).
// Independent of the algorithm's own tier and of qualityFeedback: this is what the HUMAN says the
// frame is. `.good` frames become the good/ side of a case; each defect value maps to a golden-set
// token (folder name suffix + the token the CLI gate asserts on). Session-transient in v1 — the
// exported folder tree (file copies) is the durable artifact.
enum GoldenLabel: Int, Codable, Hashable {
    case none      = 0   // unlabeled
    case good      = 1   // KEEP — a clean reference frame
    case trailing  = 2   // star trailing / tracking error
    case cloud     = 3   // cloud / low transparency
    case gradient  = 4   // sky gradient / twilight / dawn (bright washed background)
    case defocus   = 5   // out-of-focus / bloated PSF / wind-shake (high FWHM)
    case lowSNR    = 6   // thin cloud / low signal
    case darkFrame = 7   // dark / dome flat / cap-on (no real signal)
    case badStar   = 8   // bad star shape (astigmatism / coma burst)

    /// Golden-set folder/gate token. Good frames have no defect token (they go to good/).
    /// Tokens are chosen to match GoldenMiniSetTests.assertMetricSeparation substrings.
    var token: String {
        switch self {
        case .none, .good: return ""
        case .trailing:    return "trail"
        case .cloud:       return "cloud"
        case .gradient:    return "gradient"
        case .defocus:     return "defocus"
        case .lowSNR:      return "lowsnr"
        case .darkFrame:   return "dark"
        case .badStar:     return "badstar"
        }
    }

    /// True for every value that belongs in the PRE-DELETE (bad) side of a case.
    var isBad: Bool { self != .none && self != .good }

    /// Short human label for menus / badges.
    var displayName: String {
        switch self {
        case .none:      return "Clear"
        case .good:      return "Good"
        case .trailing:  return "Trailing"
        case .cloud:     return "Cloud"
        case .gradient:  return "Gradient / Twilight"
        case .defocus:   return "Defocus / Wind"
        case .lowSNR:    return "Low SNR"
        case .darkFrame: return "Dark / Dome"
        case .badStar:   return "Bad Star Shape"
        }
    }
}

// Core data model representing a single astro image in the session
struct ImageEntry: Identifiable, Hashable {
    let id = UUID()
    // Mutable so a file can be relocated in place after a rename (see `relocated(to:newFilter:)`)
    // without recreating the entry and throwing away its already-measured metrics. The pixels are
    // unchanged by a rename, so the computed star/noise/trailing metrics stay valid.
    var url: URL

    // URL used for decoding: points to local cache for network files, same as url for local
    var decodingURL: URL

    // Session index — unique 1-based running number of the frame in the loaded session, assigned
    // once per load in chronological order (`TriageViewModel.assignSessionIndices`). It never
    // changes while the session stays loaded: sorting, filtering, PRE-DELETE, undo and renames
    // keep it. Shown in the "#" column and used by AIsaac to refer to a frame.
    var sessionIndex: Int = 0

    /// The session number as the user sees it: zero-padded to four digits ("0052"), wider only
    /// when a session holds 10 000 frames or more. nil before a number has been assigned.
    /// The file-hash `shortId` stays the cross-session identity (Frame History DB, exports);
    /// it is no longer what the file list shows (6.11.4).
    var sessionNumberLabel: String? {
        sessionIndex > 0 ? String(format: "%04d", sessionIndex) : nil
    }

    // Parsed metadata (from filename, headers, or CSV)
    var frameNumber: Int?
    var filter: String?
    var time: String?          // "23:54:58"
    var date: String?          // "2026-03-06"
    var exposure: Double?      // seconds
    var hfr: Double?
    var starCount: Int?
    var sensorTemp: Double?
    var fwhm: Double?
    var gain: Int?
    var offset: Int?
    var binning: String?       // "1x1"
    var telescope: String?
    var camera: String?
    var target: String?
    var frameType: String?     // LIGHT, FLAT, DARK, BIAS
    var focuserTemp: Double?
    var ambientTemp: Double?   // Ambient/environment temperature from AMBTEMP header
    var focusPosition: Double? // Focuser position from FOCPOS header (steps, for AF event detection)
    var mount: String?
    var bayerPattern: String?  // CFA pattern from BAYERPAT header (RGGB, GRBG, GBRG, BGGR)
    var pierSide: String?      // Pier side from PIERSIDE header (EAST or WEST)
    var rotatorAngle: Double?  // Camera rotator angle from ROTATOR header (degrees)
    var wcsRotation: Double?   // WCS image rotation from CROTA2 or CD matrix (degrees)
    var objctRA: String?       // Object RA from OBJCTRA header (e.g. "20 14 28")
    var objctDec: String?      // Object Dec from OBJCTDEC header (e.g. "+36 29 24")
    var subfolder: String      // Relative path from session root (empty if root)
    var fileSize: Int64?       // File size in bytes

    // Noise statistics (computed during prefetch from STF subsample — essentially free)
    var noiseMedian: Float?    // Background level [0,1] — median of normalized pixel values
    var noiseMAD: Float?       // Noise estimator [0,1] — 1.4826 * median absolute deviation

    // Computed star metrics (GPU star detection + CPU HFR/FWHM during prefetch)
    // These are always computed for all images to ensure per-group source consistency
    // in quality scoring. Header/filename values take display priority.
    var computedHFR: Double?        // HFR measured from image data (pixels)
    var computedFWHM: Double?       // FWHM measured from image data (pixels)
    var computedStarCount: Int?     // Number of stars measured
    var computedEccentricity: Double?
    // Diagnostics for the moment-vs-fit eccentricity override (StarMetricsCalculator).
    // Populated by the measurement pipeline, never read by scoring — they exist so the
    // override window can be evaluated against real frames via AstroScoreCLI.
    var momentEccentricity: Double?     // median image-moment eccentricity
    var fitEccentricity: Double?        // median elliptical-fit eccentricity
    var momentPreferredFraction: Double? // fraction of fitted stars where the moment won
    var fitAcceptedFraction: Double?     // fraction of stars whose elliptical fit was accepted
    var ellipticalChi2: Double?          // median chi2 of the elliptical PSF fit
    var circularChi2: Double?            // median chi2 of the circular PSF fit
    var relResidualEllip: Double?        // median scale-free residual, elliptical fit
    var relResidualCirc: Double?         // median scale-free residual, circular fit  // Median star eccentricity [0..1] from 2D image moments
    var psfFluxSum: Double?            // Total estimated PSF flux (for PSFSignalWeight)
    var psfMeanFlux: Double?           // Mean PSF flux per star (resolution/seeing proxy)
    var focalLength: Double?           // From FOCALLEN header (mm) — for adaptive trailing thresholds
    var pixelSizeMicrons: Double?      // From XPIXSZ header (microns) — for arcsec/pixel computation
    var siteLatitude: Double?          // From SITELAT header — imaging site latitude
    var siteLongitude: Double?         // From SITELONG header — imaging site longitude
    var solvedRA: Double?              // Plate-solved center RA in degrees from CRVAL1 header
    var solvedDec: Double?             // Plate-solved center Dec in degrees from CRVAL2 header
    // Full WCS plate-solve data for fast frame-to-frame alignment via CD matrix composition.
    // ASIAir (and most plate-solve implementations) write this for every captured frame.
    // With these values available we can compute exact pixel-to-pixel transforms between
    // any two frames without star matching — filter/exposure/night independent.
    var wcsCRPIX1: Double?             // Reference pixel X (from CRPIX1 header)
    var wcsCRPIX2: Double?             // Reference pixel Y (from CRPIX2 header)
    var wcsCD11: Double?               // CD matrix element (1,1) — deg per pixel
    var wcsCD12: Double?               // CD matrix element (1,2) — deg per pixel
    var wcsCD21: Double?               // CD matrix element (2,1) — deg per pixel
    var wcsCD22: Double?               // CD matrix element (2,2) — deg per pixel
    var twilightPhase: TwilightPhase?  // Sun position classification at capture time

    /// Copy the PSF-fit diagnostics of a star measurement — the same eight fields on every
    /// measurement path (prefetch pipeline, priority re-measure, archive scanner, headless rig).
    /// The dark-rule exemption (algo v43) reads `relResidualCirc`; until 6.11.2 only the rig
    /// set these, so the app and the rig disagreed about what a frame "measured".
    mutating func applyPSFDiagnostics(_ m: StarMetrics) {
        momentEccentricity = m.medianMomentEcc
        fitEccentricity = m.medianFitEcc
        momentPreferredFraction = m.momentPreferredFraction
        fitAcceptedFraction = m.fitAcceptedFraction
        ellipticalChi2 = m.medianEllipticalChi2
        circularChi2 = m.medianCircularChi2
        relResidualEllip = m.medianRelResidualEllip
        relResidualCirc = m.medianRelResidualCirc
    }

    // Trailing analysis (computed by TrailingAnalyzer after star metrics)
    var trailingScore: Double?         // 0 = no trailing, 1 = severe trailing (consensus-weighted, FL-adaptive)
    var trailingPA: Double?            // Position angle of trailing direction (degrees, 0-180)
    var trailingAxisRatio: Double?     // Median minor/major axis ratio (1 = round, 0 = line)
    var trailingConsensus: Double?     // Fraction of stars agreeing on PA direction [0..1]

    // Star chain detection (tracking hop pattern)
    var starChainFraction: Double?     // Fraction of stars in parallel close-neighbor chains [0..1]

    // User confidence rating: 0 = unrated, 1-3 = star rating (orthogonal to quality scoring)
    var userConfidence: Int = 0

    // Quality feedback: user agreement with algorithm's quality tier assessment
    var qualityFeedback: QualityFeedback = .none

    // Golden-set curation label: the human's ground-truth verdict (good / defect token) used to
    // build a calibration set via GoldenSetExporter. Session-transient (not persisted in v1).
    var goldenLabel: GoldenLabel = .none

    // Sky-field index from FieldGrouping (1 = the field with the most frames), recomputed after
    // header enrichment and after an in-app plate solve. Nil = no coordinates. Session-transient.
    var fieldIndex: Int?

    // Object the in-app plate solve identified at the frame center (catalog canonical name, e.g.
    // "NGC6888"), set by the interactive solve whether or not it is saved. Names the subfolder
    // when a field is split off the session (6.12.0). Session-transient; the header's OBJECT
    // value is what `target` carries.
    var identifiedObject: String?

    // Star-based visual alignment transform (frame pixels → reference pixels).
    // Computed in the prefetch pipeline against the per-target reference frame.
    // Nil = not yet computed or alignment failed (display falls back to header flip).
    var alignmentTransform: AffineTransform2D?

    // Lightweight 32×32 spatial fingerprint (1024 bytes, transient / session-
    // scoped — not persisted to Frame History DB). Used as the last-resort
    // signal in auto-rotate when headers are silent and star matching fails:
    // a 180° rotation mirrors the fingerprint index order, so comparing SAD
    // direct vs 180°-rotated gives a robust binary "is this frame flipped?"
    // signal that works on RASA setups (no PIERSIDE/rotator) and on rotation-
    // invariant star fields where triangle matching can produce spurious
    // identity matches. See `OrientationFingerprint`.
    var orientationFingerprint: [UInt8]?

    // File identity hash (SHA256 of first 64KB) — for Frame History Database
    var fileHash: String?
    // Human-readable short ID derived from fileHash (e.g. "A3-2917")
    var shortId: String? {
        guard let hash = fileHash else { return nil }
        return Self.computeShortId(from: hash)
    }

    /// Compute human-readable short ID from file hash.
    /// Format: "XX-NNNN" (2 uppercase hex chars + 4-digit number).
    static func computeShortId(from hash: String) -> String {
        let hex = hash.uppercased()
        let prefix = String(hex.prefix(2))
        let start = hex.index(hex.startIndex, offsetBy: min(2, hex.count))
        let end = hex.index(start, offsetBy: min(4, hex.distance(from: start, to: hex.endIndex)))
        let numHex = String(hex[start..<end])
        let num = (UInt64(numHex, radix: 16) ?? 0) % 10000
        return "\(prefix)-\(String(format: "%04d", num))"
    }

    // Moon data (computed from date + site coordinates)
    var moonIllumination: Double?      // 0.0 = new moon, 1.0 = full moon
    var moonDistance: Double?          // Angular distance from target in degrees

    // Light pollution (computed from site coordinates via BortleGrid)
    var bortleClass: Double?            // Bortle 1.0 (pristine) to 9.0 (inner city), fractional

    // Canonical target name (normalized for grouping: "NGC 7000" = "NGC7000", "Orion Nebula" = "M42")
    var canonicalTarget: String?

    // Major (parent) target for sub-target association: "MEL15" → majorTarget "IC1805" (Heart Nebula)
    // nil when canonicalTarget IS the major target (most common case)
    var majorTarget: String?

    // Pixel scale for display (computed from focal length + pixel size)
    var arcsecPerPixel: Double? {
        guard let fl = focalLength, fl > 0, let px = pixelSizeMicrons, px > 0 else { return nil }
        return 206.265 * px / fl
    }

    /// Display-only sky background level as approximate 16-bit ADU (noiseMedian is the
    /// normalized [0,1] background median). A useful cull aid at BOTH ends: abnormally HIGH
    /// = washed-out sky (clouds / moon / light pollution); abnormally LOW = a dark/dead frame
    /// (e.g. a broken capture). Purely informational — NOT fed into quality scoring.
    var skyBackgroundADU: Double? {
        guard let bg = noiseMedian else { return nil }
        return Double(bg) * 65535.0
    }

    // Per-star quality data: positions + eccentricity for problem star visualization
    // Stored during precache when star metrics are computed. Used by Compare window
    // to overlay circles on problematic stars. Coordinates are in full-res pixel space.
    var starDetails: [StarDetail]?

    // Quality breakdown (computed after header enrichment via QualityEstimator)
    // nil = group too small (<10 frames) or metrics unavailable
    // Contains: tier, combined z-score, per-metric z-scores, SNR contribution,
    // cached SNR², garbage reason, and recommendation label.
    var qualityBreakdown: QualityBreakdown?

    // Convenience accessors
    var qualityTier: QualityTier? { qualityBreakdown?.tier }
    var qualityZScore: Double? { qualityBreakdown?.combinedZScore }

    /// Ordering for the "Best" reference of Compare: the TIER decides first, the combined
    /// z-score only inside a tier. The z-score alone is not enough — session sanity and the
    /// Excellent guard change a frame's tier without touching its z-score, so a demoted frame
    /// could still carry the highest z of its group and be offered as "Best".
    /// Returns true when `a` is a WORSE reference than `b` (usable with `max(by:)`).
    static func isWorseCompareReference(_ a: ImageEntry, _ b: ImageEntry) -> Bool {
        let ra = compareTierRank(a.qualityTier), rb = compareTierRank(b.qualityTier)
        if ra != rb { return ra < rb }
        return (a.qualityZScore ?? -100) < (b.qualityZScore ?? -100)
    }

    /// Rank of a quality tier as a Compare reference: higher is better, an unrated frame
    /// ranks below trash. Shared by "Compare with Best" and the two-frame Compare.
    static func compareTierRank(_ tier: QualityTier?) -> Int {
        switch tier {
        case .excellent: return 3
        case .good: return 2
        case .borderline, .uncertain: return 1
        case .trash: return 0
        case nil: return -1
        }
    }

    /// Side order when two frames the user picked are compared with each other (6.14.0).
    /// The Compare window reads "reference on the left, frame in question on the right", so
    /// the frame with the better quality tier goes left. With equal tiers (or two unrated
    /// frames) the order of the file list decides — the upper row is left. The z-score
    /// inside a tier is deliberately NOT used: it moves a little from run to run, and two
    /// frames of the same tier must not swap sides between two looks at them.
    /// - Parameters: `upper` is the frame higher up in the file list, `lower` the other one.
    static func comparePairOrder(upper: ImageEntry, lower: ImageEntry) -> (left: ImageEntry, right: ImageEntry) {
        compareTierRank(lower.qualityTier) > compareTierRank(upper.qualityTier)
            ? (left: lower, right: upper)
            : (left: upper, right: lower)
    }

    // Display helpers: prefer header/filename values, fall back to computed
    var displayHFR: Double? { hfr ?? computedHFR }
    var displayFWHM: Double? { fwhm ?? computedFWHM }
    var displayStarCount: Int? { starCount ?? computedStarCount }
    var hfrIsComputed: Bool { hfr == nil && computedHFR != nil }
    var fwhmIsComputed: Bool { fwhm == nil && computedFWHM != nil }
    var starCountIsComputed: Bool { starCount == nil && computedStarCount != nil }

    var filename: String { url.lastPathComponent }
    var fileExtension: String { url.pathExtension.lowercased() }
    var isXISF: Bool { fileExtension == "xisf" }
    var isFITS: Bool { ["fits", "fit", "fts"].contains(fileExtension) }

    // Triage state
    var isMarkedForDeletion: Bool = false

    // Batch modification indicator — set to true after batch rename/header edit
    var batchModified: Bool = false

    // Decoded image dimensions (populated after first decode)
    var width: Int?
    var height: Int?
    var channelCount: Int?

    // Astronomical "observing night" — the evening date of the session.
    // Images captured after midnight (00:00–11:59) belong to the previous evening's night.
    // This ensures a session from e.g. 22:00 Mar 11 to 04:00 Mar 12 is treated as one night.
    // Returns "YYYY-MM-DD" of the evening, or raw date if time is unavailable.
    var observingNight: String? {
        guard let d = date, d.count >= 10 else { return date }
        guard let t = time, t.count >= 2 else { return d }

        // Parse hour from "HH:MM:SS" or "HH:MM"
        let hourStr = String(t.prefix(2))
        guard let hour = Int(hourStr) else { return d }

        // Before noon → belongs to previous evening
        if hour < 12 {
            // Parse date and subtract one day
            let dateOnly = String(d.prefix(10))
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            if let parsed = formatter.date(from: dateOnly),
               let prevDay = Calendar.current.date(byAdding: .day, value: -1, to: parsed) {
                return formatter.string(from: prevDay)
            }
        }
        return String(d.prefix(10))
    }

    // Sorting: combine date+time into a single comparable value
    var dateTime: String? {
        guard let d = date, let t = time else {
            return date ?? time
        }
        return "\(d) \(t)"
    }

    // Human-readable file size (e.g. "123.4 MB")
    var fileSizeFormatted: String {
        guard let size = fileSize else { return "" }
        let mb = Double(size) / (1024.0 * 1024.0)
        if mb >= 1024 {
            return String(format: "%.1f GB", mb / 1024.0)
        }
        return String(format: "%.1f MB", mb)
    }

    init(url: URL, subfolder: String = "") {
        self.url = url
        self.decodingURL = url
        self.subfolder = subfolder
    }

    // Pin Hashable to the immutable `id` rather than the synthesized all-fields hash. `url` is
    // mutable (see above), so an all-fields hash would change if an entry were relocated while
    // held in a Set/Dictionary — a silent footgun. `id` is a stable UUID, so the hash is stable
    // for the entry's whole lifetime regardless of any field mutation.
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    /// Returns a copy of this entry relocated to a new on-disk URL after a rename or a move.
    /// Neither touches the pixel data, so every measured/computed metric, alignment, fingerprint,
    /// user state and the running session number survive (`var copy = self` copies them all);
    /// only what the operation changed is updated: the URL, the local decode cache pointer (only
    /// if it pointed at the old file) and, when given, the filter (Change Filter), the target
    /// (plate-solve OBJECT write, 6.12.0) and the subfolder (move into a subfolder, 6.12.0).
    /// `markModified` is the "header/name edited in this session" flag; a plain move into a
    /// subfolder leaves the file itself untouched and passes false.
    func relocated(to newURL: URL,
                   newFilter: String? = nil,
                   newTarget: String? = nil,
                   newSubfolder: String? = nil,
                   markModified: Bool = true) -> ImageEntry {
        var copy = self
        // If decodingURL still pointed at the original file (local case) follow it to the new name.
        // For network sessions decodingURL points at a separate local cache of the same pixels —
        // that cache is still valid, so leave it untouched.
        if copy.decodingURL == self.url {
            copy.decodingURL = newURL
        }
        copy.url = newURL
        if let newFilter { copy.filter = newFilter }
        if let newTarget { copy.target = newTarget }
        if let newSubfolder { copy.subfolder = newSubfolder }
        if markModified { copy.batchModified = true }
        return copy
    }
}
