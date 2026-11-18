# Original-program comparison

## Confirmed defects corrected

- Version 0.4 uses the human male performer (male2). Restored its fallback portrait and default animation selection.
- Start documents and Information were positioned beyond the original Box.png white viewport. Moved them into the viewport and enabled document wrapping.
- Box return button was at the screen edge. Positioned it in the original artwork's central bottom recess.
- Snapshot rendering omitted native subviews, hiding the Read Me defect. Capture now includes native text/scroll views.
- Diagnostic self-tests persisted actor choices into user preferences. Diagnostic launches now use separate preferences and a temporary learner store.

## Confirmed incomplete behavior

- Language chooser now displays the original bitmap rows, supports held-arrow scrolling, preserves selection and switches source-language artwork/help/instruction audio. English/Russian rendering and unchanged Finnish target artwork were checked. Resource presence audit found 106 complete source sets; IDs 77, 106, 108 and 126 lack some referenced original images. The original chooser availability check (00548000 -> 004de01c) checks the source folder, so those four partial sets remain selectable. Original per-file image fallback behavior still needs verification.
- Runtime comparison against the original Windows executable has not been performed in the current environment. Form-name references and file counts do not prove parity.

## Additional verified corrections

- Quiz NextCardExit uses a one-based answer counter and continues only below spread size (Easy 004fd4ec, Hard 005062c8). The port now leaves the last card unasked. Complete asynchronous perfect-game runs verified every spread's answer count and final totals of 45 (Easy) / 55 (Hard), removing the Easy route to nonexistent msc51...54 recordings.
- Restored ShowScore's BringToFront call at 004fb0f4 so the Quiz host no longer covers the large result digits. Dedicated finale snapshots check both games.
- The source-resource audit now also compares 138 reaction, score, effect and instruction recordings with the original disc, in addition to 550 word recordings and 885 unique course images. The app bundle passed with no mismatches; this is resource evidence, not complete runtime parity.
- Split introductory narration by screen: Start uses original help1; Menu uses original help3, consistent with Menu FormCreate 0050de54. The old combined startup queue lost help3 when the learner navigated to name entry. Completion preferences are now set on successful completion rather than queue creation. The new Menu preference is independent of the legacy startup preference. Checks cover interrupted playback, correct recording URLs, duplicate display callbacks and one-time completion using a simulated successful audio delegate callback; they do not prove physical speaker output.
- Local Start now follows original dispatcher state 2 (jump table 00545862; block 00545aa3): the local branch checks learner count at 00545b4a, opens TypeName mode 1 for an empty list (00545b7b), otherwise ChooseName (00545b97). The NewUser branch is gated by the remote-mode flag set from the "remote" command-line option. Records remains a separate start-screen action. ChooseName cancellation returns to Start as in 0050c514, rather than Records.
- Checked the isolated first/returning learner routes, both cancellation routes and the separate Records action. In the ordinary application window, Start opened ChooseName with the existing learner list and Escape returned to Start.
- Records Create now opens TypeName mode 4, matching 00527dc0 -> state 6 and initializer call 00545a87. It uses newstur.png and help page 38 (0050cfb4). Confirmation returns to Records (0050cfdc) instead of entering the course; cancellation also returns there (0050cf90). A new record has zero sessions until entering the course. Isolated checks cover create, cancel, help, artwork and the first session increment.
- Removed the opaque outer white/neutral matte from all 1,312 original actor frames so it no longer paints over the Words Easy speech bubble. Boundary-connected masking preserves enclosed white details; a small closing pass retains the white collar. First-frame RGB pixels for all four actors match fresh decodes of the original movies. Both human performers were rendered over the Words Easy introduction for visual inspection. This corrects the reported overlap; original runtime pixel parity remains unverified.
- Restored name-confirmation enable/disable transitions from ChooseName Edit_NameChange (0050c888) and list selection (0050c718). Typing clears list selection, blank input disables confirmation and rejected duplicates clear the edit. Added the original 24-character limit, original edit coordinates/font and bounded long names. The shared TypeName edit now uses its own Top=469 instead of ChooseName's Top=592.
- Native text subviews are included in accessibility children. Standard Edit commands provide Command-A/X/C/V through the macOS responder chain.
- Verified in the ordinary app window: entering text enables confirmation; Command-A followed by Backspace empties the edit and disables confirmation. The editable field appears in macOS accessibility. Returned to Records without creating a test learner.
- Enter follows the original enabled-button guard (0050c94c -> 0050c92c and 0050d134); it cannot bypass a disabled confirmation with blank/whitespace input.
- Corrected the shared four-frame button strips: frame 1 is disabled and frame 2 is pressed. Rendered snapshots cover normal, hover, pressed and disabled states.
- Body Hard and Shopping Hard now use help page 22, as do all three original calls to initializer 005030bc (Food call 005460d4, Body 0054651f, Shopping 0054690a). The earlier pages 31 and 37 incorrectly described clocks and entering a name.
- Labels now honor the recovered font family, bold/italic style and AutoSize. Records use a short date including the year; long learner names remain bounded. Snapshot checks cover a long Unicode name, five-digit sessions and six-digit score; the course self-test also passed after this renderer change.
- Export now includes Food: 275 tracks across all nine sections, including 41 Food tracks. MP3/M4A samples from every section decode. The bundled MP3 encoder resolves its library inside the bundle.
- Export cancellation requires confirmation and preserves completed files. Staged conversion preserves existing exports on conversion failure/cancellation; replacement export is checked.
- Printed pages and certificates use the selected source language. Certificate sample text/signatures are cleared before dynamic overlays to avoid doubled printing.
- Speak Record follows the recovered Record -> Next -> Click cycle; strips survive completion for comparison. 27 strip configurations and a complete four-card playback comparison were checked using fixtures. Live microphone capture is not verified by these tests.
- Speak/Practice record to staged WAV files. Only successful, decodable audio replaces an existing recording. Cancellation, corrupt audio, valid replacement and temporary-file cleanup were checked with generated audio, without microphone access.

- Hard Quiz now preserves the remaining answer time across repeated prompts and correct/wrong-answer feedback. Recovered WaitUserEntry 005058a0 resumes the current cover angle (+0x554), and WaitUserExit 00505b58 stops its animator; only a new spread restores the budget. The native port previously restarted the full spread timeout on each prompt. The clock uses monotonic uptime and excludes narration/feedback. Exact integer-angle timing remains unverified.

- Restored the Hard Quiz cover display using the original Cover bitmap with a transparent elliptical sector from 00504fbc. The exposed sector grows after each dealt card (00505638), shrinks over spread-size seconds in the memory phase (00505710), and follows the shared answer budget in the timed phase. Number markers now appear after each card rather than all at round start; both Easy 004fcd3c/004fca70 and Hard 00505638/00505354 use this progression. The original routine overwrites the design-time PartCover bitmap and clears the sector to its white transparency key, exposing the scene underneath. This does not establish original Windows pixel parity.

- Restored the Easy Quiz cover using the same verified angle table (0054fc1c) and transparent-sector routine 004fc6f0. Dealing now uses the original 300 ms card reveal; Easy then enters SayWord (004fcdac/004fcdb8), while Hard uses silent 300 ms Deal2 (005056a8). Both games apply original per-slot arm sides/poses from 0054fbc0/0054fbec and 0054fc98/0054fcc4. Undeal now removes cards and number markers sequentially; Easy updates its cover after each removal (004fd5ac), Hard preserves its remaining angle (00506388). The native undeal currently splits Duration=100/ExtraTime=100 into two 100 ms phases; exact original ExtraTime scheduling is still unverified.

- Quiz answer reactions now use the original eight-frame 800 ms nod/shake sequences (004fd2b4/004fd214, 0050606c/00505e3c), with Tick/Cross centered on the selected card by the geometry of 004de83c. Score changes follow the reaction rather than preceding it. Answered cards remain on the table: Easy and timed Hard turn successful cards face down (004fd418/005061d0), while memory Hard keeps them face up until Undeal. Memory mistakes turn back down after feedback (00505ed0); selection reveal and answer flips use the original 300 ms duration and arm poses. Initial memory-card turns use 100 ms (0050575c). Full Windows runtime equivalence is not established by these source-driven corrections.

- Quiz now uses learner-weighted draws without replacement within each spread (QuizChop 004fc528; Hard equivalent), resetting its candidate catalog at every StartRoundExit (00505440). Previously it consumed one uniformly shuffled queue across rounds. The first response to each selected target updates that target weight once (+0x539 guard; 00549384/005493c8), using the same bounded learning factors as the lesson games. The original category tables 0054fb74/0054fc4c map category 4 to Body and 5 to Numbers, skipping Phrases. Corrected the main-menu Quiz completion lamps to use that mapping as well. Quiz weights persist under their original lesson categories when the game stops or finishes, so ordinary lessons and Quiz share learning history.

- Removed the screen-entry rewrite of Quiz category 0 to category 1. Original QuizMenu handlers 0050f594/0050f5d4 pass the button Tag unchanged; the ninth button has default Tag 0 and uses the all-topics icon. The mixed route now includes all eight Quiz topics and stores/displays results under category 0 rather than overwriting First Words results.

- Help and Delete dialogs now use native buttons backed by the original four-frame strips, including hover and disabled artwork. Delete previously reacted to any mouse-up inside the drawn rectangle; it now uses normal press/release tracking and exposes named native controls to Accessibility. Escape cancellation, the original 250 ms lid delay and duplicate-action guard are retained. Static review of the 30 constant-valued original HelpClick handlers found no help-page mismatch; both Time levels intentionally request page 30.

- Restored the reachable StartNew export launcher: FUN_0054224c shows the upper promotion/button when the language list is hidden and the lower pair when it is visible. Export now retains the Start backdrop and draws its 403x119 popup at (282,514), matching 00542344, rather than rendering it at the upper-left of a black full-screen canvas. The backdrop is darkened by the original BlackMask opacity 153/255 and excluded from hit testing. A focused route/snapshot check verified launch, three popup hit targets, placement and return.
- Cross-section diagnostic review loaded 77 forms and checked 275 study items with 550 decoded recordings; representative first/last lesson screens were inspected. This provides route/content evidence, not proof of original runtime parity.

- Restored the language-selection greeting from 005073ac: morning before local 12:00, afternoon until 18:00, evening thereafter. Confirmed the EXE Single constants 0.5/0.75 and suffixes m/a/e directly. A changed chooser row uses that language’s original general/aif recording, preferring .aif then .mp3; absent greetings remain silent rather than playing Russian. Selecting the same row does not restart playback, and navigation stops the greeting through the shared audio lifecycle.

- Corrected Start Information/Licence/ReadMe geometry from 0050ab78 and 005422a8, with EXE field-table confirmation: InfoBox x=345; RichEdit x=342, y=212, 341x265; StartNew return button (494,481), inherited Start (489,484). Hide both export images and their buttons while these panels are open, as in 00542210. Previously export artwork remained visible and document bounds were enlarged/shifted.

- Document overlays now scale their RTF content with the course canvas and retain fixed logical text width, including fractional window sizes. Native clip-view pixel rounding no longer changes wrapping. Rebuilding a start screen now removes its prior document overlay; previously BoxExit reconstructed the start form while leaving the RTF on top.

- Shared game-exit review passed all 20 section/difficulty menu-entry and quit routes, score-key persistence, audio cleanup and cancellation of stale callbacks. See GAME-EXIT-REVIEW.md for the 16 original Stop handlers and the outstanding original exit timing/interrupt-policy question.

- Removed Russian fallback for missing source-language instruction recordings. Original helpers 0050daa8 and 00507d9c check AIFF then MP3 and do nothing when both are absent. The disc lacks all three help recordings in source 60 and help2 in source 153. Native playback now preserves silence and continues pending audio completion.
- Image-import exception evidence: the handler at 00499d84 raises `Import of %s failed. %s` (string at 00499ea8), rather than loading a Russian substitute. Caller-level recovery and preservation of previously loaded artwork still require verification before changing image fallback behavior.

## Verification limits

- Automatic tests exercise specific paths and cannot establish every interaction, exact animation timing or pixel parity.
- Full microphone behavior, all source-language variants and a side-by-side execution of the original are still outstanding.

- Original execution attempt (2026-11-18): an isolated Wine 8.0.1 / KegworksCX 23.7.1-3 prefix initialized successfully after resolving its missing libinotify search path. The recovered TalkNow.exe ran with an isolated cloned disc mapped as a CD-ROM. Computer-use tools could not expose its window; no original screen or gameplay comparison was obtained. Only that reference prefix was stopped afterward. This is diagnostic progress, not runtime parity evidence.

## Evidence locations

- Original recovered pseudocode: outputs/EuroTalk Source Recovery/Windows/pseudocode/005076ec_TForm_Language__DIBI_ListClick.c and 00506ca8_TForm_Language__FormCreate.c.
- Version 0.4 reference: work/native/dmg-0.4/EuroTalk Native 0.4.app/Contents/Resources/m-actor.png.
