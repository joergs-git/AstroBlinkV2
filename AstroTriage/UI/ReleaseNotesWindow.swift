// Release Notes window — shows what's new in each version.
// Accessible from Help > What's New menu item.

import SwiftUI

class ReleaseNotesWindowController {
    static let shared = ReleaseNotesWindowController()
    private var window: NSWindow?

    func show() {
        if let w = window, w.isVisible {
            w.makeKeyAndOrderFront(nil)
            return
        }

        let savedScale = AppSettings.loadFloat(for: .fontScale).map { CGFloat($0) } ?? 1.0
        let hostingView = NSHostingView(rootView: ReleaseNotesView().environment(\.fontScale, savedScale))
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 560, height: 620),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        win.title = "What's New — AstroBlinkV2"
        win.contentView = hostingView
        win.center()
        win.isReleasedWhenClosed = false
        win.minSize = NSSize(width: 420, height: 400)
        win.makeKeyAndOrderFront(nil)
        self.window = win
    }
}

// MARK: - Release notes data (shared between view and copy)

private let allReleases: [(version: String, date: String, items: [(ReleaseNotesView.ChangeType, String, String)])] = [
    ("6.14.0", "December 13, 2026", [
        (.added, "Compare Two Frames of Your Choice", "Until now Compare always put the displayed frame next to the best frame of its group. Highlight exactly two rows in the file list (Cmd-click or Shift-click) and press C — or right-click one of them and choose \"Compare the 2 Selected Frames\" — and the same window shows those two side by side. Each side is labelled with the frame's number from the \"#\" column, both frames get the star circles and their own recommendation, and zoom, pan, the metric line and all keys work as before. The frame with the better quality rating is on the left; with the same rating the upper row of the list is on the left. No rating is needed, and the two frames may differ in filter, exposure or target. With any other selection C still compares with the best frame of the group."),
    ]),
    ("6.13.3", "December 9, 2026", [
        (.changed, "GPU Work Respects the Limits of Intel Graphics", "Everything AstroBlink computes on the graphics card — stretch, debayer, previews, star detection and the star-shape fits, stacking, denoise, sharpening, gradient removal — was handed to the card in blocks of a fixed size (32 × 32 pixels at a time). Apple silicon allows that size for every one of the app's operations; Intel graphics can allow less for some, and a block above the card's limit is undefined: the operation may not run at all. The block size is now taken from what the card reports and stays 32 × 32 wherever that is allowed. Nothing changes on Apple silicon: on the 104-frame reference set every measured value is identical before and after. A precaution after 6.13.1 — no failure of this kind has been reported, and it could not be tried on an Intel Mac before the release."),
    ]),
    ("6.13.2", "December 9, 2026", [
        (.changed, "AstroBin CSV: Filters Filled In Out of the Box", "The filter column of the AstroBin CSV block stayed empty until you had entered AstroBin's numeric filter ID for every filter name under \"Filter IDs\". L, R, G, B, Ha, OIII and SII are now preset with Baader's 2\" filters (CMOS-optimized R/G/B, UV/IR Cut / Luminance, 6.5 nm H-alpha, O-III and S-II), recognised under the usual spellings (H, Ha, Lum, O, OIII, …). If you use other filters, open Filter IDs once: each field shows the ID the CSV will carry and, below a preset, the filter it stands for. Type your own filter's number over it — the number at the end of the filter's page URL in AstroBin's equipment database, every size has its own — or empty the field to write no filter. Your own entries are remembered and always win; Restore Defaults brings the presets back. Dual-band and other filters have no preset."),
    ]),
    ("6.13.1", "November 30, 2026", [
        (.fixed, "Blink Movie Export Was Black on Intel Macs", "On a Mac with an Intel processor the exported GIF or MOV had the right number of frames, but every frame was black — while the blink on screen looked fine. The export read each frame back from the graphics card in a way that only works on Apple silicon; on Intel and AMD graphics that read returns zeros. It now uses one path that works on both kinds of Mac. The same read is replaced in the VLM-Check mosaic, in the picture of the current frame that AIsaac receives, and in \"Save as PNG\" and \"Freeze\" of the stack, preview and Color Combine windows. A frame that cannot be read is skipped or reported instead of being written as a black image. Nothing changes on Apple silicon."),
    ]),
    ("6.13.0", "November 16, 2026", [
        (.added, "Quick Scan: a Session's Numbers in Seconds", "File → Quick Scan Folder… (⌥⌘O) opens one or several folders and reads only the file headers, straight from where the files are — also on a NAS. Nothing is downloaded, no image is decoded, nothing is rated. The file list shows the metadata and the Session panel shows objects, filters, frame counts, nights and hours. On a NAS that is about 30 ms per file on first access (330 frames in 11 s). The viewer stays empty; \"Load Fully\" opens the same selection the normal way. Commands that need pixels or ratings say so and offer the full load."),
        (.added, "AstroBin CSV Block in the Session Panel", "Below the fact sheet: the loaded light frames as AstroBin acquisition CSV, one line per night × filter × sub length, to paste into AstroBin's \"Import from CSV\". Carries date, number, duration and — when the files have them — binning, gain, sensor temperature, Bortle, measured FWHM in arcseconds and ambient temperature. AstroBin wants the filter as the numeric ID from its equipment database: enter it once per filter under \"Filter IDs\", it is remembered. A session with several objects gets a picker."),
    ]),
    ("6.12.3", "November 14, 2026", [
        (.changed, "Quality Overview: Two Bars, One Colour Language", "The table in the Session panel showed three number columns in scientific notation, three narrow bars and three different colour scales. It now shows one wide bar each for noise and sky background with the value in small digits behind it, and one rule for both: green is good, yellow is medium, red is bad. Every row is compared with the other nights of the same filter, so a red bar means that night was far worse than that filter's best night. The SNR bar is gone — a bright, smooth sky raises a single sub's SNR, so the clouded night showed the best one."),
        (.changed, "A Brighter Sky Alone Is No Longer \"Abnormal Background\" (Algorithm v46)", "On a stable session the rule fired from about 10–20% above the group's background: the first frames of a night on a low object were marked as defects with full star counts, one step away from an Excellent neighbour. A background verdict now also needs the sky to reach twice the group's level or the star count to drop below 80% of the group's — a cloud brightens the sky and takes the stars. On the reporting session 19 of 54 background verdicts are lifted; all real cloud frames stay marked."),
    ]),
    ("6.12.2", "November 14, 2026", [
        (.fixed, "File List Rows Could Show Another Frame After a Re-Sort", "When the list re-sorted itself — after scoring or by a header click — a refresh could get lost: the rows kept the frames they had shown before, while the selection moved with its frame. The highlighted row then carried a different frame's number, time, values and quality icon than the viewer and the Inspector, so an Excellent frame could look \"marked red\". The list now checks the row order it rendered against the order it should show and refreshes whenever they differ."),
        (.changed, "Default Blink Speed 0.05 s", "Playback starts at 0.05 s per frame instead of 0.1 s. The picker still offers 0.05–2 s."),
    ]),
    ("6.12.1", "November 14, 2026", [
        (.fixed, "Compare: Star Circles Sit on the Stars Again", "When Auto Rotate turned a frame by 180° after a meridian flip, the Compare window rotated the image but drew the star circles (C key) unrotated — every circle landed on empty sky at the mirrored position. The circles now turn with the image. Measurement and scoring were never affected."),
        (.changed, "\"Trailing Far Above Session Norm\" Now Means It (Algorithm v45)", "The session check compared a frame's trailing score with the best tenth of the session only. That best tenth is almost always 0.00, so on a 753-frame session two thirds of all frames — the median frame included — carried the flag, and any that was also a little soft was trashed next to a near-identical neighbour. The flag now also has to clear the session's median by a margin. On that session 16 frames come back from trash; no defect verdict changed."),
        (.changed, "A Clearly Softer Frame Is No Longer \"Excellent\"", "A frame whose FWHM is more than one robust sigma worse than its group is capped at Good, whatever star count and noise contribute. It never drops below Good. Compare now picks its \"Best\" by tier first and by score inside the tier."),
    ]),
    ("6.12.0", "November 7, 2026", [
        (.changed, "Plate Solving Now Really Names the Object", "\"Also name the object in OBJECT\" used to fill in OBJECT only when it was empty; a frame that already carried a different name kept it, and the result window said so in one grey line. On a night where the mount had moved on to NGC 6888 while the second camera still wrote M45 into every file, the five mislabelled frames stayed mislabelled after a save that reported success. Since every save begins with a backup copy of each file, a differing OBJECT is now replaced by the identified name. The save bar says beforehand how many frames change and shows the dominant pair (3 frames currently say \"M45\" → NGC6888); the saved state lists every replacement; the backup folder keeps the originals. A header that spells the same object differently (M 45 where the catalogue says M45) is left alone, and \"Save Changed\" counts an OBJECT replacement or a rename as a change. Arrow keys step through the result table."),
        (.added, "Rename Files Along With the Plate Solve", "The save bar gained \"Rename files: replace … with …\", prefilled with the OBJECT pair it found (M45 → NGC6888) and editable, because a filename can be anything. The replacement applies to the frames whose identified object is NOT the one the search text names — the thirty real M45 frames keep their names, the five NGC 6888 frames named M45 are renamed — and it works whether or not OBJECT changes in the same save. An existing target name is never overwritten; any failure restores that frame from its backup and the rest of the batch continues. The file list follows the new names with every metric, score and session number intact."),
        (.added, "Undo a Plate-Solve Save", "The saved state offers \"Undo This Save\": every written or renamed file is restored from the save's backup folder and the session reloads. Refused, with the reason, when another batch edit has happened since — the backup folder stays for a manual restore."),
        (.added, "Full Filename in the Viewer", "Session filenames run past a hundred characters and no column shows them whole. The frame's own black margin now does: bottom-left, small and dim, truncated in the middle when the window is narrow so both the leading object/filter and the trailing frame number survive. Follows the overlay toggle; click-drag zoom still starts anywhere on it."),
        (.added, "Move the Other Sky Fields Into Subfolders", "Select the session (⌘A), right-click → \"Move 5 Frames of Field F2 into Subfolder NGC6888…\". The field with the most selected frames stays where it is; every other field moves into a subfolder next to its files, named after the object plate solving identified for it (else the field's own OBJECT name when it differs, else Field-F2). A confirmation lists each field, count and folder first. A plain move — no backup, no file rewritten — and ⌘Z moves them back. The frames remain in the session with their rows, metrics, scores and numbers; only the Subfolder column changes."),
    ]),
    ("6.11.4", "November 6, 2026", [
        (.changed, "The \"#\" Column Shows a Running Frame Number Again", "Since 5.6.0 the first column showed the hash-based frame ID (#A3-4821) — stable across sessions, but it reads as a random number and cannot be followed down the list. It now shows the running number of the loaded session, four digits (0001, 0002, …), assigned in order of capture time when the session is loaded. The number is fixed until the session is loaded again: sorting, filtering, PRE-DELETE, undo and renames do not change it. It is deliberately not the number from the filename, which restarts per filter and per night. AIsaac refers to frames by the same number (#0052). The hash ID still identifies a file across sessions in the Frame History database and in exports."),
        (.fixed, "Batch Rename Lost the Frame Number", "A renamed frame was rebuilt from its new filename and dropped its session number, so the \"#\" column fell back to the number in the filename. The session number now survives a rename."),
    ]),
    ("6.11.3", "November 6, 2026", [
        (.fixed, "Round Stars Next to Bright Stars Are No Longer \"Star Trailing\" (Algorithm v44)", "On a long focal length in ordinary seeing — 3\" on an RC at 0.4\"/px is 7.6 px — frames of a field with bright stars (the Pleiades) were trashed for \"star trailing/elongation\" although their stars were round, while the frame a minute earlier was fine. The shape measurement tells a star from nebulosity by how concentrated it is, and it tested that inside a fixed 5 px radius: every star broader than 6.6 px failed and was discarded as nebulosity, and the rescue for bloated stars only opens at 8 px. In between, the measurement was refilled with the only things that still passed — noise peaks on the halo flanks and the fine diffraction rays of saturated stars, which measure as strongly elongated. On the reported frame 57 of the 60 measured \"stars\" sat in the halos of five bright stars. The radius now follows the frame's own star size. On the reported two-night session the false trailing flags drop from 36 to 3 of 244 frames and Good + Excellent rise from 135 to 193; on the 971-frame calibration set every defect type is caught exactly as before. Three good-labelled RC frames with genuinely oval stars now cross the absolute trailing limit and one crosses back — the long-focal-length limits themselves are unchanged."),
        (.added, "Scoring Rig: Per-Star Dump", "The headless calibration rig can write one row per measured star (position, eccentricity, direction, axis ratio) — the sample behind eccentricity and the trailing score. Plotting it over the frame is what showed the sample sitting in the halos of the bright stars."),
    ]),
    ("6.11.2", "November 2, 2026", [
        (.fixed, "One Pointing, One Field — the WCS Reference Pixel Is Not the Frame Center (Algorithm v43)", "CRVAL is the sky position of the reference pixel CRPIX, and ASIAIR places that pixel anywhere in the frame: on one 85 mm session the image centers of 391 frames agreed to 0.04° while their CRVALs scattered 1.4°. Everything that read CRVAL as \"where the frame points\" went wrong at once — the Field column split one pointing into F1/F2 frame by frame, 88 frames were trashed as \"target shifted off sensor\", Auto Rotate blinked them with up to 3.4° of spurious rotation and 103 px of offset (the meridian convergence between two reference pixels, not the camera), and every re-solve \"disagreed\" with the header. The Field column, the decentered-target rule, Auto Rotate and the re-solve comparison now project the image center through each solution's own tangent plane. The decentered rule now asks whether the group's center still lies on the frame's sensor, per axis — a 40% offset is the same image. NINA and ASTAP solutions are unaffected; the 464-frame calibration set does not move by a single frame."),
        (.fixed, "H-alpha OSC Frames Are No Longer \"Noise Peaks, Not Real Stars (Dome/Cap)\" (Algorithm v43)", "60 s H-alpha through an OSC at gain 100 on an f/5.5 refractor puts the sky a few ADU above the offset, so its background scatter is identical to a dome-closed dark's — and the dark rule trashed 337 of 392 frames of one session and 85 of 115 of another, each with 1600–4600 measured stars and the nebula plainly visible. A flat background now counts as a dark only without a stellar population: at least 20 PSF-shaped stars per megapixel with a Gaussian-fit residual below 0.17 mark a faint sky; real darks measure 2–4 warm-pixel clusters per megapixel at residual 0.23–0.28. All 62 calibration darks stay caught, false alarms drop 21 → 19; 8 bad frames that had been caught only by this wrong reason are now reported honestly as missed."),
        (.fixed, "Scoring Rig Measured OSC Frames on the Raw Bayer Mosaic", "The headless calibration rig neither debayered nor read focal length, pixel size or CRVAL, so its numbers for ASIAIR OSC cases differed from the app's: 3–7× fewer stars, \"no signal\" on frames with 3400 stars, no decentered rule. Fixed, and the calibration reference numbers are re-based in the algorithm changelog."),
    ]),
    ("6.11.1", "November 1, 2026", [
        (.changed, "Dual-Band Filters Score as Narrowband (Algorithm v42)", "An L-eXtreme, L-eNhance, L-Ultimate, Duo or Quad frame is a nebula frame with Ha + OIII stars, yet the filter-aware trailing penalty treated it as an unknown filter and penalised mild trailing more than twice as hard as on an Ha frame of the same night. One shared filter table now serves scoring, the session overview, the Frame History charts and Color Combine, so a filter cannot be one thing in a chart and another in the score. On the 464-frame calibration set nothing is lost: false alarms unchanged, the L-eXtreme case catches one more bad frame and flags six others more decisively."),
        (.fixed, "Scoring Rig Classified H, O and S as Unknown Filters", "The headless calibration rig stubbed the filter alias table as the identity, so its narrowband cases were scored with the stricter unknown-filter multiplier while the app used the narrowband one. The rig now uses the same table as the app."),
    ]),
    ("6.11.0", "November 1, 2026", [
        (.added, "Plate-Solve on Load (Orientation Only)", "Window → Plate-Solve on Load makes AstroBlink solve every frame with ASTAP right after a session loads — in memory only, nothing is written to your files — and use the fresh solutions for Auto Rotate and the Field column. A header WCS is only as fresh as the capture software's last solve: ASIAIR copies it into every following frame, so right after a meridian flip the header can still describe the orientation from before the flip, and the star-pattern fallback is blind to a symmetric field. Two low-priority background processes, about 0.3 s per frame, cached per file so a re-opened session is oriented instantly. Off by default; needs ASTAP and its star database. Saving solutions into the files still goes through Plate Solve Frames…."),
        (.fixed, "Filter Totals Counted L-eXtreme as Luminance", "The session overview grouped Extr, Lextr, L-eNhance and L-Pro under \"L\", so 460 dual-band frames hid behind 40 true L frames and the Frame History L trend lines were pulled down to narrowband levels. Dual- and multi-band filters are now their own classes (Lextr, Lenh, Lult, Duo, Quad) with their own colors, sorted after the pure narrowband filters."),
    ]),
    ("6.10.0", "October 26, 2026", [
        (.added, "Field Column: Which Sky Field a Frame Points At", "Frames are grouped by their plate-solved center (CRVAL, or the OBJCTRA/OBJCTDEC header) into sky fields: F1 is the field with the most frames, F2… the others, each in its own color. The tolerance follows your optics — frames belong to one field while their centers are within 60% of the larger field edge, the overlap LightspeedStacker needs to align them. The column stays blank while the whole session is one field. Right-click a frame → Select All N Frames of Field F2 highlights that field, ready to stack. Night mode keeps the number and drops the color."),
        (.changed, "LightspeedStacker's Same-Target Check Is Field-of-View Aware and Overridable", "It refused selections whose frames were more than a fixed 1° from the first selected frame — a third of an 85 mm / APS-C field, yet more than the whole field of an RC12 — and blamed \"mixed targets\" when the object names differed although the distance was the problem. It now uses the same optics-based tolerance as the Field column, measures from each field's center, copes with a field straddling 0h RA, and the dialog lists the fields with frame counts, names, centers and separation, the field of view and the tolerance. Stack Anyway aligns whatever overlaps the largest field and skips the rest, so a mixed selection can lose frames but never corrupt the stack."),
        (.fixed, "Plate Solving Wrote WCS Keywords as Quoted Strings", "An in-app solve left CRVAL1 = '22.7545063223' (CRPIX, CD and CROTA2 alike) in the FITS header. AstroBlink reads that fine, but the FITS standard requires numeric cards, and PixInsight, Siril, ASTAP or NINA may ignore a quoted number and treat the frame as unsolved. WCS keywords, SSWEIGHT and PSFSWGHT are now numeric cards. Files solved with 6.9.x keep the quoted values until re-solved: Window → Plate Solve Frames… with All rewrites them, with a backup folder as always."),
        (.fixed, "zstd-Compressed XISF Files Open", "XISF 1.0 Revision 1 (September 2026) made zstd and zstd+sh standard codecs — what PixInsight 1.9.5 writes — and AstroBlink's reader had zstd compiled out, so such a file failed with \"Unknown compression codec\" before its header could be read. zstd 1.5.7 is now built into the decoder on macOS, in the Quick Look extensions and on iOS. An empty vector or matrix property no longer makes a file unreadable either."),
        (.fixed, "Quick Look Thumbnails Crashed on a Fully Saturated Frame", "A frame whose median sits at full scale drove the auto-stretch shadows point to exactly 1.0; the thumbnail extension divided by zero and trapped while converting NaN to a byte, and Finder showed a generic icon. The stretch parameters now stay inside their valid range and non-finite values never reach the conversion."),
    ]),
    ("6.9.2", "October 22, 2026", [
        (.fixed, "A Failed PRE-DELETE No Longer Clears the List", "Moving marked frames to PRE-DELETE (also Move to Folder and Quarantine) removed every marked frame from the file list after the move, whether or not the file had actually moved. When the session folder had lost its write access — a NAS, or a session opened from several folders — every move failed, the list emptied as if the delete had worked, and the only trace was a \"(N failed)\" in the status bar. Now only frames that physically moved leave the list, the ones that failed stay in it still marked, and a dialog names the reason. PRE-DELETE also checks that the session folder is writable before moving anything and asks for access again if it is not."),
        (.added, "Pre-Delete Button, Menu Item and Context Menu", "Moving marked frames to PRE-DELETE was keyboard-only (⌘⌫). It is now also a Pre-Delete toolbar button next to Undo (dimmed while nothing is marked), an Edit → Move Marked to PRE-DELETE… menu item, and a file-list context-menu entry that says how many frames are marked."),
        (.fixed, "Frame History Records PRE-DELETE Moves", "The deleted flag was computed from the list after the moved frames had already been removed from it, so it was always empty. Moved frames are now flagged as deleted, and ⌘Z clears the flag again."),
    ]),
    ("6.9.1", "September 15, 2026", [
        (.fixed, "Plate-Solve Result Shows Skipped Frames", "Running plate solving over a session where most frames already carry a solve, and choosing \"Only Unsolved\", reported something like \"Solved 6 of 6 frames (100%)\" with no mention of the several hundred frames skipped because they were already solved. The result read as if the session had shrunk. The skipped count now appears in the summary line, as a chip in the result window, and in the clipboard export."),
    ]),
    ("6.9.0", "September 15, 2026", [
        (.added, "Plate Solving With ASTAP", "AstroBlink can now plate-solve a session's frames — Window → Plate Solve Frames… (Cmd+Shift+P), or right-click a selection in the file list. About 0.3 seconds per frame, because AstroBlink hands ASTAP the field size it already knows from your focal length and pixel size. Frames that already have a solve can be re-solved as a check: the new solution is compared against the stored one and any that disagree are flagged, which is how a stale or misidentified solve becomes visible. The result table names the object each frame points at, shows the solved coordinates, and warns when FOCALLEN disagrees with the measured scale — a forgotten reducer shows up immediately. Clicking a row shows that frame. Nothing is written until you decide after the run whether to save all, only the changed frames, or none; saving always creates a backup first and never overwrites an OBJECT name you already have. Requires ASTAP and a star database to be installed — both free, and licensing prevents shipping them inside AstroBlink. Works with both FITS and XISF."),
        (.fixed, "Backup Folders Were Loaded Back Into The Session", "Any folder AstroBlink creates before modifying your files — the new _platesolve_backup_, and since 6.5.0 also _batch_backup_ and _filter_backup_ — was scanned like a normal subfolder the next time you opened that session. Every modified frame then appeared twice: once current, once as it was before the change. The session doubled, the extra copies were scored alongside the real ones, and because they still carried their old headers they looked like frames that permanently disagreed with themselves. Backup folders are now skipped. It is worth looking through your session folders for old _batch_backup_ and _filter_backup_ directories."),
        (.added, "Progress And Cancel While Plate Solving", "A long run used to show nothing but a line in the status bar. A panel now shows how many frames are done, which frame is being worked on right now — so a stall is visible as a stuck name rather than a stuck bar — and a Cancel button that really stops the run. Frames already in flight finish, nothing further starts, and the result says plainly that the run was cancelled."),
        (.added, "Announcements Can Be A Popup With A Video", "Until now every in-app announcement rendered as the slim banner at the top of the window. A message can now be shown as a proper popup instead, and can carry a short YouTube or Vimeo clip — useful for showing a new feature rather than describing it. An \"Open in browser\" button below the player takes the video full size in your normal browser, where it also outlives the popup. Videos load from the privacy-preserving YouTube domain, nothing the player stores survives closing the popup, and a link clicked inside the player opens your normal browser rather than navigating inside AstroBlink."),
        (.changed, "Announcements Arrive The Same Day", "Messages were only re-fetched every 24 hours, so a new announcement could take a full day to reach you. AstroBlink now checks once at every launch and keeps the 24-hour interval only for the periodic check while the app stays open."),
    ]),
    ("6.8.1", "September 10, 2026", [
        (.fixed, "AIsaac Can Now Explain A Frame's Tier", "\"Ask AIsaac about this frame\" asked AIsaac to explain the z-scores, but it only ever received the combined z-score and had to guess which metric drove the tier. It now gets the same breakdown the Header Inspector shows — per-metric z-scores for stars, FWHM, HFR, noise, trailing and PSF flux — plus the trailing direction consensus and star-chain fraction that every elongation rule keys on, the calibration-lock and low-confidence flags, the session-sanity and historical-baseline reasons, and the recommendation label."),
        (.fixed, "AIsaac's Algorithm Knowledge Updated To v41", "Its built-in description of the scoring rules was three months old: dark frames keyed on 10000 hot-pixel \"stars\", the absolute trailing ceiling still gated on the group, tracking hops on a 25% chain fraction, and the pre-6.7.2 auto-mark levels. Rewritten to the current algorithm — hot-pixel gate, flat-pedestal dark rule, elongation as an absolute defect, direction-based hop detection, plausibility corridor, background floor, frame-of-reference auto-mark — with a version history back to v29 so it can also explain older Frame History records. The same update reaches 6.7.0-6.8.0 installs via remote knowledge."),
        (.fixed, "AIsaac Header List No Longer Cut Alphabetically", "AIsaac received the first 40 header keys in alphabetical order, so on NINA and ASIAIR files OBJECT, PIXSIZE, RA/DEC, ROTATOR, SITELAT/SITELONG, TELESCOP and XBINNING were regularly missing. Headers are now ordered by relevance — target, filter, optics, sensor, pointing, site, environment first — and the cap is 60."),
    ]),
    ("6.8.0", "September 9, 2026", [
        (.fixed, "Hot Pixels No Longer Counted As Stars (Algorithm v41)", "Requested from live testing on an ASI6200: hot-pixel frames reported 10000-25000 \"stars\" where the same frames carry about 2500 real ones, and that one flaw was the root of three problems fixed separately in 6.7.2 and 6.7.3. Neither star detector required a detection to have any spatial extent — a hot pixel is trivially a local maximum and maximally sharp. Every candidate is now checked on the original, unbinned pixels: light from a star spreads in two dimensions, so the pixel above or below the peak AND the pixel left or right of it must each carry a real share of its brightness. Single hot pixels, and the adjacent pairs and short chains this sensor produces, extend along one axis only and are rejected. On the 464-frame calibration set: frames reporting over 10000 stars 30 → 0, frames whose star shapes could not be measured 70 → 3, bad frames caught 147 → 158, good frames wrongly flagged unchanged at 4."),
        (.fixed, "Dome-Closed Frames Scored Good Once The Phantoms Were Gone", "The dark-frame rules keyed on a star count of 10000 or more — and on the RASA those counts had been hot pixels. A frame whose background carries no spatial structure at all (a flat pedestal, the physical signature calibrated in 6.7.1) is now a dark frame on its own, no star count required. All 62 dome-closed frames of the affected night are caught again."),
        (.fixed, "Hazy Frames: Caught By Measurement Instead Of By Accident", "18 hazy OIII frames of one night had been flagged \"no signal detected\" only because the shape measurement failed on them. They now measure 40-370 real stars against 800-3300 on the same night and are flagged \"zero/near-zero stars\". On an unculled second night the fix surfaces six frames whose stars are all trailed diagonally in one direction — crop mosaics confirm the defect. One-shot-colour cameras: detection runs on the debayered green channel, where a hot pixel becomes a small cross; the new check catches about half of those, a complete fix needs a test on the raw colour data."),
    ]),
    ("6.7.3", "September 7, 2026", [
        (.fixed, "Frames With Near-Linear Stars Still Passing (Algorithm v40)", "A follow-up to the fix below. Rescuing just enough star shapes to compute an average was not enough to analyse their DIRECTION — the trailing analysis needs a real sample before it reports anything — so a frame whose stars measured as almost straight lines (eccentricity 0.98) still reported no trailing at all and passed every check, including Aggressive. Seven frames of one reported night sat in that gap. The rescue now collects a sample large enough for the analysis that consumes it."),
        (.fixed, "Egg-Shaped Stars Not Detected On Frames With Sensor Artefacts (Algorithm v39)", "Shape measurement uses the brightest detections in a frame, and on a sensor with hot pixels those are the hot pixels — single bright dots that get discarded as artefacts, leaving too few real stars to measure. Eccentricity then came out as \"not measured\", and every elongation check silently had nothing to look at, so a clearly trailed frame appeared flawless. On the reported session 12 of 21 OIII frames had no shape measurement at all; once real stars are reached they measure eccentricity 0.86-0.90. A rescue pass now looks further down the list, but only for frames where the normal measurement failed — frames that already worked keep exactly the same result."),
        (.fixed, "Good Frames At Long Focal Length Flagged As Tracking Hops (Algorithm v39)", "With shapes finally being measured, frames whose stars are elongated by ordinary optics and seeing were reported as mount errors. What distinguishes a real tracking hop is that every star moves in the SAME direction; optical elongation points every which way. That direction agreement is now required, which separates the two cleanly — confirmed hops sit at consensus 0.50 and above, the affected good frames at 0.22-0.49."),
        (.fixed, "Frames With No Stars At All Were Scored As Good", "Reported from live testing: frames containing nothing — not one star — were rated \"Good\" and survived even the Aggressive level. A star count only counts as measured when the shape measurement actually succeeded; the raw detector output on an empty frame is hot-pixel noise. Four places in the app assigned that raw count unconditionally, so an empty frame carried a plausible star count, and the \"no signal detected\" check has an exception for frames that clearly do have signal — which the fabricated count satisfied. The headless path used for calibration always did this correctly, which is why the calibration set never showed the problem while the app did. All five places now agree."),
    ]),
    ("6.7.2", "September 7, 2026", [
        (.fixed, "Elongated Frames Not Detected When A Whole Night Was Affected (Algorithm v38)", "Star elongation could only be flagged if a frame was trailed more than its own group — so a mount problem lasting a whole night went undetected, because the night's own median was trailed and nothing stood out. One reported frame was clearly trailed (direction consensus 0.91, eccentricity 0.72) yet measured BELOW its neighbours and was passed over. The absolute rule now judges the frame itself: strong elongation with a consistent direction is mount motion, regardless of what the rest of the night looks like. Optical aberration still passes, because it produces random star angles rather than one shared direction — which is what protects fast optics. On the reported session this detects 17 additional Ha and 22 additional SII frames."),
        (.fixed, "Narrowband Frames With Thousands Of Stars Flagged As Having None (Algorithm v38)", "The star-count floor compares a frame against the best frames of its group, and frames carrying hot-pixel sensor artefacts — which report 10-20k \"stars\" — pushed that bar above genuine frames. A reported frame with 2257 real stars was called \"zero/near-zero stars\". On narrowband the target is nebulosity and stars are incidental; the neighbouring rule already accounted for that, this one did not. Now consistent."),
        (.fixed, "Conservative Auto-Mark Only Removes Real Defects", "Reported from a live 833-frame session: Conservative was marking frames with no defect at all — in one case 11 of 19 frames of a night, 9 of them scoring ABOVE their own group average, purely because a different night that happened to be loaded had better seeing. The three levels used to differ only in how far down the quality list they reached, so \"this frame has no stars\" and \"this frame is not among the session's best\" were indistinguishable. They now differ by what each level may compare against: Conservative takes only frames with an actual defect (no stars, trailing, tracking hops, clouds, gradient, low SNR — judged absolutely or against the frames you loaded), Balanced adds the weakest frames of what you loaded, and Aggressive additionally judges against your earlier nights. On the curated calibration set the selection is unchanged; on the reported session it releases 20 of 76 Ha and 14 of 82 SII frames."),
        (.fixed, "Good Frames Flagged As Abnormal Background On Stable Nights (Algorithm v37)", "The background check measures how far a frame deviates from its group. When a night is so stable that most frames report an identical background level, that comparison had nothing left to divide by, and a difference of 3 ADU out of 65535 registered as a large anomaly. The comparison now has a lower bound that scales with the group's own sky brightness, so it follows filter and exposure instead of being a fixed number. Genuine outliers are unaffected: a frame at 9x the background of its own night is still caught."),
    ]),
    ("6.7.1", "September 6, 2026", [
        (.fixed, "Good Narrowband Frames Wrongly Marked As Dome-Closed (Algorithm v36)", "Reported from a live 833-frame session: on RC12 narrowband data, 92 of 244 perfectly good SII frames were flagged \"noise peaks, not real stars (dome/cap)\" — including frames with visible star trailing, which obviously are not dome-closed. The dark-frame detector judges whether a frame's background carries any structure, and the limit it used was a fixed number calibrated on three telescopes. Narrowband at long focal length produces a much smoother background, so the whole distribution sits lower and that fixed number landed in the middle of the normal range instead of below it. It now sits between real dark frames and the quietest genuine frame measured on any setup. No other frame type is affected: on the 464-frame calibration set every result is identical to 6.7.0, all dark frames are still caught, and the one genuine dark frame in the reported session is still detected."),
    ]),
    ("6.7.0", "September 5, 2026", [
        (.fixed, "Dome-Closed and Cloud Frames No Longer Scored Good (Algorithm v33)", "An entire night of dome-closed frames could be rated good: 56 of 62 carried no garbage reason at all. Three separate causes, all the same mistake — a check that trusted something other than the frame's own pixels. (1) The \"has signal\" guard used SNR, which is background level divided by background scatter, and is therefore HIGHEST on a flat frame with no sky at all — dark frames measured 113 against 20 for good frames, so the dark detector never fired. (2) A failed star fit returns a width of exactly 0, which was treated as a real measurement, letting featureless frames slip past every star-based rule at once. (3) Garbage detection read the FWHM that the capture software writes into the filename; a dome-closed frame still carries a plausible-looking value. Measured on a curated 464-frame calibration set across three telescopes, dark-frame catch went from 36% to 100% and cloud from 36% to 90%."),
        (.fixed, "Good Frames Wrongly Flagged As Severely Defocused (Algorithm v34)", "In a group containing many unusable frames, ALL the good frames could be marked \"severe defocus\" — the more garbage a group contained, the more certainly its good frames were flagged. Failed star measurements report a width of 0, and those zeros were counted when computing the group's typical star size, dragging it down until every intact frame looked twice as wide as normal. In one real case, 18 cloud frames pulled the group median from 3.7 down to 1.4 and all 11 good frames were flagged. Failed measurements are now simply absent instead of counted as zero. False alarms in the Conservative auto-mark mode dropped from 32 to 4 out of 206 good frames."),
        (.added, "Physical Plausibility Limits For Star Measurements (Algorithm v35)", "A star cannot be sharper than the atmosphere and your sampling allow. The app now derives that limit for your specific setup from focal length and pixel size — no lookup table, so it scales smoothly from a small smart telescope to a long-focal-length SCT — and discards measurements below it as failures rather than treating them as exceptionally sharp stars. Both limits are configurable rather than hard-coded. Calibrated so that no good frame across three very different telescopes was affected."),
        (.changed, "More Accurate Quality Comparisons Between Frames", "The headless scoring tool used for calibration was measuring with a different image-analysis chain than the app itself, which meant tuning was done against numbers the app never produced. Both now run the identical pipeline."),
    ]),
    ("6.6.0", "July 29, 2026", [
        (.fixed, "Fewer Good Frames Wrongly Flagged (Algorithm v32)", "Clean, good frames in a small per-night group were being demoted to the blue \"uncertain\" tier purely because the group contained few frames — the two-pass night grouping can split one filter's frames across nights, and a small night group tripped the uncertain rule even for frames squarely in the good z-band. Measured on a curated multi-scope calibration set, this cut the good-frame false-alarm rate on clean nights from ~20% to ~5% (on one clean RC12 group, 6 wrongly-flagged → 0). Uncertainty is now about low quality confidence, not small sample size: it applies only to genuinely borderline frames, never to good ones. Bad-frame catch rate is unchanged."),
        (.added, "Golden-Set Curation Tool", "Build a good/bad quality calibration set from inside the app instead of sorting folders by hand. Right-click frames → Golden Set ▸ to tag them Good or a defect (Trailing / Cloud / Gradient / Defocus / Low SNR / Dark-Dome / Bad Star); an optional GS column shows the labels. Then Export Golden Set… (Advanced menu) copies the labeled frames — grouped by scoring group, good frames shared across the group — into a clean <case>/good + <case>/PRE-DELETE folder tree with a metrics manifest. Originals are only ever copied, never moved or deleted. Golden Set Coverage… shows how much material you have per group."),
    ]),
    ("5.28.0", "April 22, 2026", [
        (.fixed, "Rotator-Fallback Removed From Auto-Rotate", "The rotator-fallback branch in WCS alignment used to build a display transform from rotator_frame − rotator_ref for frames without plate-solve data — about 80% of non-WCS frames. Cross-session rotator deltas turned out to be unreliable (7–13 distinct rotator positions per target across sessions from manual recalibrations / home-resets), and this transform silently overrode every other signal. Non-WCS frames now fall cleanly through to PIERSIDE / fingerprint logic."),
        (.added, "32×32 Pixel Fingerprint For Orientation Matching", "New OrientationFingerprint: a 32-cell spatial signature computed from the raw pixel buffer during decode (<1ms per frame). Compares bright-spot positions in the frame against the reference in both direct and 180°-rotated orientation. Immune to filter/gain/exposure changes and to rotation-invariant star field failure modes in triangle matching. Used as the last-resort flip detector when headers are silent, and as an independent veto against bad WCS plate-solve transforms."),
        (.added, "Unified Reference Frame Between Header and WCS Paths", "applyWCSAlignment now overwrites targetOrientationRefs with the frame it picked as WCS reference (smart median CRVAL). Previously the header path and the WCS path used different reference frames of the same target, causing WCS-aligned frames and PIERSIDE-flipped frames to render in different orientations — visible as a 180° offset between the two groups while blinking."),
        (.added, "Plate-Solve Sanity Checks", "Two new sanity nets: (1) within-night + same-rotator frames can't have ≥45° WCS rotation — reject as bad plate solve; (2) if alignment transform rotation ≥45° but pixel fingerprint says the real relationship is a 180° mirror, the transform is wrong by ~90° and we force a clean 180° flip. Catches both rotator-encoder false-positive plate solves and cross-session WCS errors."),
        (.changed, "Per-Setup Orientation Grouping", "Each physical rig (telescope + focal length + camera) now gets its own orientation group, so within one setup everything is internally consistent. Cross-setup comparison of the same sky target will render each setup in its own orientation — a limitation we hit when there's no plate-solve data on one side. Within a single capture setup (the most common case) everything is aligned."),
    ]),
    ("5.27.0", "April 22, 2026", [
        (.fixed, "Auto-Rotate Misfire on Rotation-Invariant Fields", "When frame headers clearly indicated a meridian flip (PIERSIDE differed from the per-target reference, or ROTATOR / WCS rotation ≥ 90°), but the star-matching aligner landed on a spurious near-identity match — which happens on rotation-invariant fields like galaxies and uniform star backgrounds because triangle ratios are rotation invariant — the transform overrode the header decision and the frame rendered un-flipped. Fix: the transform's rotation is now cross-checked against the header signals; if they disagree, we discard the transform and do a clean 180° flip based on the headers. Concrete case: NINA sessions with RC12 + ASI6200MM + Pegasus rotator where PIERSIDE East / West frames rendered inconsistently while blinking."),
        (.added, "Centroid-Mirror Flip Detection", "Auto-rotate gains a 4th fallback signal for meridian flips on frames where PIERSIDE, ROTATOR and WCS are all silent or missing and star matching fails. A 180° rotation maps the reference's star centroid to the mirrored position; when the frame's centroid lands significantly closer to that mirror than to the original (and the reference is clearly off-center, so symmetric star fields don't trigger), a flip is declared. Uses the same star list already computed during prefetch — no new compute cost."),
    ]),
    ("5.26.3", "April 22, 2026", [
        (.fixed, "Overlay Mini-Map Pink Box", "The floating overlay's mini-map thumbnail rendered as a flat pink/magenta rectangle on both OSC and monochrome frames instead of a downsampled preview. The readback path no longer routes through CoreImage — it renders the source texture directly through the same Metal quad pipeline the main viewer uses, then blits into a shared linear MTLBuffer and builds the CGImage with the alpha channel explicitly skipped. Thumbnail colors now match what you see in the main image, for OSC (post-debayer RGB) and mono alike."),
    ]),
    ("5.26.1", "April 18, 2026", [
        (.added, "Floating Image Overlay", "New always-accessible overlay in the top-left of the image viewer: big filter letter (Ha / L / OIII …), capture time + observing-night date, a 5%-size mini-map of the full image, and your current 1-3 star rating. Anchored in viewport space so it stays pinned while you zoom and pan. Default on; toggle with ⌘⇧O or View → Show Image Overlay. Auto-enabled in Blind Curation."),
        (.added, "Live Viewport Indicator on Mini-Map", "A thin white dashed rectangle on the mini-map tracks the currently visible region in real time as you zoom and pan. Hides automatically when the whole image fits the viewer."),
        (.changed, "Mini-Map Thumbnail via CoreImage", "Thumbnail generation switched from direct MTLTexture.getBytes to CIImage → CIContext to avoid a SIGSEGV in AGX when the display texture uses a GPU-private tile-swizzled layout."),
    ]),
    ("5.26.0", "April 18, 2026", [
        (.fixed, "Stage 1.5 Severe-FWHM False Positives (Algorithm v23)", "Removed the single-flag 'severe FWHM' demote path. Empirical validation against 4540 user-rated frames showed this path uniquely triggered on frames where FWHM was the only flag at ~34% precision — 65 false positives for every 33 true garbage catches. The 2-flag rule catches genuinely bad frames via co-occurring metric flags. Net +32 frames correctly classified on the curated set."),
        (.fixed, "Stage 4 Rescue Preserves Session-Sanity Reasons", "When the Stage 4 FWHM-sanity pass lifts a z-score-trash frame to borderline, it now preserves session-sanity and historical-baseline reasons. Rescued borderline frames now surface 'REVIEW — <reason>' in the recommendation label and tooltips instead of showing generic reasoning. Better Autopilot decisions, clearer user feedback."),
        (.fixed, "Uncertain Tier Reasoning Text", "Frames that get flipped to the uncertain tier after a rescue now show 'Small group — low confidence' instead of stale rescue narrative text. Tooltips match the final tier."),
        (.fixed, "Isolated-Frame Silent Drop", "A frame that couldn't produce any z-score (e.g. the only measured frame in its group) previously vanished silently from the scoring result — no quality icon, no tooltip, no downstream stage saw it. Now produces an uncertain breakdown with explicit 'No comparable frames in group' reasoning."),
        (.changed, "Stage 3 Rescue Rule Discrimination", "Rescue Rule A now requires a normal star count so Rule B (star-dip rescue) can own the 'star count dip — likely transient event' narrative. Tier outcome identical; reasoning text more accurate for star-drop frames."),
        (.changed, "Documentation — Curation-Validated Decisions", "Added a comprehensive quality-pipeline review document (wiki/quality-pipeline-review-2026-04-18.md) capturing the methodology, empirical data, and decision rationale for all 10 reviewed findings — including the ones explicitly rejected as empirically net-negative. Per-night overwrite behavior, P90 small-array indexing, Rule 7b bimodal guard, and Rule 8 raw-MAD threshold now have inline comments noting they are curation-validated intentional behavior."),
    ]),
    ("5.25.1", "April 17, 2026", [
        (.changed, "Compare Window Redesign", "BEST (green) and SELECTED (orange) labels with one-line metadata summary (Filter, Exposure, Cam-Temp, Night, Time). Centered metric comparison bar shows Stars, FWHM, HFR, Eccentricity, and SNR with color-coded values for instant visual assessment."),
        (.added, "Compare Window Keyboard Shortcuts", "+/- zoom in/out, Cmd+1/Cmd+2 for 100%/200% true-pixel zoom, C to toggle star circle overlay, 0 to reset zoom. Matches main viewer conventions."),
        (.added, "Blink Play/Pause (P Key)", "P key toggles auto-blink play/pause. Works with multi-selection (highlighted rows) or all visible images."),
        (.changed, "Blink Delay Options", "New 0.05s ultra-fast option for rapid blinking. Dropdown widened to show full label text."),
        (.changed, "Extended Zoom Range", "Minus key zoom now reaches 5% (was 25% minimum). Fine 5% steps below 25%, standard 25% steps above."),
    ]),
    ("5.25.0", "April 16, 2026", [
        (.fixed, "FWHM Accuracy on Saturated Stars", "Star metric candidates are now filtered by full-resolution saturation check before Gaussian fitting. Previously, stars that appeared bright in the downsampled image could be fully saturated at native resolution — producing meaningless FWHM values. Affects moonlit broadband sessions with high-gain cameras and bright targets (open clusters like M45, NGC 884). Algorithm v21."),
        (.added, "Peak-SNR Star Gate", "Star candidates must pass a local peak-to-noise ratio check. On moonlit broadband frames, elevated sky background creates noise peaks that pass shape detection but are not real stars. The gate rejects them before FWHM/HFR measurement, preventing inflated star counts and corrupted medians."),
        (.fixed, "GPU PSF Fitter Edge Case", "The circular Gaussian PSF kernel had an edge case where saturated cores produced NaN sigma values. Initial estimates are now clamped and validated before FWHM derivation."),
        (.added, "AIsaac Newton Icon", "AIsaac — named after Isaac Newton — now has a custom icon in the chat window and toolbar, replacing the generic SF Symbol."),
        (.added, "Ask AIsaac Button in Quality Inspector", "When quality scoring cannot use all metrics (e.g. FWHM nil due to saturated stars), the header inspector shows a 'Quality Assessment Incomplete' section with an 'Ask AIsaac for details' button. Opens AIsaac with the frame's full context pre-loaded. Also available on normal quality panels."),
        (.changed, "AIsaac Per-Frame Context Expanded", "AIsaac now receives SNR, moon illumination %, moon angular distance, and canonical object name per frame — enabling more specific advice like 'your Ha near 95% moon is fine, but L shows elevated background'."),
    ]),
    ("5.22.3", "April 14, 2026", [
        (.added, "Auto-Mark — Per-Filter Loss Breakdown", "Each Conservative / Balanced / Aggressive option in the Auto-Mark popover now shows a third compact line listing how many frames per filter would be marked, with the per-filter integration time. Sorted biggest loss first, shown only when 2+ filters are affected. Lets you judge channel-level risk before confirming. Example: 33 Ha = 2.0h   56 R = 1.0h   22 B = 30m"),
        (.fixed, "Welcome Window — Get Started Button Visibility", "The 'Get Started' button on the first-launch welcome window used SwiftUI's borderedProminent style, which renders nearly invisibly in an inactive NSHostingView window. Replaced with an explicit accent-colored rounded button — always visible regardless of window focus state."),
        (.fixed, "Welcome Window — Traffic Lights & Resizing", "The first-launch welcome window now has standard close / minimize / zoom buttons in the title bar and is resizable within sane bounds (720×560 to 1100×820). Previously it only had a title bar."),
        (.fixed, "Session Load Benchmark — Time to First Image", "The 'Time to first image' metric used to measure how long until the user CLICKED on a frame, not how long until the app was actually ready to display one — so leaving the app idle after loading would inflate the value to 30+ minutes. Now fires the moment the very first preview lands in the prefetch cache, completely decoupled from MTKView attachment timing and user navigation. Reflects real app readiness."),
    ]),
    ("5.22.2", "April 13, 2026", [
        (.fixed, "Session Sanity — Mixed Plate Scales (Algorithm v18)", "Sessions that mix two configurations of the same scope (e.g. native FL vs focal-reducer) no longer get their longer-FL frames falsely demoted by the Stage 1.5 session sanity check. Pool FWHM is now compared in arcseconds instead of pixels whenever the pool's plate-scale variation exceeds 10% — physical seeing quality drives the verdict, not pixel-scale bias. Single-plate-scale sessions (the common case) are unaffected because the conversion is a uniform multiplier. Star-count sanity is skipped on mixed pools (detection sensitivity varies with plate scale). Algorithm version bumped to 18."),
    ]),
    ("5.22.1", "April 13, 2026", [
        (.fixed, "Quality Feedback Round-Trip", "Feedback state (Agree / Disagree / Partly) now reloads from the Frame History DB when a folder is reopened — was already persisted and synced to Supabase, just not read back. fileHash is the stable cross-machine identity, so the same feedback also appears when the session is opened on a different Mac via iCloud-synced SQLite."),
        (.changed, "Feedback Icons → Thumbs", "Agree / Disagree / Partly now render as thumbs up / thumbs down / sideways pointing hand — clearer semantics than the old checkmark / cross / half-circle. Context menu items gain matching icons."),
        (.fixed, "Session Overview Hide State Persists", "Hiding the right-side Session panel now sticks across folder reopens AND across app restarts (and iCloud-synced to other Macs). Previously the panel was force-shown on every load."),
        (.fixed, "Parent Folder Load — Merge Root + Subfolders", "Opening a parent folder with stray root-level frames plus per-filter subdirs (e.g. Ha/, OIII/, SII/) now loads EVERYTHING. Pre-5.22.1 the scanner short-circuited to root-only when any file was present, hiding thousands of frames in subfolders."),
        (.fixed, "Multi-Folder PRE-DELETE Sandbox", "Opening multiple folders at once and trying to PRE-DELETE frames from the second or third folder no longer fails with a sandbox error. Security scope is now held on every picked folder, not just the first."),
        (.fixed, "Mixed Files + Folders Selection", "Picking a mix of loose files and folders in the Open panel used to silently drop the folders (they lacked a .fits extension and were filtered out). Both are now loaded correctly, deduped by URL."),
        (.fixed, "Deepest-Common-Ancestor Session Root", "Multi-source sessions now compute their session root as the deepest common ancestor of every picked item, not the first folder's parent. A one-time confirmation sheet on the first PRE-DELETE explains where the files will land."),
        (.fixed, "PRE-DELETE Folder Auto-Skip", "PRE-DELETE / _predel folders encountered during parent-folder recursion are no longer auto-loaded alongside the rest of the session. They still load normally when the user explicitly picks one (to review or restore culled frames)."),
        (.fixed, "Per-Group Telemetry Counts", "Feedback and algorithm-agreement counts uploaded to community_sessions are now scoped to each filter/exposure group individually. Pre-5.22.1 stamped session-wide totals onto every row, inflating server-side aggregates. The corrupted 2026-04-13 RC12 rows were manually deleted from Supabase before shipping this fix."),
    ]),
    ("5.22.0", "April 13, 2026", [
        (.added, "AutoRotate — WCS Plate-Solve Alignment", "Pixel-locks every frame of a target to a single reference using the FITS/XISF WCS data (CD matrix + CRPIX + CRVAL) that ASIAir and NINA already write. Direct matrix algebra — microseconds per frame, mathematically exact. Works across any filter, exposure, night, or camera rotator angle. Smart median-CRVAL reference selection. Rotator-based synthetic fallback for frames without plate-solve."),
        (.added, "Quality Feedback (A key)", "New feedback loop on the algorithm's quality tier. Press A to cycle Agree → Disagree → Partly → Clear. New 'FB' column with colored icons right next to Q. Context menu submenu. Persisted in Frame History DB and uploaded to community_sessions table (anonymously) so thresholds can be tuned from real agreement rates."),
        (.added, "Auto-upload Session Benchmarks", "Session load timings are now uploaded anonymously to the community leaderboard automatically after caching completes. No more manual click on the Benchmark button."),
        (.added, "XISF NAXIS Injection", "libxisf doesn't expose image dimensions as FITS keywords — they live in the <Image> geometry attribute. The bridge now injects synthetic NAXIS1/NAXIS2 entries so XISF files work in all downstream code paths that need pixel dimensions (including WCS alignment)."),
        (.changed, "FL-Adaptive Star Chain Detection", "closeThreshold in chain detection now scales with plate scale (40 arcsec / plate scale, capped at 120 px). Long FL (2423mm) unchanged; mid FL (468mm, 85mm aperture scopes) drops to ~24 px. Fixes false positives on NGC 2024 at short focal lengths. R and garbage thresholds interpolate smoothly across 0.5–2.5\"/px."),
        (.changed, "Meridian Flip → AutoRotate", "Toolbar toggle renamed and repurposed — the feature is broader than pier-side correction now. Replaced broken XOR with OR in the legacy header-flip fallback path: any single signal (PIERSIDE / ROTATOR / CROTA2) triggers flip."),
        (.changed, "Checkered-Flag Auto-Mark Icon", "Toolbar Auto-Mark button now uses a red/white racing finish flag instead of the magic wand — clearer visual metaphor for 'finish the culling job'."),
        (.changed, "Play Speed Default 0.1s", "Blink playback now defaults to the fastest 0.1s step (was 0.5s)."),
    ]),
    ("5.21.0", "April 11, 2026", [
        (.fixed, "PE Arc Detection", "Gradient-based second chance in star shape measurement rescues PE arc stars that fail the concentration check. Catches 8 more periodic error frames at long focal lengths (RC12 2400mm)."),
        (.fixed, "Clouded Frame Detection", "Frames where no star PSF could be measured (heavy clouds, fog, lens cap) are now reliably detected as garbage. Simple rule: no FWHM = trash."),
        (.added, "Filter-Aware Historical Baseline", "Stage 1.5b historical comparison now applies relaxed thresholds for narrowband filters. Prevents false trash on Ha/OIII/SII data with slightly worse seeing than broadband baseline."),
        (.fixed, "Stacking Mixed Targets", "Nearby targets sharing the same field of view (e.g. M81 + M82) can now be stacked together. Uses plate-solved coordinates for proximity check."),
        (.added, "Focal Length Column", "New 'FL' column shows focal length per frame. Enable via column picker."),
        (.fixed, "Stretch Reset", "Reset button now persists the default stretch value across app restarts."),
    ]),
    ("5.20.0", "April 7, 2026", [
        (.added, "Meteoblue Weather", "Replaced 7Timer + Open-Meteo with Meteoblue via Supabase Edge Function. Cloud layers (low/mid/high), visibility, fog probability, 7-day hourly forecast. Hover any bar for detailed card. Past hours greyed, NOW marker, future in color."),
        (.added, "Target Hierarchy", "120+ parent/child mappings across 30+ deep-sky complexes. Sub-targets show 'Part of' parent, parents show clickable sub-target pills. Hover tooltip includes hierarchy. Unique feature — no other astro tool has this."),
        (.added, "Fuzzy Target Matching", "Compound names ('M81-Bode'), typo tolerance ('Bode Galaxcie'), and suffix normalization all resolve correctly. All grouping paths use canonical target names."),
        (.added, "Compare Fallback Label", "Compare with Best shows reason when cross-filter or cross-exposure fallback is used (e.g., 'Best (R filter)')."),
        (.added, "Setup Dedup", "Frame History dropdown disambiguates identical mount+camera labels by appending focal length (e.g., '620mm' vs '2423mm')."),
        (.changed, "Monthly Trend Line", "Session Score chart always shows nightly bars + white monthly median trend line overlay when >6 months of data."),
        (.changed, "Common Names Everywhere", "AIsaac context, history, and catalog all show 'M81 (Bode\\'s Galaxy)' format."),
        (.fixed, "Database Audit", "IC434/B33 duplicate merged, ABELL21/SH2-274 orphan fixed, LEOTRIPLET/IC1805/NGC7000 aliases cleaned, IC4604→RHOOPH, NGC7822 added, unreachable parent maps removed."),
    ]),
    ("5.19.1", "April 6, 2026", [
        (.added, "Welcome Screen", "New first-launch onboarding with 4 marketing pillars: Speed Demon, Data Nerd, Community Learner, Power User. Hover cards reveal additional details. Replaces old About dialog. Accessible via About menu anytime."),
        (.changed, "VLM Check — Marked ALPHA", "LLM vision models cannot reliably detect instrumental artifacts (ice, frost, dust) in auto-stretched sub-exposures. Tested 4+ prompt strategies across multiple LLM systems. Warning dialog shown before use. Feature remains for experimentation."),
        (.added, "Cancellable VLM Mosaic", "Cancel button on the mosaic generation overlay lets you abort if clicked accidentally."),
        (.added, "Highlighted Selection for VLM", "Select 2+ files in the file list, then click VLM Check to analyze only those frames regardless of mark status."),
        (.added, "Computational Anomaly Detection", "Bin4 center-vs-edge and total deviation detectors run instantly on mosaic generation — no API call needed. Star-count-based clean tile selection."),
        (.changed, "VLM Prompt: Invariance-Based", "Prompt instructs AI to check positional invariance across frames first, classify by stability, evaluate only large-scale morphology. Forbids transient events and brightness differences."),
        (.fixed, "SPM Resource Bundle Signing", "GRDB_GRDB.bundle now properly signed for App Store Connect distribution."),
    ]),
    ("5.18.0", "April 5, 2026", [
        (.added, "VLM Check — Visual Anomaly Detection", "Toolbar button generates mosaic wallpapers from session frames grouped by target+filter+setup. Claude Vision AI analyzes for ice crystals, dew, clouds, obstructions, focus shifts, and light leaks — anomalies that metric-based scoring cannot catch."),
        (.added, "Deviation Map", "Waveform toggle shows per-tile deviation from group median. Bright areas highlight significant differences, making gradual degradation (e.g., slow dew buildup) easy to spot."),
        (.added, "Interactive Mosaic Tiles", "Click any tile to mark/unmark the corresponding frame for pre-deletion (blue overlay). Anomaly list with jump-to-frame on click."),
        (.added, "Mark Flagged / Unmark", "One-click marking of all VLM-flagged frames, or clear marks set by the VLM window."),
        (.added, "Re-Analyze", "Re-run VLM analysis on current mosaic pages after marking/unmarking frames."),
        (.added, "Free VLM Quota", "10 free VLM checks per day via Supabase edge function. Unlimited with own Claude API key."),
    ]),
    ("5.15.0", "April 4, 2026", [
        (.added, "Target Catalog Browser", "Browse 533+ deep-sky objects from a Supabase-backed catalog. Search by name, filter by type/constellation/difficulty. Sortable column headers, hover card on target names, azimuth direction arrows, setup-specific integration hours. Detail panel with coordinates, photometry, filter recommendations, scoring weights, and aliases."),
        (.added, "Alt/Az Visibility Chart", "See tonight's altitude curve for any target with moon altitude overlay (dashed). Red dot marks current time. Shows max altitude, transit time, and hours above 30°."),
        (.added, "Weather Forecast Bar", "Tonight's cloud cover, seeing, temperature, humidity, and wind from 7Timer + Open-Meteo. Seeing quality contextualized for your latitude. Hourly cloud mini-chart with current hour highlighted."),
        (.added, "FOV Simulation", "Proportional target-in-sensor rectangle using your actual equipment profile. Shows plate scale and fill ratio. Switch between equipment setups."),
        (.added, "Filter Gap Analysis", "Compare recommended filter ratios against your actual integration hours from Frame History. Traffic-light bars per filter. 'Need X more hours of FILTER' recommendations."),
        (.added, "Location & Setup Picker", "Switch between known imaging locations and equipment setups. Weather and visibility recompute automatically."),
        (.added, "Moon Distance in List", "Angular separation from moon shown per target (red <30°, orange <60°). Moon illumination in weather bar."),
        (.added, "DSS Sky Survey Thumbnails", "NASA public domain sky survey images in the detail panel. Disk-cached by coordinates for fast reload."),
    ]),
    ("5.14.0", "April 3, 2026", [
        (.added, "Target-Aware Quality Scoring", "Metric weights adjust by target type: galaxies prioritize FWHM (1.4×), emission nebulae prioritize noise (1.4×), IFN weights noise 2.0×. 229+ embedded deep-sky targets with type classification."),
        (.added, "FOV Fill Ratio Modulation", "Secondary weight adjustment based on target angular size vs sensor FOV. Small target boosts FWHM weight; target filling frame boosts noise weight."),
        (.added, "Practical Significance MAD Floor", "Prevents z-score amplification in tight sessions. FWHM floor scales with focal length. Differences like FWHM 4.6 vs 4.5 no longer cause tier demotions."),
        (.added, "Planet Exclusion", "Solar system objects (Jupiter, Saturn, Moon, etc.) excluded from quality scoring — short-exposure lucky imaging uses fundamentally different metrics."),
        (.added, "Scoring Regression Tests", "9 golden-set tests with real M82 metrics catch scoring regressions before manual testing. Runs in 0.014s."),
        (.fixed, "GroupKey Canonicalization", "\"NGC 7000\", \"NGC7000\", and \"North America Nebula\" now correctly land in the same scoring group. FL-bucketed to prevent cross-setup scoring."),
        (.fixed, "Compare Filter Matching", "Compare with Best now prioritizes same filter + same setup. Never compares Ha to L or different filter classes."),
        (.fixed, "Dark Frame FL-Scaling", "Wide-field dome detection threshold adjusted for focal length. Fixes false positive on L-eXtreme filter at low gain."),
    ]),
    ("5.13.0", "April 3, 2026", [
        (.added, "User Confidence Rating", "Press 1/2/3 to rate frames with 1-3 stars. Yellow star icons in the new ★ column. Same key toggles off. Persisted across sessions via Frame History DB. Filter with rating:1/2/3."),
        (.added, "Chart Scroll & Zoom", "Frame History date-axis charts now support horizontal scroll and pinch-to-zoom. 90-day visible window, auto-positioned at most recent data."),
        (.added, "PixInsight Bridge v1.2", "Enhanced PI script: 'Open in AstroBlink' launches the app from PixInsight with your session folder pre-selected. 'Prepare for WBPP' creates a kept-files list with SSWEIGHT instructions."),
    ]),
    ("5.12.0", "April 2, 2026", [
        (.added, "Elliptical PSF Fitting", "New 5-parameter GPU kernel (A, σx, σy, θ, B) derives eccentricity and position angle analytically from the PSF shape — more accurate than image moments."),
        (.added, "PSF Flux Z-Score", "PSF Flux z-score now shown in Quality Metrics panel and tooltip. Shows how total stellar signal compares to the group."),
        (.added, "Frame History Re-Analysis", "Re-Analyze button in History window re-scores stale records with current algorithm. One click to update all frames scored with older versions."),
        (.added, "Monthly Chart Aggregation", "History charts auto-switch to monthly buckets when date range exceeds 6 months for cleaner long-term trends."),
        (.added, "PixInsight Bridge", "New companion PJSR script imports AstroBlink triage results into PixInsight. Reads CSV, displays triage table, writes SSWEIGHT keywords."),
        (.fixed, "FWHM on Poor Seeing Frames", "CPU FWHM values now preserved as fallback when GPU fit fails. Fixes missing FWHM/trailing data on frames with bad seeing."),
    ]),
    ("5.11.0", "April 2, 2026", [
        (.added, "GPU PSF Fitting", "Metal compute kernel fits circular Gaussian PSF model per star using Gauss-Newton optimization. Replaces CPU linearized FWHM with proper nonlinear fit — gives accurate amplitude, sigma, and flux."),
        (.added, "PSFSignalWeight Export", "PixInsight 1.8.9+ compatible PSFSWGHT keyword written alongside SSWEIGHT. More robust than SNRWeight — PSF flux inherently rejects hot pixels and satellites."),
        (.added, "PSF Flux Column", "New hideable column showing total PSF signal per frame. Higher = more useful star signal. Enable via column picker."),
        (.added, "Dome/Dark Frame Detection", "Closed dome images now reliably detected by star count + background level. Hot pixel clusters no longer fool the detector even when they produce valid HFR."),
        (.added, "Batch Delete Keyword", "New 'Delete Key' scope in Batch Rename removes any FITS/XISF header keyword entirely. Use for SSWEIGHT removal."),
        (.added, "Filter Search Aliases", "filter:Ha now matches H, H2, HII, H-alpha and all other canonical aliases."),
        (.fixed, "Session Sanity False Positives", "Single-night multi-filter sessions no longer false-trash frames when filters have different FWHM characteristics."),
        (.fixed, "Batch Header Editing", "Case-insensitive matching, null pointer crash fix, selected-files-only safety."),
    ]),
    ("5.10.3", "April 2, 2026", [
        (.fixed, "Trailing False Positives on Long FL", "Trailing garbage rules now require the frame to be a trailing outlier (z > 1σ) within its group. Fixes mass false positives on RC12/long FL where normal optical eccentricity triggered trailing detection."),
    ]),
    ("5.10.2", "April 1, 2026", [
        (.added, "Severity-Dependent Trailing", "Narrowband trailing penalty now escalates with severity. Mild trailing stays reduced, severe trailing gets full penalty. Fixes missed trailing on Ha/OIII/SII."),
        (.added, "Star Count Drop Detection", "New Rule 7b: frames with <65% stars + <65% SNR flagged as atmospheric attenuation (cloud/dew/fog)."),
        (.added, "Aggressive Auto-Mark Upgrade", "Now also catches weak-good frames with <30% SNR contribution — negligible signal that degrades the stack."),
        (.fixed, "Narrowband Trailing Detection", "Severe trailing on narrowband was mathematically impossible to detect (threshold 2.33, score max 1.0). Now uses absolute ceiling + severity escalation."),
        (.fixed, "Missing Quality Scores", "Fixed race condition where cached preview frames skipped metric analysis. All frames now reliably scored."),
    ]),
    ("5.10.1", "April 1, 2026", [
        (.added, "Zoom Overlay", "True pixel zoom percentage bottom-right of image canvas. Updates live during drag, pinch, and keyboard zoom."),
        (.added, "Zoom Shortcuts", "Cmd+0: fit to view. Cmd+1: 100% actual pixels. Cmd+2: 200%. Cmd+/Cmd-: 25% step zoom. Font size moved to View menu."),
        (.added, "Option+Drag Pan", "Hold Option and drag to pan the image — faster and more precise than scroll wheel."),
        (.fixed, "iCloud Multi-Mac Sync", "Fixed race condition, evicted file downloads, and stale DB after import. Multi-Mac sync now works reliably."),
    ]),
    ("5.10.0", "March 31, 2026", [
        (.added, "Blink Playback", "Play/stop button with delay picker (0.1-2s) blinks through visible images endlessly. Multi-select blinks only selected frames. ESC to stop."),
        (.added, "Convergence Guard", "Autopilot warns before marking when quality spread is tight or SNR loss exceeds integration loss. Prevents over-culling with diminishing returns."),
        (.added, "Session Spread Stats", "Auto-Mark popover shows per-metric distribution with min/max, z-score spread, and stack readiness bar."),
        (.fixed, "File > Open Menu", "Menu item now works — was posting notification without observer."),
        (.fixed, "AIsaac 800-Frame Marking", "Increased max_tokens to 4096 — large batch mark commands no longer truncate."),
    ]),
    ("5.9.0", "March 30, 2026", [
        (.added, "AIsaac Collapsible Window", "AIsaac now starts as a compact floating strip with preset chips and input field. Click to expand full chat — 80% screen height. Always on top."),
        (.added, "AIsaac Weather-Aware", "Every AIsaac response now considers local weather, seeing, moon phase, and conditions — not just Plan Tonight. Ask anything and get weather-informed advice."),
        (.added, "AIsaac Knows Your History", "Ask 'What targets have I imaged?' or 'Where do I need more data?' — AIsaac queries your full Frame History database."),
        (.added, "Mini Histogram", "64-bin luminance histogram in the viewer toolbar, computed from raw pre-stretch data."),
        (.added, "Filter Totals", "Per-filter integration summary with hours, percentages, and color bars in Session Overview. Canonical sort order L R G B Ha OIII SII."),
        (.added, "Deletion Tracking", "AIsaac planner shows how much data you've deleted per target to prevent over-culling."),
        (.fixed, "Culling Spiral of Death", "Quality scores no longer recalculate after deletion — prevents iterative over-culling where good frames become 'relatively bad' in smaller groups."),
        (.fixed, "Meridian Flip XOR Logic", "Per-target orientation correction handles same-pierside + rotator change across nights. Both changed = cancel out."),
        (.fixed, "Quality 'Why' Text", "Full reason text visible — no longer truncated after 2 lines."),
    ]),
    ("5.8.3", "March 30, 2026", [
        (.fixed, "iCloud Sync Reliability", "Frame History sync dialog now runs at startup to detect diverging databases across Macs. Database also exported to iCloud on app quit — no more stale backups."),
    ]),
    ("5.8.2", "March 29, 2026", [
        (.added, "AIsaac Remote Knowledge", "AIsaac's knowledge can now be updated from the server without app releases. New features, tips, and corrections appear automatically within an hour."),
        (.added, "AIsaac Bortle Awareness", "AIsaac now understands fractional Bortle sky quality from VIIRS 2024 satellite data and can advise on filter choice based on your light pollution."),
    ]),
    ("5.8.1", "March 29, 2026", [
        (.added, "Rich Tooltips Everywhere", "All 6 History charts show full context on hover: targets, filters, FWHM, moon %, cause analysis for bad nights. Performance shows per-setup FWHM breakdown."),
        (.added, "Conditions Chart Redesign", "Toggleable X-axis: Moon / FWHM / Temperature / Bortle. Nearest-point hover shows all environmental factors. See what really impacts your background noise."),
        (.added, "Setups Tooltip", "Hover Setup Comparison bars to see frame count, date range, trash rate, and target list per equipment combo."),
        (.fixed, "GRDB Crash", "Fixed reentrant database access crash when hovering Performance chart with All Setups selected."),
    ]),
    ("5.8.0", "March 29, 2026", [
        (.added, "Chart Hover Tooltips", "Mouse over Score, Efficiency, and Performance charts to see per-night details — score, retention, FWHM with dashed crosshair."),
        (.added, "Time Range Filter", "All / 3M / 6M / 9M / 12M / 24M / 36M picker filters all History charts and summary cards by date range."),
        (.added, "Rolling Average Picker", "5 / 10 / 20 session window selector on Performance chart for smoother or more responsive FWHM trending."),
        (.added, "Integration Progress Redesign", "Hours instead of frames, per-filter stacked bars with hover detail showing filter breakdown, nights, best FWHM. Sortable asc/desc."),
        (.added, "AIsaac Session Planner", "Plan Tonight now includes moon phase, twilight times, per-target filter gaps, recent performance trends, and weather-adaptive exposure advice."),
        (.added, "Target Catalog Expansion", "300+ targets with common names — all Messier, major NGC/IC, Sharpless, Barnard, Abell, vdB, LDN objects and cross-references."),
        (.fixed, "Chart Bar Overflow", "Bars no longer bleed through header, tabs, or summary cards. Global clipping on all chart plot areas."),
        (.fixed, "Chart Flickering", "Stable content-based IDs replace UUID() in all chart data structs. No more animation jitter on re-render."),
        (.fixed, "Flexible Catalog Matching", "IC1848 = IC 1848 = IC-1848 = iC18 48. Handles any separator/spacing combo for NGC, IC, M, SH2, and 20+ catalog prefixes."),
        (.fixed, "Target Deduplication", "M 82 and M82 now merge into one entry in Progress chart, target picker, and summary stats."),
    ]),
    ("5.7.1", "March 29, 2026", [
        (.added, "Bortle Sky Quality (VIIRS 2024)", "Real satellite-measured light pollution for every frame. Fractional Bortle (B4.8) from NOAA VIIRS 2024 via Supabase. Offline fallback via embedded Falchi atlas."),
        (.added, "In-App Messaging", "Server-driven announcements and feedback collection without app updates. Rich actions, targeting, email collection with AIsaac boost."),
        (.added, "Target Clustering", "Canonical target names for cross-session grouping. \"NGC 7000\" = \"NGC7000\", \"Orion Nebula\" = \"M42\". ~150 aliases."),
        (.added, "Chart Summary Cards", "Frames, Nights, Best FWHM, Trash Rate, Targets at a glance above History charts."),
        (.added, "Algorithm Versioning", "DB records track scoring algorithm version for future re-analysis detection."),
        (.changed, "UI Consistency", "Night mode and Cmd+/- font scaling now work in ALL windows (Benchmark, Stack, Color Combine, Release Notes)."),
        (.fixed, "Archive Scanner Calibration", "FLAT/DARK/BIAS frames no longer scanned into Frame History. 1,792 calibration records cleaned up."),
    ]),
    ("5.5.0", "March 27, 2026", [
        (.added, "Session-Wide Sanity Check", "Cross-group quality comparison catches uniformly bad nights. Uses P10/P90 benchmarks — 2+ metrics far below session norm = trash."),
        (.added, "Uncertain Quality Tier", "Blue ? icon for small groups (<8 frames) with ambiguous quality. Visual inspection recommended."),
        (.added, "Filter-Aware Twilight", "Narrowband tolerates nautical twilight (sun -12° to -6°). RGB/L flagged as garbage. Context shown in quality metrics."),
        (.fixed, "Chain Detection Timing", "Fixed race condition where starChainFraction was nil during scoring. Tracking hops now reliably detected."),
        (.fixed, "Compare Cross-Group Fallback", "Compare with Best now searches across all filters when same-group best is also garbage."),
    ]),
    ("5.4.0", "March 27, 2026", [
        (.added, "Font Size Scaling", "Cmd+/Cmd-/Cmd+0 to adjust UI font size across file list, inspector, session overview, and compare window. Persisted via iCloud."),
        (.added, "Auto-Mark Toolbar Button", "Culling autopilot promoted to main toolbar with colorful gradient icon. One-click Conservative/Balanced/Aggressive auto-marking."),
        (.added, "Toolbar Reorganization", "Buttons grouped by function with visual dividers. Toggle labels reformatted to two-line layout."),
        (.fixed, "False Satellite Trail Detection", "Edge-on galaxies (M82, NGC 4565) no longer trigger false 'zero/near-zero stars' garbage. Axis ratio verification rejects false positives."),
        (.fixed, "What's New Version Drift", "Button no longer shows hardcoded version number."),
    ]),
    ("5.3.0", "March 23, 2026", [
        (.added, "Community Detection Learning", "Opt-in anonymous sharing of quality metrics to improve detection for everyone. No filenames, images, or personal data shared — only metric averages like FWHM, SNR, and retention rate."),
        (.added, "Instant Community Calibration", "New equipment gets instant quality baselines from the community — no 30-frame warmup needed. Gray lock badge for community-locked frames."),
        (.added, "Community Status Bar Toggle", "Clickable icon next to iCloud. Green = active. Hover for privacy explanation."),
    ]),
    ("5.2.1", "March 23, 2026", [
        (.fixed, "Compare Window Trash Recommendation", "Z-score-based trash frames now correctly show \"DELETE — below quality threshold\" in the Compare window instead of no recommendation."),
        (.fixed, "Compare Best Selection Consistency", "Context menu \"Compare with Best\" now uses fine-grained z-score ranking, matching keyboard shortcut behavior."),
        (.fixed, "Compare Window Readability", "Quality metrics and recommendation text size increased from 10pt to 13pt."),
    ]),
    ("5.2.0", "March 22, 2026", [
        (.added, "FL-Adaptive Eccentricity Detection", "New Rule 5: frames with eccentricity > 2× the focal-length baseline are flagged as garbage. Adapts automatically to any optics — no fixed thresholds."),
        (.added, "Multi-Reason Garbage Display", "Quality panel now shows ALL detected issues per frame, not just the first one. Multiple reasons displayed on separate lines."),
        (.added, "Twilight/Dawn Detection", "Sun position computed from capture time + site coordinates. Frames shot during civil twilight or daylight are auto-flagged. Twilight phase shown for all frames."),
        (.added, "Decentered Target Detection", "When plate-solved coordinates show the frame center shifted off sensor (mount recenter), a specific garbage reason is shown."),
        (.fixed, "Trailing Detection False Negatives", "Frames with extreme star elongation but normal FWHM (e.g., long focal length setups) were incorrectly rated as Good. Now caught by direct eccentricity check."),
    ]),
    ("5.1.3", "March 22, 2026", [
        (.fixed, "Splash Screen Checkbox", "\"Don't show on startup\" checkbox now works correctly — clicking it no longer immediately dismisses the splash window."),
        (.fixed, "Background Anomaly False Positives", "Quality scoring no longer flags the best frames as \"abnormal background\". Only elevated background (clouds/gradient) is flagged — lower background (clearer sky) is correctly treated as good."),
    ]),
    ("4.0.0", "March 15, 2026", [
        (.added, "Star Eccentricity Detection", "2D image moment analysis (SExtractor method) detects star elongation from tracking errors. Eccentricity > 0.6 = immediate trash. Weight 1.5x in quality scoring (highest)."),
        (.added, "SNR Contribution Score", "Shows how much each frame adds to a weighted stack relative to the best frame: (SNR_i/SNR_best)^2. Hidden for trash frames to avoid misleading display."),
        (.added, "Per-Metric Quality Tooltip", "Hover quality icon for per-metric z-score breakdown (Stars, FWHM, HFR, Noise, Ecc) with arrows, SNR contribution %, and bold KEEP/DELETE recommendation."),
        (.added, "Orange Gradient Icons", "Borderline tier split into 4 visual sub-levels from light amber (nearly good) to deep orange (nearly trash)."),
        (.added, "Live SNR Retention Bar", "Status bar shows real-time SNR retention % as you mark frames. Green (>95%) to red (<80%). Updates on every Space toggle."),
        (.added, "Deletion Impact Summary", "Pre-delete dialog shows integration time lost, SNR impact %, and quality tier breakdown before moving files."),
        (.added, "Smart Keep/Delete Recommendations", "Research-backed labels: round stars = always KEEP (even with worse seeing). Elongated = DELETE. Based on stacking SNR physics."),
        (.changed, "Compare with Best", "Now picks the truly best frame by z-score, not an arbitrary one from the same quality tier."),
        (.changed, "Quality Sort", "Re-applies after every quality recomputation (not just initial load). Sort persists after Reset."),
        (.fixed, "Metric Bar Scroll Bug", "Fixed constraint accumulation causing cell values to disappear after scrolling. Proportional width constraints now properly removed on reuse."),
        (.fixed, "Stretch Slider Sync", "Slider initial value now loads from saved settings instead of hardcoded 0.25."),
    ]),
    ("3.13.0", "March 14, 2026", [
        (.added, "Help: Background Tab", "Comprehensive FAQ-style documentation covering quality scoring, metric bars, smart sorting, STF stretching, debayering, denoise, deconvolution, and triage tips."),
        (.added, "4-Tier Quality Icons", "Full green (excellent), half-green (good), orange (borderline), red (garbage). Z-score shown on hover. Fine-grained sorting within tiers."),
        (.added, "Compare with Best (C key)", "Side-by-side synchronized zoom/pan comparison with the best frame from the same group. Opens at 300% zoom. ESC to close."),
        (.added, "Metric Bar Indicators", "Tiny red-to-green bars below Stars/FWHM/HFR/SNR show per-group relative ranking at a glance."),
        (.added, "Context Menu", "Right-click: Open With... (PixInsight etc.), Show in Finder, Compare with Best, Copy paths."),
        (.changed, "Smart Column Sorting", "4-case auto-sort by session type with exposure as grouping element. Fires once after precache completes."),
        (.changed, "Quality Scoring", "Two-stage detection: Stage 1 catches garbage (< 50% of median), pitch-black frames. Stage 2 ranks by weighted z-score. Star weight 1.2x."),
        (.fixed, "FITS Special Characters", "Files with brackets/parentheses in names now open correctly (cfitsio diskfile API)."),
        (.fixed, "Initial Sort Timing", "Sort now applies correctly after first precache, using recommended column order regardless of saved layout."),
    ]),
    ("3.12.0", "March 14, 2026", [
        (.added, "Double-Click Image Preview", "Double-click any image in the file list to open it in a floating window with Stretch, Sharpen, Contrast, Dark Level, Color, Denoise, and Deconvolution controls. Open multiple images for side-by-side comparison."),
        (.added, "GPU Bilateral Denoise", "Two-pass noise reduction: bilateral filter for pixel noise + chrominance denoise in YCbCr space to remove green/magenta color patches. Slider 0-200%."),
        (.added, "Richardson-Lucy Deconvolution", "Iterative ML deconvolution with Gaussian PSF for recovering star and nebula detail. Toggle between RL and multi-scale USM. GPU-accelerated, 5-20 iterations."),
        (.added, "OSC Debayer in Stacking", "Color camera (OSC) images are now debayered before stacking, producing full-color stacked results instead of monochrome."),
        (.added, "Hot/Cold Pixel Rejection", "GPU-based cosmetic correction before stacking: detects and replaces hot/cold pixels using 3x3 median + sigma-clipped MAD threshold."),
        (.added, "Color Saturation Slider", "Adjustable color saturation (0-3x) in all result windows. Only appears for RGB/OSC images."),
        (.changed, "True Star Count", "Stars column now shows the actual total number of detected stars (not capped at 50). GPU atomic counter reads the true count."),
        (.changed, "Dynamic Column Order", "Columns auto-reorder based on session content: single-object sessions prioritize quality metrics, multi-object sessions move Object column to front."),
        (.changed, "Center-Crop Quality", "HFR, FWHM, and noise measurements use center 70% of image, excluding edge stars affected by optical aberrations, vignetting, and dithering."),
        (.changed, "Per-Channel STF Stretch", "Unlinked stretch with per-channel shadow clip and midtone balance. Linked toggle available. Fixed vDSP bug that caused color casts."),
        (.fixed, "PNG Export Colors", "Save PNG now correctly handles RGBA vs BGRA textures — red channel no longer swapped with blue."),
        (.fixed, "Splash Dismiss", "Splash screen now dismisses on any click, including inside the splash window."),
    ]),
    ("3.10.0", "March 13, 2026", [
        (.added, "About / Splash Screen", "Custom About window with app info, social links, Tell a Friend share sheet, What's New, and App Store buttons. Shows as splash on launch."),
        (.added, "Tell a Friend", "Share AstroBlinkV2 via native macOS share sheet — available in About window and Release Notes."),
        (.fixed, "Star Column Empty", "GPU-detected star count now correctly shown in file list (displayStarCount includes computedStarCount)."),
        (.changed, "Quality Scoring", "Cross-night comparison — groups by filter + target + exposure only, so consistently bad nights score lower overall."),
        (.fixed, "Spacebar Marking", "Keyboard-highlighted rows now correctly toggle pre-delete marks, including multi-selection and filtered views."),
        (.fixed, "Benchmark Total Ready Time", "Total session duration now freezes once both caching and headers complete, instead of continuously recalculating."),
        (.fixed, "Lock STF Interaction", "Locking STF on cached previews no longer darkens images. Stretch slider works correctly when STF is locked."),
        (.changed, "Toggle Order", "Toolbar toggle order: Apply All → Debayer → Lock STF → MeridianFlip (consistent left-to-right workflow)."),
        (.changed, "Benchmark Icon", "Light blue speedometer icon, positioned right of Night toggle."),
        (.changed, "Leaderboard Chip Column", "Left-aligned header to match column content."),
        (.changed, "Toolbar Cleanup", "Removed MEM/CPU stats from toolbar — cleaner layout."),
    ]),
    ("3.9.0", "March 13, 2026", [
        (.added, "Anti-Moiré Trilinear Filtering", "GPU mipmap-based filtering eliminates shimmer on MacBook screens when zoomed out. Pixel-accurate zoom preserved when zoomed in."),
        (.added, "Leaderboard Copy Button", "Copy entire leaderboard as tab-separated text for spreadsheets or forums."),
        (.changed, "Leaderboard Layout", "Proper column alignment, larger fonts (11pt), consistent spacing, wider window."),
        (.changed, "Leaderboard Limit", "Fetches up to 1000 entries (was 200), ordered newest first."),
        (.fixed, "Calibration Filtering", "Flexible matching — any filename or folder containing dark/flat/bias is excluded, not just strict NINA patterns."),
    ]),
    ("3.8.0", "March 13, 2026", [
        (.added, "Lights-Only Folder Scan", "Calibration frames (DARK, FLAT, BIAS) are automatically excluded when opening folders. Works via filename tokens and subfolder names. Individual file selection is unaffected."),
    ]),
    ("3.7.0", "March 13, 2026", [
        (.added, "Benchmark Sharing & Community Leaderboard", "Share your stacking and session load benchmarks anonymously. See how your machine ranks against others. Privacy-first: only hardware specs and timing shared."),
        (.added, "Session Load Benchmarks", "New \"Session Load\" tab — compare file scanning, first image, header reading, and caching performance. Ranked by MB/s throughput, auto-detects SSD vs network."),
        (.added, "Sortable Leaderboard Columns", "Click any column header to sort. Secondary sort by primary metric on ties."),
        (.added, "Release Notes in App", "You're looking at it! Help > What's New."),
        (.added, "Speedometer Toolbar Icon", "Quick access to Benchmark Stats from the toolbar."),
        (.changed, "Toolbar Layout", "Separator between icons and sliders. Centered image settings. MeridianFlip moved to row 1."),
        (.changed, "Fair Ranking", "Stacking ranked by t/frame (seconds per frame) for fair comparison across frame counts."),
    ]),
    ("3.6.0", "March 12, 2026", [
        (.added, "GPU Star Metrics", "HFR and FWHM automatically computed during session load via GPU star detection + Gaussian fitting."),
        (.added, "ROTATOR Meridian Flip Detection", "Works with mounts that don't report PIERSIDE (e.g. ZWO ASIAIR on AM5)."),
        (.added, "Observing Night Grouping", "Sessions spanning midnight correctly attributed to the evening's date."),
        (.added, "Header Inspector Copy", "Multi-select + Cmd+C for header values."),
    ]),
    ("3.5.0", "March 10, 2026", [
        (.added, "Quality Scoring", "Automatic quality estimation with noiseMAD metric."),
    ]),
    ("3.4.0", "March 8, 2026", [
        (.added, "LightspeedStacker", "GPU-accelerated stacking — ~15s for 16 frames vs ~102s with NormalStacker."),
        (.added, "Benchmark Stats Window", "See session load phase timings and memory usage."),
        (.added, "Photoshop-style Zoom", "Click-drag horizontal zoom in stack result window."),
    ]),
    ("3.2.0", "March 6, 2026", [
        (.added, "Quick Stack", "Select 3+ subs, stack with star-alignment. Triangle matching, affine alignment."),
        (.added, "Save as PNG", "Export stacked results with current adjustments."),
        (.changed, "Doubled Slider Ranges", "Stretch 0-100%, Sharp -4/+4, Contrast -2/+2."),
    ]),
    ("3.0.0", "March 4, 2026", [
        (.added, "Spotlight-style Search", "Real-time filtering with column:value syntax."),
        (.added, "Cmd+M Move to Folder", "Move checkmarked files to any destination."),
        (.added, "GPU Post-Processing", "Real-time sharpening, contrast, dark level sliders."),
    ]),
]

// MARK: - Release Notes View

struct ReleaseNotesView: View {
    @Environment(\.fontScale) private var fontScale
    private func fs(_ base: CGFloat) -> CGFloat { round(base * fontScale) }
    @State private var copied = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(Array(allReleases.enumerated()), id: \.offset) { idx, release in
                        releaseSection(
                            version: release.version,
                            date: release.date,
                            items: release.items,
                            showDivider: idx < allReleases.count - 1
                        )
                    }
                }
                .padding(20)
                .textSelection(.enabled)
            }

            Divider()

            HStack {
                Button(action: shareApp) {
                    HStack(spacing: 4) {
                        Image(systemName: "square.and.arrow.up")
                        Text("Tell a Friend")
                    }
                    .font(.system(size: fs(12)))
                }
                .buttonStyle(.borderedProminent)
                .padding(10)

                Spacer()

                Button(action: copyAllToClipboard) {
                    HStack(spacing: 4) {
                        Image(systemName: copied ? "checkmark" : "doc.on.doc")
                        Text(copied ? "Copied" : "Copy All")
                    }
                    .font(.system(size: fs(12)))
                }
                .buttonStyle(.bordered)
                .padding(10)
            }
        }
    }

    private func shareApp() {
        let shareText = "Check out AstroBlinkV2 — a fast astrophotography image triage & stacking tool for macOS with GPU-accelerated auto-stretch, quality scoring, and LightspeedStacker!\n\n\(appStoreURL)"
        let url = URL(string: appStoreURL)!
        let picker = NSSharingServicePicker(items: [shareText, url])
        if let contentView = NSApp.keyWindow?.contentView {
            let rect = NSRect(x: contentView.bounds.midX, y: contentView.bounds.midY, width: 1, height: 1)
            picker.show(relativeTo: rect, of: contentView, preferredEdge: .minY)
        }
    }

    private func copyAllToClipboard() {
        var text = "AstroBlinkV2 — Release Notes\n"
        text += String(repeating: "=", count: 40) + "\n\n"

        for release in allReleases {
            text += "v\(release.version) — \(release.date)\n"
            text += String(repeating: "-", count: 30) + "\n"
            for item in release.items {
                let tag: String
                switch item.0 {
                case .added: tag = "NEW"
                case .changed: tag = "CHG"
                case .fixed: tag = "FIX"
                }
                text += "[\(tag)] \(item.1): \(item.2)\n"
            }
            text += "\n"
        }

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        copied = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { copied = false }
    }

    enum ChangeType {
        case added, changed, fixed

        var icon: String {
            switch self {
            case .added: return "plus.circle.fill"
            case .changed: return "arrow.triangle.2.circlepath.circle.fill"
            case .fixed: return "wrench.and.screwdriver.fill"
            }
        }

        var color: Color {
            switch self {
            case .added: return .green
            case .changed: return .blue
            case .fixed: return .orange
            }
        }
    }

    private func releaseSection(version: String, date: String, items: [(ChangeType, String, String)], showDivider: Bool = true) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("v\(version)")
                    .font(.system(size: fs(18), weight: .bold, design: .monospaced))
                Text("—")
                    .foregroundColor(.secondary)
                Text(date)
                    .font(.system(size: fs(13)))
                    .foregroundColor(.secondary)
            }

            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: item.0.icon)
                        .font(.system(size: fs(12)))
                        .foregroundColor(item.0.color)
                        .frame(width: 16, alignment: .center)
                        .padding(.top, 2)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.1)
                            .font(.system(size: fs(13), weight: .semibold))
                        Text(item.2)
                            .font(.system(size: fs(12)))
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

            if showDivider {
                Divider()
            }
        }
    }
}
