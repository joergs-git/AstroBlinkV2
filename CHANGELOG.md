# Changelog

All notable changes to AstroBlink & AIsaac will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/).

## [6.14.0] — 2026-12-13

### Added

- **Compare two frames of your choice with each other.** Until now Compare always put the
  displayed frame next to the best frame of its group. Highlight exactly two rows in the file list
  (Cmd-click or Shift-click) and press **C** — or right-click one of them and choose **Compare the
  2 Selected Frames** — and the same window shows those two side by side. Synchronized zoom and
  pan, the metric line (stars, FWHM, HFR, eccentricity, SNR) and all keys work as before. What is
  different in this mode:
  - each side is labelled with the frame's running number from the "#" column (`#0166`, `#0167`)
    instead of BEST / SELECTED;
  - both frames get the star circles (the count next to the switch reads `left | right`) and both
    get their own recommendation, each at its end of the metric line;
  - the frame with the better quality rating is on the left; with the same rating the upper row
    of the list is on the left, so two frames of equal standing never swap sides;
  - no rating is needed, and the two frames may differ in filter, exposure or target — you chose
    them.
  With one row or more than two rows highlighted nothing changes: C and "Compare with Best"
  compare with the best frame of the group.

## [6.13.3] — 2026-12-09

### Changed

- **GPU work respects the limits of Intel graphics.** Everything AstroBlink computes on the
  graphics card — stretch, debayer, previews, star detection and the star-shape fits, stacking,
  denoise, sharpening, gradient removal — was handed to the card in blocks of a fixed size
  (32 × 32 pixels at a time). Apple silicon allows that size for every one of the app's 20
  operations. Intel graphics can allow less for some of them, and a block above the card's limit
  is undefined: the operation may not run at all. The block size is now taken from what the card
  reports, and stays 32 × 32 wherever that is allowed. Nothing changes on Apple silicon: on the
  104-frame reference set every measured value is identical before and after, down to each of
  the 5620 measured stars. This is a precaution after 6.13.1 (the black movie export on an Intel
  Mac) — no failure of this kind has been reported, and like 6.13.1 it could not be tried on an
  Intel Mac before the release.

## [6.13.2] — 2026-12-09

### Changed

- **AstroBin CSV: the filter column is filled out of the box.** Until now the `filter` cell of
  every line stayed empty until you had entered AstroBin's numeric filter ID for each filter
  name under **Filter IDs** — easy to miss, and the pasted acquisitions then arrived without
  filters. The seven classic channels now start with built-in IDs: L, R, G, B, Ha, OIII and SII
  are preset with Baader's 2" filters (UV/IR Cut / Luminance 2411, Red 5110, Green 5006,
  Blue 4988 — the CMOS-optimized R/G/B —, H-alpha 6.5nm 5017, O-III 6.5nm 5069, S-II 6.5nm
  5118; IDs checked against AstroBin's equipment database). The channel is recognised under the
  usual spellings ("H", "Ha", "H-alpha", "Lum", "O", "OIII", …); a name that states its own
  bandwidth ("Ha_3nm") or says "Clear" gets no preset, because it names another filter. **If you
  use other filters, open Filter IDs once:** each field shows the ID the CSV will carry, and
  below a preset the name of the filter it stands for. Type your own filter's number over it (the
  number at the end of the filter's page URL in AstroBin's equipment database; every size of a
  filter has its own), or empty the field to write no filter for that name. Your own entries are
  remembered and always win; **Restore Defaults** brings the presets back. IDs you entered in
  6.13.0 or 6.13.1 are kept. Dual-band and other filters (L-eXtreme, …) have no preset and still
  show as "missing" until you enter an ID.

## [6.13.1] — 2026-11-30

### Fixed

- **Blink movie export was pure black on Intel Macs.** On a Mac with an Intel processor the
  exported GIF or MOV had the right number of frames, but every frame was black — while the blink
  on screen looked fine, with debayer on or off and at any export scale. The export fetched each
  frame back from the graphics card through a kind of texture that exists only on Apple silicon;
  on Intel and AMD graphics that read returns zeros. Every such read now goes through one path
  that Apple documents for both kinds of Mac (a copy into a shared buffer, the technique the
  overlay mini-map already used). The same read sat in six more places and is replaced there
  too: the VLM-Check mosaic, the picture of the current frame that AIsaac receives, "Save as
  PNG" in the stack result, in the preview window and in Color Combine, and "Freeze" in the
  stack result. A frame that cannot be read is now skipped or reported instead of being written
  as a black image. Nothing changes on Apple silicon, apart from the frame read itself being
  about four times faster (86 frames at 1920×1080: 87 ms instead of 344 ms on an M3 Ultra).
  AstroBlink is developed and tested on Apple silicon: the correction follows Apple's documented
  rules for Intel and AMD graphics, but could not be run on an Intel Mac before this release.
  Thanks to the user with the Intel iMac who reported it and verified the pixel values.

## [6.13.0] — 2026-11-16

### Added

- **Quick Scan: a session's numbers in seconds, without loading it.** File → Quick Scan Folder…
  (⌥⌘O) opens one or several folders and reads only the file headers — straight from where the
  files are, also on a NAS. Nothing is downloaded, no image is decoded, nothing is rated. The file
  list shows every metadata column and the Session panel shows objects, filters, frame counts,
  nights and hours as usual. Measured on a Synology over SMB: about 30 ms per file on first access
  (330 frames / 39 GB in 11 s, 376 frames / 20 GB in 13 s), under a second when repeated. The
  viewer stays empty and says "No images in Quick Scan mode"; **Load Fully** opens the same
  selection the normal way. Commands that need pixels or ratings (Compare, stacking, Color
  Combine, blinking, video export, plate solving, VLM Check, SSWEIGHT export) say so and offer the
  full load. A Quick Scan writes nothing to the Frame History and teaches the calibration nothing.
- **AstroBin CSV block in the Session panel.** Below the fact sheet there is a second
  copy-and-paste block: the loaded light frames as AstroBin acquisition CSV, one line per night ×
  filter × sub length, ready for AstroBin's "Import from CSV". Columns: `date`, `filter`,
  `number`, `duration`, and — when the files carry them — `binning`, `gain`, `sensorCooling`,
  `bortle`, `meanFwhm` (arcseconds, only from measured star sizes) and `temperature`. AstroBin
  wants the filter as the numeric ID from its equipment database (the number in the URL of the
  filter's page): enter it once per filter name under **Filter IDs**, it is remembered. Without an
  ID the filter cell stays empty. A session with several objects gets a picker, because an
  AstroBin image is one object. Works in a Quick Scan too.

## [6.12.3] — 2026-11-14

### Changed

- **Quality Overview (Session panel) redrawn: two bars, one colour language.** The table showed
  three number columns in scientific notation, three narrow bars and three different colour scales
  (green/brown/orange, cyan/blue/purple). It now shows one wide bar each for Noise and Background
  with the value in small digits behind it (`1.4` under the header `Noise e-3`), and one rule for
  both: green is good, yellow is medium, red is bad. Every row is compared with the other nights
  of the SAME filter — a luminance night is naturally brighter than a blue one — so a red bar
  means "this night was far worse than this filter's best night" (more than 2× its lowest value).
  The SNR bar is gone: the SNR of a single sub is background ÷ noise, and a bright, smooth sky
  raises it — the clouded night showed the best SNR of the session. The help window (?) explains
  the new reading.
- **A brighter sky alone is no longer "abnormal background" (algorithm v46).** The rule fired from
  about 10–20 % above the group's background on a stable session: the first frames of a night on a
  low object (1015–1132 ADU against 853) were marked as defects with full star counts, one step
  away from an Excellent neighbour. A background verdict now also needs the sky to reach twice the
  group's level or the star count to drop below 80 % of the group's — a cloud brightens the sky
  AND takes the stars. On the reporting session 19 of 54 background verdicts are lifted (those
  frames carry 11–60 % MORE stars than the median); all 35 real cloud frames stay marked.

## [6.12.2] — 2026-11-14

### Fixed

- **File list rows could show another frame after a re-sort.** A sort runs one tick after it is
  requested, and the list's "refresh done" bookkeeping of that same moment could land after the
  sort — the refresh was lost. Every row then kept the frame it had shown before, while the
  selection (which follows the frame) moved: the highlighted row displayed a different frame's
  number, time, values and quality icon than the viewer and the Inspector. An Excellent frame
  could so appear "marked red". The list now compares the row order it rendered with the order it
  should show and refreshes whenever they differ; a soft refresh also covers rows the table keeps
  ready just outside the visible area.

### Changed

- **Default blink speed is 0.05 s per frame** (was 0.1 s). The picker still offers 0.05–2 s.

## [6.12.1] — 2026-11-14

### Changed

- **"Trailing far above session norm" now means it (algorithm v45).** The flag compared a frame's
  trailing score with the best tenth of the session only. That best tenth is almost always 0.00, so
  the bar sat at 0.15 — and on a 753-frame RC12 session two thirds of all frames, the median frame
  included, were "far above session norm". Any of them that was also a little soft was demoted to
  trash, while a near-identical neighbour was not. The flag now also has to clear the session's
  typical (median) trailing score by 0.15. On that session the flag drops from 442 to 108 frames and
  16 frames come back from trash; no defect verdict (dark, cloud, trail, elongation) changed.
- **A clearly softer frame is no longer "Excellent".** A frame whose FWHM is more than one robust
  sigma worse than its group is capped at Good, whatever star count and noise contribute. It never
  drops below Good, so auto-mark is unaffected.
- **Compare picks its "Best" by tier first.** The reference was the frame with the highest combined
  z-score, even when that frame had been demoted; now the best tier wins and the z-score decides
  inside the tier.

### Fixed

- **Compare window: star circles sit on the stars again when the frame is shown rotated.** The
  circles (C key) are drawn from star positions measured in the file. When Auto Rotate turned a
  frame by 180° after a meridian flip, the image was rotated but the circles were not, so every
  circle landed on empty sky at the point-mirrored position. The circles are now mirrored through
  the image center together with the image. Measurement and scoring were never affected — only the
  drawing.

## [6.12.0] — 2026-11-07

### Changed

- **Plate solving now really names the object.** "Also name the object in OBJECT" used to fill in
  OBJECT only when it was empty; a frame that already carried a different name kept it, and the
  result window said so in a single grey line. On a night where the mount had moved on to
  NGC 6888 while the second camera still wrote M45 into every file, the five mislabelled frames
  stayed mislabelled after a save that reported success. Since every save begins with a backup
  copy of each file, the rule had no job left: a differing OBJECT is now replaced by the identified
  name. The save bar says beforehand how many frames change and shows the dominant pair
  (`3 frames currently say "M45" → NGC6888`); the saved state lists every replacement; the backup
  folder keeps the originals. A header that spells the same object differently (`M 45` where the
  catalogue says `M45`) is the same object and is left alone. "Save Changed" now counts an OBJECT
  replacement or a rename as a change, so a session whose re-solves all confirmed the stored WCS
  still offers exactly the frames that need their object name instead of "Save Changed (0)".

### Added

- **Rename files along with the plate solve.** The save bar gained "Rename files: replace … with
  …", prefilled with the OBJECT pair it found (`M45` → `NGC6888`) and editable, because a filename
  can be anything. The replacement applies to the frames whose identified object is NOT the one
  the search text names — the thirty real M45 frames keep their names, the five NGC 6888 frames
  named M45 are renamed — and it works whether or not OBJECT changes in the same save, so a rename
  forgotten the first time still works on a second run. Plain text, every occurrence; an existing
  target name is never overwritten; any failure restores that frame from its backup and the rest
  of the batch continues. The file list follows the new names with every metric, score and session
  number intact.
- **Undo a plate-solve save.** The saved state offers "Undo This Save": every written or renamed
  file is restored from the save's backup folder and the session reloads. Refused, with the reason,
  when another batch edit has happened since — the backup folder stays for a manual restore. A frame
  that was moved after the save (PRE-DELETE, a subfolder split) is left where it is rather than
  restored to its old path as a second copy; the ⌘Z entries of a subfolder split follow a later
  rename, so ⌘Z still finds the files and restores their location under the new name.
- **Full filename in the viewer.** Session filenames run past a hundred characters and no column
  shows them whole. The frame's own black margin now does: bottom-left, small and dim, truncated in
  the middle when the window is narrow so both the leading object/filter and the trailing frame
  number survive. Follows the overlay toggle, so one key hides every readout; click-drag zoom still
  starts anywhere on it.
- **Arrow keys in the plate-solve results.** ↑/↓ step through the result table and show each
  frame in the main window, the way clicking a row does.
- **Move the other sky fields into subfolders.** Select the session (⌘A), right-click → "Move N
  Frames of Field F2 into Subfolder "NGC6888"…". The field with the most selected frames stays
  where it is; every other field moves into a subfolder next to its files, named after the object
  plate solving identified for it (else the field's own OBJECT name when it differs, else
  `Field-F2`). A confirmation lists each field, count and folder first. It is a plain move — no
  backup, no file rewritten — and ⌘Z moves them back. The frames remain in the session with their
  rows, metrics, scores and numbers; only the Subfolder column changes. Saves collecting the frames
  the mount had already slewed away from by hand in Finder.

## [6.11.4] — 2026-11-06

### Changed

- **The "#" column shows a running frame number again.** Since 5.6.0 the first column showed the
  hash-based frame ID (`#A3-4821`) — stable across sessions, but it reads as a random number and
  cannot be followed down the list. It now shows the running number of the loaded session, four
  digits (`0001`, `0002`, …), assigned in order of capture time when the session is loaded. The
  number is fixed until the session is loaded again: sorting, filtering, PRE-DELETE, undo and
  renames do not change it. It is deliberately not the number from the filename, which restarts
  per filter and per night. AIsaac refers to frames by the same number (`#0052`). The hash ID
  stays what identifies a file across sessions — in the Frame History database and in exports —
  it just is no longer what the list shows.

### Fixed

- **Batch Rename kept the row but lost its frame number.** A renamed frame was rebuilt from its
  new filename and dropped its session number, so the "#" column fell back to the number in the
  filename. The session number now survives a rename.

## [6.11.3] — 2026-11-06

### Fixed

- **Round stars next to bright stars are no longer "star trailing" (algorithm v44).** On a long
  focal length in ordinary seeing — 3" on an RC at 0.4"/px is 7.6 px — frames of a field with
  bright stars (the Pleiades) were trashed for "star trailing/elongation" although their stars were
  round, while the frame a minute earlier was fine. The shape measurement tells a star from
  nebulosity by how concentrated it is, and it tested that inside a fixed 5 px radius: every star
  broader than 6.6 px FWHM failed and was discarded as nebulosity, and the rescue for bloated stars
  only opens at 8 px. In between, the measurement was refilled with the only things that still
  passed — noise peaks on the halo flanks and the fine diffraction rays of saturated stars, which
  measure as strongly elongated. On the reported frame 57 of the 60 measured "stars" sat in the
  halos of five bright stars. The test now uses a radius of 1.25 × the frame's own star size for
  frames below 8 px. On the reported two-night session the false trailing flags drop from 36 to 3
  of 244 frames and Good + Excellent rise from 135 to 193. On the 971-frame calibration set every
  defect type is caught exactly as before and good frames below Good drop 19 → 16; three
  good-labelled RC frames with genuinely oval stars (eccentricity 0.55–0.59, one common direction)
  now cross the absolute trailing limit and one crosses back — a calibration question of the
  long-focal-length limits that this release does not touch. Frames with stars narrower than
  4.4 px or from 8 px on are measured exactly as before.

### Added

- **`AstroScoreCLI --stars-csv`** (headless scoring rig): one row per measured star — position,
  eccentricity, position angle, axis ratio — i.e. the sample behind eccentricity and the trailing
  score. Plotting it over the frame is what showed the sample sitting in the halos.

## [6.11.2] — 2026-11-02

### Fixed

- **One pointing, one field: the WCS reference pixel is not the frame center (algorithm v43,
  part 1).** CRVAL is the sky position of CRPIX, and ASIAIR places that pixel anywhere in the
  frame — on one 85 mm session the image centers of 391 frames agreed to 0.04° while their CRVALs
  scattered 1.4°. Everything that read CRVAL as "where the frame points" went wrong at once: the
  Field column split one pointing into F1/F2 frame by frame, 88 frames were trashed as "target
  shifted off sensor", Auto Rotate blinked them with up to 3.4° of spurious rotation and 103 px of
  offset (the CD matrix of a tangent plane 3.8° east is rotated by the meridian convergence — not
  the camera), and every re-solve "disagreed" with the header by that amount. All four now project
  the image center through each solution's own tangent plane (`WCSProjection`); the decentered rule
  now asks whether the group's center still lies on the frame's sensor, per axis (a 40% offset is
  the same image; was a fixed 30% of the field). NINA / ASTAP solutions
  (reference pixel at the center) are unaffected. Exactly neutral on the 464-frame calibration set.
- **H-alpha OSC frames are no longer "noise peaks, not real stars (dome/cap)" (algorithm v43,
  part 2).** 60 s H-alpha through an OSC at gain 100 on an f/5.5 refractor puts the sky a few ADU
  above the offset, so its background scatter equals a dome-closed dark's — and the dark rule
  trashed 337 of 392 frames of one session and 85 of 115 of another with 1600–4600 measured stars
  each. A flat background now counts as a dark only without a stellar population: at least 20
  PSF-shaped stars per megapixel whose Gaussian-fit residual is below 0.17 (real darks: 2–4
  warm-pixel clusters per megapixel at residual 0.23–0.28) mark a faint sky. On the calibration
  set all 62 darks stay caught, false alarms 21 → 19 of 203; 8 of 250 bad frames that had been
  caught only by this wrong reason (mild trailing the rules do not see) are now reported as missed.
- **The headless scoring rig measured OSC frames on the raw Bayer mosaic and knew no optics.** It
  neither debayered nor read focal length, pixel size or CRVAL, so its numbers for ASIAIR OSC
  cases differed from the app's (3–7× fewer stars, "no signal" on frames with 3400 stars, no
  decentered rule). Fixed; GOLDENSET1 reference numbers re-based in `ALGORITHM_CHANGELOG.md`.

## [6.11.1] — 2026-11-01

### Changed

- **Dual-band filters score as narrowband (algorithm v42).** An L-eXtreme, L-eNhance,
  L-Ultimate, Duo or Quad frame is a nebula frame with Ha + OIII stars, yet the filter-aware
  trailing penalty treated it as an "unknown" filter (× 0.7 instead of the narrowband × 0.3).
  The classification now lives in one shared table (`FilterClasses`) used by scoring, the
  session overview, the Frame History charts and Color Combine, so a filter cannot be one
  thing in a chart and another in the score. GOLDENSET1 (464 frames, headless rig): false alarms unchanged at 18 of 203 good frames; catch 170 → 169 of 250 bad frames. The L-eXtreme case gains one catch (11 → 12 of 24) and six of its bad frames move from borderline to trash with no new false alarm. The two single-frame losses are in H and OIII cases where the rig only now applies the narrowband leniency the app has always applied (see Fixed) — not an app-side change.

### Fixed

- **The headless scoring CLI classified "H", "O" and "S" frames as unknown filters.** Its stub
  of the filter alias table mapped names to themselves, so the rig applied the × 0.7 trailing
  multiplier where the app applied × 0.3 — every GOLDENSET1 number for those cases since the
  tuning rig was introduced carried this. The CLI now uses the same shared table as the app.

## [6.11.0] — 2026-11-01

### Added

- **Plate-Solve on Load (Orientation Only).** Window → *Plate-Solve on Load* makes AstroBlink
  solve every frame with ASTAP right after a session loads — in memory only, nothing is written
  to the files — and use the fresh solutions for Auto Rotate and the Field column. Why: a header
  WCS is only as fresh as the capture software's last solve. ASIAIR copies that solve into every
  following frame, so right after a meridian flip the header can still describe the orientation
  from before the flip, PIERSIDE is often absent, and the star-pattern fallback is blind to a
  symmetric field — the "some frames are upside down while blinking" that has haunted Auto
  Rotate for years. Two background processes at low priority, about 0.3 s per frame; solutions
  are cached on disk per file so a re-opened session is oriented instantly. Off by default;
  needs ASTAP and its star database like the Plate Solve Frames… command. Saving a solution into
  the files still goes through that command.

### Fixed

- **Filter Totals counted L-eXtreme frames as luminance.** The session overview grouped "Extr",
  "Lextr", "L-eNhance", "L-Pro" and friends under "L", so 460 dual-band frames hid behind 40
  true L frames and the Frame History L trend lines were dragged down to narrowband levels.
  Dual- and multi-band filters are now their own classes — Lextr, Lenh, Lult, Duo, Quad — with
  their own colors, sorted after the pure narrowband filters. Only luminance, clear and
  broadband light-pollution filters (L-Pro, UV/IR cut) still count as "L".

## [6.10.0] — 2026-10-26

### Added

- **A "Field" column shows which patch of sky each frame points at.** Frames are grouped by their
  plate-solved center (CRVAL, or the OBJCTRA/OBJCTDEC header) into sky fields: `F1` is the field
  with the most frames, `F2`… the others, each with its own color. The grouping tolerance follows
  the optics — frames count as one field while their centers are within 60% of the larger field
  edge, which is the overlap LightspeedStacker needs to align them. The column stays blank while
  the whole session is one field. Right-click a frame → *Select All N Frames of Field F2*
  highlights that field, ready to stack. Night mode keeps the number and drops the color.

### Changed

- **LightspeedStacker's same-target check is now field-of-view aware, honest, and overridable.**
  It refused selections whose frames were more than a fixed 1° from the FIRST selected frame —
  35% of an 85 mm / APS-C field (two pointings 1.2° apart overlap by 60% and stack fine), yet
  more than the whole field of an RC12 — and when the object names also differed it blamed the
  names ("mixed targets detected") for what was a coordinate mismatch. It now groups the
  selection into sky fields with the same optics-based tolerance as the Field column, measures
  from each field's center rather than from whichever frame happened to be first, and handles a
  field straddling 0h RA (a plain |ΔRA| read 359°). The dialog lists the fields with frame
  counts, object names, centers and separation, states the field of view and the tolerance, and
  offers **Stack Anyway**: the engine aligns whatever overlaps the largest field and skips the
  rest, so a mixed selection can lose frames but never corrupt the stack. The trigger was a
  session with SH2-157 and SH2-188 in one folder — 17° apart, correctly refused, wrongly
  explained. Also found there: ASIAIR copies its last plate solve (the centering step, BEFORE
  the correction slew) into the following frames' CRVAL, up to 1.4° off, so within ONE object
  the old gate could refuse the object itself.

### Fixed

- **Plate solving wrote WCS keywords as quoted strings.** Every keyword went through the string
  writer, so an in-app solve left `CRVAL1 = '22.7545063223'` (CRPIX, CD and CROTA2 alike) in the
  FITS header. AstroBlink's own reader strips the quotes, so nothing looked wrong in the app —
  but the FITS standard requires numeric cards, and PixInsight, Siril, ASTAP or NINA may ignore
  a quoted number and treat the frame as unsolved. WCS keywords, SSWEIGHT and PSFSWGHT are now
  written as numeric cards. Files solved by 6.9.x keep their quoted values until re-solved:
  Window → Plate Solve Frames… with **All** rewrites them (a backup folder is made as always).

- **Quick Look thumbnails crashed on a fully saturated frame.** A frame whose median sits at
  full scale (a blown-out flat, a lamp test, a clipped export) drove the auto-stretch shadows
  point to exactly 1.0; the thumbnail extension then divided by zero, produced NaN and trapped
  while converting it to a byte (EXC_BREAKPOINT in `buildLUT`, seen on macOS 27.0.1). Finder
  showed a generic icon and the extension restarted. The stretch parameters are now kept
  strictly inside their valid range and non-finite values never reach the conversion.
- **XISF files compressed with Zstandard could not be opened.** Revision 1 of the XISF 1.0
  specification (September 2026) made `zstd` and `zstd+sh` standard codecs — the recommended
  ones, and what PixInsight 1.9.5 writes. AstroBlink's reader had zstd compiled
  out, so such a file failed with "Unknown compression codec" before even its header could be
  read: no thumbnail, no metadata, no plate-solve write-back. zstd 1.5.7 is now built into the
  decoder, on macOS, in the Quick Look extensions and on iOS alike. The README had claimed
  zstd support all along; now it is true.
- **An empty vector or matrix property made the whole XISF file unreadable.** Revision 1
  defines how a zero-length vector is stored (an inline block with empty contents), and the new
  standard astrometric-solution properties are vectors and matrices. The reader tripped over a
  zero-length block and gave up on the entire file, pixels and headers included. It now reads
  the empty property and moves on.

No scoring change — the quality algorithm is still v41.

## [6.9.2] — 2026-10-22

### Added

- **PRE-DELETE has a button now.** Moving marked frames to PRE-DELETE was keyboard-only
  (⌘⌫). It is now also a **Pre-Delete** toolbar button next to Undo (dimmed while nothing is
  marked), an **Edit → Move Marked to PRE-DELETE…** menu item, and a file-list context-menu
  entry that says how many frames are marked. All four run the same confirmation dialog.

### Fixed

- **A failed PRE-DELETE cleared the list while every file stayed in place.** All three move
  commands — PRE-DELETE (⌘⌫), Move to Folder (⌘M) and Quarantine (Q) — removed every marked
  frame from the file list after the move loop, whether or not the file had actually moved.
  When the session folder had lost its write access (a NAS, or a session opened from several
  folders or individual files), every move failed, the list emptied as if the delete had
  worked, and the only trace was a "(N failed)" in the status bar. Now only frames that
  physically moved leave the list; the ones that failed stay in it, still marked, and a dialog
  names the reason. PRE-DELETE also checks that the session folder is writable BEFORE moving
  anything and asks for access again if it is not — previously that check only ran when the
  PRE-DELETE folder did not exist yet, so a second delete, or a reopened session, skipped it.
- **Frame History never learned which frames went to PRE-DELETE.** The flag was computed from
  the list after the moved frames had already been removed from it, so it was always empty.
  Moved frames are now flagged as deleted, and ⌘Z clears the flag again.

No scoring change — the quality algorithm is still v41.

## [6.9.1] — 2026-09-15

### Fixed

- **The plate-solve result hid the frames it never attempted.** Running plate solving over a
  session where most frames already carry a solve, and choosing "Only Unsolved", reported
  something like "Solved 6 of 6 frames (100%)" — with no mention of the several hundred frames
  that were skipped because they were already solved. The result read as if the session had
  shrunk. The count now appears in the summary line, as a chip in the result window, and in the
  clipboard export.

## [6.9.0] — 2026-09-15

**Announcements can now be a popup with a video, and they show up the same day.**

### Added

- **Plate solving with ASTAP.** AstroBlink can now plate-solve the frames of a session —
  **Window → Plate Solve Frames…** (⌘⇧P), or right-click a selection in the file list. About
  0.3 seconds per frame, because AstroBlink hands ASTAP the field size it already knows from
  your focal length and pixel size. Frames that already carry a plate solve can be re-solved
  as a CHECK: the new solution is compared against the stored one and any that disagree are
  flagged, which is how a stale or misidentified solve becomes visible. The result table also
  names the object each frame is pointing at, shows the solved coordinates, and tells you when
  FOCALLEN disagrees with the scale actually measured — a forgotten reducer shows up
  immediately. Nothing is written until you decide, after the run, whether to save all frames,
  only the changed ones, or none; saving always makes a backup first and never overwrites an
  OBJECT name you already have. Requires ASTAP and one of its star databases to be installed
  (both are free, and licensing prevents shipping them with AstroBlink); AstroBlink asks once
  for permission to read the database and remembers it. **Works with FITS and XISF** — ASTAP
  itself cannot read XISF, so those frames are decoded and handed over as a temporary image;
  your files are never touched by it.
- **Message popups.** An announcement can now be shown as a proper popup window instead of
  the slim banner at the top of the window. Which one is used is decided per message, so
  short notes stay unobtrusive and something worth reading gets your attention on launch.
- **Video in announcements.** A popup can carry a short YouTube or Vimeo clip — useful for
  showing a new feature rather than describing it. An **Open in browser** button below the
  player takes the video full size in your normal browser, where it also outlives the popup.
  Videos are loaded from the privacy-preserving YouTube domain, nothing the player stores
  survives closing the popup, and clicking a link inside the player opens your normal
  browser instead of navigating inside AstroBlink.

- **Progress while plate solving.** A panel shows how many frames are done, which one is being
  worked on right now, and a Cancel button that actually stops the run. A long run used to show
  nothing but a line in the status bar.

### Fixed

- **AstroBlink's own backup folders were being loaded back into the session.** Any folder
  AstroBlink creates before modifying your files — `_platesolve_backup_…`, and since 6.5.0 also
  `_batch_backup_…` and `_filter_backup_…` — was scanned like a normal subfolder the next time
  you opened that session. Every modified frame appeared **twice**: once current, once as it was
  before the change. That doubled the session, doubled what was scored, and made the untouched
  copies look like frames permanently disagreeing with their own headers. Backup folders are now
  skipped. **Worth checking your session folders for old `_batch_backup_*` and `_filter_backup_*`
  directories — they may have been counted for a while.**
- **The plate-solve result window could not be resized.** It now opens exactly as wide as its
  table, so nothing has to be scrolled to be seen, and grows if a later run adds columns.

### Changed

- **Announcements arrive the same day.** Messages were only re-fetched every 24 hours, so a
  new announcement could take a day to appear. AstroBlink now checks once at every launch
  and keeps the 24-hour interval only for the periodic check while the app stays open.

### Notes

- No scoring change — the quality algorithm is untouched (still v41).

## [6.8.1] — 2026-09-10

**AIsaac now sees the same quality breakdown you see, and knows the current algorithm.**

### Fixed

- **"Ask AIsaac about this frame" could not explain the tier.** The button asked AIsaac to
  explain the z-scores, but AIsaac only ever received the combined z-score. It now gets the
  same per-metric breakdown the Header Inspector shows (Stars, FWHM, HFR, Noise, Trailing,
  PSF flux z-scores), the trailing direction consensus and star-chain fraction that every
  elongation rule keys on, the calibration-lock and low-confidence flags, the session-sanity
  and historical-baseline flags (which survive a rescue), and the recommendation label.
- **AIsaac's algorithm knowledge was three months stale.** Its built-in description still
  had the pre-6.7 rules: dark frames keyed on 10000 hot-pixel "stars", the absolute trailing
  ceiling gated on the group, tracking hops on a 25% chain fraction, and the old auto-mark
  levels. Rewritten to algorithm v41: hot-pixel gate, flat-pedestal dark rule, elongation as
  an absolute defect, direction-based hop detection, physical plausibility corridor,
  background MAD floor, the frame-of-reference auto-mark levels, and a version history v29
  to v41 so it can explain records scored by older versions. The knowledge block is
  deliberately complete rather than short.
- **Header list was cut alphabetically.** AIsaac received the first 40 header keys in
  alphabetical order, so on NINA and ASIAIR files (60 to 80 keys) OBJECT, PIXSIZE, RA/DEC,
  ROTATOR, SITELAT/SITELONG, TELESCOP and XBINNING were regularly missing. Headers are now
  ordered by relevance (target, filter, optics, sensor, pointing, site, environment first,
  WCS and bookkeeping last) and the cap is 60.
- **Remote knowledge for the already-released 6.8.0** delivers the same algorithm update to
  6.7.0 through 6.8.0 without an app update.

## [6.8.0] — 2026-09-09

**Hot pixels are no longer counted as stars (Algorithm v41).**

Requested from live testing on an ASI6200: "isolated hot pixels without neighbours must
never be counted as stars." Hot-pixel frames reported 10000-25000 "stars" where the same
frames carry ~2500 real ones, and that single flaw was the root of three problems fixed
separately in 6.7.2 / 6.7.3 (star-count floor inflated, shape measurement crowded out,
empty frames with a fabricated count).

### Fixed

- **Sensor defects counted as stars (Algorithm v41).** Neither star detector required a
  detection to have any spatial extent — a hot pixel is trivially a local maximum and
  maximally "sharp". Every candidate is now checked on the ORIGINAL, unbinned pixels: light
  from a star spreads in two dimensions, so the pixel above or below the peak AND the pixel
  left or right of it must each carry a real share of its brightness. Single hot pixels, and
  the adjacent pairs and short chains this sensor produces, extend along one axis only and
  are rejected. Measured on the 464-frame calibration set: frames reporting more than 10000
  stars 30 → 0, frames whose star shapes could not be measured at all 70 → 3, bad frames
  caught 147 → 158, good frames wrongly flagged unchanged at 4, good frames below "Good"
  29 → 21. Star counts on frames without artefacts move by 1-2% (RASA) to 10% (RC12
  broadband); on narrowband RC12 frames they roughly halve — that half was hot pixels.
- **Dome-closed frames scored good once the phantoms were gone.** The dark-frame rules
  keyed on a star count of 10000 or more — and on the RASA those counts had been hot
  pixels. A frame whose background carries no spatial structure at all (a flat pedestal,
  the physical signature calibrated in 6.7.1) is now a dark frame on its own, no star count
  required. All 62 dome-closed frames of the affected night are caught again.
- **Hazy frames were caught by accident, now by measurement.** 18 hazy OIII frames of one
  night had been flagged "no signal detected" only because the shape measurement FAILED on
  them (hot pixels plus few real stars). They now measure 40-370 real stars against
  800-3300 on the same night and are flagged "zero/near-zero stars" — a verdict from the
  pixels instead of from a failure. On the unculled second night the fix surfaces six frames
  whose stars are all trailed diagonally in one direction; crop mosaics confirm the defect.

### Known limitation

- On one-shot-colour cameras detection runs on the debayered green channel, where a hot
  pixel becomes a small cross of interpolated neighbours. The new check catches about half
  of those; a complete fix needs a test on the raw colour-filter data before debayering.

## [6.7.3] — 2026-09-07

**Hotfix: frames with nothing in them were scored as good in the app.**

Reported from live testing: frames containing no stars at all — not one — were rated
"Good" and survived even the Aggressive level.

### Fixed

- **Frames with near-linear stars still passing (Algorithm v40).** A follow-up to the
  fix below: rescuing just enough star shapes to compute an average was not enough to
  analyse their direction, so a frame whose stars measured as almost straight lines still
  reported no trailing at all and passed every check. The rescue now collects a sample
  large enough for the analysis that consumes it.
- **Egg-shaped stars not detected on frames with sensor artefacts (Algorithm v39).**
  Shape measurement uses the brightest detections, and on a sensor with hot pixels those
  are the hot pixels — single bright dots that get discarded, leaving too few real
  measurements. Eccentricity then came out as "not measured", and every elongation check
  silently had nothing to look at, so a clearly trailed frame appeared flawless. On the
  reported session 12 of 21 OIII frames had no shape measurement at all. A rescue pass now
  looks further down the list, but only for frames where the normal measurement failed —
  frames that already worked are untouched.
- **Good frames at long focal length flagged as tracking hops (Algorithm v39).** With
  shapes finally being measured, frames whose stars are elongated by optics and seeing were
  reported as mount errors. What distinguishes a real tracking hop is that every star moves
  in the SAME direction; ordinary optical elongation points every which way. That direction
  agreement is now required.

- **Empty frames scored as good (app measurement path).** A star count only counts as
  measured when the shape measurement actually succeeded; the raw detector output on an
  empty frame is hot-pixel noise. Four places in the app assigned that raw count
  unconditionally, so a frame with nothing in it carried a plausible star count, and the
  "no signal detected" check has an exception for frames that clearly do have signal —
  which the fabricated count satisfied. The headless scoring path used for calibration
  always did this correctly, which is why the calibration set never showed the problem
  and the app did. All five places now agree.

## [6.7.2] — 2026-09-07

**Conservative auto-mark now only removes frames that actually have a defect.**

Reported from a live 833-frame session: Conservative was marking frames with no defect
at all — in one case 11 of 19 frames of a night, 9 of them scoring ABOVE their own group
average, purely because a different night that happened to be loaded had better seeing.

### Fixed

- **Conservative marked frames that were merely below average (auto-mark levels).** The
  three levels used to differ only in how far down the quality list they reached, so
  "this frame has no stars" and "this frame is not among the session's best" were
  indistinguishable. They now differ by what each level is allowed to compare against:
  Conservative takes only frames with an actual defect (no stars, trailing, tracking
  hops, clouds, gradient, low SNR — judged absolutely or against the frames you loaded);
  Balanced adds the weakest frames of what you loaded; Aggressive additionally judges
  against your earlier nights. Measured on the curated calibration set this changes
  nothing (identical selection, identical false alarms), and on the reported live session
  it releases 20 of 76 Ha frames and 14 of 82 SII frames that had no defect.
- **Elongated frames not detected when a whole night was affected (Algorithm v38).** Star
  elongation could only be flagged if a frame was trailed more than its own group — so a
  mount problem lasting a whole night went undetected, because the night's own median was
  trailed and nothing stood out. One reported frame was clearly trailed (consensus 0.91)
  yet measured *below* its neighbours. The absolute rule now judges the frame itself:
  strong elongation with a consistent direction is mount motion regardless of what the
  rest of the night looks like. Optical aberration still passes, because it produces
  random star angles rather than one direction. On the reported session this detects 17
  additional Ha and 22 additional SII frames.
- **Narrowband frames with thousands of stars flagged "zero/near-zero stars" (Algorithm
  v38).** The star-count floor compares against the best frames of the group, and frames
  with hot-pixel artefacts reporting 10-20k "stars" pushed that bar above genuine frames.
  On narrowband the target is nebulosity and stars are incidental — the neighbouring rule
  already accounted for that, this one did not. Now consistent.

- **Good frames flagged "abnormal background" on very stable nights (Algorithm v37).**
  The background check measures how far a frame deviates from its group. When a night is
  so stable that most frames report an identical background, that comparison had nothing
  left to divide by, and a difference of 3 ADU out of 65535 registered as a large
  anomaly. The comparison now has a lower bound that scales with the sky brightness of
  the group. Genuine outliers are unaffected — a frame at 9x the background of its night
  is still caught.

## [6.7.1] — 2026-09-06

**Hotfix: good narrowband frames were wrongly marked as dome-closed.**

Reported from a live 833-frame session: on RC12 narrowband data, 92 of 244 perfectly
good SII frames were flagged "noise peaks, not real stars (dome/cap)" — including
frames with visible star trailing, which are obviously not dome-closed.

The dark-frame detector judges whether a frame's background has any structure, and
the limit it used was a fixed number calibrated on three telescopes. Narrowband at
long focal length produces a much smoother background, so the whole distribution sits
lower and that fixed number landed in the middle of the normal range instead of below
it. Lowered so it sits between real dark frames and the quietest genuine frame
measured on any setup.

### Fixed

- **Good narrowband frames marked as dome/cap (Algorithm v36).** No change to any
  other frame type: measured on the 464-frame calibration set, every result is
  identical to 6.7.0 — all 63 dark frames still caught, no good frame affected. On the
  reported live session all 92 false flags are gone while the one genuine dark frame in
  that folder is still detected.

## [6.7.0] — 2026-09-05

**Unusable frames — dome closed, lens cap on, opaque cloud — are now reliably
detected, and far fewer good frames are wrongly flagged.**

Starting point was a real failure: an entire night of dome-closed frames was rated
"good". Investigating it surfaced four separate defects that all share one shape —
a threshold sitting on a quantity with no physical meaning, which made it select
the wrong frames while looking perfectly calibrated.

Measured on a curated 464-frame calibration set spanning three telescopes
(620mm RASA, 1964mm RC12, 468mm refractor), scored against hand-labelled frames:

| | before | after |
|---|---|---|
| Dark / dome-closed frames caught | 36% | **100%** |
| Cloud frames caught | 36% | **90%** |
| Unusable frames caught overall | 46% | **78%** |
| Good frames wrongly flagged (Conservative) | 32 of 206 | **4 of 206** |
| Good frames wrongly flagged (all modes) | 42% | **7.4%** |

### Fixed

- **Dome-closed and cloud frames scored as good (Algorithm v33).** Three causes,
  each one a check that trusted something other than the frame's own pixels. The
  "does this frame have signal" guard used SNR — background level over background
  scatter — which is *highest* on a flat frame containing no sky at all (dark
  frames measured 113 against 20 for good frames), so the dark-frame detector
  could never fire. A failed star fit returns a width of exactly 0, which was
  treated as a valid measurement, letting featureless frames slip past every
  star-based rule simultaneously. And garbage detection read the FWHM value the
  capture software writes into the filename — a dome-closed frame still carries a
  plausible-looking one.
- **All good frames in a group flagged "severe defocus" (Algorithm v34).** Failed
  star measurements were counted as zero when computing a group's typical star
  size, dragging it down until every intact frame looked twice as wide as normal.
  The more unusable frames a group contained, the more certainly its good frames
  were flagged. In one real case 18 cloud frames pulled the group median from 3.7
  to 1.4 and all 11 good frames were marked.
- **Calibration tooling measured differently than the app.** The headless scoring
  tool skipped GPU PSF fitting and plate-scale-aware apertures, so tuning was done
  against numbers the app never produced. Both now run the identical pipeline.

### Added

- **Physical plausibility limits for star measurements (Algorithm v35).** A star
  cannot be sharper than the atmosphere and your sampling allow. The app derives
  that limit for your setup from focal length and pixel size — a formula, not a
  lookup table, so it scales continuously from a small smart telescope to a long
  focal-length SCT — and discards anything below it as a measurement failure
  instead of treating it as an exceptionally sharp star. Calibrated so that no
  good frame across three very different telescopes is affected. Both limits are
  configurable rather than compiled in.

### Known limitations

- Detection of star trailing on fast optics remains the weakest area. Trailed
  frames on some setups measure nearly the same elongation as good ones, so a
  portion still passes. This is a measurement limitation, not a threshold that can
  be tuned, and is the next area of work.
- Sky gradients are not measured at all: the noise statistics are distribution
  measures without any spatial component, so a gradient does not show up in them.
  Gradients are usually correctable in processing, so this is low priority.

## [6.6.0] — 2026-07-29

**Fewer good frames wrongly flagged, plus a tool to build your own quality
calibration set.**

### Fixed

- **Auto-mark over-flagging of good frames (Algorithm v32).** Clean, good frames
  in a small per-night group were being demoted to the blue "uncertain" tier
  purely because the group happened to contain few frames — the two-pass
  night-grouping can split one filter's frames across nights, and a small night
  group tripped the "uncertain" rule even for frames sitting squarely in the good
  z-band. Measured on a curated multi-scope calibration set, this cut the
  good-frame false-alarm rate on clean nights from ~20% to ~5% (on one clean
  RC12 group, 6 wrongly-flagged frames → 0). Uncertainty is now about low quality
  confidence, not small sample size: the tier applies only to genuinely
  borderline frames, never to good ones. Catch rate for bad frames is unchanged.

### Added

- **Golden-Set curation tool.** Build a good/bad calibration set from inside the
  app instead of sorting folders by hand. Right-click frames → **Golden Set ▸**
  to tag them **Good** or a defect (Trailing / Cloud / Gradient / Defocus /
  Low SNR / Dark-Dome / Bad Star); an optional **GS** column shows the labels.
  Then **Export Golden Set…** (in the Advanced menu) copies the labeled frames —
  grouped by scoring group, good frames shared across the group — into a clean
  `<case>/good` + `<case>/PRE-DELETE` folder tree with a metrics manifest.
  Originals are only ever copied, never moved or deleted. **Golden Set Coverage…**
  shows how much material you have per group vs the recommended targets.
- **Headless scoring CLI + JSON-tunable thresholds (developer tooling, GitHub
  build).** The quality-scoring engine can now be driven from a command line to
  score any folder and report agreement against your golden set, with the
  decision thresholds externalized to a JSON config — the machinery behind the
  measured tuning above.

## [6.5.0] — 2026-06-25

**Dedicated "Change Filter" command — relabel a group of frames safely.**
A purpose-built way to change the filter of the highlighted files (e.g.
`Lextr → L`) without the footgun of a free-text rename.

### Added

- **Edit → Change Filter… (⌘⇧F).** For the highlighted files, sets the
  FITS/XISF `FILTER` header keyword to an exact new value **and** renames only
  the filter token in the filename. Enter the new filter (and, optionally,
  "only change files currently set to X" to safely touch a subset of a mixed
  selection), preview the before/after for every file, then apply.
- The filename edit is bounded to the filter token located by the NINA filename
  parser, so the rest of the name (LIGHT, exposure, gain, …) can never be
  corrupted by a too-broad search term. Files without a locatable token get a
  header-only change and keep their name untouched.
- Live preview, an Undo-last button, and full reuse of the proven batch-edit
  safety machinery: mandatory per-file backup, read-back verification of every
  header write, restore-from-backup on any failure, never aborts mid-batch, and
  refuses to overwrite an existing rename target.

### Changed

- Renaming a frame now preserves its already-measured metrics (the pixels are
  unchanged), so changing a filter label no longer drops a frame's quality
  score; scores are recomputed because filter drives grouping.

### Fixed

- Batch undo now keeps the backup folder when any file fails to restore — it
  never deletes the last copy of a file it couldn't put back.
- Header-only changes in subfolders now undo to their correct original path.
- The XISF temp file is cleaned up if an atomic rename fails.

## [6.4.1] — 2026-05-24

**Astrofile Locations window UI fix + MCP work paused as WIP.** Patch
release closing the v6.4.0 cycle.

### Fixed

- "Window → Astrofile Locations…" was rendering as a narrow strip that
  extended below the screen edge with no visible content. Root cause:
  `NSHostingView(rootView:)` derives its initial frame from SwiftUI's
  intrinsic content size before AppKit's `setContentSize` runs. The
  empty-state body had several `.fixedSize(horizontal: false, vertical: true)`
  Text views whose intrinsic width was minimal and intrinsic height
  was huge — so the window snapped to that pre-layout. Switched the
  panel to `NSHostingController` + a hard `.frame(width: 620, height: 480)`
  cap on the SwiftUI root, plus `isRestorable = false` to stop AppKit's
  state restoration from re-applying old huge frames.

### Note

MCP integration is paused as work-in-progress at the v6.4.x line. The
in-app HTTPS server + bundled stdio proxy work end-to-end with Claude
Desktop (DevID/GitHub build) and Claude Code (direct URL). Next
iteration will: (a) iterate on which MCP tools are most useful in
practice based on real Claude Desktop usage, (b) revisit the App Store
path once Apple ships either Claude-Desktop URL-config support or a
sandbox-compatible CLI helper story.

## [6.4.0] — 2026-05-24

**Bundled stdio→HTTPS proxy so Claude Desktop just works.** v6.3.0 shipped
an HTTPS MCP server inside the app and tried to wire Claude Desktop to it
via a `{"url": …}` config entry. That doesn't work — Claude Desktop
silently rejects URL entries in `claude_desktop_config.json` (only stdio
configs `{"command": …}` are accepted). v6.4.0 ships a tiny stdio↔HTTPS
proxy bundled inside `AstroBlinkV2.app/Contents/Helpers/AstroBlinkMCPProxy`.
The MCP Connector window now installs Claude Desktop to launch that
proxy, which forwards bytes to the in-app HTTPS server.
`kAlgorithmVersion` unchanged.

### Added

- **AstroBlinkMCPProxy** — ~120 LOC Swift CLI binary, bundled in
  `Contents/Helpers/`. Reads JSON-RPC lines from stdin, POSTs each to
  `https://127.0.0.1:8765/mcp` with the captured session ID, parses
  SSE `data:` frames out of the response, writes the JSON-RPC results
  back to stdout. Zero app state, just byte forwarding. Not sandboxed
  (sandbox needs an .app container; bare CLI children of Claude Desktop
  have none — AMFI rejects sandboxed standalone CLIs).
- "Install to Claude Desktop" in the MCP Connector window now copies a
  stdio-format config snippet to the clipboard AND opens the Claude
  config file in your default editor (TextEdit by default). Paste,
  save, restart Claude Desktop. The whole flow sidesteps the sandbox
  write-block on `~/Library/Application Support/Claude/`.

### Changed

- Two-section UI in MCP Connector: a Claude Desktop section (stdio
  proxy install) and a URL-aware client section (Claude Code, custom
  integrations) that still uses the certificate-trust flow from v6.3.0.
- README + CHANGELOG honest about which builds ship the proxy:
  GitHub-only. App Store users use Claude Desktop Settings → Connectors
  UI to add the URL directly, or use Claude Code.

### Why the proxy isn't in the App Store build

App Store distribution requires `app-sandbox=true` on every embedded
executable. A sandboxed CLI needs an .app container anchor; the kernel
(AMFI) rejects a bare sandboxed CLI launched as a child of an unrelated
app like Claude Desktop. So the proxy is included only in the Developer
ID / GitHub build via `SKIP_MCP_PROXY=0` (the App Store archive job
sets `SKIP_MCP_PROXY=1` to omit it). App Store users who want
AstroBlink↔Claude Desktop integration grab the notarized .zip from the
GitHub release (same bundle id, overrides the App Store install).

## [6.3.0] — 2026-05-24

**HTTPS for the in-app MCP server.** Claude Desktop refuses plain `http://`
URLs as a security policy, even for localhost. v6.3.0 generates a
self-signed TLS certificate at first launch and serves the MCP endpoint
over HTTPS at `https://127.0.0.1:8765/mcp`. The MCP Connector window now
has a "1. Install Certificate" button that adds the cert to the user's
login keychain and marks it trusted for SSL — one click, one keychain
prompt, no admin password, no Node, no `npx mcp-remote` proxy.
`kAlgorithmVersion` unchanged.

### Added

- `MCPCertificate.swift` — generates a P-256 EC key and a self-signed
  X.509 certificate via Apple's `swift-crypto` + `swift-certificates`
  packages. Valid 10 years, with SAN entries for `localhost` and
  `127.0.0.1`. Persists to `~/Library/Containers/<id>/.../Application
  Support/AstroBlinkV2/mcp-tls/{cert,key}.pem` with 0600 perms on the key.
- NIOSSL wired into the NIO HTTP1 pipeline as the first handler, so the
  server speaks TLS over the same `127.0.0.1:8765` socket.
- MCP Connector "1. Install Certificate" button calls
  `SecItemAdd` + `SecTrustSettingsSetTrustSettings(.user)`. The
  `.user` domain avoids the admin password prompt. macOS shows a single
  keychain access prompt the first time and never again.
- Live preflight in MCP Connector shows three traffic-light rows: server
  running, certificate trusted, Claude Desktop installed.

### Changed

- Claude config snippet format: `{"url": "https://127.0.0.1:8765/mcp"}`
  (scheme is now `https`, not `http`).
- "Test Connection" button is disabled until the certificate has been
  installed, so users don't see a confusing TLS handshake failure.

### Migration

- No user action besides clicking "1. Install Certificate" once in the MCP
  Connector window. Existing `mcpServers.astroblink` entries that still
  point at `http://…` are overwritten with the HTTPS URL on next "Install
  to Claude Desktop" click.
- The `mcp_command_status` v10 migration table remains unused.

## [6.2.0] — 2026-05-23

**MCP architecture refactor — in-app HTTP server instead of bundled helper.**
Same 13 tools, same one-click installer, but the entire MCP server now runs
inside `AstroBlinkV2.app` itself on `http://127.0.0.1:8765/mcp`. The
v6.1.0 helper binary, postBuildScript embedding, URL-scheme `scan`/`mark-garbage`
verbs, and `mcp_command_status` polling table are all gone. Result: same
feature works identically in the App Store version (just needs the
`network.server` entitlement). `kAlgorithmVersion` unchanged.

### Added

- In-process `MCPHTTPServer` based on swift-nio HTTP1 + the official
  `mcp-swift-sdk`'s `StatefulHTTPServerTransport`. Auto-binds to the first
  free port starting at 8765.
- MCP Connector window now shows the running endpoint URL (live-polled
  until the server is ready) and has a "Test Connection" button that
  probes the running server with an `initialize` round-trip.
- `network.server` entitlement on the main app target so a sandboxed App
  Store build can also listen on `localhost`.

### Changed

- Tool handlers call `FrameHistoryDatabase.shared`, `AstroRootStore.shared`,
  `ArchiveScanner.shared`, and the active `TriageViewModel` directly,
  via `MCPViewModelBridge`. No URL-scheme indirection, no status-table
  polling. `scan_for_new_frames` is a regular `async` function that
  awaits `ArchiveScanner.isScanning == false`.
- Claude config snippet format: `{"url": "http://127.0.0.1:8765/mcp"}`
  instead of `{"command": "/path/to/binary"}`. Both Claude Desktop (recent
  versions) and Claude Code accept this form.

### Removed

- `AstroBlinkMCPServer` standalone executable target (and the `MCPServer/`
  directory).
- `Embed AstroBlinkMCPServer` postBuildScript and the `SKIP_MCP_HELPER`
  build-time switch.
- `astroblink://scan` and `astroblink://mark-garbage` URL verbs.
- `MCPCommandRunner.swift`, `MCPCommandStatus.swift`, the
  `saveMCPCommandStatus` / `updateMCPProgress` DB helpers.

### Migration

- No user action required. The v10 schema migration's `mcp_command_status`
  table is still present (unused now) — left in place to avoid an
  immediate v11 migration. A future cleanup can drop it.
- Previously-installed Claude Desktop configs that point at the old
  helper-binary path still exist but are inert. Re-run "Install to Claude
  Desktop" from the MCP Connector window to overwrite with the URL.

## [6.1.0] — 2026-05-23

**MCP Integration — drive AstroBlink from Claude Desktop / Claude Code.**
AstroBlink now ships an embedded [Model Context Protocol](https://modelcontextprotocol.io)
helper (`AstroBlinkMCPServer`) so an external LLM client can query your
entire frame history and trigger headless scans by name. Pure addition —
no scoring changes, `kAlgorithmVersion` unchanged.

### Added

- **`AstroBlinkMCPServer` CLI helper** bundled inside the .app at
  `Contents/Helpers/AstroBlinkMCPServer`. Built as a separate Swift
  executable target using the official `mcp-swift-sdk 0.12`, automatically
  re-signed during the app's build.
- **13 MCP tools** exposed over stdio JSON-RPC:
  - Read-only (FrameHistory SQLite, no app needed): `list_setups`,
    `list_astro_roots`, `list_nights`, `night_summary`, `recent_sessions`,
    `target_integration`, `frames`, `setup_summary`, `quality_summary`,
    `filter_advice`.
  - App-delegating (via `astroblink://` URL scheme): `scan_for_new_frames`,
    `mark_auto_garbage_for_predelete`. Move-to-PRE-DELETE stays user-driven
    (Cmd+Backspace) — no silent deletion.
  - Health: `ping`.
- **"Window → Astrofile Locations…"** — register default folders (NAS
  roots, local archives) with security-scoped bookmarks and an optional
  setup tag (e.g. `RC12`) so MCP queries can resolve human-friendly names.
- **"Window → MCP Connector (Claude)…"** — one-click installer that
  patches Claude Desktop's `claude_desktop_config.json` to register the
  embedded helper. Existing config is preserved; a timestamped `.bak`
  file is written before any change.
- **Database v10 migration** adds two tables:
  - `astro_root` — persistent default folders with security-scoped bookmarks.
  - `mcp_command_status` — async rendezvous table for URL-scheme commands.

### Changed

- `astroblink://` URL scheme now handles three verbs: `open` (existing),
  `scan` (new), `mark-garbage` (new). Each new verb inserts a status row
  and dispatches via NotificationCenter to `MCPCommandRunner`.

### Privacy

- Everything runs locally. The MCP helper is just a subprocess Claude
  Desktop launches and talks to over stdin/stdout. No network listener,
  no remote tunneling.

## [6.0.4] — 2026-05-11

**Stage 1.5 P90 outlier clamp + AIsaac verdict-column context fix.**
Two surgical fixes from one user investigation into why a "normal-
looking" frame (`Stars Z +0.84 σ`, `combinedZ -0.35 σ`) was marked
Trash with the contradictory verdict "star count far below norm". The
investigation surfaced two independent root causes — one a scoring
edge-case, one a long-standing context bug — both fixed here.
`kAlgorithmVersion` bumps 29 → 30.

### Fixed

- **Stage 1.5 session-sanity `P90` is no longer hijackable by a single
  outlier** (algorithm v30). The pool's "best decile" benchmark for
  star count and SNR is now `min(P90_raw, 2.5 × median)`. A single
  anomalous frame (e.g. one 4928-star detection burst in a pool whose
  peers measure 900-1200 stars) used to single-handedly define the
  benchmark, dragging the "far below norm" threshold up to ~2000 stars
  and false-flagging every normal frame. Combined with even moderate
  trailing on the same frame, the 2-flag rule fired and demoted
  typical frames to Trash. The clamp is a no-op when no outlier is
  present (the common case), so the vast majority of sessions are
  unchanged. P10 metrics (FWHM / Ecc / Trailing) deliberately stay
  unclamped — their symmetric failure mode hasn't been observed in
  practice and Trailing already has an absolute floor.
- **AIsaac per-frame context now surfaces Stage 1.5 / 1.5b / 4
  verdict text.** The per-frame data table the LLM reads previously
  emitted only Stage 1 hard-garbage rule names in its `reason`
  column. Frames demoted by session sanity, historical baseline, or
  rescued at Stage 4 reached AIsaac with `reason = ""` — so when a
  user asked "why is this trash" AIsaac would speculate, occasionally
  contradict itself, and once recommended pressing **A** (Disagree)
  on a frame whose `trailingZ` was at the +3.0 σ cap. The column is
  now renamed `verdict` and falls back to
  `QualityBreakdown.reasoningText` when no Stage 1 rule fired. The
  Stage 1.5 prompt section directs AIsaac to quote the verdict
  verbatim instead of guessing from z-scores. UI/context only — no
  scoring impact.

### Validation

- 305 tests across all suites, 0 failures.
- New regression `testSessionSanity_starCountOutlierDoesNotInflateP90`
  captures the exact failure mode — 16 pool frames, one with 4928
  stars. Asserts no normal frame carries the "star count" Stage 1.5
  flag.
- Marathon `testAnalyzeAllSetups` re-runs the full 7-setup,
  1638-frame curated corpus through the v30 pipeline. No regression.
- `testM82_JanuaryFramesMustNotBeGood` still flags the uniformly-bad
  January M82 night correctly (those frames fail on FWHM + trailing +
  chain, not on the clamped metrics).

## [6.0.3] — 2026-05-11

**OSC measurement overhaul + delivery-race fix.** Five fixes that
together recover HFR / FWHM measurement on fast-optics OSC sessions
(RASA / Hyperstar / RedCat at long exposures) and stop the 35-50
silently-unrated-frames-per-session pattern that was visible on every
multi-night OSC load. `kAlgorithmVersion` bumps 27 → 29.

### Fixed

- **Page Up / Page Down now page** through the file list one viewport
  at a time (was: jump to first / last). `Home` and `End` keep the
  jump-to-end behaviour. Docs in `CLAUDE.md`, `README`, and
  `wiki/Keyboard-Shortcuts.md` updated to match.
- **OSC star metrics always debayer for measurement** (algorithm v28).
  When display debayer was off and `BAYERPAT` was known, HFR / FWHM
  ran on the raw Bayer mosaic — the radius-10-pixel aperture saw
  R/G/G/B striation, the Gaussian fit assumes a smooth PSF, and the
  measurement collapsed to the all-zero partial-metrics sentinel
  ("!" in every HFR cell). Measurement now uses a separate always-
  debayered buffer; display still honours the user toggle. Reuses
  the display buffer when display debayer is already on (zero extra
  GPU cost).
- **Per-frame measurement channel pick** (algorithm v28). Was
  hardcoded to green (channel 1) on debayered OSC. Fine for broadband
  but wrong for narrowband (Lextr / L-eXtreme / Optolong / SHO duo-
  band) where stellar continuum lands in red. New
  `bestMeasurementChannel` picks per-frame by counting bright pixels
  on a 5 % subsample — filter-agnostic, no FILTER-header parsing.
- **Annular HFR / FWHM for saturated-core stars** (algorithm v29).
  On RASA f/2.2 + 300 s, dozens of bright stars saturate per frame.
  `computeHFR`'s flat-topped saturated core inflated the cumulative
  flux at small radii and returned HFR < 0.5, failing the lower-bound
  check; `computeFWHMGaussian` admitted the flat top and the linear
  log(I) vs r² fit collapsed. Both calculators now accept a
  `skipSaturatedCore` flag and integrate only the unsaturated wings
  when the star peak is within 5000 ADU of the saturation ceiling
  (the same "isBright" test the shape calculator was already using).
  `computeFWHMGaussian` additionally tightens its upper inclusion
  bound from `peakValue × 1.1` to `peakValue × 0.99` so saturated
  pixels never enter the fit even when `skipSaturatedCore` is false.
- **`filterStars` relaxed saturation cut** (algorithm v29). Was 98 %,
  now 99.5 % (matches `filterStarsForShape`). Bright stars with one
  or two saturated central pixels but clean wings now enter the
  measurement set — the annular calculators handle them correctly.
  The redundant 5×5 / 98 % full-res re-filter at the top of `measure`
  is gone.
- **GPU star-detection cap bumped 200 → 1000.** On Lextr OSC at
  300 s the brightest 200 are commonly all saturated; `filterStars`'
  3×3 patch then rejected every one of them and the candidate pool
  collapsed to zero. 1000 keeps brightness-priority sorting but adds
  800 mid-brightness candidates so unsaturated stars always survive.
  The GPU candidate buffer already holds 16 384, no resource
  constraint.
- **Half-measured frames re-analyse on resume** (`needsAnalysis &&` →
  `||` in both local and NAS prefetch paths). Was: if a frame had
  noise stats but not star metrics (or vice versa), it was excluded
  from re-analysis on the next prefetch and stayed half-measured
  forever. Now any frame missing EITHER metric goes through the full
  pipeline again.
- **Sort-in-place preserves concurrent metric callbacks.**
  `TriageViewModel.applySortDescriptors` was capturing `images` into
  a snapshot, sorting it locally, then async-dispatching
  `self.images = sortedImages`. Any prefetch callback that wrote to
  `self.images[idx]` between the snapshot capture and the dispatch
  execution was silently overwritten by the stale snapshot — leaving
  35-50 frames per OSC session permanently unrated. Sort now happens
  in place on the deferred dispatch tick; concurrent writes survive.
- **Metric callbacks land across `invalidateAll`.** Both the priority-
  queue and bg-queue MainActor delivery tasks guarded ALL post-work
  side effects behind `sessionGeneration == workerGeneration`. When
  header enrichment detected OSC and called `invalidateAll()` mid-
  load (gen bumps 0 → 1 → 2 → 3 on a typical OSC open), every worker
  that finished AFTER the bump lost its metric callbacks. The
  generation guard now only gates session-coupled state (preview
  storage, `onProgress`, priority-ready notification); metric
  callbacks are URL-keyed and harmless on a mismatch, so they land
  regardless.

### Algorithm version

- `kAlgorithmVersion` 27 → 29. Frame History DB records scored at
  versions ≤ 28 with `medianHFR == 0 && medianFWHM == 0 &&
  totalStarCount > 0` are stale candidates for re-analysis. The
  existing stale-record detection surfaces them on next session
  load.

### Compatibility

- Built against the **macOS 26 (Tahoe) SDK in Xcode 26.3**. Deployment
  target stays macOS 14.

## [6.0.2] — 2026-05-09

Stability triple. Three independent fixes — pure logic, no scoring
change, `kAlgorithmVersion` stays 27.

### Fixed

- **LightspeedStacker abort on fast-GPU dispatches.** The per-frame
  Metal command buffer in `QuickStackEngineV2` had `addCompletedHandler`
  attached *after* `commit()`. On fast frames the buffer could finish
  first, and Metal aborts the process with "Completion handler added
  after command buffer completed". Reproduced as ~5 % of frames
  crashing during a 200-frame stack. Handler is now attached before
  commit; behaviour identical, no race.
- **NAS-folder open trapped on macOS 15.7+.** `MainActor.assumeIsolated`
  was being called from `DispatchQueue.concurrentPerform` workers in
  the prefetch pool — the strict-concurrency suppression that silenced
  a Swift 6 warning aborts the process at runtime under the new
  enforcement. Cancellation reads now go through nonisolated,
  lock-protected accessors on `TriageViewModel`; the worker pool no
  longer touches `MainActor` at all.
- **NAS sessions left frames "Quality Assessment Incomplete"
  indefinitely.** The local-prefetch pipeline already had a debouncer
  hook for late-arriving Stars / FWHM / SNR / HFR measurements, but
  the parallel NAS-prefetch callbacks were never wired to it. Frames
  whose measurements arrived after the post-header recompute never got
  a final score on slow shares. Both `onNoiseStats` and
  `onStarMetrics` in the NAS path now request a debounced rescore
  (1.5 s quiescence, no-op while bulk caching), and an end-of-cache
  safety net catches anything that landed during the suppression
  window. New `[Bench] LOAD READY (NAS)` log line mirrors the local
  one.

### Compatibility

- Built against the **macOS 26 (Tahoe) SDK in Xcode 26.3**. Deployment
  target stays macOS 14. Build is warning-clean under the new SDK.

## [6.0.1] — 2026-05-05

Stability point release. No new features, no scoring changes, no
`kAlgorithmVersion` bump.

### Fixed

- **NAS-load hang on Xcode 26 / Swift 6.1**. A `nonisolated(unsafe)`
  buffer alias introduced during the strict-concurrency wave silently
  dropped WCS header writes on the new toolchain. Symptoms: every frame
  ended up with `nil` plate-solve fields, the prefetch pipeline could
  not skip star matching, the resulting MainActor Task storm starved
  SwiftUI, and the app beachballed mid-load on NAS folders > 500 frames.
  Reverted to the pre-Wave-3 form (`5b60a6f`).
- **SwiftUI "Publishing changes from within view updates" warning storm**
  cleared on two more emitters: `FileListView.updateNSView` flag resets
  (`288c6ad`) and the `applySortDescriptors` write set (`a14491c`). Both
  are routed through `DispatchQueue.main.async` so the on-screen state
  matches within the same tick while the @Published assignment lands on
  the next runloop turn.
- **`SystemStats` no-op when value unchanged** (`db9b695`). The 2-second
  stats timer was firing `objectWillChange` on every tick — 1,800
  rebuilds per hour even when neither memory nor core count had moved.
  `SystemStats` is now `Equatable` and the assignment is value-guarded;
  idle apps emit zero updates from this path.

### Changed

- **AIsaac sees the community-baseline summary** in its system prompt
  (`1dd59b9`). Lets the assistant compare your frame's metrics against
  what other equipment-matched users typically achieve.

### Compatibility

- Built against the **macOS 26 (Tahoe) SDK in Xcode 26.3**. Deployment
  target stays macOS 14. Build is warning-clean under the new SDK.

## [6.0.0] — 2026-05-03

### Privacy & Security

- **PRIVACY.md fully rewritten** to match what the app actually sends. Adds explicit sections for anonymous telemetry (default-on, opt-out), approximate location from FITS `SITELAT`/`SITELONG` rounded to 0.1°, in-app email collection for entitlements, and curated-frame uploads that include equipment metadata. Region corrected from US to EU (Supabase project lives in `eu-west-1`/Ireland; Anthropic stays US).
- **Onboarding screen now discloses telemetry** with an inline opt-out checkbox above "Get Started" and an info button linking to PRIVACY.md. The Settings → Community Learning toggle stays the long-term control.
- **Status-bar Community Learning tooltip** corrected — it previously claimed "no equipment names" which contradicted the curated_frames pipeline. Tooltip now matches PRIVACY.md.
- **Supabase RLS hardened.** Five `admin_*` SECURITY DEFINER functions had `EXECUTE` granted to anon/authenticated/PUBLIC and could be called by anyone holding the public anon key — including `admin_delete_by_machine` and `admin_delete_by_setup`, which would have let any client wipe other users' data. All `EXECUTE` grants revoked except `service_role`. Nine `public.*` functions had their `search_path` pinned to `public, pg_temp` as defense in depth.
- **`curated_frames` and `message_interactions` UPDATE policies** tightened from `USING (true) WITH CHECK (true)` to require `machine_hash = request.headers ->> 'x-device-id'`. The client now auto-injects that header through `SupabaseClient.makeRequest`.
- **`message_interactions` schema fix**: missing `UNIQUE (message_id, machine_hash)` constraint added so the existing `Prefer: resolution=merge-duplicates` UPSERT actually merges instead of accumulating duplicates. Existing duplicate rows de-duplicated as part of the migration.
- **`curated_frames.rated_at` trigger** added so re-rating a frame refreshes the timestamp instead of keeping the original INSERT time.
- **`AIsaac Profile → Export (JSON) / Delete`** in Window → Advanced → AIsaac Profile menu. Save panel for export, confirmation alert for delete; both local and iCloud copies are removed.

### Robustness

- **`FrameHistoryDatabase` no longer hard-fails on a corrupt SQLite file.** The bad file is renamed to `FrameHistory.corrupt-<timestamp>.sqlite` (kept for manual recovery), a fresh empty DB is created, and a `Notification.Name.frameHistoryDidImport` posts so the UI can show a notice. If even fresh creation fails, falls back to in-memory so the app at least starts.
- **`ImageDecoder` rejects pathological dimensions** before allocation. 200 MP cap covers any astro camera (ASI6200MM ≈ 62 MP) with headroom; the division-form bound check avoids overflow during the check itself. Manipulated FITS that previously could trigger huge allocations now produce a clean error.
- **Force-unwrap cleanup** in `FrameHistoryDatabase`, `SessionCache`, `TargetCatalogService`, `TriageViewModel` (video export), `KeyboardHandler`. Sandbox-edge-case fallbacks added where the OS could in principle return nil; pixel-buffer force-unwrap during MOV export now drops the frame and continues instead of crashing.
- **`PrefetchCache` session-generation guard.** Workers from a previous session that complete after `clear()` / `invalidateAll()` no longer pollute the freshly-cleared cache with stale entries.
- **`SessionCache.cleanupAllCaches()`** now preserves named sibling caches (e.g. `dss_thumbnails/` is supposed to live across launches). Previously it nuked the entire `~/Library/Caches/AstroBlinkV2/` on quit, defeating the "download once, cache forever" design of the DSS thumbnail cache.

### Code organization

Roughly 4 000 lines of single-file monoliths split into focused, testable units. Behaviour identical, file count up, mental model down.

| File | Before | After | New companions |
|---|---|---|---|
| `AstroTriageApp.swift` | 1934 | 512 | OnboardingView, AboutWindow, HelpWindow |
| `FileListView.swift` | 1512 | 393 | FileListView+Coordinator |
| `FrameHistoryWindow.swift` | 1666 | 667 | FrameHistoryChartTheme + 7 chart structs (SessionScore, Efficiency, EquipmentHealth, Conditions, TargetProgress, SetupComparison, Metrics) |
| `QuickStackWindow.swift` | 1704 | 835 | StackResultView, ImagePreviewWindow |
| `TargetDatabaseWindow.swift` | 2088 | 1300 | TargetDetailView, DSSThumbnailCache |
| `ContentView.swift` | 1977 | 1223 | ContentViewSupport |
| `FrameHistoryDatabase.swift` | 1338 | 1154 | FrameHistoryMigrations |

Side benefit: each Frame History chart now owns its own hover state. Hovering one chart no longer paints the rule mark on all others.

`SupabaseClient.swift` introduced as a single point of truth for URL building, header setup, and the `X-Device-Id` injection. Forty-four direct `BenchmarkConfig.supabaseURL` / `.supabaseAnonKey` references across ten services migrated to the helper. `PlaybackController.swift` extracted as the first slice of the eventual `TriageViewModel` split (auto-blink timer + index iteration); behaviour identical, owner unchanged.

### Fixed

- **Coffee dialog timing**: now fires 120s after session-load instead of 2s. The 2s slot is still used by the App-Store review prompt; the two are mutually exclusive on a given session.

### Notes

- `kAlgorithmVersion` is **unchanged** — no quality / scoring logic was touched. Frame History DB records remain compatible.
- Six Supabase migrations applied during this release cycle: `revoke_admin_function_grants`, `revoke_admin_function_grants_from_public`, `pin_function_search_paths`, `tighten_per_machine_update_policies`, `curated_frames_bump_rated_at_on_update`, `message_interactions_unique_on_message_machine`. All live and verified against EU prod.

---

## [5.29.0] — 2026-05-03

### Added
- **Lightspeed Stacker BETA notice** — the stacker progress panel now shows a "BETA: LightspeedStacker" title and a red one-liner ("Quick preview only — not a replacement for professional stacking, WBPP, PixInsight, etc."). Sets correct expectations: this is fast, no rejection beyond min/max + WCS/triangle alignment, no proper calibration — *not* a full integration tool.
- **"Buy me a coffee" support dialog** — friendly, non-invasive ask that appears once between every 10–100 sessions. Small circular portrait of the developer + first-person copy + a triple-sized centered ☕ above the buttons. Three actions: **Yes, sure!** opens `buymeacoffee.com/joergsflow` and never prompts again. **Maybe later** snoozes 2 sessions. **No thanks** snoozes ~50–60 sessions. Honors night mode. Default action = Return; Esc = No.
- New persisted keys `coffeeNextPromptAt` / `coffeeThanked` in `AppSettings`. First scheduling picks a random offset in `[10, 100]` from the current `sessionCount` so the prompt doesn't fire on a fresh install and isn't predictable.

### Fixed
- **App Store review (and now coffee) prompt missed two of three load paths.** `checkForReviewPrompt()` was only called from `loadSession(url:)` (single-folder picker), so users who opened individual FITS/XISF files via Cmd+O (`loadFiles`) or selected multiple folders (`loadMultipleFolders`) never got their `sessionCount` incremented and never saw the review prompt. Wired into all three paths so the counter is consistent regardless of how a session was opened.

### Notes
- No quality/scoring logic touched in this release; `kAlgorithmVersion` is **unchanged**. Frame History DB records remain compatible.

---

## [5.28.0] — 2026-04-22

### Auto-Rotate Pipeline Overhaul

A full rework of the meridian-flip / cross-session orientation system after an empirical survey of the 6 210-frame local Frame History DB exposed multiple failure modes that only appear on multi-setup, multi-session targets.

**Data survey** (findings that drove the rework):
- 20.8 % of frames have neither PIERSIDE nor rotator angle in headers (mostly RASA setups).
- Many targets (Cosmic Horseshoe, M81, …) show 7–13 distinct rotator positions across sessions — reflecting manual recalibrations / home-resets / camera re-mounts that invalidate naïve rotator-delta math.
- Plate solvers occasionally lock onto 90°-rotated false solutions on repetitive star fields; those WCS rotations propagate into the display transform without validation.
- Triangle-based star matching can return a spurious near-identity match for ALL frames of a rotation-invariant target, bypassing the header-based flip detection.

**Changes**:

- **Rotator-fallback removed from `applyWCSAlignment`.** Previously ~80 % of non-WCS frames got an `alignmentTransform` synthesised purely from `rotator_frame − rotator_ref`, which silently overrode every other signal (headers, fingerprint, star match). Cross-session rotator deltas are not reliable; non-WCS frames now fall cleanly through to the header/fingerprint pipeline.
- **`OrientationFingerprint` — 32×32 pixel signature** per frame, computed during prefetch (< 1 ms), stored on `ImageEntry` (transient / session-scoped). Each cell = max pixel vs. global median, quantised to 0…255 — immune to filter / gain / exposure shifts. Added as signal 3 in `shouldRotateForMeridian` (after PIERSIDE and star centroid) and as an independent veto for bad WCS transforms in `updateMeridianRotation`.
- **Unified reference selection**: `applyWCSAlignment` now overwrites `targetOrientationRefs` with its own WCS-picked reference frame (smart median-CRVAL pick). Previously the header path and the WCS path used different reference frames of the same target, causing WCS-aligned frames and PIERSIDE-flipped frames to render in different orientations.
- **Plate-solve rotational sanity check**: inside `applyWCSAlignment`, when frame and reference are in the same observing night + same telescope + same rotator angle (Δ < 5°), any WCS-implied rotation ≥ 45° is treated as a plate-solve false solution and discarded.
- **Transform-vs-fingerprint veto in `updateMeridianRotation`**: if the alignment transform has a rotation ≥ 45° BUT the pixel fingerprint says the frame and reference are a 180° mirror, the transform's rotation is wrong (typically a 90°-off plate solve); a clean 180° flip from the header angle is applied instead.
- **Per-setup orientation grouping**: `canonicalTargetKey` now combines `target | telescope | focalLength | camera` so each physical rig has its own internally-consistent orientation group. Each setup has its own rotator-encoder zero and its own WCS solve quality; merging setups into one group forces the auto-rotate logic to compare structurally-different signals. Cross-setup alignment is a future feature (would require per-setup rotation offsets).
- **Rotator-only header math dropped**: `headerRotationDeg` now uses only WCS-rotation diff and PIERSIDE binary flip (180°), no longer composes `pier_flip + rotator_delta` because cross-session rotator recalibrations routinely invalidate the rotator contribution.

### Known Trade-off
- **Cross-setup blinking** (e.g. same target captured with two different focal lengths) will render each setup in its own orientation. Within a setup everything is aligned. Mathematically there's no signal to resolve cross-setup orientation without WCS on both sides, and in the local corpus roughly 73 % of frames have no WCS.

---

## [5.27.0] — 2026-04-22

### Fixed
- **Header-vs-Transform Conflict on Rotation-Invariant Star Fields** — when a frame had clear header evidence of a meridian flip (PIERSIDE differs from the per-target reference, or ROTATOR / WCS rotation ≥ 90°), but the star-matching aligner happened to land on a spurious near-identity match (which can happen on rotation-invariant fields — galaxies, rich uniform backgrounds — because triangle ratios are rotation invariant), the transform overrode the header decision and the frame rendered un-flipped. The fix: when a valid per-frame `alignmentTransform` exists we first extract its rotation (`atan2(c, a)` on the 2×2 block) and cross-check against `shouldRotateForMeridian(entry)`. If the headers say flip but the transform's rotation magnitude is below 135° (i.e. the matcher didn't find a rotation consistent with the physical pier flip), we discard the transform and fall back to a clean 180° flip. When headers and transform agree — or when no header signal exists — the transform still wins (it gives sub-pixel alignment). Addresses concrete case reported on 2025-04 NINA sessions with RC12 + ASI6200MM + Pegasus rotator where PIERSIDE East vs West frames rendered inconsistently.

### Added
- **Centroid-Mirror Flip Detection** — new 4th signal in the auto-rotate OR chain. Catches meridian flips when **all** of PIERSIDE, ROTATOR, WCS rotation, and star-matching alignment are silent or fail (common on captures without a plate solver, where the rotator physically didn't move, or on setups that don't log PIERSIDE at all). A 180° rotation maps the reference's star-distribution centroid `(cx, cy)` to `(W-cx, H-cy)`. When the frame's centroid is at least 2× closer to the mirrored position than to the original — and the reference is clearly off-center (≥ 8% of each sensor dim from image center, so symmetric fields don't trigger) — a flip is declared. The 2× margin keeps ordinary dithers and pointing drift from triggering false positives. Implementation is unweighted mean of detected star positions from `starDetails`; runs on the same StarMetricsCalculator output already computed during prefetch, so no new compute cost.

---

## [5.26.3] — 2026-04-22

### Fixed
- **Overlay mini-map rendered as a pink box** — the floating viewer overlay's mini-map thumbnail showed a flat magenta/pink rectangle on OSC *and* monochrome frames instead of a downsampled image preview. Two causes: (1) the v5.26.1/v5.26.2 readback path routed through `CIImage` → `CIContext.render(_:to:...)`, which reinterpreted the source texture's color space and alpha in ways that diverged from the main viewer's pixel output; (2) the CGImage was built with `CGImageAlphaInfo.premultipliedFirst`, so when the main-viewer pipeline left the alpha channel undefined (CAMetalLayer is opaque, so the display discards alpha) the CG de-premultiply step produced the classic pink/magenta artifact. The thumbnail path now renders the source texture directly through Metal's existing `quad_vertex` / `quad_fragment` pipeline — bit-identical to the main viewer — into a small `.private` intermediate, blits that intermediate into a `.shared` linear `MTLBuffer` as before, and builds the CGImage with `CGImageAlphaInfo.noneSkipFirst` so the alpha byte is ignored entirely. Colors on the mini-map now match what the user is actually looking at, for both OSC (post-debayer RGB) and mono sources. No CoreImage dependency on the thumbnail path.

---

## [5.26.2] — 2026-04-18

### Fixed
- **Overlay Thumbnail SIGSEGV after long idle** — The viewer overlay's mini-map crashed the app (`EXC_BAD_ACCESS` / `KERN_INVALID_ADDRESS` inside `agxsTwiddleAddressCommon` on Apple M2) whenever SwiftUI fired an `updateNSView` against a `.storageMode = .private` tile-swizzled display texture — most visibly after the app had been idle for several hours and macOS re-drove the window on wake. The v5.26.1 CoreImage fallback turned out not to help: `CIImage(mtlTexture:)` + `CIContext.createCGImage(...)` still ends up calling `MTLTexture.getBytes` internally on the private texture, tripping the same AGX detiler bug. The thumbnail path now routes through a CoreImage downsample into a small `.private` intermediate, then **blits that intermediate into a `.shared` `MTLBuffer`** (row-major linear by definition). The CGImage is built from the buffer — `getBytes` is never called on a tile-swizzled texture. Side benefit: the intermediate is allocated at thumbnail size (~200 px longest side) instead of full sensor resolution, so the CGImage is no longer a 200 MB+ transient allocation on high-resolution sensors.

---

## [5.26.1] — 2026-04-18

### Added
- **Floating Image Overlay** — Top-left overlay on the image viewer with four pieces stacked vertically: large filter letter (Ha / L / OIII / …), capture time + observing-night date, a 5%-size mini-map of the full image, and the current 1-3 star rating (1★ = outline, 2/3★ = filled; all monochrome white). Anchored in viewport space so it stays pinned during zoom and pan. Default on for new installs (persisted via AppSettings + iCloud); toggle with ⌘⇧O or View → Show Image Overlay. Auto-enabled on entering Blind Curation, restored to prior state on exit.
- **Live Viewport Indicator** — A thin white dashed rectangle (2pt dashes, 1pt gaps) on the mini-map tracks the currently-visible sub-region of the full image in real time while you zoom and pan the main viewer. Hides automatically when the whole image fits (no cropping). Works with click-drag zoom, ⌥-drag pan, and scroll-wheel pan.

### Fixed
- **Mini-map thumbnail SIGSEGV on AGX** — The direct `MTLTexture.getBytes` readback path crashed inside `agxsTwiddleAddressCommon` when the display texture used a GPU-private tile-swizzled layout. Thumbnail generation now goes through CoreImage (`CIImage` + `CIContext.createCGImage`) which handles storage-mode translation and detiling internally.
- **Viewport indicator Y sign / pan lag** — Initial implementation used the wrong sign for Y (indicator showed a position above the actual visible region) and only refreshed on zoom, not on pan or scroll. Both are now corrected: viewport center derives from `renderQuad`'s NDC convention (panOffset.y is negated in NDC, so both X and Y use `0.5 - panOffset/(imgDim·effScale)`), and the pan-drag and scroll-wheel paths now refresh the indicator live.

---

## [5.26.0] — 2026-04-18

### Fixed
- **Stage 1.5 Severe-FWHM False Positives (Algorithm v23)** — The Stage 1.5 session-sanity check's single-flag "severe FWHM" demote path has been removed after empirical validation against 4540 user-rated frames from the Frame History DB. That path uniquely fired on frames where FWHM was the only flag at ~34% precision — 65 false positives for every 33 true catches. Genuinely bad frames still fail multiple metrics simultaneously and are caught by the 2-flag rule. Net impact: +32 frames correctly classified on the curated set; the biggest wins expected on broadband sessions with moderate-seeing nights that previously got over-aggressively demoted.
- **Stage 4 FWHM-Rescue Preserves Session-Sanity Reasons** — When a frame demoted by Stage 1.5 or Stage 1.5b (historical baseline) has FWHM within the good-frame 90th percentile and gets rescued back to borderline, the original `sessionSanityReasons` and `historicalBaselineReasons` now carry through to the new breakdown. The recommendation label renders "REVIEW — <reason>" so the user still sees why the frame was originally flagged. Previously the reasons were silently dropped during the rescue's breakdown reconstruction.
- **Uncertain Tier Reasoning Coherence** — When the small-group uncertain override flips a rescued frame from `.good`/`.borderline` to `.uncertain`, the tooltip now reads "Small group — low confidence" instead of the stale rescue narrative ("FWHM and noise within group norm" etc.). Cosmetic but noticeable in tooltips and Autopilot decisions.
- **Isolated-Frame Silent Drop** — A frame that passed the measurement guard but couldn't produce any z-score (e.g. the only measured frame in a 6-frame group — `zscores()` needs ≥2 values) was silently dropped from the scoring result. No quality icon, no tooltip, no downstream stage saw it. Now produces an uncertain breakdown with explicit "No comparable frames in group — metrics unmeasured or isolated" reasoning.

### Changed
- **Stage 3 Rescue Rule Discrimination** — Rescue Rule A (`fwhmOK && noiseOK && trailingOK` → good) now additionally requires the star count to be within normal range, so Rule B (star-dip rescue) can own the "Star count dip with normal FWHM — likely transient event" narrative. Tier outcome is identical (both rules → `.good`); reasoning text is now more accurate for the ~63 frames per curated session where stars dropped but other metrics stayed fine.
- **Algorithm Version Documentation** — Added inline code comments documenting empirically-validated intentional behavior at four sites: per-night overwrite of combined-pass breakdowns, P90/P10 small-array index convention in Rule 1c and Stage 1.5, Rule 7b `starWeight > 0` guard, and Rule 8's raw-MAD threshold. These are changes that a static review might want to "fix" but empirical data shows they are net-correct — the comments prevent future reviewers from re-deriving the evidence.
- **QualityEstimator Header Comment** — Top-of-file pipeline description now lists the full execution order (stages 1, 1.5, 1.5b, 2, 3, 4 + side-lanes) instead of only stages 1, 1.5, 2.

### Added
- **Quality Pipeline Review Document** — `wiki/quality-pipeline-review-2026-04-18.md` captures the full 10-finding code review, empirical validation methodology (4540-frame confusion matrix: 22.1% FP rate + 19.1% FN rate at v22 entry), per-finding decision rationale, and a 5-step re-review checklist for future reviewers. Includes documentation of three findings explicitly rejected as empirically net-negative (per-night overwrite, P90 small-array indexing, Rule 7b bimodal guard) with the numbers that justify keeping current behavior.
- **4 Regression Tests** — New tests in `QualityEstimatorTests.swift` guarding the v23 changes: single-FWHM-flag-does-not-demote, Stage-4-preserves-sanity-reasons, uncertain-reasoning-coherence, wSum==0-produces-uncertain-not-silent-drop.

---

## [5.25.2] — 2026-04-17

### Fixed
- **Mixed-sensor scoring separation (Algorithm v22)** — Sessions with multiple cameras (e.g. ASI6200MM full-frame + ASI2600MC APS-C on the same scope) now correctly partition quality scoring by sensor resolution. Previously, the smaller sensor's frames were compared against the larger sensor's star counts and noise, producing false trash marks. GroupKey now includes image dimensions so each camera gets scored against its own peers.
- **Auto-rotate dimension guard** — Meridian flip rotation is now skipped for frames with different dimensions than the reference. Prevents meaningless 180° UV flips when mixing full-frame and APS-C images.

### Added
- **Mixed-dimension warning** — When loading a session with multiple sensor resolutions, a non-blocking alert lists each dimension group with camera names and frame counts, recommending separate folders for best results.
- **1-star garbage UX** — 1-star rating now displays as outline star (☆) instead of filled (★) to visually distinguish garbage from real quality ratings. Pressing 1 auto-marks the frame for pre-delete, saving an extra Space press. Tooltip updated to indicate auto-mark behavior.

---

## [5.25.0] — 2026-04-16

### Fixed
- **Full-res saturation filter for FWHM/HFR** (Algorithm v21) — Star metric measurement now rejects saturated stars at full resolution before computing FWHM and HFR. Previously, a single clipped star on a moonlit B-filter open cluster frame (NGC 2251, ASI6200MM @ 504mm, 120s gain 100) inflated FWHM to 11.88px — wildly above the true session median. The saturation filter checks peak pixel intensity against a configurable ceiling and excludes stars whose cores are clipped, ensuring only well-exposed stars contribute to the final FWHM/HFR values. External user report from first beta tester (Mac Studio M3 Ultra, Virginia USA).
- **Peak-SNR quality gate** — Filters noise measurement peaks on bright moonlit backgrounds that produced spurious noise MAD spikes, preventing false quality demotion on frames with elevated but uniform sky background.
- **GPU PSF fit initial guess** — `psf_fit_gaussian` and `psf_fit_elliptical` Metal kernels now use the stamp peak pixel for the amplitude initial guess instead of the bin2x peak. The bin2x value underestimated amplitude on undersampled stars, causing slow convergence or fit failure.

### Added
- **AIsaac Newton custom icon** — Purple silhouette with stars replaces the SF Symbol sparkles icon across toolbar button, chat window, and header inspector. Distinctive branding for the AI assistant.
- **Quality Assessment Incomplete UX** — When FWHM or HFR measurement is incomplete (e.g. too few unsaturated stars), the file list cell shows "!" with a tooltip explaining why. The Header Inspector's Quality Metrics section displays a detailed explanation. A dedicated "Ask AIsaac" button auto-fires a context-rich query about the specific frame's measurement issue.
- **AIsaac per-frame context enrichment** — System prompt now includes SNR, moon illumination %, moon distance, object name, and night identifier for the currently selected frame. AIsaac references frames by their deterministic `#XX-NNNN` hash ID. Metrics-first analysis rule ensures data-driven responses.
- **"Ask AIsaac about this frame" button** — Available on ALL quality metric sections in the Header Inspector, not just incomplete assessments. One-click to get AI analysis of any frame's quality metrics in context.

### Changed
- **Toolbar polish** — VLM Check button uses grid icon (grey). Auto-Mark button uses purple tint with white glow effect. Delete button removed from toolbar. Night mode now follows system appearance setting. Top padding adjusted for cleaner layout.

---

## [5.24.0] — 2026-04-14

### Added
- **Curated dataset auto-sync to Supabase** — every time the user rates a frame with `1`/`2`/`3` (setting `userConfidence > 0`), the full ground-truth row is mirrored to the new `public.curated_frames` Supabase table via fire-and-forget REST upsert. Clearing a rating (same key twice → `userConfidence = 0`) deletes the row on Supabase so stale labels don't accumulate. Keyed on `(file_hash, machine_hash)` so the same frame rated on two different Macs stays as two distinct rows — cross-machine consensus is a query, not an overwrite. The local `FrameHistory.sqlite` remains the source of truth; Supabase is a queryable mirror that Claude Code sessions can read via MCP without needing the user's Mac to be online. Network failures are silently swallowed, same pattern as `BenchmarkSharing.autoUploadSessionLoad`. New file `AstroTriage/Engine/CurationService.swift` with `uploadCuratedFrame(entry:)`, `deleteCuratedFrame(fileHash:)`, and `bulkSync(completion:)`. Uses `Prefer: resolution=merge-duplicates` + the table's `UNIQUE (file_hash, machine_hash)` constraint for native PostgREST upsert semantics. Wired into `TriageViewModel.setUserConfidence()` right next to the existing Frame History DB update. (`AstroTriage/Engine/CurationService.swift`, `AstroTriage/Engine/TriageViewModel.swift`)
- **Window → Advanced → Sync Curated Dataset to Supabase…** — bulk backfill for ratings made while offline or before `CurationService` existed. Iterates every row from `FrameHistoryDatabase.curatedFrameRecords()` and upserts each to Supabase, reporting success/failure counts in the status bar. Safe to re-run — upsert semantics mean duplicate calls are no-ops. (`AstroTriage/App/AstroTriageApp.swift`, `AstroTriage/UI/ContentView.swift`)
- **Supabase `public.curated_frames` table** — new migration `create_curated_frames`. 39 columns: `(file_hash, machine_hash)` composite unique identity; denormalized filename / capture timestamp / equipment / capture parameters; every computed pixel-derived metric (FWHM, HFR, stars, ecc, noise, PSF flux, trailing); environment (moon, bortle, twilight) for future stratification; the algorithm's verdict at rating time (`quality_tier`, `combined_z_score`, `garbage_reasons`) so drift per `algorithm_version` can be measured; the ground-truth label `user_confidence` (CHECK constraint 1..3); `quality_feedback` for the orthogonal A-key signal; algorithm + app version + rated_at for provenance. Two indexes: `(machine_hash, setup_hash, filter)` for per-setup regression queries, `canonical_target` for target-type stratification. RLS enabled with anon INSERT / SELECT / UPDATE policies mirroring the existing `session_benchmarks` pattern.

### Changed
- **Advanced menu reorganized** — the former "Export Curated Dataset…" item is now "Export Curated Dataset to File…" to disambiguate from the new Supabase sync option sitting right above it. Both paths produce the same data; the Supabase one is the canonical store going forward, the file one is for offline inspection and diffing.

---

## [5.23.0] — 2026-04-14

### Added
- **Blind Curation mode** (`Window → Advanced → Toggle Blind Curation`, `⌘⇧B`) — a labeling mode for building a ground-truth quality dataset. When active, every metric column, the quality tier icon, the feedback column, and the Header Inspector's Quality Metrics section are hidden so the user rates frames purely on visual impression. Only `#`, filename, date, time, filter, and star (`★`) remain visible. Rate with `1`/`2`/`3` (same keys as normal confidence rating — `1` = worst, `2` = fair, `3` = good). On exit, the prior column layout and Header Inspector state are restored from a snapshot taken at entry time, so your normal workflow UI comes back exactly as it was. Status bar reports rated count on exit. The blind column set is never persisted to `visibleColumns` AppSettings so it can't contaminate your regular layout. Pairs with the new curated-dataset export feature. (`AstroTriage/Engine/TriageViewModel.swift`, `AstroTriage/UI/FileListView.swift`, `AstroTriage/App/AstroTriageApp.swift`, `AstroTriage/UI/ContentView.swift`)
- **Export Curated Dataset** (`Window → Advanced → Export Curated Dataset…`) — exports every frame the user has personally rated (`userConfidence > 0` in the Frame History DB) as a timestamped folder containing three files: `curated_dataset.csv` (flat table with 54 columns — identity, equipment, capture params, all computed metrics, trailing analysis, environment, algorithm results, ground-truth labels, meta), `curated_manifest.json` (same data as a structured Codable snapshot with summary), and `curated_summary.txt` (human-readable per setup × filter × rating breakdown). Option A of the curation plan: metrics only, no pixel file copies. Regression harnesses read these files and open the original NAS/SSD frames on demand. New `FrameHistoryDatabase.curatedFrameRecords()` query method (`WHERE userConfidence > 0 ORDER BY setupHash, filter, captureDate, captureTime`). New `CuratedExport` engine with `runInteractive(viewModel:)` entry that shows a folder picker, writes all three files, and reveals the result in Finder on success. Row builder is split out as `csvRow(for:)` so the Swift type checker doesn't time out on the 54-field literal. (`AstroTriage/Engine/CuratedExport.swift`, `AstroTriage/Engine/FrameHistoryDatabase.swift`, `AstroTriage/App/AstroTriageApp.swift`, `AstroTriage/UI/ContentView.swift`)

### Fixed
- **NAS session header corruption (cross-contaminated DATE-LOC / EXPTIME / filter across rows)** — `TriageViewModel.cacheNetworkFiles` updated `self.images[index].decodingURL = localURL` via index-based write from inside `DispatchQueue.concurrentPerform`. The adjacent `networkURLUpdater` callback in the same closure used URL-based lookup (correct), but the `decodingURL` write did not. Because `applySortByColumnOrder` reorders `self.images` on quality-score completion while downloads are still in flight, stale indices from the `concurrentPerform` snapshot then landed cache paths onto the wrong entries. The subsequent `enrichWithHeaders()` call (line 1655) reads `images[i].decodingURL` and assigns the read headers back via `headersByURL[images[i].url]` — so the right URL key silently received headers from a different physical file. Manifested as "file `2026-03-31_...` shows `DATE-LOC = 2026-04-09T01:02:07` and `EXPTIME = 300` in the Header Inspector" while the file on disk held the correct `2026-04-01T04:12:06` and `EXPTIME = 180`. Local-disk sessions are unaffected because `decodingURL` stays equal to `url` there and the race can't happen. Fix: capture `sourceURL` at the top of the closure and use `self.images.firstIndex(where: { $0.url == sourceURL })` for the assignment, matching the URL-based pattern already used by `networkURLUpdater` two lines below. Blast radius on sessions loaded before this fix: Frame History DB rows (and iCloud rotation of them) may contain wrong filter, exposure, captureDate/Time, focalLength, target, and derived quality tiers for affected frames; a clean reload rewrites those rows via UPSERT on `fileHash`. `CommunityDetectionService.uploadSessionData` and `CalibrationDatabase.commitSession` only fire on PRE-DELETE confirm, so if you hadn't confirmed a PRE-DELETE in an affected session, community baselines and Welford calibration stats are clean. `benchmarkService.autoUploadSessionLoad` is unaffected — it only uploads aggregate timings, no per-frame fields. Full post-mortem in this session's conversation. (`AstroTriage/Engine/TriageViewModel.swift`)
- **Swift 6 strict type inference — pre-existing compile breaks** — Three `abs($0 - median)` closures in `QualityEstimator.swift` and one in `FrameHistoryModel.swift:fwhmChartStats` failed "ambiguous use of 'abs'" under stricter Swift 6 overload resolution; one Int→Double coercion in `FrameHistoryModel.swift` FL-cluster merge failed the same way; two `abs($0.date.timeIntervalSince(hd))` closures and one stale `Swift.abs(...)` namespace prefix in `FrameHistoryWindow.swift` also failed. Replaced `abs(x)` with `x.magnitude` in the closures (single unambiguous method instead of a multi-type overload set), and added explicit `[Double]` / `Double` annotations on the MAD computation temporaries so the nested map→sorted→subscript→multiply chain resolves in reasonable time. The fixes are behavior-identical and unlock the build without touching scoring logic. (`AstroTriage/Engine/QualityEstimator.swift`, `AstroTriage/Engine/FrameHistoryModel.swift`, `AstroTriage/UI/FrameHistoryWindow.swift`)

---

## [5.22.3] — 2026-04-14

### Added
- **Auto-Mark popover — per-filter loss breakdown** — Each Conservative / Balanced / Aggressive option in the Auto-Mark popover now shows a third compact line listing how many frames per filter would be marked, with the per-filter integration time. Sorted by exposure descending (biggest loss first), shown only when the option would touch 2+ distinct filters. Lets the user judge channel-level risk before confirming a culling step instead of just seeing one aggregate frame count and hour total. Example output: `33 Ha = 2.0h   56 R = 1.0h   22 B = 30m`. `ContentView.AutoMarkPopover.MarkOption` extended with a `filterBreakdown: [FilterImpact]` field; nil/empty filters bucketed as "—" so unknown frames still surface. (`AstroTriage/UI/ContentView.swift`)

### Fixed
- **Welcome window — "Get Started" button now reliably visible on first show** — The first-launch onboarding window's "Get Started" button used SwiftUI's `.borderedProminent` style, which renders nearly invisibly inside an `NSHostingView` when the parent NSWindow is inactive at first paint. Adding `NSApp.activate()` and `keyboardShortcut(.defaultAction)` was not sufficient because `borderedProminent`'s background fill follows the system `controlActiveState`. Replaced with a plain Button + explicit `Color.accentColor` `RoundedRectangle` background and white-on-blue text label — immune to inactive-window state and renders identically whether the window is key or not. (`AstroTriage/App/AstroTriageApp.swift`)
- **Welcome window — standard window chrome** — The onboarding window previously had only a `.titled` style mask, missing the red close, yellow miniaturize, and green zoom traffic-light buttons. Now uses `[.titled, .closable, .miniaturizable, .resizable]` with `minSize` 720×560 and `maxSize` 1100×820 so the user can close, minimize, zoom, and resize within sane bounds. Root view frame switched from a hard `.frame(width: 820, height: 640)` to flexible `min/ideal/max` so the bottom Get Started VStack can never be clipped by an over-tight root frame. (`AstroTriage/App/AstroTriageApp.swift`)
- **Session load benchmark — "Time to first image" now measures app readiness, not user click latency** — The metric was firing from `displayCurrentImage()` callbacks (`TriageViewModel.swift` ~lines 5220 / 5319), which silently no-op when `findMTKView()` returns nil (the Metal view is not yet attached at session-load time) or when the user navigated to a different image while the original decode was still running. The result was that the metric only landed when the user eventually clicked something — sometimes 30 minutes after session start — producing nonsense values. Fix: added `onFirstPreviewStored` callback on `PrefetchCache`, fired exactly once per session from `storePreview()` the very first time any preview lands in the cache (regardless of which image, regardless of user navigation). Wired in `TriageViewModel.init` to call `benchmarkStats.markFirstImageDisplayed()`. The flag is reset by `resetFirstPreviewTracking()` at every `markSessionStart()` call (4 callsites: `loadFiles`, `loadMultipleFolders`, `loadMixedSelection`, `loadSession`). The original `displayCurrentImage()` calls remain as a defensive fallback (idempotent due to the `firstImageDisplayTime == nil` guard inside `BenchmarkStats`). (`AstroTriage/Engine/PrefetchCache.swift`, `AstroTriage/Engine/TriageViewModel.swift`)

---

## [5.22.2] — 2026-04-13

### Fixed
- **Session sanity now compares FWHM in arcseconds on mixed-plate-scale pools** (Algorithm v18) — `QualityEstimator.sessionSanityCheck`: when the target+exposure pool contains frames at different plate scales (min/max `arcsecPerPixel` ratio > 1.10 and every frame has a plate scale), both the pool P10 benchmark and the per-frame comparison are computed in arcseconds instead of pixel FWHM. The original cross-setup "catch a bad night" design intent is preserved; the plate-scale bias that systematically over-flagged longer-FL frames is removed. Single-plate-scale sessions — the common case — have zero behavioral change because the arcsec conversion is a uniform multiplier per frame and the `fwhm/P10` ratio is identical. Star-count sanity check is skipped on mixed-plate-scale pools because detection sensitivity scales with plate scale and there is no clean normalization. `kAlgorithmVersion` bumped 17 → 18. Triggered by analysis of the user's M97 session where the RC12 native (2423mm) + RC12 + 0.81× reducer (1964mm) frames landed in the same pool and the native frames were being demoted despite equivalent physical seeing.

### Under the hood
- New unit tests `testSessionSanityCheck_mixedPlateScaleArcsecNormalization` (positive: good mixed-FL pool not demoted) and `testSessionSanityCheck_mixedPlateScaleStillCatchesRealBadNight` (negative control: bad native-FL frames still caught in a mixed pool). `testSessionSanityCheck_demotesBadCrossGroup` remains untouched and passes — pre-existing synthetic tests don't populate plate scale, so they traverse the unchanged pixel-FWHM fallback path.

---

## [5.22.1] — 2026-04-13

### Fixed
- **Quality feedback now reloads across sessions and machines** — User agree/disagree/partly feedback (the `A` key cycle) was already persisted to the Frame History DB and uploaded to Supabase, but was not read back when a folder was reopened. Added restore in both `onFileHash` callbacks mirroring the existing `userConfidence` path. Because `fileHash` is the primary key on `frame_record` and the SQLite file is iCloud-synced, feedback given on one Mac now also appears when the same session is opened on another Mac — without any new sync code.
- **Parent folder with stray root files + subfolders now merges everything** — `SessionScanner.scan` no longer short-circuits on `rootHasImages`. Opening a parent like `M97/` with 2 loose `.fits` files at root plus per-filter `Ha/`, `OIII/`, `SII/` subdirs now loads all of them instead of just the 2 at root.
- **PRE-DELETE folders auto-skipped during recursion, loadable when explicitly picked** — `_predel` / `pre-delete` / `predelete` (case-insensitive) directories encountered at `depth > 0` during a parent-folder scan are skipped so their contents don't pollute the session. Opening one directly as the top-level rootURL still works, so power users can review and restore previously culled frames.
- **Multi-folder selection security scopes & session root** — `loadMultipleFolders` now holds security-scoped access on every picked folder (pre-5.22.1 only kept scope on the first one, so PRE-DELETE moves for frames in folders 2, 3, … failed with a sandbox error). `sessionRootURL` is now the deepest common ancestor of the picked folders instead of the first folder's parent.
- **Mixed files + folders in Open panel** — Picking a mix of loose files and folders used to silently drop every folder because `loadFiles` filtered URLs by `.fits` extension. A new `loadMixedSelection` path scans every picked directory and merges every loose file as its own `ImageEntry`, deduped by standardized URL.
- **Multi-source PRE-DELETE confirmation** — Multi-folder / mixed sessions now show a one-time informational line in the PRE-DELETE confirmation dialog explaining where the files will be moved (`<commonAncestor>/PRE-DELETE/`). Subsequent deletes in the same session don't re-prompt.
- **Per-group feedback & algorithm-agreement counts in Supabase upload** — `CommunityDetectionService.uploadSessionData` previously computed session-wide totals of `user_agreed/disagreed/partly_agreed/algo_flagged_trash/user_overrode_keep` and stamped them onto every filter/exposure row, inflating server-side aggregates by a factor of (group count). Fixed to compute each counter from its own group's entries. Misleading comment on `CommunitySessionEntry` corrected. Existing corrupted rows from 2026-04-13 were manually deleted from Supabase before shipping this fix.

### Changed
- **Feedback icons redesigned** — Agree / Disagree / Partly now render as `hand.thumbsup.fill` / `hand.thumbsdown.fill` / `hand.point.right.fill` (thumbs up / thumbs down / sideways pointing hand) in the FB column and the right-click Quality Feedback submenu. Clearer semantics than the old checkmark / cross / half-circle.
- **Right-side Session Overview panel visibility persisted** — New `showSessionOverviewPanel` AppSettings key (dual-write UserDefaults + iCloud). Load paths (`loadFiles`, `loadMultipleFolders`, `loadSession`, `loadMixedSelection`) no longer force-show the panel on every folder open; the user's last choice is respected. First-run default remains collapsed.

---

## [5.22.0] — 2026-04-13

### Added
- **AutoRotate — WCS plate-solve based visual alignment** — Pixel-locks every frame of each target to a single reference regardless of filter, exposure, or night. For plate-solved frames (the vast majority of ASIAir and NINA captures), the transform is computed exactly from the FITS/XISF WCS data (`CD1_1`/`CD1_2`/`CD2_1`/`CD2_2` matrix, `CRPIX1`/`CRPIX2`, `CRVAL1`/`CRVAL2`) via direct matrix algebra — takes microseconds, is mathematically exact, and works for any rotation or pointing offset. Frames without WCS fall back to a synthetic rotation transform derived from the `ROTATOR` header vs the reference's rotator. Smart reference selection picks the frame whose pointing is closest to the median CRVAL of the target group, so outliers (e.g. a frame where the mount lost center) never become the baseline everyone else aligns to. Replaces the old header-flip / star-matching paths as the primary alignment route.
- **Synchronous WCS pre-scan** — On session load, FITS/XISF headers for every file are read in parallel (`DispatchQueue.concurrentPerform`) before prefetch workers start. Populates WCS fields (`wcsCD11`/`wcsCRPIX1`/`solvedRA`/etc.) plus `NAXIS1`/`NAXIS2` dimensions synchronously, so prefetch workers see accurate per-frame WCS state and can skip expensive triangle matching for plate-solved frames. ~50ms for 180 local files; scales with file count and I/O speed.
- **XISF NAXIS keyword injection** — `ImageDecoderBridge.read_xisf_headers` now appends synthetic `NAXIS1`/`NAXIS2` entries from `LibXISF::Image::width()` and `height()`. XISF stores image dimensions as `<Image>` geometry attributes, not FITS-style keywords, so libxisf's `fitsKeywords()` wasn't exposing them. Without this fix, XISF files couldn't participate in WCS alignment (the normalization step needs pixel dimensions).
- **Quality Feedback** — New user feedback loop on the algorithm's quality tier assessment. Press **A** to cycle: Agree → Disagree → Partly → Clear. New "FB" column right next to the Q column with colored icons (green checkmark / red X / orange half). Context menu "Quality Feedback" submenu for mouse users. Multi-selection aware. Persisted in the Frame History DB (migration v9) and in the per-setup CalibrationProfile. Uploaded anonymously to the `community_sessions` table so thresholds can be tuned from real user agreement rates.
- **Auto-upload of session load benchmarks** — Session scan/first-image/header/caching timings are now uploaded anonymously to the community leaderboard automatically after caching completes. No more manual click on the Benchmark button. Only meaningful sessions (≥5 files) are uploaded. Machine identity is already a SHA256 hash of the hardware UUID — unchanged from the existing community upload path.
- **Checkered-flag Auto-Mark icon** — The toolbar Auto-Mark button now uses SF Symbols' `flag.checkered` with red/white palette rendering — a racing finish-line flag instead of the previous magic wand. Clearer visual metaphor for "finish the culling job".

### Changed
- **Star chain detection is now FL-adaptive** — The `closeThreshold` in `StarMetricsCalculator.detectStarChains()` scales with plate scale when `arcsecPerPixel` is available. Physical threshold of 40 arcseconds divided by plate scale, capped at 120 pixels. At long FL (2423 mm, 0.32"/px) the threshold stays at 120 px (preserves existing behavior); at mid FL (468 mm / 85 mm aperture scopes, ~1.66"/px) it drops to ~24 px, preventing the false positives on NGC 2024 and similar dense wide-field targets where normal star clustering used to get flagged as tracking hops. Directional consensus (R) and garbage fraction thresholds now scale smoothly with plate scale across 0.5–2.5"/px (linear interpolation, no discontinuous behavior between 450mm and 550mm). Algorithm version bumped to 17.
- **Quality Feedback column visible by default** — The new FB column auto-migrates into existing users' saved visible column set via a new `seenDefaultColumns` UserDefaults key. Future default-visible column additions inherit this migration behavior.
- **Play speed default 0.1s** — Blink playback now defaults to the fastest step (0.1s). Previously defaulted to 0.5s.
- **community_sessions table extended** — New columns `user_agreed`, `user_disagreed`, `user_partly_agreed`, `algorithm_version`. Migration `20260412_community_feedback_columns.sql` applied to Supabase. Enables server-side analysis of per-setup agreement rates and baseline-drift correlation with algorithm versions.
- **Renamed "Meridian Flip" → "AutoRotate"** — Toolbar toggle label, status pill, tooltip, help text, and README. The feature is now broader than pier-side correction — it handles any plate-solved transform.
- **Line-buffered stdout for debug runs** — `setvbuf(stdout, nil, _IOLBF, 0)` at app startup so `print()` output is visible live when redirected to a file during debugging (was block-buffered, hiding everything until exit).

### Fixed
- **Meridian flip detection** — Replaced XOR logic with OR: any single signal (PIERSIDE change, rotator ≥ 90°, WCS rotation ≥ 90°) triggers the flip. The old XOR cancelled detection on ASIAIR/AM5 mounts where BOTH PIERSIDE and ROTATOR change during a flip. Used as fallback only when WCS is unavailable.
- **Mirrored alignment transforms rejected** — Added determinant sign check in `DisplayAligner.solveAffine` and `refineTransform`. Triangle-ratio matching is invariant to triangle handedness, so the hash search could pair a CCW triangle with its CW mirror and produce a negative-determinant affine. Mirror transforms are never legitimate between frames from the same camera, so they're rejected regardless of rotation angle.

---

## [5.21.1] — 2026-04-12

### Fixed
- **Filter Gap Integration Hours** — Fixed SQL GROUP BY that merged multiple targets imaged on the same night with the same filter into one row, causing one target to receive all hours while others showed zero. Integration hours in the Target Catalog's Filter Gap Analysis now correctly attribute hours per target.
- **Borderline Frames Counted** — Filter Gap Analysis now includes borderline and uncertain frames (qualityTier 1 & 4) in the usable integration count. These frames are stackable and were incorrectly excluded, causing actual hours to appear lower than reality.

---

## [5.21.0] — 2026-04-11

### Added
- **Focal Length Column** — New hideable "FL" column shows FOCALLEN header value in mm. Sortable. Enable via column picker (right-click header).
- **Filter-Aware Stage 1.5b** — Historical baseline check now applies relaxed thresholds for narrowband filters (Ha, OIII, SII): FWHM 6 MADs (was 3), trailing scaled by filter multiplier, combined 7.0 (was 3.5). Prevents false trash on narrowband data with slightly worse seeing.
- **Rule 1 P90 Floor** — Star count garbage detection now also checks against group P90 (top 10%). Catches clouded frames in groups where many bad frames drag the median down.

### Fixed
- **PE Arc Detection** — Gradient-based second chance in `computeShape()` rescues PE arc stars that fail concentration check. Only activates when medianFWHM >= 8px (avoids narrowband nebula false positives). M82 PE detection improved from ~52/64 to ~60/64.
- **Clouded Frame Detection** — Rule 0 simplified: no computed FWHM = trash. Catches heavy clouds, fog, lens cap, dome closed regardless of group composition.
- **Stacking Mixed Targets** — `validateSameTarget()` now uses plate-solved coordinates (CRVAL1/CRVAL2) as primary source. Nearby targets sharing same FOV (e.g. M81 + M82, ~0.6 degrees apart) can now be stacked together.
- **Stretch Reset Persistence** — Reset button now saves default stretch value (0.25) to AppSettings, persisting across app restarts.

### Changed
- Algorithm version bumped to 16 (re-analysis recommended for previously scored frames).

---

## [5.20.5] — 2026-04-09

### Added
- **Temperature vs HFR Metrics Tab** — New "Metrics" tab in Frame History window. Scatter plot: X=ambient temperature, Y=HFR, colored by filter. 1°C-binned rolling average trend line shows focus drift correlation. Night picker for single-night per-frame detail or all-nights nightly medians longterm view. Filter scope: All/Narrowband/Broadband/per-filter.
- **Rain Forecast in Target Catalog** — Hourly precipitation probability bars below cloud cover chart. Blue/cyan/indigo color scale, past/current/future styling. Only shown when precipitation > 0%.
- **Setup Management** — Gear icon next to Setup picker opens management dialog: rename (nickname), fix focal length (override bad plate-solve values), merge into another setup, delete setup. Orphaned sessions auto-cleaned on load.
- **Destroy All DB Data** — Window > Advanced > Destroy All DB Data. Two safety confirmations. Destroys local SQLite, iCloud backups, and calibration files.
- **FOCPOS Header Extraction** — Focuser position from FOCPOS/FOCUSPOS FITS header extracted to ImageEntry for autofocus event detection.
- **Educational Tooltips** — All 6 History chart types now include explanatory text about what the metric means, why it matters, and what to look out for.
- **Overall Stats in Tooltips** — Score (avg/median), Efficiency (avg/median), Performance (avg/median/MAD), Metrics (avg HFR/temp) shown in hover tooltips for numerical comparison.
- **Rolling Average 50/100** — Performance chart rolling window options expanded from 5/10/20 to 5/10/20/50/100.

### Changed
- **No More X-Axis Scrollbars** — Score, Efficiency, and Performance charts now always fit to window width instead of horizontal scrolling.
- **Tooltip Flip** — Tooltips automatically flip to left side of cursor when near right window edge.
- **Tooltip Readability** — Font scaled 1.2x, max width constrained to 380px.
- **Fuzzy Hover Detection** — Bar charts use nearest-point matching within 30 days instead of exact day match.

### Fixed
- **Empty Setups Filtered** — Setups with 0 frames (orphaned after merge/delete) no longer appear in dropdown.
- **Merge/Delete Cleanup** — Setup merge and delete operations now also clean session_record table.
- **Metrics Tab Data Loading** — Fixed: metricsFrameData, metricsNights, metricsEvents now @Published for immediate view updates.
- **Crash on M Key** — Fixed range crash (1..<0) when pressing M key with no session loaded.

---

## [5.20.0] — 2026-04-07

### Added
- **Meteoblue Weather Forecast** — Replaced 7Timer + Open-Meteo with Meteoblue via Supabase Edge Function. 1-hourly cloud layers (low/mid/high), visibility (km), fog probability, wind, humidity, pressure for 7 days. Past hours greyed out, bold NOW marker on current hour, future bars in color. Hover any bar for rich detail card (cloud breakdown, seeing estimate, temp, humidity, wind, fog, rain). "powered by meteoblue" attribution
- **Target Hierarchy (Industry First)** — 120+ parent/child mappings across 30+ deep-sky complexes (Orion, Heart & Soul, Veil, Carina, Rho Oph, Virgo, etc.). Sub-targets show "Part of [parent]" in catalog detail and list rows. Parents show clickable sub-target pills. Hover tooltip shows hierarchy. Frame History rolls up sub-target integration time to parent. `majorTarget` field on ImageEntry + FrameRecord with DB migration
- **Fuzzy Target Name Matching** — Compound name splitting ("M81-Bode" → "M81"), suffix typo normalization ("Bode Galaxcie" → "M81"). All compare and grouping paths use canonical target names
- **Compare Fallback Label** — Shows reason when cross-filter or cross-exposure fallback is used ("Best (R filter)", "Best (180s exposure)")
- **Setup Dedup** — Frame History dropdown disambiguates duplicate mount+camera labels by appending focal length (e.g., "ZWO AM5 + ZWO ASI6200MM Pro (620mm)")
- **Setup Nicknames Everywhere** — `setupDisplayName()` helper, nickname in AIsaac historical context
- **Common Names Everywhere** — AIsaac context shows "M81 (Bode's Galaxy)" format for all targets

### Changed
- **Monthly Trend Line** — Session Score chart always shows nightly bars + monthly median trend line (white/dark adaptive) when >6 months of data. Median computed from per-night scores, not aggregated metrics
- **Seeing Estimation** — Multi-factor heuristic using visibility (primary), high clouds, wind speed, humidity instead of simplistic 7Timer scale

### Fixed
- **Database Audit** — IC434/B33 duplicate merged (fixed type to emissionNebula), ABELL21/SH2-274 orphan resolved, LEOTRIPLET aliases removed (M65/M66/NGC3628 keep standalone entries), IC1805 alias IC1795 removed (Fish Head is sub-target), NGC7000 alias IC5070 removed (Pelican is sub-target), IC4604→RHOOPH parent references fixed, NGC7822 added to DB, unreachable parentTargetMap entries cleaned, added CYGNUSWALL→NGC7000 and PICKERINGSTRIANGLE→NGC6960

## [5.18.0] — 2026-04-05

### Added
- **VLM Check — Claude Vision Anomaly Detection** — New "VLM Check" toolbar button in Actions group generates mosaic wallpapers from cached session frames grouped by target/filter/setup. Claude Vision (Opus with extended thinking) analyzes mosaics for ice crystals, dew, clouds, obstructions, focus shifts, and light leaks
- **Deviation Map** — Computes per-pixel median across all tiles in a group, displays heat map (black→blue→cyan→yellow→red→white) showing how each tile deviates from the group median. Makes any anomaly visually obvious at a glance. Toggle via waveform button in bottom bar
- **Click-to-Mark Tiles** — Single-click any tile in the mosaic to toggle mark/unmark on the corresponding frame in the file list. Blue "MARKED" overlay on toggled tiles. Works independently of VLM analysis
- **Chronological Sequence Analysis** — VLM prompt guides model to walk through tiles in time order, detecting transient defects that appear, persist, or worsen across the session
- **Mosaic Tile Annotations** — Each 480×360px tile is center-cropped 80% and annotated with frame number, capture time, moon distance, and twilight phase
- **Supabase Edge Function Routing** — Routes VLM requests through Supabase edge function (`vlm-check`, 10 checks/day rate limit) with fallback to user's own Claude API key
- **VLM Anomaly Overlay** — Red rectangle border with type/confidence label on flagged tiles (no fill, no cross — tiles stay fully visible)
- **Floating Validation Window** — Group tabs, zoomable mosaic, scrollable anomaly list with jump-to-frame. Re-analyze button, Mark Flagged, Unmark, and Save mosaic JPEG actions

## [5.17.0] — 2026-04-04

### Added
- **Blink Video Export** — Export blink sequence as animated GIF or HEVC .mov video. Film icon button next to blink delay picker opens export popover with:
  - Format selection: GIF (with size limit: 2/5/10 MB, auto frame-dropping) or MOV (HEVC)
  - Scale: 25%/50%/75%/100% of cached preview resolution
  - Loops: 1/2/3/5 walkthroughs
  - Crop to zoom: captures the current zoomed/panned view region
  - Multi-select support: exports only highlighted rows if selected
  - Save panel for sandbox-compatible file access

### Fixed
- **Status Bar Noise** — Removed "Marked for deletion" / "Unmarked" status messages that cluttered the status bar during rapid marking

## [5.16.0] — 2026-04-04

### Fixed
- **M42 H-alpha False Positive** — Rule 0b dome/dark frame detection no longer falsely flags bright nebulae with 10000+ real star detections. Added FWHM + background cross-check: real PSFs (FWHM > 3px) with significant sky background pass through
- **Moon Distance Column Empty** — Now reads `RA`/`DEC` FITS keywords (decimal degrees) as fallback when `CRVAL1`/`CRVAL2` are absent. NINA writes target coordinates as RA/DEC
- **Blink Playback Status Flickering** — Suppressed "Loading..." status message during blink playback to prevent status bar flickering and window resizing

### Changed
- **Catalog Selection Highlight** — Changed from light blue (hard to read) to dark grey for better text readability
- **MoonDist Column Width** — Increased default width from 60 to 75px for better value display

### Added
- **Target Catalog Aliases** — Added 40+ missing alternative designations across all catalogs:
  - Sharpless IDs for Messier nebulae (M1→SH2-244, M8→SH2-25, M16→SH2-49, M17→SH2-45, M20→SH2-30, M42→SH2-281)
  - Caldwell designations for NGC/IC objects (NGC253→C65, NGC891→C23, NGC7023→C4, NGC7293→C63, NGC7331→C30, NGC7380→SH2-142, NGC7635→C11/SH2-162, NGC7789→C56, IC342→C5, IC5146→C19/SH2-125, SH2-155→C9)
  - Common names and cross-references (Leo Triplet→M65/M66/NGC3628, Horsehead→IC434, IC443→SH2-248, NGC6888→C27/SH2-105, Rosette→C49/SH2-275, IC1848→SH2-199/W5, Veil→C33/C34, SH2-240→Simeis 147)

## [5.15.1] — 2026-04-04

### Fixed
- **LSHandlerRank Warning** — Added missing `LSHandlerRank` key to Folder document type in Info.plist. Resolves Xcode build warning 90788 about incomplete document type configuration
- **Direction Filter Transit Logic** — Compass direction filter now uses the primary direction at transit time instead of all directions throughout the night, giving more accurate filtering results

## [5.15.0] — 2026-04-04

### Added
- **Target Catalog Browser** — Supabase-backed catalog of 533+ deep-sky objects. Search by name/catalog ID/alias, filter by type chips (15 types), difficulty picker. Sortable column headers. Detail panel with DSS thumbnail (enlarges on hover), coordinates, filter recommendations, scoring weights
- **Alt/Az Visibility Chart** — Tonight's altitude curve with 25°/30° threshold lines. Moon altitude overlay (dashed yellow). Red dot + vertical rule at current time. Transit time, max altitude, hours above 30°
- **Azimuth Direction Arrows** — Compass arrows showing target direction during the night (↑N →E ↓S ←W). Side-by-side with altitude sparkline in list rows
- **Weather Forecast Bar** — Tonight's forecast from 7Timer + Open-Meteo: cloud cover, seeing (location-relative quality — 2" is normal in Germany, poor in Chile), temperature, humidity, wind. Moon illumination %. 1-hourly cloud bars with midnight gap and current hour highlight
- **FOV Simulation** — Proportional target-in-sensor rectangle using your equipment profiles. Plate scale and fill ratio. Optimal FOV filter toggle (≥30% sensor fill)
- **Filter Gap Analysis** — Compares recommended filter ratios against your actual integration hours (setup-specific, not total). Traffic-light bars. "Need X more hours of FILTER" recommendations. Only shown for previously imaged targets
- **Location & Setup Picker** — Switch imaging locations and equipment setups. Weather, visibility, FOV, and integration hours all recompute automatically
- **Moon Distance** — Angular separation in list (☽ icon, red <30°, orange <60°) and detail panel with illumination %
- **DSS Sky Survey Thumbnails** — NASA/STScI public domain images, disk-cached by RA/Dec. Enlarges on hover in detail panel (120px → 300px)
- **Floating Hover Card** — Mouse over target name shows compact datasheet with all key parameters. Follows mouse position
- **Sortable Column Headers** — Click any header to sort (Name, Mag, Size, Alt, Hours). Active column highlighted with chevron
- **AIsaac v5.14.0 + v5.15.0 Knowledge** — Target-aware scoring, MAD floor, planet exclusion, Target Catalog documented in embedded prompt and Supabase
- **Data Sources** — OpenNGC (CC-BY-SA-4.0), 7Timer, Open-Meteo, NASA/STScI DSS

### Changed
- AIsaac knowledge test validates v5.14.0 concepts (target-aware, MAD floor, planet exclusion, FOV fill)
- AIsaacWeather: hourly cloud data from Open-Meteo stored separately for 1-hourly resolution
- Integration hours filtered by selected equipment setup (setupHash) instead of total across all setups

## [5.14.0] — 2026-04-03

### Added
- **Deep-Sky Target Database** — 229+ embedded deep-sky targets with type classification (galaxy, emission nebula, planetary nebula, globular cluster, IFN, etc.), angular sizes, RA/Dec J2000, magnitude, surface brightness, constellation, and filter recommendations (SHO/HOO/LRGB ratios per target type)
- **Target-Aware Quality Scoring** — Stage 2 metric weights adjust by target type: galaxies weight FWHM 1.4x and trailing 1.2x (resolution-critical), emission nebulae weight noise 1.4x (SNR-critical), IFN weights noise 2.0x with FWHM only 0.4x (every photon counts). Unknown targets use 1.0x (unchanged behavior)
- **FOV Fill Ratio Modulation** — Secondary weight adjustment based on target angular size vs sensor FOV. Small target in large FOV boosts FWHM weight. Target fills frame boosts noise weight
- **Practical Significance MAD Floor** — Prevents z-score amplification of insignificant metric differences in tight sessions. FWHM floor scales with focal length (0.20-0.80px), stars floor 10% of median, noise floor 0.0008, trailing floor 0.04. A human would never reject FWHM 4.6 vs 4.5 — now the scoring agrees
- **Planet/Solar System Exclusion** — Jupiter, Saturn, Moon, Sun, Mars, Venus, Mercury and other solar system objects excluded from quality scoring entirely (fundamentally different imaging technique)
- **Scoring Regression Tests** — 9 golden-set tests with real M82 metric values: trailing detection, chain detection, dark frame isolation, narrowband preservation, cross-setup scoring, tight session sanity, tier distribution. Runs in 0.014s, catches regressions before manual testing
- **Session Sanity Target-Type Thresholds** — FWHM sanity multiplier scales by target type: emission nebulae 1.6x P10 (diffuse targets tolerate seeing), IFN/dark nebula 1.8x, galaxies/clusters unchanged at 1.3x

### Fixed
- **GroupKey Canonicalization** — GroupKey and PoolKey now use `TargetCatalog.canonicalName()` instead of raw strings. "NGC 7000", "NGC7000", and "North America Nebula" now land in the same scoring group
- **GroupKey Setup Separation** — GroupKey includes focal length (±50mm bucket) to prevent cross-setup scoring. RASA 620mm and RC12 1964mm frames of the same target are scored in separate groups (different plate scales, different FWHM expectations)
- **Session Sanity Cross-Setup** — PoolKey deliberately excludes focal length so session sanity can cross-compare setups. January RC12 bad data is still caught by comparing against March data, even at different FL
- **Compare Filter Matching** — Compare with Best now prioritizes: 1) same filter + same setup, 2) same filter any exposure, 3) same filter class (NB↔NB, BB↔BB). Never compares Ha to L or R to L — different channels look completely different
- **R0b Dark Frame FL-Scaling** — Path B star threshold now scales with focal length: wide-field (620mm) threshold ~10000 (many real stars), long FL (2423mm) threshold ~5100 (few real stars). Background threshold tightened from 0.003 to 0.002. Fixes false positive on L-eXtreme filter at low gain

### Changed
- Algorithm version bumped to 14 (from 13). Target-aware weights, MAD floor, FL-aware grouping, R0b FL-scaling

## [5.13.0] — 2026-04-03

### Added
- **User Confidence Rating** — Press 1/2/3 to rate selected frames with 1-3 stars (same key toggles off). Yellow star icons in new ★ column after Quality. Persisted in Frame History DB via GRDB (migration v7). Filter syntax: `rating:1`, `rating:2`, `rating:3`, `rating:>0`. Works with multi-selection
- **Chart Scroll & Zoom** — Frame History date-axis charts (Session Score, Efficiency, Equipment Health) now support horizontal scroll and pinch-to-zoom. 90-day visible window, positioned at most recent data
- **PixInsight Bridge v1.2.0** — Enhanced PI script: "Open in AstroBlink" button launches the app from PI with session folder pre-selected (clipboard handoff + sandbox-safe dialog). "Prepare for WBPP" creates kept-files list. Color-coded quality tiers, sort controls, SNR/Trailing columns. Installable via PI Update Repository
- **astroblink:// URL Scheme** — Registered custom URL scheme for external app communication. Used by PI Bridge for folder handoff

### Changed
- PixInsight Bridge script uses `ExternalProcess.execute` (confirmed PJSR API) and clipboard marker for reliable cross-app communication with sandboxed AstroBlink

## [5.12.0] — 2026-04-02

### Added
- **Elliptical GPU PSF Fitting** — New Metal kernel `psf_fit_elliptical` fits 5-parameter elliptical Gaussian (A, σx, σy, θ, B) via Gauss-Newton with Levenberg-Marquardt damping. Derives eccentricity analytically from σx/σy and position angle from θ — more accurate than image moments for well-fitted stars
- **PSF Flux Z-Score Display** — PSF Flux z-score now visible in Quality Metrics panel (header inspector) and quality column tooltip. Shows how total stellar signal compares to the group
- **Frame History Re-Analysis** — Orange "Re-Analyze" button in History window re-scores all stale records (older algorithm version) using current scoring engine. Handles frames in small groups by preserving existing tier and bumping version
- **Monthly Chart Aggregation** — History window charts automatically switch to monthly buckets when date range exceeds 6 months. Calendar icon indicator shown. Affects Score, Efficiency, and Performance charts
- **PSF Flux Persistence** — psfFlux column added to Frame History DB (migration v6). Enables historical PSF flux comparison across sessions
- **PixInsight Bridge Skeleton** — Separate `pixinsight-astroblink` repo with ES5 PJSR script for importing AstroBlink triage results into PixInsight. CSV parser, TreeBox UI, SSWEIGHT header writing, platform detection

### Fixed
- **FWHM CPU Fallback** — When GPU circular PSF fit produces chi² > 1000 for all stars (poor seeing), CPU-computed FWHM values are now preserved as fallback. Previously, GPU fit cleared all CPU values then failed quality checks, leaving FWHM as nil — causing scoring to miss garbage frames
- **Re-Analysis Completeness** — Frames in groups too small for QualityEstimator (minimum group size not met) now get their algorithm version bumped anyway, preventing stale record count from sticking

### Changed
- Algorithm version bumped to 13 (from 12). Elliptical PSF, psfFlux persistence, FWHM fallback

## [5.11.0] — 2026-04-02

### Added
- **GPU PSF Fitting** — Metal compute kernel (`psf_fit_gaussian`) replaces CPU linearized Gaussian FWHM estimation. Gauss-Newton optimization with Levenberg-Marquardt damping, 8 iterations on 11×11 stamps, 3 free parameters (Amplitude, Sigma, Background). Proper fitted amplitude enables accurate PSF flux computation
- **PSFSignalWeight (PSFSWGHT)** — PixInsight 1.8.9+ compatible weight keyword written alongside SSWEIGHT during export. Computed as `log10(psfFluxSum / noiseMAD²) × 10`. More robust than SNRWeight — PSF-based flux inherently rejects non-PSF sources (hot pixels, satellites)
- **PSF Flux Column** — New hideable column showing total PSF signal per frame (formatted as K/M suffixes). Higher = more total star signal = better. Searchable via `psf:>500000`
- **PSF Flux in Quality Scoring** — PSF flux z-score replaces star count in Stage 2 combinedZ when available. Captures both star count AND brightness — immune to hot pixel inflation
- **Dome/Dark Frame Detection (Rule 0b)** — Detects closed dome images by star count ≥10000 (absolute ceiling after 16σ auto-escalation) or ≥5000 + near-zero background (<0.003). Dark frames excluded from group statistics to prevent contamination
- **SSWEIGHT on Selection** — Export operates on highlighted files if any selected, all scored files otherwise
- **Batch Delete Keyword** — New "Delete Key" scope in Batch Rename removes FITS/XISF header keywords entirely (e.g. SSWEIGHT). C bridge: `delete_fits_keyword` / `delete_xisf_keyword`
- **Filter Search Aliases** — `filter:Ha` now matches H, H2, HII, H-alpha via `canonicalFilterName()` resolution. Fallback raw contains for non-canonical names

### Fixed
- **Session Sanity Multi-Night Guard** — Stage 1.5 now requires ≥2 distinct nights. Single-night multi-filter sessions (NGC7000 H+O) no longer false-trash Ha frames when OIII has lower FWHM
- **Batch Header Case-Insensitive** — Header value replacement uses case-insensitive matching (FILTER "H" matches search "h")
- **Batch Header Crash** — Fixed null pointer crash in `String(cString:)` when reading headers via safe pointer rebinding
- **Batch Rename Selected-Only** — Operations now require files to be highlighted first for safety
- **Dark Frame Group Statistics** — Dome frames excluded from median/z-score computation, preventing real frames from appearing as outliers

### Changed
- Algorithm version bumped to 12 (from 11). Dark frame detection + PSF flux scoring
- SSWEIGHT toolbar button simplified (single Export, removal via Batch Rename Delete Key)

## [5.10.3] — 2026-04-02

### Fixed
- **Trailing Outlier Guard** — All trailing garbage rules (5, 6, 6a) now require the frame to be a trailing outlier (z > 1.0σ) within its group. On long focal length telescopes (RC12 at 1964mm, baseline 0.255), normal optical eccentricity (0.50–0.70) triggered false positives — 112 of 140 frames trashed despite looking identical to the best frame. If a frame's trailing matches the group average, it's the telescope's characteristic, not a tracking defect

## [5.10.2] — 2026-04-01

### Added
- **Severity-Dependent Trailing Multiplier** — Narrowband trailing penalty now escalates with severity: mild trailing (score <0.3) stays reduced at ~0.3×, severe trailing escalates toward full luminance penalty (1.0×). Formula: `baseMult + (1-baseMult) × trailingScore²`. Fixes false-Good ratings on clearly trailed Ha/OIII/SII frames
- **Rule 6a: Absolute Trailing Ceiling** — New filter-independent safety net: trailingScore >0.50 + consensus >0.5 → garbage. Intentionally bypasses FWHM cross-check because tracking error produces normal FWHM + high eccentricity — consensus is the definitive guard
- **Rule 7b: Star Count Drop Detection** — Frames with <65% of group median star count AND <65% median SNR flagged as atmospheric attenuation (cloud/dew/fog). FWHM cross-check confirms it's not defocus. Catches thin-cloud degradation that z-scores can't detect
- **Aggressive Auto-Mark: Weak-Good Frames** — Aggressive culling mode now also marks "Good" frames with <30% SNR contribution (SNR <55% of best). These add negligible signal and degrade the final stack

### Fixed
- **PrefetchCache Race Condition** — Frames with cached preview textures but missing star metrics are now re-analyzed via `needsAnalysis` parameter (both loop-level and operation-level skip checks)
- **MainActor Callback Delivery Race** — Quality scoring now retries up to 3× at 0.5s intervals when frames have metrics but no quality score. Catches out-of-order MainActor Task delivery where `onProgress(total)` fires before all metric callbacks complete
- **Narrowband Trailing Was Mathematically Impossible to Detect** — Previous flat 0.3× narrowband multiplier made garbage threshold 0.7/0.3=2.33, but trailing score capped at 1.0. Severe trailing on Ha/OIII/SII could never be flagged regardless of severity

### Changed
- Algorithm version bumped to 11 (from 10). Frame History DB records carry this version for re-analysis tracking

## [5.10.1] — 2026-04-01

### Added
- **Zoom Overlay** — True pixel zoom percentage displayed bottom-right of image canvas (e.g. "Fit (42%)", "100%", "200%"). Updates live during mouse drag, pinch, and keyboard zoom
- **Zoom Keyboard Shortcuts** — Cmd+0: fit to view, Cmd+1: 100% actual pixels, Cmd+2: 200%. Cmd+/Cmd-: 25% step zoom in/out (replaces font size shortcuts). Font size controls remain in View menu
- **Option+Drag Pan** — Hold Option key and drag to pan image (hand tool). Faster and more precise than scroll wheel panning
- **iCloud Sync Logging** — Diagnostic messages throughout the iCloud sync pipeline visible in Console.app

### Fixed
- **iCloud Sync Race Condition** — Replaced fixed 4-second timer with callback-based iCloud resolution. Sync check now waits until iCloud container is actually resolved (can take 10–30s on new Macs)
- **iCloud Evicted Files** — New Macs with cloud-only file placeholders now trigger `startDownloadingUbiquitousItem` + `NSFileCoordinator` to download before reading. Previously failed silently
- **iCloud Import DB Stale** — Frame History window now reloads immediately after iCloud import (GRDB DatabaseQueue reopened, notification posted). Previously required app restart
- **iCloud Export on Quick Quit** — Synchronous iCloud fallback during `applicationWillTerminate` prevents silent export failure when async resolution hasn't completed

## [5.10.0] — 2026-03-31

### Added
- **Blink Playback** — Play/stop button with delay picker (0.1–2s) in the slider bar. Blinks through all visible (unhidden/filtered) images endlessly. Multi-select blinks only selected frames. ESC or stop button to end. Status bar shows "Blink" pill during playback
- **Convergence Guard** — Autopilot now warns before marking when quality spread is already tight (< 0.3) or SNR loss exceeds integration loss. Confirmation dialog explains diminishing returns. Conservative mode is never guarded (trash is always trash)
- **Session Spread Stats** — Collapsible "Session Spread" section in the Auto-Mark popover shows per-metric distribution: FWHM, Stars, Noise, Trailing with min/max range, z-score spread, and tight/normal/wide labels. Overall quality spread + readiness percentage with color-coded bar
- **ConvergenceDetector activated** — Full convergence analysis (quality spread, SNR stopping, stack readiness) now runs in production. Previously only used in unit tests. Status bar shows quality spread value when session is uniform

### Fixed
- **File > Open menu** — Menu item posted notification but nothing observed it. Cmd+O worked (keyboard handler), menu didn't. Added `.onReceive` for `.openFolderRequest`
- **AIsaac max_tokens** — Increased from 2048 to 4096 for pro mode. Marking 800 files generated a `mark_frames` JSON that exceeded the token limit, truncating the response mid-JSON

### Changed
- **ContentView refactored** — Body extracted into computed properties (`toolbarArea`, `mainContentArea`, `statusBarArea`, etc.) and ViewModifier structs to resolve Swift type-checker timeout. Future UI additions no longer risk compiler limits

## [5.9.0] — 2026-03-30

### Added
- **AIsaac collapsible floating window** — Window starts collapsed showing preset chips + input field, always on top. Click title or type to expand to 80% screen height. Presets fire immediately on click
- **AIsaac always-on weather context** — Weather, seeing, moon phase, and planning data now included in every AIsaac response, not just "Plan Tonight". Any question benefits from local conditions
- **AIsaac Frame History DB access** — AIsaac can answer "What targets have I imaged?", "Which setup do I use most?", "Where do I need more data?" from full session history
- **Mini histogram** — 64-bin luminance histogram in the viewer slider bar, computed from raw pre-stretch data during preview generation
- **Filter Totals in Session Overview** — Per-filter integration hours, %, file count with proportional color bars. Canonical filter order (L R G B Ha OIII SII)
- **Session Detail collapsible** — Integration table collapsed by default, expandable via chevron
- **Clickable Quality Overview** — Filter name and date in Quality Overview jump to first matching image
- **Deletion history tracking** — Frame History DB tracks deleted frames per target. AIsaac planner shows deletion rates
- **Uncertain filter** — Added to quality filter preset dropdown in search bar
- **Canonical filter sort order** — L R G B Ha OIII SII everywhere (Session Overview, Quality Overview, charts)

### Fixed
- **Culling spiral of death** — Removed `recomputeQualityScores()` after pre-delete. Z-scores no longer recalculate on smaller group, preventing iterative over-culling
- **Meridian flip: rotator-aware XOR** — Per-target orientation correction using XOR logic: piersideFlipped XOR rotatorFlipped. Handles same-pierside + rotator change across nights
- **Quality "Why" text** — No longer truncated after 2 lines in header inspector
- **# column width** — Widened from 45→62px so frame IDs are fully visible
- **"Pre-caching" → "Analyzing"** — Renamed in all user-visible strings

## [5.8.3] — 2026-03-30

### Fixed
- **iCloud freshness dialog wired up** — Startup now checks if local and iCloud Frame History databases differ and prompts which to keep. Was defined but never called since v5.1.3
- **iCloud export on quit** — Frame History database exported to iCloud in `applicationWillTerminate`. Previously only exported after session save and archive scan — if user quit without saving, iCloud stayed stale

## [5.8.2] — 2026-03-29

### Added
- **AIsaac remote knowledge refresh** — Knowledge snippets fetched from Supabase `aisaac_knowledge` table. Cached locally (1h refresh), version-gated, priority-sorted. AIsaac's knowledge can now be updated without app releases
- **Bortle VIIRS 2024 in AIsaac knowledge** — AIsaac now knows about fractional Bortle from satellite data, can advise on filter choice based on light pollution
- **Updated chart knowledge** — AIsaac knows about all 6 KPI charts, hover tooltips, time range filter, Conditions factor picker

## [5.8.1] — 2026-03-29

### Added
- **Rich tooltips on all 6 charts** — Every chart data point now shows full context on hover: targets, filters, FWHM, moon %, frame counts. Bad nights get a "Likely:" cause analysis (seeing, bright moon + broadband, few frames)
- **Performance per-setup breakdown** — Hovering "All Setups" Performance chart shows per-setup FWHM with orange highlight on outliers dragging the average
- **Conditions chart redesign** — Toggleable X-axis factor: Moon / FWHM (seeing) / Temperature / Bortle. Nearest-point hover shows all environmental factors at once. Broadband vs narrowband color coding
- **Setups chart tooltip** — Hover shows frame count, date range, trash rate, and target list per setup

### Fixed
- **GRDB reentrant crash** — `perSetupFWHM()` called `allNicknames()` inside `dbQueue.read` block, causing reentrant serialized queue access. Moved outside read block

## [5.8.0] — 2026-03-29

### Added
- **Chart hover tooltips** — Mouse over Score, Efficiency, and Performance charts to see per-night details (score, retention %, FWHM) with dashed crosshair rule mark
- **Time range filter** — All / 3M / 6M / 9M / 12M / 24M / 36M picker in History header filters all charts and summary cards
- **Rolling average picker** — 5 / 10 / 20 session segmented control on Performance chart for configurable FWHM trending window
- **Integration Progress redesign** — Custom row-based view with target names, hours (not frames), per-filter stacked bars, hover detail (filter breakdown, nights, best FWHM), sort toggle (asc/desc)
- **AIsaac Session Planner context** — Plan Tonight preset now includes: tonight's moon phase + guidance, astronomical dark start/end from SunCalculator, per-target integration status with filter gaps, recent 2-3 session performance trends, weather-adaptive exposure advice (wind/humidity/seeing), dome vs portable setup awareness
- **Target catalog expansion** — 300+ named targets covering all Messier objects, major NGC/IC nebulae and galaxies, Sharpless HII regions, Barnard/LDN dark nebulae, vdB reflection nebulae, Abell planetaries and galaxy clusters, with comprehensive cross-references

### Fixed
- **Chart bar overflow** — `.clipped()` on all chart plot areas prevents bars from bleeding into header, tabs, or summary cards
- **Chart flickering** — All chart data structs use stable content-based IDs (night string, target+filter) instead of UUID(). Eliminates animation jitter
- **Flexible catalog matching** — Robust regex-free prefix detection handles any separator: IC1848 = IC 1848 = IC-1848 = iC18 48. Works for NGC, IC, M, SH2, and 20+ catalog prefixes
- **Target deduplication** — TargetCatalog.canonicalName() applied in Progress chart grouping, summary stats, and target picker. "M 82" and "M82" merge correctly
- **Progress chart sort stability** — Alphabetical tiebreaker prevents equal-hours targets from shuffling on re-render. Bar scaling uses absolute max, not first-item

## [5.7.1] — 2026-03-29

### Added
- **Bortle from real satellite data** — Fractional Bortle values (B4.8, not just B5) from NOAA VIIRS 2024 annual composite via Supabase. 136K grid cells at 0.1° resolution. Local Falchi 2015 grid as offline fallback. One Supabase call per unique location, cached forever.

### Fixed
- **Archive Scanner calibration exclusion** — FLAT/DARK/BIAS frames no longer scanned into Frame History DB. Checks full path for calibration keywords. 1,792 existing calibration records cleaned up via DB migration.
- **Bortle accuracy** — Replaced population-based model (±2 near cities) with actual VIIRS satellite radiance data. User suburb: B6→B4.8 (matches lightpollutionmap.app).
- **GRDB migration crash** — Fixed assertion failure from renamed migration (v4→v5). Migrations are now immutable once applied.

## [5.7.0] — 2026-03-29

### Added
- **In-app messaging system** — Server-driven messages from Supabase without app updates. Rich actions (yes/no/email/radio/slider/text), targeting by version/usage/entitlements, repeat modes (once/always/interval), auto-entitlement on email submission (AIsaac boost 50/day)
- **Bortle sky quality column** — Fractional Bortle class (e.g. B4.8) from site coordinates. Primary: VIIRS 2024 satellite data via Supabase. Fallback: embedded Falchi 2015 atlas grid (1.6 MB).
- **Target name normalization** — Canonical target names for consistent cross-session grouping. "NGC 7000" = "NGC7000", "Orion Nebula" = "M42", "IC 63 Ghost" = "IC63". ~150 common name aliases
- **History chart summary cards** — Row of 5 cards above charts: Frames, Nights, Best FWHM, Trash Rate, Targets. Color-coded trash rate
- **Algorithm versioning** — kAlgorithmVersion constant (=10) + ALGORITHM_CHANGELOG.md. DB records carry version for future re-analysis. Stale records indicator in History window
- **App start telemetry** — Anonymous fire-and-forget ping to Supabase (machine hash, version, chip, cores, RAM)
- **Open Database/iCloud Directory** — File menu items to quickly access hidden data directories
- **AIsaac knowledge update** — Comprehensive knowledge about Frame History, Archive Scanner, Charts, Bortle, Target Clustering, Moon data
- **Percentile-clamped Y-axis** — History charts use P2-P98 range, preventing outlier (e.g. 704K star count) from crushing the scale

### Changed
- **Charts fixed to window width** — No more horizontal scrolling, charts always fit the window
- **Night mode in all windows** — FrameHistoryWindow, BenchmarkStats, BenchmarkLeaderboard get full dark-adapted night mode via shared AppColors
- **Font scaling in all windows** — Cmd+/Cmd- now works in QuickStack, ColorCombine, Benchmark, ReleaseNotes windows
- **AIsaac Edge Function** — Dynamic per-device rate limit from device_entitlements table (email-verified users get 50 queries/day)

## [5.5.0] — 2026-03-27

### Added
- **Session-wide sanity check (Stage 1.5)** — Cross-group comparison using P10/P90 benchmarks. When 2+ metrics (FWHM, SNR, stars, eccentricity) are dramatically worse than the session's best-decile, frame is demoted to trash regardless of within-group z-score. Catches uniformly bad nights that z-scores normalize away
- **Uncertain quality tier** — Blue "?" icon for groups with <8 frames and ambiguous z-scores. Indicates low scoring confidence — visual inspection recommended. Treated like borderline for auto-mark
- **Filter-aware twilight detection** — Narrowband (Ha/OIII/SII) tolerates nautical twilight (sun -12° to -6°), RGB/L is garbage at nautical. Quality metrics panel shows "(OK for narrowband)" or "(degraded for R)" context
- **Automated January regression test** — 471-image test verifies zero false-Good classifications on known-bad data. Catches scoring regressions automatically

### Fixed
- **R9 chain detection timing race** — PrefetchCache merged all per-image callbacks (noise, stars, progress) into single MainActor task. Guarantees starChainFraction is populated before scoring runs
- **Compare with Best cross-group fallback** — When the same filter group's "best" frame is also garbage, Compare now searches across all filters and exposures for a genuinely good reference frame
- **Session sanity false positives** — Multi-group guard ensures session sanity only runs when pool has 2+ filter/night groups. Severe single-metric outlier (FWHM >1.4× P10) catches L-filter frames where SNR is acceptable but seeing is catastrophic

### Changed
- **Lighter orange borderline icons** — More visually distinct from red trash icons. HSB values shifted for all 4 severity levels

---

## [5.4.0] — 2026-03-27

### Added
- **Font size scaling (Cmd+/Cmd-/Cmd+0)** — Adjustable UI font size across file list, header inspector, session overview, and compare window. Persisted via iCloud sync. Range 0.7x–1.5x
- **Auto-Mark toolbar button** — Culling autopilot promoted to main toolbar with colorful gradient icon (green→orange→red). One-click access to Conservative/Balanced/Aggressive auto-marking
- **Toolbar reorganization** — Buttons grouped by function with visual dividers: File ops | Actions | Stacking | Display settings | Search. Toggle labels reformatted to two-line layout

### Fixed
- **False satellite trail detection on extended objects** — RANSAC collinear detection falsely triggered on galaxy knots in edge-on galaxies (M82, NGC 4565, NGC 891), dropping star count from ~1150 to ~183 and causing "zero/near-zero stars" garbage classification. New axis ratio verification rejects false positives. Count correction now subtracts only trail detections instead of replacing with center-crop-only count
- **"What's New" button version drift** — Removed hardcoded version from button label. Release notes data is the single source of truth

### Changed
- **Benchmark button color** — Green → blue for visual differentiation from quality indicators

---

## [5.3.0] — 2026-03-23

### Added
- **Community Detection Learning (Phase 1)** — Opt-in anonymous session sharing to improve quality detection across the community. After PRE-DELETE confirm, anonymized metric averages (FWHM, SNR, trailing, retention rate) are uploaded to a shared database. No filenames, images, coordinates, or personal data — ever
- **Community baseline for cold start** — New equipment? No more waiting 30 frames for calibration. If other users with similar pixel scale have contributed data, you get instant quality baselines from the community. Gray lock badge distinguishes community baselines from local calibration (blue)
- **Community status bar toggle** — Clickable person icon next to iCloud indicator. Green when active, dimmed when off. Hover for privacy explanation
- **Server-side data validation** — Supabase trigger rejects physically impossible metrics on upload. Admin RPCs for monitoring and cleanup

---

## [5.2.1] — 2026-03-23

### Fixed
- **Compare window recommendation for trash frames** — Z-score-based trash frames now correctly show "DELETE — below quality threshold" instead of no recommendation. Previously, only garbage-reason trash showed DELETE
- **Compare "best" selection consistency** — Context menu "Compare with Best" now uses fine-grained z-score ranking (matching keyboard shortcut behavior) instead of coarse tier-only ranking
- **Compare window font size** — Quality metrics and recommendation text increased from 10pt to 13pt for better readability

---

## [5.2.0] — 2026-03-22

### Added
- **Filter-aware trailing penalties** — Trailing weight now depends on filter type: narrowband (Ha/OIII/SII) × 0.3, RGB × 0.6, luminance × 1.0, unknown × 0.7. Slight trailing in narrowband no longer over-penalizes precious integration time. Garbage thresholds, z-score weights, rescue rules, and SSWEIGHT all scale with the filter multiplier
- **FL-adaptive eccentricity detection (Rule 5)** — Frames with eccentricity > 2× the focal-length baseline are flagged as garbage regardless of FWHM or consensus. Adapts automatically to any optics: 468mm baseline 0.52, 2455mm baseline 0.23
- **Multi-reason garbage display** — Stage 1 now checks ALL rules independently; frames can show multiple garbage reasons simultaneously (e.g., "zero/near-zero stars" + "target shifted off sensor")
- **Decentered target detection (Rule 1b)** — When plate-solved coordinates (CRVAL1/CRVAL2) show the frame center shifted > 30% of FOV from group median, reports "target shifted off sensor (mount recenter)"
- **Twilight/dawn detection (Rule 10)** — Sun position computed from DATE-OBS (UTC) + site coordinates using NOAA solar algorithm. Civil twilight or daylight → garbage. Twilight phase shown in quality panel for all frames
- **SunCalculator** — New NOAA-based solar position calculator for twilight classification (Night, Astro twilight, Nautical, Civil, Daylight)
- **AIsaac knowledge tests** — Automated test suite validates AIsaac's system prompt covers all garbage reasons, quality tiers, twilight phases, and key pipeline concepts. Catches knowledge drift on any logic change
- **AIsaac prompt updated** — Full Rules 0-10 documentation, multi-reason support, twilight phase in per-frame data, FL-adaptive eccentricity explanation

### Fixed
- **Trailing detection false negatives** — Frames with extreme eccentricity but normal FWHM (e.g., RC12 at 2455mm) were incorrectly rated "Good" because `fwhmRulesOutTrailing` suppressed the trailing check. New Rule 5 bypasses this entirely
- **"Why" redundancy** — Removed duplicate "Why" line that showed identical text to "Garbage" reasons in quality metrics panel

---

## [5.1.3] — 2026-03-22

### Fixed
- **Splash screen checkbox** — "Don't show on startup" checkbox no longer triggers immediate window dismissal; preference saves and persists correctly
- **Background anomaly false positives** — Quality scoring Rule 7 no longer flags frames with lower background (clearer sky, more stars) as "abnormal background"; only elevated background (clouds/gradient/fog) is penalized

---

## [5.1.2] — 2026-03-21

### Added
- **Progress fuel bars** — blue progress bars in the status bar for scanning, header loading, downloading (NAS), and pre-caching with time estimates
- **Interleaved NAS pipeline** — downloads and pre-caching run concurrently; pre-caching starts after first 4 files download instead of waiting for all
- **Split fuel bar** — when both downloading and pre-caching are active, two stacked bars show both progress simultaneously
- **Unmark All (U key)** — clear all deletion marks across the session; also available as AIsaac command
- **Quality filter presets** — dropdown menu next to search field with Quality (q:trash/excellent), Filter (filter:Ha), and Metrics (fwhm:>5) presets
- **Quality tier filter syntax** — `q:trash`, `q:borderline`, `q:good`, `q:excellent`, `q:unscored` + color aliases (`q:red`, `q:orange`, `q:green`)
- **Trailing score filter** — `trail:>0.5` filters by trailing score
- **QuickLook OSC debayer** — Finder previews and thumbnails now show debayered color for one-shot-color (Bayer pattern) FITS/XISF files
- **Scroll to top on folder open** — file list scrolls to first image when opening a new session

### Fixed
- **NAS filter mismatch** — header enrichment deferred to after downloads complete (reads from local SSD cache instead of NAS); uses URL-based lookup instead of index-based to prevent sort-induced header misassignment
- **Slow navigation after caching** — applied stretch/settings now properly synced for interleaved prefetch path; `cacheMatchesCurrentSettings` returns true after caching completes
- **Prefetch main-thread stalling** — replaced `DispatchQueue.main.sync` cache checks with thread-safe `NSLock`-protected URL set; background operations no longer block on main thread
- **Quality icons before analysis** — frames show empty quality icon until actually measured during pre-caching (was falsely showing trash icon for unmeasured frames)
- **Download cancellation** — opening a new folder immediately cancels in-progress NAS downloads and pre-caching
- **Scanning overlay stuck** — loading phase properly cleared for NAS sessions after scan completes
- **Quality scoring race** — interleaved prefetch completion defers quality scoring to header enrichment completion, ensuring full header data is available

### Changed
- **AIsaac context** — loading/downloading/caching status included in session context; quality filter syntax documented in command help
- Progress bars use light blue (pre-caching) and dark blue (download/loading) instead of previous style

## [5.0.0] — 2026-03-20

### Added
- **AIsaac AI Assistant** — in-app AI powered by Claude, with streaming responses, voice input/output, per-frame deep analysis, and app control commands
- **Preset question chips** — Quality Summary, Smart Mark, Filter Advice, About This Object, Nearby Objects, Plan Tonight
- **Two-tier model** — Free Sonnet Buddy (included) or Opus Superexpert (user's own API key stored in macOS Keychain)
- **Equipment learning database** — remembers telescopes, cameras, filters, locations, and imaging history across sessions
- **Voice interaction** — hold mic button to speak, optional TTS for responses
- **App control via chat** — AIsaac can navigate, highlight, mark, filter, compare, open previews, and start stacking
- **Location-aware language** — detects imaging site from FITS headers, offers to respond in local language
- **Bortle zone awareness** — factors light pollution into all filter and target recommendations
- **Session planning** — "Plan Tonight" generates complete imaging plans with targets, filters, exposures, and timeline
- **Quality metrics in Header Inspector** — purple section showing all z-scores, tier, SNR contribution, reasoning
- **SmartCull in Help panel** — comprehensive 6-item FAQ covering all 4 pipeline stages
- **Unique session index** — # column shows stable 1-based index (not NINA frame number) for clear frame identification
- **SITELAT/SITELONG extraction** — supports NINA, LAT-OBS, OBSLAT header variants
- **Microphone + speech recognition entitlements**
- **Supabase Edge Function** — proxy to Claude API with rate limiting, error handling, Pushover alerts, rolling auth token

### Changed
- **App renamed** — "AstroBlink & AIsaac" (display name, About, Help, window title)
- **maxConcurrentDecodes** — 6 → 8 for high-core machines
- **minGroupSize** — 10 → 6 for quality scoring of small filter groups
- **SmartCull in README** — new section in Complete Feature List

## [4.6.0] — 2026-03-19

### Added
- **SmartCull Quality Engine** — Multi-stage scoring with rescue rules for borderline frames
  - Stage 3 Rule A: FWHM + noise within group norm → rescued to good
  - Stage 3 Rule B: Star count dip with good FWHM → rescued (transient event detection)
  - Stage 3 Rule C: FWHM-only trash → promoted to borderline
  - Stage 4: Group-level FWHM sanity check for z-score trash
- **Quality reasoning ("Why?")** — Human-readable explanations in quality tooltips
  - New `reasoningText` field on QualityBreakdown
  - Explains dominant penalty, rescue reasons, and percentile position
- **BatchQualityAnalysisTests** — Ground-truth calibration test suite with annotated thumbnails + CSV export

### Fixed
- **Trailing false positives eliminated** — FWHM cross-check in Rule 5 prevents flagging sharp frames as "elongated" (real trailing always degrades FWHM)
- **noiseZ explosion** — Individual z-scores capped at ±3.0 in QualityBreakdown (was raw, could be 10922 in homogeneous groups)
- **Background anomaly sensitivity** — Threshold scales with group size (small groups < 20 frames use wider threshold)
- **Z-score trash threshold** — Widened from -1.5 to -2.0 (Stage 1 garbage catches truly bad frames; z-score trash now requires 2σ below average)
- **Sort tiebreaker** — Within any sort order, time is always ascending (chronological within the same night). Only grouping columns + first metric used as sort keys; no extra metrics that break time ordering.
- **Direct re-sort after scoring** — Eliminates timing issues with indirect flag mechanism

### Changed
- borderlineSeverity ranges updated for wider threshold (-0.5 to -2.0 span)
- Trailing consensus threshold raised from 0.4/0.7 to 0.5/0.8 for Rule 5b

## [4.5.0] — 2026-03-19

### Added
- **Priority Navigation Queue** — Dual-queue caching architecture for perceived-instant navigation during initial cache. When browsing to an uncached image, a high-priority queue (`.userInteractive` QoS) decodes the current image ±2 neighbors first, while background fill continues at lower priority. Auto-refreshes display when priority preview completes.
- **Async GPU Preview Generation** — Final GPU pass (bin2x → STF → post-process → mipmaps) uses `addCompletedHandler` instead of `waitUntilCompleted()`, freeing worker threads ~2-3ms earlier per image for the next decode.

### Changed
- **Concurrency Increase** — Background queue uses up to 6 workers, priority queue adds 2 more, total max 8 concurrent decode operations on high-core-count machines (was 6 max).

### Fixed
- **File List Focus** — Opening a folder now correctly focuses the file list table for immediate keyboard navigation, instead of focusing the header inspector table.
- **File List Scroll Stutter** — Reduced scroll disruption during caching: soft refreshes (cache checkmarks, quality icons) now reload only visible rows instead of full `reloadData()`. Selection change color updates use lightweight `textColor` property change instead of cell rebuilds.

## [4.4.0] — 2026-03-18

### Added
- **Color Combine** — Combine mono filter stacks into RGB color images directly in the app. Auto-detects filters (Ha, OIII, SII, L, R, G, B with broad alias matching), auto-selects best palette preset (SHO, HOO, LRGB, HSO, HaRGB, Custom). Per-channel weight sliders with on-release recombine. Optional luminance blending for LRGB. Full post-processing (stretch, dark, sharp, contrast, color, denoise, deconvolution). Result window auto-opens when combine completes. Save PNG export.
- **Min/Max Pixel Rejection** — Per-pixel per-channel min/max tracking during warp accumulation. Automatically subtracts the single brightest and darkest values when ≥3 frames contribute. Effectively removes satellite trails (1 bright frame) and hot pixels. No UI toggle needed — always active, transparent to user.
- **Lanczos-3 Interpolation** — Optional 6x6 sinc-windowed interpolation kernel for sharper stacking on large dither offsets. Selectable via segmented picker in stacking progress panel. Default remains bilinear for speed.
- **Adaptive Triangle Matching** — On alignment failure, retries with wider triangle set (25 stars, up from 20) and looser inlier threshold (15px vs 10px). Dramatically reduces alignment failures on wide-dither sessions like M81.

### Changed
- **Triangle Star Limit** — Increased from 15 to 20 (C(20,3) = 1140 triangles vs 455). Better coverage for large dither patterns.
- **V1 NormalStacker Removed** — Deleted QuickStackEngine.swift (781 lines), V1 views (920 lines), V1 toolbar button and all references. LightspeedStacker (V2) is now the sole stacking engine.
- **Dark Slider Position** — Moved between Stretch and Sharp in all result windows (LightspeedStacker, Color Combine, Image Preview).

## [4.3.0] — 2026-03-17

### Added
- **Per-Setup Calibration Database** — Learns from user actions (mark/unmark/commit) to build per-setup quality baselines using Welford's online algorithm. Persistent JSON files in `~/Library/Application Support/AstroBlinkV2/Calibration/`. Keyed by anonymized SHA256 hardware fingerprint (telescope+camera+FL+pixelSize). Designed for future Supabase community learning.
- **Absolute Quality Floor** — Frames within 1 MAD of the learned baseline for ALL metrics are locked as KEEP — z-scores cannot override. Prevents the "death spiral" where relative scoring always finds "the worst" even in excellent sets. Requires ≥30 learned frames per setup.
- **Convergence Detection** — Monitors quality spread (std dev of z-scores). When spread < 0.3, displays "Culling complete — quality is uniform". Also detects SNR stopping: warns when SNR loss % exceeds integration loss %.
- **Stack Readiness Meter** — Status bar health bar (0-100%): 40% uniformity + 35% SNR retention + 25% absolute floor coverage. Green ≥95%, yellow 80-95%, orange 60-80%, red <60%.
- **SSWEIGHT Export** — Toolbar button writes SubframeSelector-compatible SSWEIGHT keyword (float, 0-100) into FITS/XISF headers for WBPP integration. Formula: `clamp(0, 100, 50 + z*20) * (1 - trailing*0.5)`. CSV backup created alongside.
- **Lock Badge** — Blue lock.circle.fill SF Symbol overlay on quality icons for calibration-locked KEEP frames.
- **Calibration Status** — Quality scoring status bar message shows learning progress ("Learning... (N/30 frames)") or calibrated state with frame/session counts.
- **CalibrationDatabaseTests** — 11 tests: fingerprint hashing, Welford's mean/variance, MAD thresholds, profile learning, agreement rate.
- **ConvergenceDetectorTests** — 8 tests: convergence detection, SNR stopping, readiness scoring, edge cases.

### Fixed
- **QualityEstimator test data** — `testBestFrameDetectedAsExcellent` and `testRecommendationLabelNotSetForExcellent` used starCount 800 vs group median 200, triggering starCountAnomaly Rule 6. Changed to 350 (< 1.8× median).

## [4.2.0] — 2026-03-17

### Added
- **Star Trailing Detection (Industry First)** — Orientation consensus analysis using circular statistics on star position angles (PAs). When >50% of stars agree on elongation direction, it's a tracking error — not optical aberration. First astrophotography tool to use this approach.
- **Adaptive Eccentricity Aperture** — FWHM-scaled measurement radius `min(15, max(5, FWHM×2.5))` instead of fixed 3px. Captures PSF wings where trailing is visible. Bright stars measured via annular region (skips saturated core).
- **Focal-Length-Adaptive Thresholds** — Baseline eccentricity model `0.8/sqrt(FL/200)` automatically adjusts for optical setup. Short FL (468mm) allows more optical aberration; long FL (2423mm) expects tighter PSF. Uses FOCALLEN from FITS headers.
- **TrailingAnalyzer Engine** — New module: circular statistics on PAs (doubled-angle method), consensus detection, focal-length baseline model, trailing score [0..1] combining elongation excess + consensus strength.
- **Star Count Anomaly Detection** — Flags frames with >1.8x group median star count as garbage (doubled stars from tracking/dithering jumps).
- **StarAnalyzerTests** — Blackbox test harness for multi-setup validation. Auto-discovers test data folders, generates annotated PNGs with PA direction lines, consensus arrows, and relative color coding. Extracts FITS headers for full hardware context.
- **Position Angle + Axis Ratio** — StarDetail struct now stores PA of elongation axis [0..180°) and minor/major axis ratio [0..1] per star. Used for consensus analysis and compare view visualization.

### Changed
- **Eccentricity Measurement** — 60 measured stars (was 30), 10px crowding distance (was 15px), full-res position refinement via `refinePositions()`. Relaxed saturation threshold (99.5%) for shape measurement to include bright stars.
- **Quality Scoring** — `trailingScore` replaces raw eccentricity in garbage detection and z-score computation. Garbage rule: `trailingScore > 0.7` OR `(>0.4 with >70% PA consensus)`.
- **Quality Tooltips** — "Trail" metric replaces "Ecc" in z-score breakdown.

### Validated
- Tested across 5 optical setups: RC12 (2423mm f/8), refractor 140mm (904mm), refractor 85mm (468mm f/5.5), RASA 11" (620mm f/2.2). Cameras: ASI6200MM, ASI2600MC, ASI6200MC. 1338 good + 117 bad frames.

## [4.1.0] — 2026-03-17

### Added
- **Compare Star Overlay** — Compare window (C key) now shows colored circles on measured stars: green (round), orange (borderline ecc 0.3-0.5), red (elongated >0.5). Toggle on/off with switch. Per-star eccentricity, HFR, and FWHM stored during precache for visualization.
- **"Why Worse" Info Bar** — Compare window bottom bar shows metric-by-metric comparison (Stars, FWHM, HFR, Ecc, SNR % of best) plus recommendation label.
- **Global Quarantine (Q key)** — Move all marked files to `~/Desktop/Astro-Quarantine/` regardless of source folder. Same undo (Cmd+Z) as PRE-DELETE. Sandbox-safe with NSOpenPanel fallback.
- **Freeze-Stamp Processing** — Stack result windows now have Freeze/Unfreeze buttons for sequential processing. Freeze bakes current adjustments into a new base layer, then apply further adjustments on top. Full undo stack.
- **Best Frame Metrics Comparison** — Stack result windows show "Best frame vs N stacked" row with Stars, FWHM, HFR, Ecc, and estimated SNR improvement from stacking.
- **Compare Loading Indicator** — Floating "Preparing Compare..." panel with progress bar while images are decoded. Auto-dismisses when compare window opens.

### Changed
- **Compare Window Zoom** — Opens at fit-to-view (1.0x) when star overlay is present, instead of 300% zoom. Ensures all star circles are visible immediately.
- **Compare Window Focus** — Now receives keyboard/scroll focus immediately on open (makeKeyAndOrderFront).
- **Pre-Delete Dialog** — Better formatting with section headers, indented values, and blank line separators between Integration lost, SNR impact, and Tier breakdown.
- **Quality Tooltips** — Added section headers ("── Metrics ──", "── Recommendation ──"), better column alignment, and blank line separators for improved readability.
- **Stack Save Filename** — Now includes `_stacked-N` suffix (e.g., `M81_2026-03-12_H_stacked-14.png`).
- **Stack Preview Aspect Ratio** — Mini preview in stacking progress overlay now matches image aspect ratio instead of hardcoded 200×200 square.

### Fixed
- **Hide-Marked Selection** — Pressing H to hide marked files now correctly selects exactly 1 image (nearest to current). Previously left multiple files highlighted, which was confusing.
- **Stale Stack Preview** — Running a second stack no longer shows the previous stack's mini preview. Preview texture and star positions cleared at start.

## [4.0.0] — 2026-03-15

### Added
- **Star Eccentricity Detection** — 2D image moment analysis (SExtractor/DAOPHOT method) detects star elongation from tracking errors, wind shake, mount issues. Eccentricity > 0.6 = immediate trash. Weight 1.5x in quality scoring (highest — elongation can't be fixed by stacking).
- **SNR Contribution Score** — New "Contrib" column shows how much each frame adds to a weighted stack: `(SNR_i / SNR_best)^2 × 100%`. Hidden for trash frames. Placed next to Q column for quick assessment.
- **Per-Metric Quality Tooltip** — Hover any quality icon for z-score breakdown per metric (Stars, FWHM, HFR, Noise, Ecc) with arrows, SNR contribution %, and bold KEEP/DELETE recommendation based on stacking physics.
- **Orange Gradient Icons** — Borderline tier split into 4 visual sub-levels: light amber (nearly good) to deep orange (nearly trash), using hollow/filled exclamation marks.
- **Live SNR Retention Bar** — Status bar health bar showing real-time SNR retention % as you mark frames. Green (>95%) → Yellow (90-95%) → Orange (80-90%) → Red (<80%). Per-group breakdown on hover.
- **Deletion Impact Summary** — Enhanced pre-delete dialog shows integration time lost, SNR impact %, and quality tier breakdown before moving files.
- **Smart Keep/Delete Recommendations** — Research-backed labels: round stars = always KEEP (even with worse seeing). Elongated = DELETE. Based on Svalgaard comparison tests and stacking SNR physics.
- **Ecc column** — Visible by default after SNR. Shows median star eccentricity [0..1] with metric bar (lower = better).

### Changed
- **Compare with Best** — Now picks the truly best frame by continuous z-score, not an arbitrary one from the same quality tier.
- **Quality Sort** — Re-applies after every quality recomputation (not just initial load). Sort persists correctly after Reset.
- **QualityBreakdown struct** — Replaces old `(tier, zScore)` tuple. Pre-computes per-metric z-scores, SNR contribution, cached SNR^2, garbage reason, and recommendation label.
- **Status bar** — Removed pixel dimension/RGB info and filter display. Added SNR retention bar.

### Fixed
- **Metric bar scroll bug** — Fixed constraint accumulation causing all cell values to disappear after repeated scrolling. Proportional width constraints now properly removed from parent view on cell reuse.
- **Stretch slider sync** — Slider initial value now loads from saved UserDefaults instead of hardcoded 0.25.
- **compareWithBest selection** — Used `qualityTier.rawValue` (0-3 enum) instead of continuous z-score, picking arbitrary frames among same-tier images.

## [3.13.0] — 2026-03-14

### Added
- **Help: Background Tab** — Comprehensive FAQ-style documentation covering quality scoring (4-tier system with z-scores), metric bars, smart 4-case column sorting, STF stretching algorithm, debayering, denoise, deconvolution, triage tips.
- **4-Tier Quality Icons** — Full green (excellent), half-green (good), orange (borderline), red (garbage). Z-score shown on hover. Fine-grained sorting within tiers via raw z-score.
- **Compare with Best (C key)** — Side-by-side comparison with synchronized zoom/pan against the best frame in group. Opens maximized at 300% zoom. ESC to close.
- **Metric Bar Indicators** — Per-group red-to-green bars below Stars, FWHM, HFR, SNR values showing relative ranking within the same target+filter+exposure group.
- **Context Menu Enhancements** — Open With... (PixInsight, etc.), Show in Finder, Compare with Best.
- **Pitch-Black Frame Detection** — Frames with no stars and no noise data (camera failure, shutter stuck) marked as garbage.
- **Splash "Don't show on startup"** — Checkbox to suppress splash screen on launch.

### Changed
- **Smart Column Sorting** — 4-case auto-sort by session type with exposure as grouping element. Sort fires once after initial precache using recommended order (not saved layout).
- **Quality Scoring Refinements** — Two-stage detection, star weight 1.2x, narrowband 25% garbage threshold, FWHM/HFR sort ascending.

### Fixed
- **FITS Special Characters** — `fits_open_diskfile` replaces `fits_open_file` for bracket/parenthesis support.
- **Initial Sort Timing** — Sort correctly fires after first precache completes, regardless of saved UserDefaults column order.
- **PNG Export Colors** — RGBA vs BGRA pixel format check prevents R/B channel swap.
- **vDSP STF Bug** — Fixed `vDSP_vsadd` scalar parameter misuse in preview STF computation.

## [3.12.0] — 2026-03-14

### Added
- **Double-Click Image Preview**: Open any image in a floating window with Stretch, Sharp, Contrast, Dark, Color, Denoise, and Deconvolution sliders. Multiple windows for side-by-side comparison.
- **GPU Bilateral Denoise**: Two-pass noise reduction — bilateral filter (pixel noise) + chrominance denoise in YCbCr (color patches). 0-200% slider.
- **Richardson-Lucy Deconvolution**: Iterative GPU deconvolution with Gaussian PSF. Toggle between RL and multi-scale Unsharp Mask (USM). 5-20 iterations.
- **OSC Debayer in Stacking**: Color camera images debayered (GPU bilinear) before stacking — full-color stacked results.
- **Hot/Cold Pixel Rejection**: GPU cosmetic correction before stacking — sigma-clipped median detects and replaces hot/cold pixels.
- **Color Saturation Slider**: 0-3x saturation control in all result windows (RGB images only).
- **Leaderboard Latest Badge**: Most recent personal entry highlighted with bold fonts and green "LATEST" badge.

### Changed
- **True Star Count**: Stars column shows actual total detected stars (GPU atomic counter), not capped at 50.
- **Dynamic Column Order**: Auto-reorder columns based on single vs multi-object sessions after header enrichment.
- **Center-Crop Quality (70%)**: HFR, FWHM, noise stats measured from center 70% of image — excludes edge optical effects.
- **Per-Channel STF Stretch**: Unlinked per-channel c0/mb with Linked toggle. Precomputed from full-res data via STFCalculator.
- **Benchmark Icon**: Medium dark green speedometer icon.
- **Benchmark Default Tab**: Session Load tab shown by default when no stacking data.
- **File List Auto-Focus**: Keyboard focus set to file list after initial load for immediate arrow key navigation.

### Fixed
- **PNG Export Colors**: Correct RGBA/BGRA handling — red channel no longer swapped with blue.
- **vDSP STF Bug**: Fixed vDSP_vsadd API misuse (&scalar vs [scalar]) that corrupted MAD computation in preview STF.
- **Splash Dismiss**: Splash screen dismisses on any click (inside or outside window).
- **Stretch Slider**: Precomputed STF params only used at default 25% — slider adjustments now recompute correctly.

## [3.10.0] — 2026-03-13

### Added
- **About / Splash Screen**: Custom About window replacing standard macOS panel. Shows app icon, version, social links, Tell a Friend share sheet, What's New button, and App Store link. Displays as splash on launch (auto-dismiss after 6s or click outside).
- **Tell a Friend**: Native macOS share sheet for recommending AstroBlinkV2 — available in About window and Release Notes.

### Changed
- **Quality Scoring**: Cross-night comparison by default. Groups by filter + target + exposure only (removed night grouping). Consistently bad nights now score lower overall instead of being judged only within their own night.
- **Toggle Order**: Toolbar toggles reordered to Apply All → Debayer → Lock STF → MeridianFlip for consistent left-to-right workflow.
- **Benchmark Icon**: Light blue speedometer, positioned right of Night toggle.
- **Leaderboard Chip Column**: Left-aligned header to match textual column content.
- **Toolbar Cleanup**: Removed MEM/CPU system stats from toolbar row 1.

### Fixed
- **Star Column Empty**: `displayStarCount` now includes GPU-computed star count (`computedStarCount`), not just NINA-sourced `starCount`.
- **Spacebar Marking**: Keyboard-highlighted rows now correctly toggle pre-delete marks. Works with multi-selection and filtered views (hideMarked, showOnlyMarked, search filter).
- **Benchmark Total Ready Time**: `totalSessionDuration` is now a frozen stored value instead of a computed property. Stops counting once both caching and header enrichment complete.
- **Lock STF Darkening**: Locking STF while showing a cached preview no longer causes images to go dark. Current image is decoded first to capture correct STF params.
- **Stretch Slider + Lock STF**: Moving the stretch slider while STF is locked now recalculates STF params AND re-freezes the lock, so the change is visible.
- **Reset Sliders**: Reset now restores `applyAllEnabled = true`, matching the exact state after initial folder load.

## [3.9.0] — 2026-03-13

### Added
- **Anti-Moiré Trilinear Filtering**: GPU mipmap generation + trilinear sampler eliminates moiré artifacts when images are zoomed out on lower-resolution screens (MacBook 13"/14"). Pixel-accurate nearest-neighbor zoom preserved when zoomed in.
- **Leaderboard Copy Button**: Copy entire leaderboard as tab-separated text for pasting into spreadsheets or forums.

### Changed
- **Leaderboard Layout**: Proper column alignment with consistent spacing, increased font sizes (10→11pt), divider between headers and data, wider window (920px). All numeric columns right-aligned, chip name left-aligned.
- **Leaderboard Limit**: Fetch up to 1000 entries (was 200), ordered by newest first.

### Fixed
- **Calibration Frame Filtering**: Flexible case-insensitive substring matching for DARK/FLAT/BIAS in filenames and folder names. No longer requires strict NINA `_DARK_` underscore pattern.

## [3.8.0] — 2026-03-13

### Added
- **Lights-Only Folder Scan**: When opening a folder, calibration frames (DARK, FLAT, BIAS) are now automatically excluded. Detection works via both NINA filename tokens (`_DARK_`, `_FLAT_`, `_BIAS_`) and calibration subfolder names (`DARK/`, `FLAT/`, `BIAS/`, `DARKS/`, `FLATS/`, etc.). Individual file selection bypasses this filter so you can still open any file type directly.

## [3.7.0] — 2026-03-13

### Added
- **Benchmark Sharing & Leaderboard**: Share your stacking and session load benchmarks anonymously with the community. See how your machine ranks against others. Powered by Supabase with privacy-first design (only hardware specs and timing shared, machine identity is a non-reversible SHA256 hash).
- **Session Load Benchmarks**: New "Session Load" tab in the leaderboard — compare file scanning, first image display, header reading, and pre-caching performance across machines. Ranked by MB/s throughput, auto-detects local SSD vs network storage.
- **Sortable Leaderboard Columns**: Click any column header to sort ascending/descending. Active sort column highlighted with chevron indicator. Secondary sort by primary metric on ties.
- **Release Notes in Help Menu**: "What's New" menu item shows release notes for each version directly inside the app.
- **Share & Compare Button**: Green prominent button in Quick Stack result windows and Benchmark Stats window. Uploads benchmark and opens the community leaderboard.
- **Speedometer Toolbar Icon**: Quick access to Benchmark Stats from the main toolbar.
- **Duplicate Prevention**: Identical benchmarks are detected before upload and silently skipped.

### Changed
- **Toolbar Layout**: Thin separator line between toolbar icons and image settings row. Image settings (stretch, sharp, contrast, dark) are now centered. MeridianFlip toggle moved to toolbar row 1 between Lock STF and Apply All.
- **Reset Button**: Now shows icon + "Reset" label for clarity.
- **Toolbar Spacing**: Slightly increased padding between main toolbar icons.
- **Leaderboard Ranking**: Stacking benchmarks ranked by t/frame (seconds per frame) instead of absolute time for fair comparison across different frame counts. Added ms/MP/frame metric for cross-resolution comparison.

## [3.6.0] — 2026-03-12

### Added
- **GPU-Accelerated Star Metrics**: HFR (Half-Flux Radius) and FWHM (Full Width at Half Maximum) are now automatically computed for every image during session loading using GPU star detection + CPU Gaussian fitting. No external software or FITS header data required.
- **ROTATOR-based Meridian Flip Detection**: For mounts without PIERSIDE header (e.g. ZWO ASIAIR on AM5), AstroBlinkV2 now detects meridian flips from the ROTATOR angle (~180° change).
- **"Night" column**: New default-visible column showing the astronomical observing night (evening date). Images captured after midnight are correctly attributed to the previous evening's session.
- **Header Inspector: Copy support**: Multi-row selection with Cmd+Click/Shift+Click, Cmd+C to copy selected rows as "KEY = VALUE" lines, plus a "Copy All" button.
- **Quality score tooltips**: Hovering over the Q column now explains the score meaning or why it's empty (e.g. "needs ≥20 images per group").

### Changed
- **Column order**: Quality metrics (Q, SNR, FWHM, HFR) now grouped together right after Filter for quick scanning. "Date" column moved to hidden-by-default (replaced by "Night").
- **Observing night grouping**: Quality scoring and Session Overview now group by astronomical night (evening date) instead of calendar date. Sessions spanning midnight are no longer split into two groups.
- **Star detection shared**: Extracted star detection into shared `StarDetector` utility used by both QuickStack engines and the new star metrics pipeline.

### Fixed
- **FWHM computation**: Replaced coarse 0.5px annuli radial profile (always returned ~2.50) with linearized Gaussian fit for accurate, per-star FWHM values.
- **Star metrics coverage**: Relaxed star filtering criteria (saturation 95%→98%, edge margin 15→12px, crowding distance 20→15px, min stars 3→2) so more images get computed metrics.
- **Stars column**: No longer shows internal measurement count (capped at 30). Only displays header/filename-sourced star counts to avoid confusion.

## [3.5.1] — 2026-03-12

### Fixed
- UTI declarations: removed exported UTIs, use standard identifiers.

## [3.5.0] — 2026-03-11

### Added
- **Quality Estimator**: Automatic frame quality scoring using z-scores within filter/object/night/exposure groups (min 20 frames). Metrics: FWHM, HFR, StarCount. Filter-aware weighting for narrowband (Ha/OIII/SII). Three tiers: good (green checkmark), uncertain (orange minus), trash (red X).
- **SNR Column**: Signal-to-noise ratio computed from noiseMedian/noiseMAD, sortable and searchable (`snr:<10`).
- **Quality column**: Color-coded SF Symbol icons in file list.
- **noiseMAD metric**: Robust noise estimation for quality scoring.

### Changed
- **Column order**: Filename moved right in default layout. Quality metrics (Q, SNR) promoted to early positions.
- **4-level sort**: Column sorting now supports 4 sort levels (was 3).

## [3.4.0] — 2026-03-10

### Added
- **LightspeedStacker (V2)**: GPU-accelerated stacking engine — ~15s for 16 frames vs ~102s with NormalStacker. GPU warp+accumulate Metal kernel, parallel star detection via TaskGroup, hash-based triangle matching O(1), vDSP normalization.
- **Dual Stacker UI**: NormalStacker (turtle icon) and LightspeedStacker (bolt icon) side by side in toolbar.
- **Benchmark Stats Window**: Horizontal bar chart showing file scanning, first image, header reading, caching, Quick Stack durations plus live memory/swap usage (Window menu).
- **Photoshop-style Zoom**: Click-drag horizontal zoom in Quick Stack result window, plus pinch-to-zoom and scroll-to-pan.

## [3.3.0] — 2026-03-10

### Added
- **SNR Column**: Signal-to-noise ratio in file list, computed from noise statistics, sortable and searchable.
- **Memory Budget Warning**: Warns before caching if session exceeds 70% of physical RAM, with reduction percentage and safe image count recommendation.
- **Quality Overview Help**: Embedded example screenshot, enlarged window (600×750), real-world example data walkthrough.

### Changed
- **Status bar stats**: Replaced pixel dimensions with cache/file size stats (e.g. "108 cached (6.0 GB) — Raw: 10.2 GB").
- **Session overview panel**: Top-aligned layout (was vertically floating).

### Fixed
- **File list focus**: Fixed Shift+Space multi-mark and keyboard nav stealing focus to header inspector table.

## [3.2.0] — 2026-03-10

### Added
- **Quick Stack**: Select 3+ subs and stack with triangle star matching + affine alignment. GPU bin2x pre-processing, blue star crosses, full result window with 4 sliders + Save as PNG. Same-target validation (name + RA/DEC).
- **Save as PNG**: Export stacked results with current adjustments, smart filename from session metadata.

### Changed
- **Doubled slider ranges**: Stretch 0–100%, Sharpening -4/+4, Contrast -2/+2, Dark Level 0–1.0.
- **vDSP-optimized rendering**: Quick Stack result slider adjustments ~5-10x faster.
- **Quality Overview**: Interactive ? help button with beginner-friendly walkthrough. Brown replaces yellow for readability. Expanded quality section, compact fact sheet.

### Fixed
- Zoom +/- keys no longer lose file list focus.
- Header inspector scroll position preserved across image navigation.

## [3.0.0] — 2026-03-09

### Added
- **Spotlight-style Search**: Real-time toolbar filtering with `column:value` syntax (e.g. `filter:Ha`, `fwhm:>4`, `file:Veil`). Plain text searches across all columns. Column aliases (`fil`, `obj`, `cam`). Numeric operators (`>`, `<`, `>=`, `<=`, `=`).
- **Cmd+M Move to Folder**: Move checkmarked files to any destination folder with "Create New Folder" dialog. Full undo via Cmd+Z.
- **H Cycles 3 View States**: All files → hide marked → show only marked → all. Orange "Only Marked" pill in status bar.
- **Lock STF (S key)**: Freeze STF stretch params from current image for brightness comparison across frames.
- **Apply All**: Bake current stretch + post-processing into all cached previews for instant navigation.
- **GPU Post-Processing**: Real-time sharpening (unsharp mask), contrast (S-curve), and dark level sliders via Metal compute.
- **Mark/Unmark Filtered**: Batch checkmark all search results for quick triage.
- **Persistent Settings**: Sliders, toggles, column order remembered across sessions via UserDefaults.
- **19 default-visible columns**: Date, Time, Type, Camera promoted to default-visible.

### Fixed
- OSC debayer: proper mono/color toggle with correct stretch for both modes.
- Keyboard focus stays on table after clicking image/sliders.

## [2.2.0] — 2026-03-09

### Added
- **Lock STF toggle** (S key): Freeze exact c0/mb stretch params for brightness comparison.
- **Apply All toggle**: Bake stretch + post-processing into all cached previews.
- **GPU post-processing pipeline**: Sharpening, contrast, dark level sliders via Metal compute.
- **Persistent settings**: All sliders and toggles saved via UserDefaults.

### Changed
- Redesigned toolbar with SF Symbol toggles + status bar pills.
- Debayer pill hidden when session has no OSC images.
- Real-time CPU/memory stats in status bar.

### Fixed
- updateNSView now respects debayerEnabled + stretchStrength (was overriding user).
- Red-on-blue selection readability in night mode.

## [2.1.0] — 2026-03-08

### Added
- **QuickLook Preview Extension**: Spacebar preview in Finder shows STF auto-stretched FITS/XISF images. CPU rendering with 65536-entry LUT per channel, parallel row processing. Bin2x for images >4096px.
- **QuickLook Thumbnail Extension**: Thumbnail provider for FITS/XISF in Finder.

## [2.0.1] — 2026-03-08

### Fixed
- PRE-DELETE sandbox permission when files opened individually (request folder access via NSOpenPanel).

## [2.0.0] — 2026-03-08

### Added
- **8-Phase Performance Optimization**: Up to 5x faster on local SSD, 8x faster on NAS/10GbE.
  - Concurrent FITS decode via cfitsio `_REENTRANT` (4x throughput)
  - Zero-copy Metal buffers via `posix_memalign` + `bytesNoCopy` (-116 MB/image)
  - GPU bin2x compute kernel (30–150 ms → <1 ms per image)
  - Sliding window prefetch via OperationQueue (50% less stall)
  - Parallel header reading via `concurrentPerform` (6x faster)
  - Vectorized STF median via `vDSP_vsort` (3x faster)
  - Combined GPU command buffers (single submission)
  - Parallel network file copy (4 concurrent streams)
- **Ambient/focuser temperature columns** in file list.
- **Page Up/Home, Page Down/End** jump to first/last image.

### Changed
- Status bar rearranged: selections left, general info right.
- Navigation: arrow keys stop at boundaries (no wrap-around).
- Column order: checkbox, #, filename, object, filter, exp, amb, foc, temp, gain, size, fwhm, hfr, stars, subfolder.

## [1.5.0] — 2026-05-02 (iOS AstroFileViewer)

### Added
- **TIFF support (.tif, .tiff)** — Open 8-bit, 16-bit, and 32-bit float TIFF files alongside FITS and XISF. Decoded via system ImageIO (no new dependency). Supports mono and RGB(A); alpha channel is dropped, multi-page TIFFs use page 0. 32-bit float TIFFs auto-detect range: values in [0,1] (PixInsight, GraxPert linear) are scaled by 65535; pre-scaled DN values are passed through and clamped. The full STF auto-stretch + denoise + gradient + dark + sharpen pipeline works identically to FITS/XISF.
- **TIFF caveat** — TIFF files have no FITS keywords, so the header inspector shows nothing for them. Filter, exposure, gain, target, and plate-solve fields are unavailable. The image-quality controls work identically because they operate on pixel data, not headers.

## [1.4.1] — 2026-04-08 (iOS AstroFileViewer)

### Fixed
- **Float FITS support** — Decoder now checks BITPIX before choosing read datatype. Float FITS (BITPIX=-32/-64, used by AstroPixelProcessor, PixInsight, and GraxPert) is read as TFLOAT with auto-range detection. Integer FITS unaffected.

## [1.4.0] — 2026-03-23 (iOS AstroFileViewer)

### Added
- **File history & swipe navigation** — Files are cached locally in Documents/FileCache/ (max 10 files, 2 GB). Swipe left/right to navigate between previously opened files. Works even after app restart. Translucent chevron arrows indicate available navigation.
- **Enhanced status bar** — Shows position in history, date/time (DATE-OBS), filter, and dimensions: "1/5 2025-11-12 20:53 | Ha | 9576 x 6388 Mono"
- **Dark point slider** — Raises the black point to clip faint background noise. Range 0–100%, applied after STF stretch. Same algorithm as macOS AstroBlink.
- **GPU bilateral denoise** — Edge-preserving 5x5 bilateral noise reduction (0–300%). Smooths background noise while keeping stars and edges sharp.
- **Gradient correction slider** — Adjustable removal of linear light pollution gradients (0–300%). Fits a plane to an 8x8 grid of 20th-percentile background samples.
- **Auto-rotate** — Landscape images are automatically rotated to fill the screen in portrait mode. Zero-cost UIImage orientation metadata. Toggle in adjustments panel.
- **Swipeable adjustments panel** — Drag down to dismiss the slider panel. Drag handle at top.
- **Persistent settings** — All sliders and toggles saved via UserDefaults and restored on next launch.
- **Help & About view** — Comprehensive help section with "Play Around!" encouragement, all controls documented, tips, and about info. "Buy me a coffee" support link at top.

## [1.3.0] — 2026-03-08

### Added
- **Bin2 display** for large sensor images (>8192px) — prevents crash on ZWO ASI6200MM (9576×6388).
- **Stretch slider** from 0% (fully linear) to 100%.

## [0.9.7] — 2026-03-08

### Added
- **Debayer toggle** (D key): OSC Bayer pattern detection (RGGB/GRBG/GBRG/BGGR) from headers, GPU bilinear interpolation, default OFF for speed.
- **Night mode** (N key): Red-on-black UI for dark-adapted vision.
- **Stretch slider**: Adjustable 0–100% stretch strength per image.
- **Splash screen**: About panel on launch, auto-dismiss after 2 seconds.
- **Cache indicator**: Checkmark next to cached filenames.
- **App Nap prevention**: Background processing continues during caching.
- **Two-phase loading**: Fast filename scan + background header enrichment in parallel.

### Fixed
- Image navigation for uncached images.
- Debayer toggle refreshes currently displayed image immediately.

## [0.9.4] — 2026-03-07

### Added
- **Initial public release**: Fast visual culling tool for astrophotography sessions on macOS.
- Metal GPU rendering with PixInsight-compatible STF auto-stretch.
- FITS/XISF decoding via libxisf + cfitsio (all compression formats).
- NINA filename token parsing (date, target, time, filter, exposure, gain, temp, HFR, stars, etc.).
- Integrated side panels: Header Inspector + Session Overview with Fact Sheet generator.
- Pre-delete workflow: mark with Space, move to `_predel/` subfolder with Cmd+Backspace, full undo stack.
- Multi-level column sorting (click to sort, drag to reorder, 20+ columns).
- Keyboard-first navigation with key repeat for rapid blinking.
- Smart folder scanning with subfolder auto-detection.
- Individual file selection support.
- Network volume caching with 4 parallel streams.

### iOS — AstroFileViewer v1.0.0
- FITS/XISF viewer for iPhone/iPad with STF auto-stretch, pinch-to-zoom, header inspector, Save to Photos.
