// v6.13.2
import XCTest
@testable import AstroTriage

/// AstroBin acquisition CSV (6.13.0): header line, no spaces around commas, numeric filter
/// IDs, one line per night x filter x sub length, light frames only.
/// 6.13.2: built-in default IDs for the classic channels, own entries win, an empty own
/// entry switches a default off.
final class AstroBinCSVTests: XCTestCase {

    private func frame(_ name: String, target: String? = "M 45", date: String, time: String, filter: String?,
                       exposure: Double?, type: String? = "LIGHT", gain: Int? = 100, binning: String? = "1x1",
                       sensorTemp: Double? = -10, ambient: Double? = nil, bortle: Double? = nil,
                       fwhmPx: Double? = nil) -> ImageEntry {
        var e = ImageEntry(url: URL(fileURLWithPath: "/tmp/\(name).fits"))
        e.target = target; e.date = date; e.time = time; e.filter = filter; e.exposure = exposure
        e.frameType = type; e.gain = gain; e.binning = binning; e.sensorTemp = sensorTemp
        e.ambientTemp = ambient; e.bortleClass = bortle; e.computedFWHM = fwhmPx
        return e
    }

    func testOneLinePerNightFilterAndSubLength() {
        let images = [
            frame("a", date: "2026-11-04", time: "22:10:00", filter: "L", exposure: 180),
            frame("b", date: "2026-11-05", time: "01:30:00", filter: "L", exposure: 180),   // after midnight → same night
            frame("c", date: "2026-11-04", time: "23:00:00", filter: "Ha", exposure: 300),
            frame("d", date: "2026-11-05", time: "22:00:00", filter: "L", exposure: 180),   // next night
            frame("f", date: "2026-11-04", time: "20:00:00", filter: "L", exposure: 5, type: "FLAT"),
            frame("g", date: "2026-11-04", time: "20:00:00", filter: "L", exposure: nil),
        ]
        let groups = AstroBinCSV.groups(from: images)
        XCTAssertEqual(groups.map(\.number), [2, 1, 1], "flats and frames without exposure must not count")

        let csv = AstroBinCSV.csv(groups: groups, object: "M 45", filterIDs: ["L": "4321", "HA": " 77 "])
        XCTAssertEqual(csv, """
        date,filter,number,duration,binning,gain,sensorCooling
        2026-11-04,4321,2,180,1,100,-10
        2026-11-04,77,1,300,1,100,-10
        2026-11-05,4321,1,180,1,100,-10
        """)
        XCTAssertFalse(csv.contains(", "), "AstroBin: no spaces around commas")
    }

    func testFilterWithoutIDLeavesTheCellEmptyAndNamesAreNeverWritten() {
        let groups = AstroBinCSV.groups(from: [
            frame("a", date: "2026-11-04", time: "22:10:00", filter: "Lextr", exposure: 60.5,
                  gain: nil, binning: nil, sensorTemp: nil),
        ])
        let csv = AstroBinCSV.csv(groups: groups, object: nil, filterIDs: ["LEXTR": "abc"])
        XCTAssertEqual(csv, "date,filter,number,duration\n2026-11-04,,1,60.5")
        XCTAssertEqual(AstroBinCSV.filterNames(in: groups, object: nil), ["Lextr"])
    }

    func testOptionalColumnsAndObjectSelection() {
        var a = frame("a", date: "2026-11-04", time: "22:10:00", filter: "L", exposure: 180,
                      ambient: 4.456, bortle: 4.4, fwhmPx: 5.0)
        a.focalLength = 1964; a.pixelSizeMicrons = 3.76          // 0.3949 "/px → 1.97"
        let b = frame("b", target: "NGC 6888", date: "2026-11-04", time: "23:10:00", filter: "L", exposure: 180)
        let groups = AstroBinCSV.groups(from: [a, b])

        // "L": "" = the built-in default switched off, so the filter cell stays empty here.
        let m45 = AstroBinCSV.csv(groups: groups, object: "M 45", filterIDs: ["L": ""])
        XCTAssertEqual(m45, """
        date,filter,number,duration,binning,gain,sensorCooling,bortle,meanFwhm,temperature
        2026-11-04,,1,180,1,100,-10,4,1.97,4.46
        """)
        let other = AstroBinCSV.csv(groups: groups, object: "NGC 6888", filterIDs: ["L": ""])
        XCTAssertEqual(other, "date,filter,number,duration,binning,gain,sensorCooling\n2026-11-04,,1,180,1,100,-10")
        XCTAssertEqual(AstroBinCSV.csv(groups: groups, object: "M 1", filterIDs: [:]), "")
    }

    // MARK: - Built-in default filter IDs (6.13.2)

    /// The shipped table, pinned: a changed number attributes another filter to every user's image.
    func testDefaultFilterTable() {
        let ids = AstroBinCSV.defaultFilters.mapValues(\.id)
        XCTAssertEqual(ids, ["L": "2411", "R": "5110", "G": "5006", "B": "4988",
                             "Ha": "5017", "OIII": "5069", "SII": "5118"])
        for (channel, entry) in AstroBinCSV.defaultFilters {
            XCTAssertEqual(AstroBinCSV.validFilterID(entry.id), entry.id, "\(channel): ID must be writable as is")
            XCTAssertFalse(entry.item.isEmpty, "\(channel): the editor names the equipment item")
        }
    }

    func testDefaultsFillTheClassicChannelsUnderEveryCommonSpelling() {
        // The single letters of a NINA / ASIAIR filter wheel, plus spelled-out variants and one dual-band filter.
        let names = ["H", "O", "S", "L", "R", "G", "B", "H-alpha", "Lum", "OIII", "Lextr"]
        let frames = names.enumerated().map { index, name in
            frame("f\(index)", date: "2026-11-04", time: "22:10:00", filter: name, exposure: Double(60 + index),
                  gain: nil, binning: nil, sensorTemp: nil)
        }
        let groups = AstroBinCSV.groups(from: frames)
        let written = Dictionary(uniqueKeysWithValues: groups.map {
            ($0.filter, AstroBinCSV.resolvedFilterID(for: $0.filter, userIDs: [:]))
        })
        let d = AstroBinCSV.defaultFilters
        XCTAssertEqual(written["H"], d["Ha"]?.id)
        XCTAssertEqual(written["H-alpha"], d["Ha"]?.id)
        XCTAssertEqual(written["O"], d["OIII"]?.id)
        XCTAssertEqual(written["OIII"], d["OIII"]?.id)
        XCTAssertEqual(written["S"], d["SII"]?.id)
        XCTAssertEqual(written["L"], d["L"]?.id)
        XCTAssertEqual(written["Lum"], d["L"]?.id)
        XCTAssertEqual(written["R"], d["R"]?.id)
        XCTAssertEqual(written["G"], d["G"]?.id)
        XCTAssertEqual(written["B"], d["B"]?.id)
        XCTAssertEqual(written["Lextr"], .some(nil), "a dual-band filter has no default")

        // A name that says it is another filter gets no preset: an own bandwidth, or a clear slot.
        for name in ["Ha_3nm", "Ha 7nm", "OIII 3nm", "SII_12nm", "Clear", " clear ", "Hbeta", "NII", "L-Pro", ""] {
            XCTAssertNil(AstroBinCSV.resolvedFilterID(for: name, userIDs: [:]), "\"\(name)\" must not get a preset")
        }
        // … but still takes the user's own ID.
        XCTAssertEqual(AstroBinCSV.resolvedFilterID(for: "Ha_3nm", userIDs: ["HA_3NM": "77"]), "77")
        XCTAssertEqual(AstroBinCSV.editedFilterIDs(["HA_3NM": "77"], name: "Ha_3nm", input: ""), [:])

        // End to end: with an empty ID table every classic line carries an ID, the dual-band line none.
        let lines = AstroBinCSV.csv(groups: groups, object: nil, filterIDs: [:]).split(separator: "\n").dropFirst()
        XCTAssertEqual(lines.count, names.count)
        XCTAssertEqual(lines.filter { $0.split(separator: ",", omittingEmptySubsequences: false)[1].isEmpty }.count, 1)
    }

    func testOwnEntryWinsAndAnEmptyEntrySwitchesTheDefaultOff() {
        let groups = AstroBinCSV.groups(from: [
            frame("a", date: "2026-11-04", time: "22:10:00", filter: "H", exposure: 300, gain: nil, binning: nil, sensorTemp: nil),
            frame("b", date: "2026-11-04", time: "22:20:00", filter: "O", exposure: 300, gain: nil, binning: nil, sensorTemp: nil),
            frame("c", date: "2026-11-04", time: "22:30:00", filter: "S", exposure: 300, gain: nil, binning: nil, sensorTemp: nil),
        ])
        let sii = AstroBinCSV.defaultFilters["SII"]!.id
        // H: own ID. O: default switched off. S: untouched → default.
        let csv = AstroBinCSV.csv(groups: groups, object: nil, filterIDs: ["H": "123", "O": ""])
        XCTAssertEqual(csv, "date,filter,number,duration\n2026-11-04,123,1,300\n2026-11-04,,1,300\n2026-11-04,\(sii),1,300")

        XCTAssertFalse(AstroBinCSV.usesDefaultFilterID(for: "H", userIDs: ["H": "123", "O": ""]))
        XCTAssertFalse(AstroBinCSV.usesDefaultFilterID(for: "O", userIDs: ["H": "123", "O": ""]))
        XCTAssertTrue(AstroBinCSV.usesDefaultFilterID(for: "S", userIDs: ["H": "123", "O": ""]))
        XCTAssertFalse(AstroBinCSV.usesDefaultFilterID(for: "Lextr", userIDs: [:]), "no default to use")
        // An own entry belongs to the filter NAME it was entered for, not to the whole channel.
        XCTAssertEqual(AstroBinCSV.resolvedFilterID(for: "Ha", userIDs: ["H": "123"]), AstroBinCSV.defaultFilters["Ha"]!.id)
    }

    /// The ID field shows what the CSV carries; these are the table states its edits produce.
    func testEditingTheIDField() {
        let ha = AstroBinCSV.defaultFilters["Ha"]!.id
        // Typing an own number (non-digits are dropped) stores it under the filter's key.
        XCTAssertEqual(AstroBinCSV.editedFilterIDs([:], name: "H", input: "12a3"), ["H": "123"])
        // Emptying the field of a filter with a default = explicitly no ID …
        XCTAssertEqual(AstroBinCSV.editedFilterIDs(["H": "123"], name: "H", input: ""), ["H": ""])
        XCTAssertNil(AstroBinCSV.resolvedFilterID(for: "H", userIDs: ["H": ""]))
        // … and typing the default's own number goes back to following the default.
        XCTAssertEqual(AstroBinCSV.editedFilterIDs(["H": ""], name: "H", input: ha), [:])
        // A filter without a default: empty or zero is simply no entry, other entries stay.
        XCTAssertEqual(AstroBinCSV.editedFilterIDs(["LEXTR": "9", "H": "123"], name: "Lextr", input: ""), ["H": "123"])
        XCTAssertEqual(AstroBinCSV.editedFilterIDs([:], name: "Lextr", input: "0"), [:])
        XCTAssertEqual(AstroBinCSV.editedFilterIDs([:], name: " lextr ", input: "0042"), ["LEXTR": "42"])
        // Kept across sessions: valid IDs and the empty "switched off" entries, nothing else.
        XCTAssertEqual(AstroBinCSV.storableFilterIDs(["H": "123", "O": "", "S": "abc", "L": "0"]), ["H": "123", "O": ""])
    }

    func testHelpers() {
        XCTAssertEqual(AstroBinCSV.binningFactor("2x2"), 2)
        XCTAssertNil(AstroBinCSV.binningFactor("8x8"))
        XCTAssertEqual(AstroBinCSV.decimal(0.00012, places: 4), "0.0001")
        XCTAssertEqual(AstroBinCSV.decimal(300, places: 4), "300")
        XCTAssertEqual(AstroBinCSV.decimal(-0.001, places: 2), "0", "no negative zero")
        // Sub lengths that print the same are one line.
        let merged = AstroBinCSV.groups(from: [
            frame("a", date: "2026-11-04", time: "22:10:00", filter: "L", exposure: 300),
            frame("b", date: "2026-11-04", time: "22:20:00", filter: "L", exposure: 299.99999),
        ])
        XCTAssertEqual(merged.map(\.number), [2])
        XCTAssertNil(AstroBinCSV.validFilterID("12a"))
        XCTAssertNil(AstroBinCSV.validFilterID("0"))
        XCTAssertEqual(AstroBinCSV.validFilterID(" 0042 "), "42")
    }
}
