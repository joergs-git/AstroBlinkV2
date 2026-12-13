# AstroBlink & AIsaac

**Fast visual culling for astrophotography sessions on macOS — now with AI-powered session analysis.**

Blink, mark, stack — triage your astro XISF, FITS subs in seconds. GPU-stretched viewer with LightspeedStacker, QuickLook, SmartCull quality scoring, and the fastest keyboard workflow on macOS. **NEW: AIsaac, your built-in AI astrophotography assistant.**

AstroBlink lets you blink through hundreds of FITS and XISF sub-exposures in seconds, mark the bad ones, and move them out of the way — without ever permanently deleting a single file. Inspired by PixInsight's Blink, built from the ground up for Apple Silicon.

Super lightweight (~5 MB app size), yet high performance — Metal GPU compute for real-time auto-stretch, star detection, and eccentricity analysis. No Electron, no bloat. Pure native Swift + Metal, engineered for Apple Silicon with zero-copy GPU buffers and concurrent decode pipelines. Loads 500+ subs in seconds on M-series Macs.

Nice side effect: Finally you have a native XISF and FITS Quicklook for macOS. (press Spacebar shows a quick preview of the image). Was missing that for long! :-)

![macOS](https://img.shields.io/badge/macOS-14%2B-blue) ![Apple Silicon](https://img.shields.io/badge/Apple%20Silicon-optimized-green) ![License](https://img.shields.io/badge/license-GPLv3-blue)

---

## What's New in v6.14.0 (Build 131)

**Compare any two frames with each other.** Highlight two rows and press C (or right-click →
"Compare the 2 Selected Frames"): the Compare window shows exactly those two side by side instead
of one frame against the best of its group. Both sides carry the frame's number from the "#"
column, the star circles and their own recommendation; the better-rated frame is on the left,
with equal ratings the upper row. It needs no rating and works across filters, exposures and
targets. With any other selection C still compares with the best frame.

## What's New in v6.13.3 (Build 130)

**GPU work respects the limits of Intel graphics.** Stretch, debayer, star detection, stacking and
the other image operations were handed to the graphics card in blocks of a fixed size that Apple
silicon always allows, but Intel graphics may not. The block size now follows what the card
reports. A precaution after the Intel fix in 6.13.1 — nothing changes on Apple silicon, where
every measured value of the reference set is identical before and after.

## What's New in v6.13.2 (Build 129)

**AstroBin CSV: filters filled in out of the box.** The `filter` column of the AstroBin CSV block
stayed empty until you had entered AstroBin's numeric filter IDs yourself. L, R, G, B, Ha, OIII
and SII are now preset with Baader's 2" filters (CMOS-optimized R/G/B, UV/IR Cut / Luminance,
6.5 nm narrowband). Using other filters? Open **Filter IDs** once: each field shows the ID the CSV
carries and which filter a preset stands for — type your own number over it, or empty the field.
Your own entries are remembered and always win.

## What's New in v6.13.1 (Build 128)

**Blink movie export no longer comes out black on Intel Macs.** On a Mac with an Intel processor
the exported GIF or MOV had the right number of frames, but every one was black, while the blink
on screen was fine. The export read its frames back from the graphics card in a way that only
works on Apple silicon. That read is replaced — also for the VLM-Check mosaic, the frame picture
AIsaac receives, and "Save as PNG" / "Freeze" in the stack, preview and Color Combine windows.
Nothing changes on Apple silicon.

## What's New in v6.13.0 (Build 127)

**Quick Scan and an AstroBin CSV block.** File → Quick Scan Folder… (⌥⌘O) reads only the headers
of one or several session folders — about 30 ms per file from a NAS, nothing downloaded, nothing
rated — and fills the file list and the Session panel: objects, filters, frame counts, nights,
hours. The viewer stays empty until you press **Load Fully**. And below the fact sheet the Session
panel now offers the light frames as AstroBin acquisition CSV (one line per night × filter × sub
length) to paste into AstroBin's "Import from CSV"; the numeric AstroBin filter IDs are entered
once per filter and remembered.

## What's New in v6.12.3 (Build 126)

**The Quality Overview reads at a glance.** Two wide bars per filter and night — noise and sky
background — with the value in small digits behind each, and one colour rule: green is good,
yellow is medium, red is bad. Each row is compared with the other nights of the same filter, so a
red bar points at the night that was far worse than that filter's best. And a brighter sky alone
is no longer "abnormal background" (algorithm v46): the verdict now needs twice the group's
background or a star count below 80 % of the group's — on the reporting session 19 frames with
full star counts come back, all real cloud frames stay marked.

## What's New in v6.12.2 (Build 125)

**The file list no longer shows another frame's row after a re-sort.** When the list re-sorted
itself (after scoring, or by a header click) a refresh could get lost: the rows kept the frames
they had shown before while the selection moved with its frame, so the highlighted row carried a
different frame's values and quality icon than the viewer and the Inspector — an Excellent frame
could look "marked red". Fixed. Default blink speed is now 0.05 s per frame.

## What's New in v6.12.1 (Build 124)

**Compare shows the circles on the stars again, and "far above session norm" means it.** When Auto
Rotate turned a frame by 180° after a meridian flip, the Compare window rotated the image but not
the star circles — every circle sat on empty sky. Fixed. Behind the same screenshot: the session
check "trailing far above session norm" compared against the best tenth of the session only, which
is almost always 0.00, so two thirds of a 753-frame session carried the flag and slightly soft
frames were trashed next to near-identical neighbours. The flag now also has to clear the session's
median by a margin (algorithm v45): 16 frames of that session come back from trash, no defect
verdict changed. A frame clearly softer than its group can no longer be "Excellent", and Compare
picks its "Best" by tier first.

## What's New in v6.12.0 (Build 123)

**Plate solving now really names the object — and can rename the files.** "Also name the object
in OBJECT" used to fill in OBJECT only when it was empty; a frame that already carried a different
name kept it. On a night where the mount had moved on to NGC 6888 while the second camera still
wrote M45 into every file, the five mislabelled frames stayed mislabelled after a save that
reported success. Since every save begins with a backup copy, a differing OBJECT is now replaced
by the identified name; the save bar says beforehand how many frames change (`3 frames currently
say "M45" → NGC6888`). New next to it: **Rename files: replace … with …**, prefilled with that
pair — applied only to frames whose identified object is NOT the one the search text names, so
the thirty real M45 frames keep their names and the five NGC 6888 frames are renamed. The file
list follows with every metric, score and session number intact, and **Undo This Save** restores
everything from the backup folder.

**Move the other sky fields into subfolders.** ⌘A, right-click → "Move 5 Frames of Field F2 into
Subfolder "NGC6888"…". The field with the most selected frames stays; every other field moves into
a subfolder next to its files, named after the object plate solving identified for it. A plain
move with ⌘Z undo; the frames stay in the session, only the Subfolder column changes.

**Full filename in the viewer.** Bottom-left of the image, small and dim, truncated in the middle
when the window is narrow. Follows the overlay toggle.

---

## Previously in v6.11.4 (Build 122)

**The "#" column shows a running frame number again.** Instead of the hash-based frame ID
(`#A3-4821`), the first column shows the running number of the loaded session — four digits,
`0001`, `0002`, … in order of capture time. It is fixed until the session is loaded again
(sorting, filtering, PRE-DELETE, undo and renames keep it), and AIsaac refers to frames by the
same number. The hash ID still identifies a file across sessions in the Frame History database
and in exports.

**Since 6.11.3:**

**Round stars next to bright stars are no longer "star trailing".** On a long focal length in
ordinary seeing — 3" on an RC at 0.4"/px is 7.6 px — frames of a field with bright stars (the
Pleiades) were trashed for "star trailing/elongation" although their stars were round. The shape
measurement tested how concentrated a star is inside a fixed 5 px radius, so every star broader
than 6.6 px counted as nebulosity, and what got measured instead were noise peaks on the halo
flanks and the fine diffraction rays of the bright stars: on the reported frame 57 of 60 measured
"stars" sat in the halos of five bright stars. The radius now follows the frame's own star size
(algorithm v44). On the reported session the false trailing flags drop from 36 to 3 of 244 frames;
on the calibration set every defect type is caught exactly as before.

---

## Previously in v6.11.1 (Build 119)

**Dual-band filters score as narrowband (algorithm v42).** An L-eXtreme, L-eNhance, L-Ultimate,
Duo or Quad frame is a nebula frame with Ha + OIII stars, yet the filter-aware trailing penalty
treated it as an "unknown" filter and penalised mild trailing more than twice as hard as on an Ha
frame of the same night. One shared filter table now serves scoring, the session overview, the
Frame History charts and Color Combine. On the 464-frame calibration set nothing is lost: false
alarms unchanged, the L-eXtreme case catches one more bad frame and flags six others more decisively.

Also fixed: the headless scoring rig had scored "H", "O" and "S" frames as unknown filters, so its
narrowband numbers were stricter than the app's.

---

## Previously in v6.11.0 (Build 118)

**Plate-Solve on Load fixes the frames that blink upside down.** A header WCS is only as fresh as
the capture software's last solve — ASIAIR copies that solve into every following frame, so right
after a meridian flip the header can still describe the orientation from before the flip, and
Auto Rotate had nothing better to go on. Window → *Plate-Solve on Load (Orientation Only)* now
solves every frame with ASTAP in the background right after loading, in memory only, and Auto
Rotate and the Field column use those solutions. Cached per file, so a re-opened session is
oriented instantly. Off by default; saving solutions into files stays with Plate Solve Frames….

**Filter Totals no longer hides L-eXtreme behind "L".** Dual- and multi-band filters (L-eXtreme,
L-eNhance, L-Ultimate, Duo, Quad) are their own classes in the session overview and the Frame
History charts, with their own colors.

No scoring change — the quality algorithm is still v41.

---

## Previously in v6.10.0 (Build 117)

**A "Field" column tells you which patch of sky each frame points at.** Frames are grouped by
their plate-solved center into sky fields — `F1` is the field with the most frames, `F2`… the
others, each in its own color — and the tolerance follows your optics: frames belong to one field
while their centers are within 60% of the larger field edge, the overlap LightspeedStacker needs
to align them. The column is blank while the whole session is one field. Right-click a frame →
*Select All N Frames of Field F2*, then stack.

**LightspeedStacker's same-target check got honest.** It used to refuse anything more than a
fixed 1° from the first selected frame — a third of an 85 mm / APS-C field, more than the whole
field of an RC12 — and blamed "mixed targets" when the names differed, even though the distance
was the problem. It now uses the same optics-based tolerance as the Field column, measures from
each field's center, lists the fields with counts, names and separation, and offers **Stack
Anyway**: the engine aligns what overlaps and skips the rest.

**Plate solving now writes proper numeric WCS cards.** Since 6.9.0 the in-app solve stored
CRVAL/CRPIX/CD as quoted strings; AstroBlink read them fine, other software may not have. Files
solved with 6.9.x are repaired by re-running Plate Solve with *All*.

**zstd-compressed XISF opens.** XISF 1.0 Revision 1 made `zstd` / `zstd+sh` standard — it is what
PixInsight 1.9.5 writes — and the decoder now carries zstd on macOS, iOS and in Quick Look. Also
fixed: a fully saturated frame crashed the Quick Look thumbnail extension.

No scoring change — the quality algorithm is still v41.

---

## Previously in v6.9.2 (Build 116)

**A failed PRE-DELETE no longer pretends it worked.** When the session folder had lost its
write access (typically a NAS, or a session opened from several folders), moving marked frames
to PRE-DELETE failed for every file — yet the list emptied as if the delete had gone through,
with only a "(N failed)" in the status bar as a trace. Now only frames that physically moved
leave the list, the ones that failed stay in it still marked, a dialog names the reason, and
PRE-DELETE re-checks write access before moving anything (that check used to run only on the
very first delete into a folder). Same fix for Move to Folder and Quarantine. Frame History
also records which frames went to PRE-DELETE, which it silently never did before.

**And PRE-DELETE has a button now.** It was keyboard-only (⌘⌫); there is now a Pre-Delete
toolbar button next to Undo, an Edit-menu item and a context-menu entry in the file list.

No scoring change — the quality algorithm is still v41.

---

## Previously in v6.9.1 (Build 115)

**The plate-solve result now says how many frames it skipped.** Choosing "Only Unsolved" on a
session where most frames already carry a solve used to report something like "Solved 6 of 6
frames (100%)", with no word about the hundreds skipped as already solved — it read as if the
session had shrunk. The skipped count now appears in the summary line, as a chip in the result
window, and in the clipboard export.

No scoring change — the quality algorithm is still v41.

---

## Previously in v6.9.0 (Build 114)

**Plate solving with ASTAP, and announcements that can be a popup with a video.**

Plate-solve a whole session in about 0.3 s per frame via **Window → Plate Solve Frames…**
(⌘⇧P) or the file-list context menu. Already-solved frames can be re-solved as a check —
AstroBlink compares against the stored WCS and flags any that disagree. The result table names
the object each frame points at, shows the solved coordinates, and warns when FOCALLEN
contradicts the scale actually measured. Nothing is written until you choose, after the run,
between all frames, only the changed ones, or none; saving backs up first and never overwrites
an existing OBJECT name. Requires a separate ASTAP install plus a star database (both free —
licensing prevents bundling them). Works with FITS and XISF.
An in-app announcement can now be shown as a proper popup instead of the slim
top banner, and can carry a short YouTube or Vimeo clip. Videos load from the
privacy-preserving YouTube domain, nothing the player stores survives closing
the popup, and links clicked inside the player open your normal browser.
Messages are also re-checked at every launch instead of once every 24 hours.

Also fixed: AstroBlink's own backup folders (`_batch_backup_…`, `_filter_backup_…`,
`_platesolve_backup_…`) were scanned back into the session, so every modified frame
appeared twice. They are now skipped — worth checking old session folders for them.

No scoring change — the quality algorithm is still v41.

---

## Previously in v6.8.1 (Build 110)

**AIsaac sees your full quality breakdown and knows the current algorithm.**
"Ask AIsaac about this frame" now receives the per-metric z-scores, trailing
consensus, chain fraction, lock/confidence flags and sanity/baseline reasons
the Header Inspector shows, headers ordered by relevance instead of
alphabetically, and an algorithm description rewritten to v41 with a version
history back to v29.

---

## Previously in v6.8.0 (Build 109)

**Hot pixels are no longer counted as stars — and everything that depended on
that count is fixed with it (Algorithm v41).**

- **Sensor defects rejected at detection.** Every star candidate is now checked
  on the original, unbinned pixels: light from a star spreads in two dimensions,
  so the pixel above/below the peak AND the pixel left/right of it must each
  carry a real share of its brightness. Single hot pixels, adjacent pairs and
  short chains extend along one axis only and are dropped. On the 464-frame
  calibration set, frames reporting >10000 "stars" go 30 → 0, frames whose star
  shapes could not be measured 70 → 3, bad frames caught 147 → 158, good frames
  wrongly flagged unchanged at 4.
- **Dome-closed frames stay caught.** The dark-frame rules used to ride on the
  phantom counts; a structureless, flat background is now a dark frame on its own.
- **Hazy frames caught by measurement, not by accident.** Frames that were only
  flagged because the measurement had failed on them now measure their real
  (tiny) star count and are flagged for that.
- **Since v6.6.0 (6.7.x, previously TestFlight only):** dome/cloud detection
  reads measured pixels (v33-v35), stable-night background floor (v37),
  elongation is a defect not a ranking (v38), shape rescue on hot-pixel frames
  (v39/v40), Conservative auto-mark = defects only, plus the physical
  plausibility limits for star measurements. See CHANGELOG.md.

---

## Previously in v6.5.2 (Build 103)

**Change Filter now works reliably on NAS / external volumes, keeps the
cache warm after a rename, and adds a Sky Bg column.**

- **Change Filter / Batch Rename on network & external drives.** Editing
  files on a NAS could fail (`Backup failed…` / `You don't have permission
  to save…`) because the app didn't hold write access to the session
  folder for the edit. It now requests folder access once (a quick "Grant
  Access" prompt if needed) and then backs up, edits, and renames cleanly.
- **No more slow reload after a rename.** After **Change Filter** renames
  your files, they keep their place in the preview cache instead of being
  re-decoded from scratch — navigating through the just-renamed frames is
  instant again, and every measured value is preserved.
- **Sky Bg column (hidden by default, opt-in via the column picker).**
  Shows each frame's sky-background level. Sort it to surface outliers the
  SNR column can hide — high = washed-out sky (clouds / moon / light
  pollution), low = a dark or broken frame. Display-only; quality scoring
  is unchanged.

---

## Previously in v6.4.1 (Build 99)

**Patch closing the v6.4.x MCP cycle.** Fixes the Astrofile Locations
window that was rendering as a narrow, off-screen strip with no
visible content (an `NSHostingView` intrinsic-size pitfall — switched
to `NSHostingController` with a hard SwiftUI frame cap). MCP
integration paused as work-in-progress at this version; next iteration
will be driven by what proves useful in real Claude Desktop usage.

---

## Previously in v6.4.0 (Build 98)

**Bundled stdio↔HTTPS proxy so Claude Desktop just works.** v6.3.0
turned out to be a half-fix: Claude Desktop accepts only stdio MCP
servers in its config file, not URL endpoints. v6.4.0 bundles a tiny
proxy binary inside the .app that bridges Claude Desktop's stdio
expectations to the in-app HTTPS server. Open **Window → MCP Connector**,
click **Install to Claude Desktop**, paste the snippet (which goes
straight to your clipboard) into the Claude config file that just
opened, save, restart Claude Desktop. Done. No Node, no proxies you
have to install, no Settings → Connectors UI clicks.

Heads-up for App Store users: the proxy ships only in the GitHub
notarized build (sandbox restrictions on App Store make a launchable
CLI helper impossible). App Store install still has the in-app HTTPS
server — you can use it from Claude Code, or grab the notarized .zip
from GitHub to get the Claude Desktop integration.

---

## Previously in v6.3.0 (Build 97)

**HTTPS for the in-app MCP server — Claude Desktop now works out of the box.**
Claude Desktop refuses `http://` URLs (security policy), so v6.3.0 adds
TLS. AstroBlink generates a self-signed certificate at first launch; the
**MCP Connector** window has a new "1. Install Certificate" button that
trusts it in your login keychain (no admin password, one click). Then
the existing "2. Install to Claude Desktop" wires the HTTPS URL into
Claude's config. Zero external dependencies — no Node, no proxies. Same
13 tools, just a TLS handshake added underneath. `kAlgorithmVersion`
unchanged.

---

## Previously in v6.2.0 (Build 96)

**MCP architecture refactor — same 13 tools, now built into the app.**
The v6.1.0 helper-binary + URL-scheme + status-polling indirection is
gone. AstroBlinkV2 now runs an HTTP MCP server at
`http://127.0.0.1:8765/mcp` while it's open, and tool calls hit
FrameHistoryDatabase / TriageViewModel / ArchiveScanner directly with
no in-between layer. Result: the same feature works identically in the
App Store version, no bundled helper to sign, no DerivedData paths to
keep alive. One-click install via **Window → MCP Connector** is unchanged.
Trade-off: the app must be running for MCP to answer (the v6.1.0
"works even when app closed" stdio helper is gone).

---

## Previously in v6.1.0 (Build 95)

**MCP Integration — drive AstroBlink from Claude Desktop in plain language.**
A purpose-built [Model Context Protocol](https://modelcontextprotocol.io)
helper now ships inside the app bundle. Once installed (one click via
**Window → MCP Connector (Claude)…**), any MCP-capable LLM client can
query your entire frame history, kick off headless scans by name, and
ask the algorithm to identify trash candidates — all in plain
conversation. Read-only queries hit the FrameHistory SQLite directly
and work even when AstroBlink isn't running. Move-to-PRE-DELETE stays
user-driven; nothing is ever silently deleted. Everything runs locally
— no network listener, no remote tunneling. See the [MCP Integration
section](#mcp-integration--drive-astroblink-from-claude-desktop--claude-code)
for the seven prototypical questions and the architecture.

13 tools, two new windows (Astrofile Locations + MCP Connector), one
new DB migration (v10). No scoring changes; `kAlgorithmVersion` is
unchanged.

---

## Previously in v6.0.4 (Build 94)

**Stage 1.5 fairness fix + AIsaac honesty fix.** Two surgical fixes that
together remove a confusing false-positive in the cross-night quality
benchmark and let the in-app AI assistant cite the real reason a frame
was demoted instead of speculating. `kAlgorithmVersion` 29 → 30.

- **Stage 1.5 session-sanity no longer false-flags whole pools because
  of one anomalous frame.** If one frame in a multi-night pool measured
  dramatically more detected stars than the others — say a detection-
  burst from a hot-pixel cluster or transient — it could single-handedly
  define the "what good looks like" benchmark and false-flag every
  normal frame as "star count far below session norm". Combined with any
  trailing flag on the same frame, the 2-flag rule fired and demoted a
  typical frame to Trash with a verdict you couldn't visually justify.
  The benchmark is now clamped to `min(P90_raw, 2.5 × pool median)`, so
  a single outlier can no longer drag it up. Pools without an outlier
  are unaffected.
- **AIsaac can finally answer "why is this trash" without guessing.**
  When the algorithm demoted a frame via cross-night session sanity
  (Stage 1.5), historical baseline (1.5b), or a Stage 4 rescue, the
  reasoning text was computed but **never reached AIsaac's per-frame
  context**. The LLM saw `tier = trash` with no concrete reason and
  speculated — sometimes recommending Disagree feedback on a frame
  whose trailing was at the algorithm cap. The verdict text now lands
  in AIsaac's context directly, and the system prompt directs the
  model to quote it verbatim.

Validated against the full 7-setup, 1638-frame curated regression
corpus. 305 tests pass.

> **Algorithm version 29 → 30.** Frame History DB records scored at the
> old version are stale candidates for re-analysis. The existing
> stale-record detection surfaces them on next session load.

## Previously in v6.0.3 (Build 93)

**OSC measurement overhaul.** If you shoot one-shot-colour with a fast scope (RASA, Hyperstar, RedCat, ASIAIR setups, etc.) and noticed that 30-50 frames per session showed empty HFR / Stars / SNR / Q cells, this release fixes it. `kAlgorithmVersion` 27 → 29.

- **HFR / FWHM now work on saturated OSC frames.** Bright stars at long exposures on f/2.2 optics saturate their cores; the old algorithm rejected those stars entirely, the dim-star fallback then failed the HFR/FWHM bounds, and the whole frame collapsed to the "!" partial-metrics state. New annular measurement skips the saturated core (inner 3 px) and integrates only the clean unsaturated wings — the brightest stars per frame now produce valid measurements.
- **Smarter measurement channel per frame.** Was hardcoded to green for OSC. Wrong for narrowband filters (Lextr / L-eXtreme / Optolong / SHO duo-band) where stellar continuum lands in red — green-channel stars are too faint and every fit failed. The picker now counts bright pixels per channel and routes broadband to green, narrowband to red, automatically. No FILTER-header parsing required, works for any OSC + filter combo.
- **Measurement always debayers.** When you had display debayer OFF on an OSC sensor, measurement was running on the raw Bayer mosaic — the radius-10-pixel aperture saw R/G/G/B striation and the Gaussian fit collapsed. Display still honours your toggle; measurement uses a separate debayered buffer.
- **Star detection candidate pool 200 → 1000.** Was rejecting all 200 brightest on Lextr-OSC because they were all saturated, leaving no candidates for the filter. 1000 keeps brightness priority but adds mid-brightness fallbacks so unsaturated stars always survive.
- **Sort no longer drops concurrent metric writes.** Files sorted while prefetch callbacks were landing had their fresh measurements silently overwritten by a stale snapshot reassignment. Sort is now in place — that was the single biggest cause of the 40-frames-unrated-per-session pattern.
- **Metric callbacks survive mid-load `invalidateAll()`.** When header enrichment detected OSC and triggered a re-cache, every worker in flight lost its measurements to the generation guard. The guard now only gates display state; URL-keyed metric writes land regardless.
- **Page Up / Page Down actually page** through the file list (was: jump to first / last). `Home` / `End` keep the jump behaviour.

> **Algorithm version 27 → 29.** Frame History DB records scored at the old version with `medianHFR == 0 && medianFWHM == 0 && totalStarCount > 0` are stale candidates for re-analysis. The existing stale-record detection surfaces them on next session load.

## Previously in v6.0.2 (Build 91)

Stability triple — three independent fixes, no scoring change.

- **LightspeedStacker no longer aborts on fast frames.** A Metal-completion-handler race caused ~5 % of frames in a long stack to crash the process. The handler is now attached before commit.
- **NAS-folder open no longer traps on macOS 15.7+.** A `MainActor.assumeIsolated` call inside the prefetch worker pool aborted the process under the new strict-concurrency runtime. Cancellation reads now go through nonisolated, lock-protected accessors.
- **NAS sessions now finish quality-scoring every frame.** The debouncer hook for late-arriving measurements existed only on the local-prefetch side; both NAS callbacks are now wired, with an end-of-cache safety net.

## Previously in v6.0.1 (Build 90)

- **NAS-load hang on Xcode 26 / Swift 6.1 fix** — A `nonisolated(unsafe)` buffer alias from the strict-concurrency wave silently dropped WCS header writes on the new toolchain, causing every frame to lose plate-solve fields and the prefetch pipeline to beachball mid-load on > 500-frame folders. Reverted to the pre-Wave-3 form.
- **SwiftUI "Publishing changes from within view updates" warnings cleared** on two more emitters (`FileListView.updateNSView` flag resets and `applySortDescriptors` write set), routed through `DispatchQueue.main.async` so on-screen state matches within the same tick while `@Published` lands on the next runloop turn.
- **`SystemStats` value-guarded** — the 2-second stats timer was firing `objectWillChange` on every tick (~1,800 idle rebuilds/hour). `SystemStats` is now `Equatable` and the assignment is value-guarded; idle apps emit zero updates from this path.
- **AIsaac sees the community baseline** in its system prompt — the assistant can now compare your frame's metrics against equipment-matched community averages.
- Built against the **macOS 26 (Tahoe) SDK in Xcode 26.3**. Deployment target stays macOS 14. Build is warning-clean under the new SDK.

## Previously in v6.0.0 (Build 89)

- **Privacy & security overhaul.** PRIVACY.md fully rewritten to match what the app actually sends — explicit sections for anonymous telemetry, approximate location from FITS `SITELAT`/`SITELONG` rounded to 0.1°, in-app email collection for entitlements, and curated-frame uploads. Region corrected from US to EU. Onboarding screen now discloses telemetry with an inline opt-out checkbox. Supabase RLS hardened across 6 migrations applied to eu-west-1 prod, with `X-Device-Id` header injection on every write.
- **~4 k-line file-organisation sweep.** `AstroTriageApp` 1934 → 512, `FrameHistoryWindow` 1666 → 667, 7 chart structs split out, `PlaybackController` extracted as the first `TriageViewModel` slice, new `SupabaseClient` helper.

## Previously in v5.29.0 (Build 88)

- **BETA notice on the Lightspeed Stacker** — the in-app stacker is great for fast previews and validation, but it's not a replacement for full integration in WBPP / PixInsight. The progress panel now states this clearly: a "BETA: LightspeedStacker" title plus a red one-liner so first-time users know what they're looking at.
- **"Buy me a coffee" support dialog** — once between every 10–100 sessions you'll see a small, friendly dialog with three options: yes, maybe later (snoozes 2 sessions), or no thanks (snoozes ~50 sessions). Honors night mode.
- **Review prompt fix** — the App Store review prompt was wired only into the single-folder load path, missing single-file (`Cmd+O`) and multi-folder selections. All three load paths now bump the session counter.

## Previously in v5.28.0 (Build 87)

- **Auto-Rotate Pipeline Overhaul** — Full rework after an empirical survey of 6,210 local frames exposed multiple failure modes on multi-setup, multi-session targets. The rotator-delta fallback (which covered ~80% of non-WCS frames) turned out to be unreliable because cross-session recalibrations invalidate naïve rotator math — it was silently overriding every other signal. Removed.
- **New Pixel Fingerprint Signal** — A 32×32 spatial signature computed from the raw decoded buffer (< 1 ms per frame, 1024 bytes, session-scoped). Works as the last-resort orientation detector when headers are silent (20.8% of frames — mostly RASA), and as an independent veto against bad WCS plate-solve transforms (catches 90°-off false solutions).
- **Unified Reference Between Header + WCS Pipelines** — Previously the two paths picked different reference frames of the same target; WCS-aligned frames and PIERSIDE-flipped frames rendered in different orientations. Both pipelines now use the same WCS-median reference.
- **Per-Setup Orientation Grouping** — Each physical rig (telescope + focal length + camera) has its own internally-consistent orientation group. Cross-setup frames render in setup-local orientation — a limitation we hit when there's no plate-solve data on one side.

## Previously in v5.27.0 (Build 86)

- **Transform-vs-Header Conflict Fix** — When a frame had clear header evidence of a meridian flip but the star-matching aligner landed on a spurious near-identity match (rotation-invariant fields), the transform overrode the headers and the frame rendered un-flipped. Now the transform's rotation is cross-checked against header signals; transforms that disagree get discarded in favour of a clean 180° flip.
- **Centroid-Mirror Flip Detection** — 4th signal in the auto-rotate OR chain: star-distribution centroid mapped to its 180° mirror position; fires when headers are silent but the star field is asymmetric enough to disambiguate.

## Previously in v5.26.3 (Build 85)

- **Overlay mini-map pink tint fix** — Bypassed CoreImage, rendered via direct Metal pipeline, CGImage built with `noneSkipFirst` so alpha byte is ignored. Mini-map colors now match main viewer for both OSC (post-debayer RGB) and mono frames.
- **Filter + exposure label** — Overlay shows `Ha  —  300s` / `L  —  0.5s` in mixed-size attributed string (whole seconds / sub-second formatting).

## Previously in v5.26.1 (Build 83)

- **Floating Image Overlay** — Top-left overlay pinned to the viewer showing the big filter letter, capture time + observing-night date, a 5%-size mini-map of the full image, and your current 1-3 star rating. Stays in viewport space while you zoom and pan. Default on; toggle with ⌘⇧O or View → Show Image Overlay. Auto-on in Blind Curation.
- **Live Viewport Indicator** — A white dashed rectangle on the mini-map tracks the currently-visible sub-region in real time while you zoom and pan. Hides when the whole image fits the viewer.
- **Mini-map thumbnail via CoreImage** — Fixes a SIGSEGV in AGX when the display texture uses a GPU-private tile-swizzled layout.

## Previously in v5.26.0 (Build 82)

- **Stage 1.5 Severe-FWHM False-Positive Fix (Algorithm v23)** — Systematic 10-finding code review of the quality pipeline followed by empirical validation against **4540 user-rated frames** from the Frame History DB. The Stage 1.5 session-sanity check's single-flag "severe FWHM" demote path was removed after the data showed it uniquely fired on frames where FWHM was the only issue at ~34% precision (65 false positives per 33 true catches). Net +32 frames correctly classified on the curated set; genuinely bad frames continue to fail multiple metrics and are caught by the 2-flag rule.
- **Stage 4 Rescue Preserves Session-Sanity Reasons** — When the FWHM-sanity pass lifts a z-score-trash frame back to borderline, the original session-sanity and historical-baseline reasons now carry over. Rescued borderline frames show "REVIEW — <reason>" in the recommendation label and tooltips, giving Autopilot and manual culling clearer context.
- **Uncertain-Tier Reasoning Coherence** — Frames flipped to the uncertain tier after a rescue now display "Small group — low confidence" instead of stale rescue narrative.
- **No More Silent Frame Drops** — A frame that couldn't produce any z-score (e.g. the only measured frame in its group) previously vanished silently from the result. Now surfaces as an uncertain breakdown with explicit "No comparable frames in group" reasoning.
- **Full Analysis Document** — `wiki/quality-pipeline-review-2026-04-18.md` captures the methodology, confusion matrix (566 FP / 169 FN at entry), per-finding empirical numbers, and decision rationale — including three findings explicitly rejected as empirically net-negative. Re-review-ready for future contributors.

## Previously in v5.25.2 (Build 80)

- **Mixed-Sensor Scoring Fix (Algorithm v22)** — Sessions with multiple cameras (e.g. ASI6200MM full-frame + ASI2600MC APS-C on the same telescope) now correctly separate quality scoring by sensor resolution.
- **Mixed-Dimension Warning** — Detects sessions with different resolutions and shows an informative alert per sensor group.
- **Auto-Rotate Dimension Guard** — Meridian flip rotation skipped for frames with different sensor dimensions than the reference.
- **1-Star Garbage UX** — 1-star rating displays as outline star (☆); pressing 1 auto-marks for pre-delete.

---

![AstroBlink & AIsaac — Color Image with AI Quality Analysis](screenshots/AstroBlink_v5_color_aisaac.png)

*Rosette Nebula in full color with AIsaac's quality breakdown — per-filter analysis, recommendations, and actionable next steps.*

---

![AstroBlink & AIsaac — Compare View with Star Overlay](screenshots/AstroBlink_v5_compare_aisaac.png)

*Side-by-side comparison with star eccentricity overlay. AIsaac explains what to look for and guides your culling decisions.*

---

## AIsaac — Your AI Astrophotography Assistant

Named after **Isaac Newton** — astronomer, physicist, and the father of reflecting telescopes. Newton didn't just observe the stars, he built the tools to understand them. AIsaac carries that spirit: an AI that doesn't just look at your data, but understands it, explains it, and helps you make better decisions.

AIsaac knows your equipment, remembers your imaging history, understands light pollution at your location, and speaks your language. He's a knowledgeable friend who happens to know everything about astrophotography — with a sense of humor.

**We'd love to hear from you!** AIsaac is brand new and we're actively improving him based on real-world feedback. If you try it, let us know what works, what doesn't, and what you'd like to see next:
- [GitHub Issues](https://github.com/joergs-git/AstroBlinkV2/issues)
- [AstroBin](https://app.astrobin.com/u/joergsflow#gallery)

---

## MCP Integration — Drive AstroBlink from Claude Desktop / Claude Code

AstroBlink ships an embedded [Model Context Protocol](https://modelcontextprotocol.io) helper (`AstroBlinkMCPServer`) inside the .app bundle. Once registered with an MCP-capable client like Claude Desktop, you can drive the app — and query your entire frame history — by talking to Claude in plain language.

**Set it up in 30 seconds:**

1. In AstroBlink, open **Window → MCP Connector (Claude)…**
2. Click **Install to Claude Desktop**. Existing config is preserved, a timestamped backup is written.
3. Quit and re-open Claude Desktop. The 13 AstroBlink tools appear under the wrench icon.
4. (Optional but recommended) Open **Window → Astrofile Locations…** and register your NAS/local image folders. Tag each with a setup name like `RC12` or `RASA` so you can refer to them by name.

**Then you can ask Claude things like:**
- *"Welche Setups habe ich in AstroBlink?"* — `list_setups`
- *"Zeig mir die letzten 3 Sessions vom RC12"* — `recent_sessions`
- *"Wie viele Stunden Ha habe ich schon bei NGC 7635 gesammelt?"* — `target_integration`
- *"Verarbeite die Aufnahmen der letzten Nacht vom RC12 Teleskop"* — `scan_for_new_frames` → polls 2–5 min → `night_summary`
- *"Welcher Filter braucht bei IC 1396 noch Belichtung?"* — `filter_advice`
- *"Gib mir eine Quality-Zusammenfassung der letzten Nacht"* — `quality_summary` with garbage-reason histogram and 10 worst frames
- *"Markiere den Schrott von gestern als dry-run"* — `mark_auto_garbage_for_predelete(dry_run=true)`

**Architecture:** Read-only queries (`list_setups`, `night_summary`, `quality_summary`, etc.) hit the FrameHistory SQLite database directly — the app does NOT need to be running. App-driving tools (`scan_for_new_frames`, `mark_auto_garbage_for_predelete`) fire the `astroblink://` URL scheme; LaunchServices opens AstroBlink if needed, and the MCP server polls a small status table for completion. Move-to-PRE-DELETE always stays user-driven (Cmd+Backspace) — no silent deletion.

**Privacy:** Everything runs locally. The MCP server binds to `127.0.0.1` only — never reachable from the LAN, never reachable from the internet, no remote tunneling. By design.

---

## Highlights

- **AIsaac AI Assistant** — built-in astrophotography AI powered by Claude. Quality summaries, smart culling suggestions, filter advice, imaging plans, voice input, equipment memory. Free Sonnet tier included; bring your own API key for Opus.
- **Target Catalog Browser** — browse 533+ deep-sky objects with real-time visibility charts, weather overlay, FOV simulation for your equipment, and filter gap analysis. Plan your next imaging session without leaving the app.
- **SmartCull Quality Engine** — 5-stage pipeline (garbage detection → session sanity → z-score ranking → rescue rules → FWHM sanity) auto-classifies ~99% of frames. Target-aware scoring — 533+ deep-sky target database adjusts metric weights by object type (galaxies prioritize resolution, nebulae prioritize SNR, IFN keeps every photon). FL-aware MAD floor prevents penalizing insignificant differences. Severity-dependent trailing detection with orientation consensus (industry first). Atmospheric attenuation detection (cloud/dew/fog). Cross-group session sanity. Self-calibrating per-setup baseline.
- **LightspeedStacker** — GPU warp+accumulate stacking, 10-20x faster than CPU. Hash-based triangle matching, Lanczos-3 interpolation, min/max pixel rejection. Color Combine for mono filter palettes (SHO, HOO, LRGB).
- **GPU Post-Processing** — real-time stretch, sharpening, contrast, dark level, color saturation, bilateral denoise, Richardson-Lucy deconvolution, gradient removal, Wiener deconvolution, structure enhancement.
- **Metal GPU Rendering** — PixInsight-compatible STF auto-stretch, zero-copy Apple Silicon buffers, <32ms navigation on cache hit.
- **Compare with Best (C key)** — side-by-side synchronized zoom/pan with star eccentricity overlay and PA direction arrows. With two rows highlighted, C compares those two frames with each other.
- **Culling Autopilot** — one-click auto-marking (Conservative/Balanced/Aggressive) with integration impact preview. Convergence guard warns when quality spread is too tight for further culling. Session Spread stats show per-metric distribution.
- **VLM Check — AI Visual Anomaly Detection (ALPHA)** — experimental feature that generates tiled mosaic wallpapers from your session and sends them to Claude Vision for visual inspection. Includes deviation maps, computational center-anomaly detection, and click-to-mark tiles. Current LLM vision models have not yet demonstrated sufficient accuracy for reliable detection of instrumental artifacts (ice, frost, optical defects) in astronomical sub-exposures. Available for experimentation — results should not be relied upon for culling decisions. Cancellable. Supports highlighted selection (uses all highlighted frames regardless of mark status) or all unmarked frames.
- **Blink Playback & Video Export** — play/stop button with adjustable delay (0.1–2s) cycles through visible images endlessly. Export as animated GIF (size-constrained) or HEVC .mov with scale, loops, and crop-to-zoom. Multi-select support.
- **SSWEIGHT & PSFSignalWeight Export** — writes PixInsight-compatible SSWEIGHT and PSFSWGHT keywords into FITS/XISF headers. GPU PSF fitting (Metal Gauss-Newton) for accurate flux. Batch keyword deletion via Batch Rename.
- **Change Filter (⌘⇧F)** — relabel the filter of the highlighted files (e.g. `Lextr → L`) in one safe step: sets the FITS/XISF `FILTER` keyword to an exact value **and** renames only the filter token in the filename — the rest of the name can never be corrupted. Optional "only change files currently set to X" guard for mixed selections. Live preview, mandatory per-file backup with read-back verification, restore-on-failure, and undo. Files without a parseable filter token get a header-only change.
- **Blind Curation Mode (⌘⇧B)** — Rate frames 1-3★ without seeing algorithm scores. Your ratings train the scoring model — uploaded anonymously to improve quality thresholds across setups. Star shapes are the primary visual signal; the algorithm handles SNR, gradients, and decentering that you can't judge zoomed in. 1★ carries highest weight (may detect sensor artifacts like ice/frost invisible to metrics).
- **User Confidence Rating** — Press 1/2/3 to rate frames with 1-3 yellow stars (same key toggles off). Persisted in Frame History DB. Filter with `rating:1`, `rating:2`, `rating:3`.
- **Quality Feedback (A key)** — Tell the algorithm whether you agree with its quality tier. Press A to cycle Agree → Disagree → Partly → Clear. FB column right next to Q with thumbs-up / thumbs-down / sideways-pointing-hand icons (green / red / orange). Context menu submenu for mouse users. Persisted in Frame History DB and — because the DB is keyed on a content-based `fileHash` and iCloud-synced — the same feedback automatically reappears when you open the session on a different Mac. Uploaded anonymously (per filter/exposure group) to the community baseline so thresholds can be tuned from real agreement rates.
- **PixInsight Bridge** — PI script launches AstroBlink from PixInsight, imports CSV with quality scores, and prepares WBPP file lists. Available via PI Update Repository.
- **GPU PSF Fitting** — Metal compute kernels: circular (3 params) and elliptical (5 params: A, σx, σy, θ, B) Gaussian PSF fitting per star. Elliptical fit derives eccentricity and PA analytically. CPU FWHM fallback when GPU fit quality is poor.
- **Native FITS/XISF QuickLook** — Finder thumbnails and spacebar previews with debayer support for color cameras.
- **Bortle Sky Quality (VIIRS 2024)** — real satellite-measured light pollution for every frame. Fractional Bortle (e.g. B4.8) from NOAA VIIRS 2024 annual composite via Supabase lookup. Computed from SITELAT/SITELONG FITS headers. Offline fallback via embedded Falchi 2015 atlas.
- **Frame History Database** — persistent SQLite tracking all per-frame quality metrics across sessions. Cross-session scoring, global frame IDs, iCloud backup, archive NAS scanning.
- **Temperature vs HFR Metrics** — scatter plot correlating ambient temperature with focus quality (HFR). Per-filter colored dots, 1°C-binned rolling average trend line. Night picker for single-night detail or all-nights longterm view.
- **Rain Forecast** — hourly precipitation probability bars in the Target Catalog weather section, alongside cloud cover.
- **Setup Management** — rename, merge, delete, and fix focal length for equipment setups. Clean up duplicate entries from plate-solve variations.
- **In-App Messaging** — server-driven announcements, feedback collection, email signup without app updates. Rich actions, user targeting, feature unlocking.
- **iCloud Settings Sync** — all preferences and calibration data sync across Macs. Frame History DB with automatic sync and conflict detection.
- **Zoom Controls** — Cmd+0 fit to view, Cmd+1 actual pixels (100%), Cmd+2 double (200%), Cmd+/- 25% step zoom. Option+drag to pan. True pixel zoom % overlay.

For the full version-by-version changelog, see [CHANGELOG.md](CHANGELOG.md).

---

## Performance

**Up to 5x faster session loading on local SSD. Up to 8x faster on network volumes (NAS/10GbE).**

AstroBlinkV2 was rewritten for full hardware utilization on Apple Silicon. On a Mac Studio M3 Ultra with 300 FITS files (~100 MB each), total session load time dropped from minutes to under 45 seconds.

| What changed | Before | After | Gain |
|---|---|---|---|
| FITS decode | 1 file at a time | Up to 6 concurrent | **4x throughput** |
| Memory per decode | 116 MB copy | Zero-copy GPU buffer | **-116 MB/image** |
| Downsampling (50 MP) | 30–150 ms (CPU) | < 1 ms (GPU) | **100x faster** |
| Header reading (300 files) | ~9 s | ~1.5 s | **6x faster** |
| STF statistics | ~50 ms | ~17 ms | **3x faster** |
| Prefetch pattern | Batch 4, wait all | Sliding window | **50% less stall** |
| NAS file transfer | Single stream | 4 parallel streams | **3–4x faster** |

**End-to-end (300 files, local SSD):**

| Phase | v0.9.7 | v2.0.0+ |
|---|---|---|
| Header reading | ~9 s | ~1.5 s |
| First image display | ~250 ms | ~170 ms |
| Full session prefetch | Minutes | ~30–45 s |
| Navigation (warm cache) | < 32 ms | < 32 ms |

---

## Why AstroBlinkV2?

After a night of imaging you might have 200-600 sub-exposures. Some have clouds, tracking errors, satellite trails, or planes. You need to find and remove them before stacking. AstroBlinkV2 makes this fast:

1. **Open your session folder** (Cmd+O) — images load instantly with metadata parsed from filenames and headers
2. **Blink through frames** — arrow keys with key repeat let you scan frames like a flip-book
3. **Mark the bad ones** — hit Space on anything that looks wrong (clouds, trails, blur)
4. **Hide and skip** — press H to hide marked frames from the list, K to skip them during navigation
5. **Pre-delete** — Cmd+Backspace moves all marked files to a `PRE-DELETE` subfolder — nothing is ever permanently deleted
6. **Undo if needed** — full undo stack lets you restore any pre-delete operation (Cmd+Z)
7. **Review your session** — Session Overview shows per-filter integration times and generates a shareable Fact Sheet
8. **Stack** — select your best subs and hit LightspeedStacker for an instant stacked preview

---

## Complete Feature List

### Image Viewing & Rendering
- Metal GPU rendering — 50-megapixel images display in milliseconds on Apple Silicon
- Auto STF stretch — PixInsight-compatible Screen Transfer Function makes raw linear data visible
- Lock STF (S key) — freeze exact c0/mb stretch params from current image for brightness comparison
- Apply All — bake current stretch + post-processing into all cached previews for instant navigation
- Adjustable stretch strength — slider from 0% (linear) to 100% (maximum stretch)
- GPU post-processing — real-time sharpening (unsharp mask), contrast (S-curve), and dark level sliders
- Doubled slider ranges — Stretch 0–100%, Sharpening -4/+4, Contrast -2/+2, Dark Level 0–1.0
- Zoom & pan — click-drag zoom (Photoshop-style), trackpad pinch, +/- keys, scroll to pan
- Double-click to reset zoom to fit-to-view
- Persistent settings — all sliders, toggles, and column layout remembered across sessions

### LightspeedStacker — GPU Stacking
- **LightspeedStacker** — GPU warp kernel, hash-based triangle matching, parallel star detection, full-res centroid refinement, two-pass least-squares alignment. ~15s for 16 frames.
- Select 3+ images and stack with one click — no plate solving required
- Triangle pattern matching for scale-invariant star alignment
- Affine transform alignment (rotation + translation + scale)
- Min/max pixel rejection — automatically removes satellite trails and hot pixels
- Lanczos-3 interpolation — optional sharper kernel for large dithers
- GPU bin2x pre-processing for ~4x faster stacking
- Live blue star crosses showing detected stars during processing
- Full result window with Photoshop-style zoom and all adjustment sliders
- GPU Metal compute kernel for instant slider response in result window
- Save as PNG with smart filename (object_date_filters_camera.png)
- Same-target validation — warns if you accidentally select images of different objects
- Color Combine — mono filter stacks to RGB (SHO, HOO, HSO, LRGB, HaRGB, Custom presets)

### OSC Debayer
- Automatic Bayer pattern detection (RGGB, GRBG, GBRG, BGGR) from FITS/XISF headers
- Toggle on/off (D key) — debayer OFF (default) for fastest caching, ON for color preview
- GPU-accelerated bilinear interpolation Metal compute kernel
- Debayer indicator only visible when session contains OSC images

### Night Mode
- Red-on-black UI — preserves dark-adapted vision at the telescope
- Press N — toggle night mode on/off, affects all UI elements including file list, status bar, and overlays

### Search & Filter
- Spotlight-style search — real-time filtering in the toolbar, reduces file list as you type
- Plain text search — searches across all columns (filename, object, filter, camera, etc.)
- Column syntax — `filter:Ha`, `file:Veil`, `type:LIGHT`, `fwhm:>4`, `stars:<500`, `exp:300`
- Quality filter presets — `q:trash`, `q:excellent`, `q:borderline`, `trail:>0.5`
- Column aliases — short forms like `fil`, `obj`, `cam` work as column prefixes
- Numeric operators — `>`, `<`, `>=`, `<=`, `=` for FWHM, HFR, stars, exp, gain, etc.
- Mark/Unmark filtered — batch checkmark all search results, then move or delete

### Blink Workflow & File Operations
- Space — mark/unmark images for pre-deletion (single or multi-select)
- K — skip over already-marked images during navigation
- H — cycle view: all files → hide marked → show only marked → all
- Cmd+Backspace — move all marked files to a `PRE-DELETE` subfolder (never permanent deletion)
- Cmd+M — move checkmarked files to any folder (with "Create New Folder" dialog)
- Full undo stack — Cmd+Z undoes both PRE-DELETE and Cmd+M moves, unlimited depth
- Multi-select — Shift/Cmd+click in the file list, then Space to mark all selected at once
- Arrow keys stop at boundaries (no wrap-around)
- Page Up / Page Down to page through the file list one viewport at a time; Home / End to jump to first / last image

### Computed Star Metrics (HFR & FWHM)
- **GPU-accelerated star detection** — during session loading, every frame is analyzed for stars using a Metal compute kernel on the GPU (~3-5ms per image)
- **HFR & FWHM measurement** — Half-Flux Radius and Full Width at Half Maximum are computed via Gaussian fitting for the brightest unsaturated stars in each frame
- **Automatic quality scoring** — computed metrics feed into the SmartCull quality engine for multi-stage frame ranking
- **Works without NINA** — even if your capture software doesn't provide HFR/FWHM, AstroBlinkV2 computes them from the actual image data
- **Per-group source consistency** — when mixing images with and without capture-software HFR, quality scoring uses a single consistent measurement method per group to ensure fair comparison

### SmartCull Quality Engine
- **5-stage quality pipeline** — garbage detection, session-wide sanity check, z-score ranking, pattern-based rescue rules, and FWHM sanity check. Handles ~99% of quality decisions automatically. Uncertain tier (blue ?) for small groups with ambiguous scores
- **Orientation consensus trailing detection** — industry first: detects tracking errors by analyzing whether star elongation directions agree (tracking error) or are random (optical aberration)
- **Severity-dependent trailing penalties** — mild narrowband trailing stays reduced (~0.3×), severe trailing escalates toward full luminance penalty (1.0×). Absolute ceiling catches severe trailing regardless of filter when consensus confirms tracking error
- **Atmospheric attenuation detection** — star count drop + SNR drop with normal FWHM = cloud, dew, or fog. Catches signal loss that z-scores alone can't detect
- **Focal-length-adaptive thresholds** — automatically adjusts eccentricity tolerance based on FOCALLEN from headers (short FL = more tolerance)
- **Stage 3 rescue rules** — frames with good FWHM + acceptable noise rescued from trash; star count dips recognized as transient events
- **Quality reasoning ("Why?")** — hover any quality icon for a human-readable explanation of the scoring decision
- **Culling Autopilot** — one-click auto-marking with Conservative/Balanced/Aggressive modes, each showing impact before applying
- **Per-setup self-calibration** — learns your equipment's quality baseline over time; after 30+ frames, calibrated frames are locked as KEEP
- **SSWEIGHT export** — writes PixInsight-compatible weight keyword (0-100) into FITS/XISF headers for WBPP weighted integration

### Target Catalog Browser
- **533+ deep-sky objects** — galaxies, nebulae, star clusters, planetary nebulae, supernova remnants, and more. Searchable and filterable by type, constellation, magnitude, and size.
- **Real-time visibility charts** — altitude/azimuth curves for your location showing when each target is observable, with twilight and moon indicators.
- **Weather overlay** — live cloud cover and transparency forecast integrated into the visibility timeline, so you can plan around the weather.
- **FOV simulation** — frame your target with your actual equipment setup (telescope + camera). See exactly how the object fits your sensor before imaging.
- **Filter gap analysis** — shows which filters you've already captured for each target and which still need integration time, based on your Frame History database.
- **Data sources** — target coordinates, magnitudes, and angular sizes from [OpenNGC](https://github.com/mattiaverga/OpenNGC) (CC-BY-SA-4.0) enriched with hand-curated filter recommendations and astrophotography metadata. Weather from [7Timer](https://www.7timer.info) (seeing/transparency) and [Open-Meteo](https://open-meteo.com) (hourly cloud/wind/temperature). Sky survey thumbnails from [NASA/STScI DSS](https://archive.stsci.edu/cgi-bin/dss_form) (public domain).

### Metadata & Session Overview
- NINA filename parsing — automatically extracts target, filter, exposure, gain, temperature, HFR, star count, and more
- FITS/XISF header reading — pulls metadata directly from file headers (filter, exposure, camera, telescope, mount, coordinates, pier side, etc.)
- Header Inspector (I key) — floating window with all FITS/XISF keywords, search filtering, highlighted important keywords, scroll position preserved, multi-row selection with Cmd+C copy and "Copy All" button
- Session Overview — per-object/filter/exposure breakdown with total integration time
- Quality Overview — per-filter noise, background, and SNR statistics with color-coded bars
- Interactive quality help — click ? for beginner-friendly explanation with real-world examples and rules of thumb
- Fact Sheet generator — one click copies a ready-to-paste summary with hashtags for Astrobin, Instagram, or forums
- AutoRotate — WCS plate-solve based visual alignment. Every frame of a target is pixel-locked to a single reference using the FITS/XISF WCS data (CD matrix + CRPIX + CRVAL) via direct matrix algebra — takes microseconds per frame, is mathematically exact, and works for any filter, exposure, night, rotator angle, or pointing offset. Smart median-CRVAL reference selection keeps outliers from becoming the baseline. Falls back to a synthetic rotator-based transform for the rare frames without plate-solve data. Works with ASIAir, NINA, and any other capture software that writes WCS keywords. Blink mode shows stars pixel-locked across frames — tracking drift, focus changes, and trailing pop out as the only things moving.
- Astronomical observing night — sessions spanning midnight are treated as one night. Quality scoring and grouping use the evening date, not the calendar date

### File List & Sorting
- 20+ sortable columns — click any column header to sort, drag to reorder
- Columns include: #, Filter, Q (quality), SNR, FWHM, HFR, Night (observing night), Time, Object, Filename, Type, Camera, Exposure, Temps, Gain, Size, Stars, Subfolder, and more
- Quality tooltips — hover over Q column for score explanations or why a score is missing
- Right-click context menu — copy filename, file path, or full path
- Smart folder scanning — opens root images only when present, scans subfolders when root is empty, automatically excludes calibration frames (DARK/FLAT/BIAS)
- Individual file selection — select specific files instead of entire folders
- File size column with human-readable formatting (MB/GB)

### Format Support

| Format | Compression | Library |
|--------|-------------|---------|
| XISF | Uncompressed, LZ4, LZ4HC, zlib, zstd, ByteShuffle | libxisf |
| FITS | Uncompressed, fpack (Rice, GZIP) | cfitsio |

### Network Volumes
- Images from NAS/SMB shares are automatically cached locally for fast browsing
- Stop/continue caching at any time with inline controls
- 4 parallel network streams for maximum throughput
- Cache is cleaned up automatically on quit

### QuickLook Extensions
- Thumbnail provider — FITS/XISF thumbnails in Finder
- Preview provider — full-size FITS/XISF preview in QuickLook (press Space in Finder)
- OSC debayer support — color camera previews show debayered color

---

## Screenshots

### macOS — AstroBlink & AIsaac

**Color Image with AI Quality Analysis:**
![AstroBlink Color + AIsaac](screenshots/AstroBlink_v5_color_aisaac.png)

**Compare View with Star Eccentricity Overlay:**
![AstroBlink Compare + AIsaac](screenshots/AstroBlink_v5_compare_aisaac.png)

**Quality Summary with AIsaac Chat:**
![AstroBlink Quality + AIsaac](screenshots/AstroBlink_v5_quality_aisaac.png)

**Header Inspector with Quality Metrics:**
![AstroBlink Inspector + AIsaac](screenshots/AstroBlink_v5_inspector_aisaac.png)

### Classic Views

**Session Overview with Header Inspector:**
![AstroBlinkV2 Main View](screenshots/AstroBlinkV2_main.png)

**Night Mode — red-on-black for dark-adapted vision:**
![AstroBlinkV2 Night Mode](screenshots/AstroBlinkV2_night.png)

### iOS — AstroFileViewer

| M42 Orion (OSC color, debayered) | NGC 6960 Veil (mono) | FITS/XISF Headers |
|:---:|:---:|:---:|
| <img src="screenshots/AstroFileViewer_iphone_m42.png" width="250"> | <img src="screenshots/AstroFileViewer_iphone_veil.png" width="250"> | <img src="screenshots/AstroFileViewer_iphone_headers.png" width="250"> |

**iPad — M42 Orion Nebula with Stretch & Debayer controls:**

<img src="screenshots/AstroFileViewer_ipad_m42.png" width="600">

---

## Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `←` `→` | Previous / next image |
| `Page Up` / `Page Down` | Page up / down through the file list (one viewport, 1 row overlap) |
| `Home` | Jump to first image |
| `End` | Jump to last image |
| `+` `-` | Zoom in / out |
| `Space` | Toggle pre-delete mark (single or multi-select) |
| `Cmd+Backspace` | Move marked files to PRE-DELETE folder |
| `Cmd+M` | Move marked files to a chosen folder |
| `Cmd+Z` | Undo last move operation |
| `S` | Toggle Lock STF (freeze stretch params) |
| `K` | Toggle skip-marked during navigation |
| `H` | Cycle view: all → hide marked → only marked → all |
| `I` | Toggle FITS/XISF header inspector |
| `D` | Toggle OSC debayer (when Bayer images detected) |
| `N` | Toggle night mode (red-on-black) |
| `1` `2` `3` | Set confidence rating (1-3 stars, same key clears) |
| `C` | Compare with best frame |
| `U` | Unmark all |
| `Cmd+` `Cmd-` | Increase / decrease font size |
| `Cmd+0` | Reset font size |
| `Cmd+O` | Open folder or select files |
| `Opt+Cmd+O` | Quick Scan — headers only: metadata and Session Overview without loading images |
| `Cmd+Shift+R` | Batch rename & header edit (highlighted files) |
| `Cmd+Shift+F` | Change Filter — set `FILTER` + rename filter token (highlighted files) |
| `ESC` | Stop blink playback |
| `Double-click` | Reset zoom to fit-to-view |

---

## AstroFileViewer — iOS Companion App

**AstroFileViewer** is a companion iOS/iPadOS app for viewing FITS, XISF, and TIFF astrophotography files on your iPhone or iPad.

<!-- TODO: Add App Store badge/link when available -->
<!-- [![Download on the App Store](https://developer.apple.com/assets/elements/badges/download-on-the-app-store.svg)](https://apps.apple.com/app/astrofileviewer/idXXXXXXXXXX) -->

### Features

- **Open FITS, XISF, and TIFF files** directly from the Files app, iCloud Drive, or any document provider
- **TIFF support (v1.5.0)** — 8-bit, 16-bit, and 32-bit float `.tif`/`.tiff` files via system ImageIO, including PixInsight float32 exports, GraxPert linear output, ASTAP/Siril processed stacks, and 16-bit mono captures. Float-range auto-detected. The full STF + denoise + gradient + dark + sharpen pipeline works identically; only the FITS-keyword header inspector is unavailable for TIFF (the format has no astro metadata).
- **Auto STF stretch** — same PixInsight-compatible algorithm as the macOS app
- **Adjustable stretch strength** — slider from 0% (fully linear) to 100%
- **Dark point slider** — raises the black point to clip faint background noise (same as macOS AstroBlink)
- **GPU bilateral denoise** — edge-preserving noise reduction that smooths background while keeping stars sharp
- **Auto gradient correction** — adjustable removal of linear light pollution gradients (0–300%)
- **File history & swipe navigation** — cached files with swipe left/right to navigate between recently viewed images
- **Auto-rotate** — landscape images automatically rotated to fill the screen in portrait mode
- **OSC debayer** — automatic Bayer pattern detection with GPU-accelerated bilinear interpolation
- **Sharpening** — real-time unsharp mask with adjustable strength
- **FITS/XISF header viewer** — browse all metadata keywords with priority sorting
- **Save to Photos** — export stretched images as JPEG to your Photo Library
- **Persistent settings** — slider positions and gradient toggle saved across launches
- **Universal app** — optimized for both iPhone and iPad
- **Automatic bin2 display** — large sensor images (e.g. ZWO ASI6200MM at 9576×6388) are automatically downscaled for smooth display

### iOS Screenshots

| iPhone — M42 | iPhone — Veil | iPad — M42 |
|:---:|:---:|:---:|
| <img src="screenshots/AstroFileViewer_iphone_m42.png" width="200"> | <img src="screenshots/AstroFileViewer_iphone_veil.png" width="200"> | <img src="screenshots/AstroFileViewer_ipad_m42.png" width="350"> |

The iOS app source code is included in this repository under [`AstroFileViewer-iOS/`](AstroFileViewer-iOS/).

---

## Requirements

### macOS (AstroBlinkV2)
- **macOS 14 Sonoma** or later
- **Apple Silicon** required (M1/M2/M3/M4) — engineered for unified memory architecture
- Metal-capable GPU

### iOS (AstroFileViewer)
- **iOS 16.4** or later
- iPhone or iPad with Metal support

---

## Installation

### Download Release (macOS)

1. Download the latest release from the [Releases](https://github.com/joergs-git/AstroBlinkV2/releases) page
2. Unzip and drag `AstroBlinkV2.app` to your **Applications** folder
3. Double-click to launch — the app is signed and notarized by Apple

### AstroFileViewer (iOS)

Download AstroFileViewer from the Apple App Store (link coming soon).

### Build from Source

1. Clone the repository:
   ```bash
   git clone https://github.com/joergs-git/AstroBlinkV2.git
   cd AstroBlinkV2
   ```

2. **macOS app:** Open `AstroTriage.xcodeproj` in Xcode 15+ and build (Cmd+R)

3. **iOS app:** Open `AstroFileViewer-iOS/AstroFileViewer.xcodeproj` in Xcode 15+ and build for your device

The project includes vendored C/C++ libraries (libxisf, cfitsio) as a local Swift Package — no external dependencies to install.

---

## How It Works

AstroBlinkV2 decodes FITS and XISF files using cfitsio and libxisf through a C bridge, renders them on the GPU via Metal compute shaders with a PixInsight-compatible STF auto-stretch, and displays them in an MTKView. Navigation is keyboard-first with full key repeat support. Metadata is extracted from both filenames (NINA token patterns) and file headers, merged with header values taking priority.

The workflow is non-destructive by design: marking a file only sets a flag in memory, and the "pre-delete" action physically moves files to a dedicated subfolder — never to Trash, never permanently deleted. A full undo stack allows you to reverse any pre-delete operation.

LightspeedStacker uses triangle pattern matching on the brightest stars in each frame, computes affine transforms for alignment, and mean-combines aligned frames — all without external plate solving. The warp+accumulate step runs on the GPU via a Metal compute kernel with hash-based triangle lookup for near-instant matching.

Floating windows (Session Overview, Header Inspector, Quick Stack Result) stay above the main AstroBlinkV2 window while working but go behind other apps when you switch away.

---

## Supported NINA Filename Tokens

AstroBlinkV2 parses the standard NINA filename pattern:

```
2026-03-06_IC1848_23-54-58_RASA_ZWO ASI6200MM Pro_LIGHT_H_300.00s_#0016__bin1x1_gain100_O50_T-10.00c__FWHM_4.15_FOCT_4.46.xisf
```

Extracted tokens: date, target, time, telescope, camera, frame type, filter, exposure, frame number, binning, gain, offset, sensor temp, FWHM, focuser temp, HFR, star count.

---

## FAQ

### Why is LightspeedStacker so fast — and is it accurate?

LightspeedStacker achieves 10-20x speedup over CPU stacking while maintaining near-identical alignment quality:

1. **GPU warp+accumulate** — The biggest bottleneck in stacking is warping each frame to match the reference. LightspeedStacker offloads this to a Metal compute kernel that runs thousands of GPU threads in parallel.

2. **Parallel star detection + full-res centroid refinement** — All frames are analyzed simultaneously via Swift TaskGroup. After coarse detection on subsampled data, each star position is refined using a 9×9 weighted centroid on the full binned-resolution image — the same approach used by professional astrometry tools (SExtractor, DAOPHOT).

3. **Hash-based triangle matching** — Quantizes triangle shape ratios into hash buckets for O(1) lookups — same 455 triangles from 50 stars, but matched ~100x faster than brute-force O(N²).

4. **Two-pass least-squares refinement** — The initial 3-point affine from triangle matching is refined using ALL inlier star correspondences (typically 20-40 pairs) via least-squares normal equations. A second pass with a tighter threshold (4px) converges to sub-pixel alignment accuracy.

5. **GPU restretch** — The result window sliders use a Metal compute kernel (`restretch_float`) for instant response (<16ms) instead of CPU processing.

### Why don't the computed HFR/FWHM values match what NINA reports?

Different software measures HFR/FWHM differently. NINA measures during capture (often on a subframe), while AstroBlinkV2 measures post-capture on the full saved frame with its own star detection algorithm. The absolute numbers will differ, but the *relative ranking* (which frames are better/worse) should be very consistent. AstroBlinkV2's quality scoring always uses the same measurement method across all frames in a group to ensure fair comparison.

### Is the quality scoring scientifically accurate?

The quality scoring is designed for *triage* — quickly identifying the best and worst frames for stacking decisions. It uses robust statistical methods (median HFR, FWHM, noise estimation, z-scores within groups) but is not intended to replace scientific photometry tools like PixInsight or AstroImageJ. Think of it as a fast, automated version of the visual blinking you'd do in PixInsight's Blink tool, enhanced with quantitative metrics.

### Is this scientific stacking?

No. LightspeedStacker is designed for **visual preview only** — a quick "what does my data look like stacked?" without leaving the triage app. It is not a replacement for dedicated stacking software like PixInsight, Siril, or APP. Specifically:

- **No astrometric calibration** — alignment uses triangle pattern matching, not plate solving with a star catalog
- **No calibration frames** — no dark, flat, or bias subtraction
- **Min/max rejection only** — removes single-frame outliers (satellite trails, hot pixels) but no sigma clipping or advanced rejection

LightspeedStacker does support optional Lanczos-3 interpolation and min/max pixel rejection. The stacked result is meant to give you a quick visual impression of your session's potential — not a final image.

---

## Author

**joergsflow**

- [Astrobin Gallery](https://app.astrobin.com/u/joergsflow#gallery)
- [Instagram](https://www.instagram.com/joergsflow/)
- [GitHub](https://github.com/joergsflow)
- joergsflow@gmail.com
- [AstroBlink Homepage](https://astroblink-aisaac.joergsflow.workers.dev)

---

## License

This project is licensed under the **GPLv3 License** — see [LICENSE](LICENSE) for details.

libxisf is licensed under GPLv3. cfitsio is licensed under the NASA Open Source Agreement. zstd (bundled with libxisf) is licensed under the BSD 3-Clause License.

---

*Clear skies and happy imaging!*
