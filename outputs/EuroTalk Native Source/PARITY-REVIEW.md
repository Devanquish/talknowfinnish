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
- Export includes all 41 Food tracks. MP3/M4A samples from every section decode. The bundled MP3 encoder resolves its library inside the bundle.
- Export cancellation requires confirmation and preserves completed files. Staged conversion preserves existing exports on conversion failure/cancellation; replacement export is checked.
- Printed pages and certificates use the selected source language. Certificate sample text/signatures are cleared before dynamic overlays to avoid doubled printing.
- Speak Record follows the recovered Record -> Next -> Click cycle; strips survive completion for comparison. 27 strip configurations and a complete four-card playback comparison were checked using fixtures. Live microphone capture is not verified by these tests.
- Speak/Practice record to staged WAV files. Only successful, decodable audio replaces an existing recording. Cancellation, corrupt audio, valid replacement and temporary-file cleanup were checked with generated audio, without microphone access.

- Hard Quiz now preserves the remaining answer time across repeated prompts and correct/wrong-answer feedback. Recovered WaitUserEntry 005058a0 resumes the current cover angle (+0x554), and WaitUserExit 00505b58 stops its animator; only a new spread restores the budget. The native port previously restarted the full spread timeout on each prompt. The clock uses monotonic uptime and excludes narration/feedback. Exact integer-angle timing remains unverified.

- Restored the Hard Quiz cover display using the original Cover bitmap with a transparent elliptical sector from 00504fbc. The exposed sector grows after each dealt card (00505638), shrinks over spread-size seconds in the memory phase (00505710), and follows the shared answer budget in the timed phase. Number markers now appear after each card rather than all at round start; both Easy 004fcd3c/004fca70 and Hard 00505638/00505354 use this progression. The original routine overwrites the design-time PartCover bitmap and clears the sector to its white transparency key, exposing the scene underneath. This does not establish original Windows pixel parity.

- Restored the Easy Quiz cover using the same verified angle table (0054fc1c) and transparent-sector routine 004fc6f0. Dealing now uses the original 300 ms card reveal; Easy then enters SayWord (004fcdac/004fcdb8), while Hard uses silent 300 ms Deal2 (005056a8). Both games apply original per-slot arm sides/poses from 0054fbc0/0054fbec and 0054fc98/0054fcc4. Undeal now removes cards and number markers sequentially; Easy updates its cover after each removal (004fd5ac), Hard preserves its remaining angle (00506388). The native undeal currently splits Duration=100/ExtraTime=100 into two 100 ms phases; exact original ExtraTime scheduling is still unverified.

- Quiz answer reactions now use the original eight-frame 800 ms nod/shake sequences (004fd2b4/004fd214, 0050606c/00505e3c), with Tick/Cross centered on the selected card by the geometry of 004de83c. Score changes follow the reaction rather than preceding it. Answered cards remain on the table: Easy and timed Hard turn successful cards face down (004fd418/005061d0), while memory Hard keeps them face up until Undeal. Memory mistakes turn back down after feedback (00505ed0); selection reveal and answer flips use the original 300 ms duration and arm poses. Initial memory-card turns use 100 ms (0050575c). Full Windows runtime equivalence is not established by these source-driven corrections.

- Quiz now uses learner-weighted draws without replacement within each spread (QuizChop 004fc528; Hard equivalent), resetting its candidate catalog at every StartRoundExit (00505440). Previously it consumed one uniformly shuffled queue across rounds. The first response to each selected target updates that target weight once (+0x539 guard; 00549384/005493c8), using the same bounded learning factors as the lesson games. The original category tables 0054fb74/0054fc4c map category 4 to Body and 5 to Numbers, skipping Phrases. Quiz weights persist under their original lesson categories when the game stops or finishes, so ordinary lessons and Quiz share learning history.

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

- Live microphone verification: macOS authorization was already granted. Native Practice and Speak captured decodable approximately one-second WAVs (44.1 kHz, mono, 16-bit PCM) with nonzero samples in isolated diagnostic storage. UI recording additionally completed a four-word Speak strip, exposed the comparison button, and returned to FoodMenu. Original durations were checked at 004e8b90 (7500 ms) and 004fa6c0 (150% of source duration plus 1000 ms). Audible speech quality and complete original-runtime equivalence remain unverified. Diagnostic capture now deletes its temporary microphone audio on completion and exits explicitly after nested launch-time run loops.

- Completed the referenced source-image existence inventory across all 110 selectable languages: 106 complete sets; exactly 10 missing references in four sets. Sources 77/106 lack general/learn13.png, source 108 lacks help/help10.png through help/help16.png, source 126 lacks nu/nu0.png. See Reports/source-language-image-availability.json. This bounds the known fallback problem; it does not verify translation correctness or original exception recovery.

- Fixed Quiz persistence on untouched exit. Both original Stop handlers (004fcacc/005053b0) save only when field +0x538 is set by a real card answer in WaitUserExit (004fd0c8/00505b58). Native entry now clears a separate answered flag; accepted card clicks set it; repeat, quit and timeout do not. Exiting before any answer preserves prior score/weights and does not create a guest learner. A played game with zero points still replaces the previous result. Exit animation/deferral policy remains separately outstanding.

- Extended untouched-result protection to every native game. Original non-quiz SayWordExit/SpeakExit handlers process mouse-action parameters: quit/repeat/voice-change branches return before setting their per-form played flag. Despite the handler name, merely completing narration is not sufficient. A shared gameHasAnswered flag is now reset on form entry and set only after each answer handler validates its choice. Stop persistence preserves old scores/weights when no answer was accepted.

## Verification limits

- Automatic tests exercise specific paths and cannot establish every interaction, exact animation timing or pixel parity.
- Audible microphone comparison/speech quality, all source-language variants and a side-by-side execution of the original are still outstanding.

- Original execution attempt (2026-11-18): an isolated Wine 8.0.1 / KegworksCX 23.7.1-3 prefix initialized successfully after resolving its missing libinotify search path. The recovered TalkNow.exe ran with an isolated cloned disc mapped as a CD-ROM. Computer-use tools could not expose its window; no original screen or gameplay comparison was obtained. Only that reference prefix was stopped afterward. This is diagnostic progress, not runtime parity evidence.

## Evidence locations

- Original recovered pseudocode: outputs/EuroTalk Source Recovery/Windows/pseudocode/005076ec_TForm_Language__DIBI_ListClick.c and 00506ca8_TForm_Language__FormCreate.c.
- Version 0.4 reference: work/native/dmg-0.4/EuroTalk Native 0.4.app/Contents/Resources/m-actor.png.

- Quiz exit now respects the original pending-exit flag: untouched games leave immediately, answered games wait until WaitUser and present the score, and repeated quit clicks do not interrupt the finale. Quiz playback completion returns to QuizMenu with no extra one-second post-score delay. Executable trigger-mask constants and the state dispatcher were checked; the 18-route result diagnostic plus asynchronous correct/wrong feedback in both modes and the 20-route exit diagnostic passed. This establishes the exercised native transitions, not side-by-side timing parity. See GAME-EXIT-REVIEW.md.

- Restored automatic menu return after normal completion in all native games. The recovered 16 state lists end at Finished and route through OnStop; non-Quiz SayScore preserves its original 1000 ms ExtraTime. All 20 native section/difficulty destinations and completed score keys passed the expanded exit diagnostic. A real asynchronous Food Easy finale completed cauldron/result/congratulation playback and returned to FoodMenu with 50 points after 24.91 seconds. Physical audible quality and original runtime timing are not established by this check. Non-Quiz manual quit and input-during-narration remain separately outstanding.

- Ported non-Quiz SayWord/Speak mouse-action boundaries: answers are accepted during question playback, accepted answers cancel the prompt, manual exit after an answer presents the result, and exit during feedback waits for the next input state. All 18 non-Quiz routes passed real AVAudioPlayer prompt/answer interruption checks and preservation of old results on untouched exit. A Food wrong-answer run with actual spoken feedback verified deferred exit into its score presentation. Quiz save/feedback checks and the 20-route menu/result checks also passed. Full reference-runtime comparison is still outstanding.

- Restored original help presentation: THelpDlg is a separate screen-centred 455x381 borderless modal dialog, not an attached sheet. Verified VMT slot +0xec resolves to modal loop 0047e2ec and close handler 004e9090 sets ModalResult=1. The native live modal diagnostic passed geometry, dispatch callback progress, original button dismissal and preserved game state. See HELP-MODAL-REVIEW.md. Full original runtime audio/timer equivalence remains unverified.

- Verified source-derived question voice rules and 58 actual repeat/speaker button actions across 18 non-Quiz routes. Every action played the expected original recording and retained question/answer/score. Fixed male/female modes and alternating modes agree with recovered entry parameters; see GAME-VOICE-REVIEW.md. Initial voice, lip synchronization and audible pronunciation remain separate verification limits.

- Original runtime retry (2026-11-19): a separate macOS wrapper with its own identifier was created around the existing isolated reference prefix and CX23 engine. The wrapper and original executable ran, but computer-use selection by path and bundle identifier timed out and inventory exposed no original window. The diagnostic prefix and wrapper were stopped; no side-by-side comparison was obtained.

- Removed Russian substitution specifically for missing localized help images. Original 004e909c imports before ShowModal; a failed import raises before the help window opens. All seven known missing source108 pages (10...16) now return no content; available page17 and Russian page10 still load. The real modal close/geometry check also passed. Other missing source images still require caller-specific recovery verification.

- Resolved missing course-title fallback for source77/source106. Original 00548f00 returns the target text directory's general/default13.png when localized learn13.png is absent. Target setup 00548094 resolves to sources/13source on this disc. Native output for both missing titles matches the default13 pixels; existing English and source3 titles are preserved. The fallback asset is byte-identical to the English title. See LOCALIZED-IMAGE-REVIEW.md. Only source126 nu/nu0.png remains unresolved among the ten inventoried missing references.

- Fixed Practice help sequencing: all original Practice help handlers call 004e8dbc(...,0), disabling automatic advancement and restoring the repeat-button image without stopping current audio. Native help now follows that rule. Live-player identity/playback and disabled sequence were checked across all nine Practice sections alongside the existing help modal checks.

- Implemented the remaining known missing-image path: source126 number zero. Original 005178d0/005175c4 updates the target label before the failed source import and does not reach picture update or narration; an unchanged second click skips imports and pronounces zero. Native selection now follows that order instead of substituting Russian. Checks passed for partial asset preservation, first-selection visibility, repeat audio and valid-number recovery; help and course-title fallback checks also passed. All ten inventoried missing references now have source-derived handling, but this is not complete runtime parity proof.

- Corrected Food Easy feedback timing from the original state list/handlers: initial PauseAtStart500, cross hidden at WrongExit, penalty at NoEntry before its response finishes, tick retained through Right ExtraTime500, and exact marker centering. Focused callback/delay checks passed, as did the 18-route result/exit/audio checks. See FOOD-FEEDBACK-REVIEW.md; other games' feedback timing and original-runtime measurements remain outstanding.

- Extended verified reaction-state timing to eight more routes: Words/Phrases Easy+Hard, Body/Shopping/Colours/Countries Easy. Cross dismissal, two-point penalty, right-marker delay and WordsHard wrong-picture removal now match the traced Wrong/No/Right exits. Retained WordsEasy's Next500; removed unsupported pre-Next pauses in WordsHard/CountriesEasy. Eight-route boundary checks and the 18-route result/exit checks passed.

- Numbers Hard timing: added PauseAtStart500 and Right ExtraTime500 from its original state list; split Wrong/No playback so NoEntry (00518998) deducts two points before the no response completes, and NoExit (005189b8) hides the prize only after its 500 ms extra time. RightExit (00518a1c) begins the 500 ms prize movement. Marker artwork and concurrent score/movement scheduling still require separate review; this is not a completed Numbers Hard parity audit.

- Time Easy/Hard and Countries Hard: aligned WrongExit marker dismissal and NoEntry two-point penalties (0051d584/0051d590, 0051e6cc/0051e6d8, 0051f8fc/0051f908). Retain the tick through Right ExtraTime500 before RightExit (0051d620, 0051e768, 0051f998). Added the original PauseAtStart500 to all three routes. Subsequent reward animation and full runtime equivalence remain separate checks.

- Colours Hard: restored Right animation before Click before Yes, rather than praise before camera movement. Source RightEntry005105c0 starts the 500 ms camera movement without speech; RightExit005106c0 hides the tick. ClickEntry005106cc reveals the car while starting camera.wav; YesEntry00510794 plays female praise; YesExit005107a4 hides the camera only after Yes ExtraTime500, then starts points. Added ShowPic ExtraTime500 and shared WrongExit/NoEntry boundaries (00510594/005105a0). Full visual and sound comparison against running original remains outstanding.

- Shared Food/Body/Shopping Hard: removed invented Tick/Cross display; SayWordExit00503740 and WrongEntry005037f8/RightEntry00503868 do not display markers. Moved PauseAtStart500 before the first StartQuestion only, removed unsupported per-question and post-score pauses, retained Right ExtraTime500 before points, and applied NoEntry00503848 penalty before the no recording finishes. NextEntry00503974/NextExit00503994 transition without an extra timer. Full runtime parity remains unverified.

- Numbers Easy feedback: WrongExit005230cc hides the cross before No; NoEntry005230d8 only speaks, NoExit005230e8 starts chip deduction after ExtraTime500. Native now preserves score until that boundary and no longer inserts a pause after deduction. RightEntry005231ec stages five chips before praise; RightExit005232e8 hides the tick after Right ExtraTime500. Added PauseAtStart500 and removed unsupported post-award delay. Chip geometry, sound cadence, shuffle and safe animation still need full source/runtime comparison.

- Numbers Hard reward: RightExit00518a1c schedules a 500 ms prize move and then enters IncScore immediately; native now awards points concurrently instead of waiting for movement completion. Removed invented Tick/Cross display absent from ShowPrizeEntry00518888, WrongEntry00518948 and RightEntry005189cc. This resolves the previously noted marker/concurrency gap, not full roulette/finale parity.

- Numbers Easy chip placement: helper0052299c sets integer-centred coordinates immediately, with horizontal Random(10)-5 displacement and six-pixel stack levels. IncScoreEntry00523310 increments score, positions/raises the chip and plays click.wav without a movement animation. Removed the native 180 ms flight, corrected vertical centring, staged five chips in original reverse index order and restored front ordering. DecScoreEntry00523138 already matched decrement/hide/click ordering. Safe/shuffle behavior remains outstanding.

- Numbers Easy safe: corrected the explicit 14-frame sequence in Safe1Entry005234fc to 0,1,0,1,0,1,0,1,0,1,2,3,4,5 over 1400 ms and hide both speakers before it. Further source inspection identified the object at field0x3dc as TBlendTransition (PE short-string at004d3dd4): Safe1/2/3 use 500/2000/500 ms transitions, with Safe2 setting frame6 and hiding chips. Those whole-scene blends remain unimplemented; the finale is not yet runtime-equivalent.

- Implemented the previously missing Numbers Easy safe blends using before/after whole-scene images: 500 ms reveal, 1400 ms 14-frame sequence, 2000 ms chip removal/frame6 blend, 500 ms safe removal, then result. Transition snapshots preserve overlap and are cleared on screen changes. Durations/order derive from005234fc/005235f0/0052365c and TBlendTransition metadata; exact Windows blending arithmetic and visual equivalence remain unverified.

- Numbers Hard PopEntry00518b48: restored the independent 250 ms upward cork movement, retained the bottle after pop audio, hid Prize10 (field0x3d4) and showed Spin (field0x428). Field names confirmed in PE published-field records at00517d76/00517ece. Source waits for audio rather than cork animation; full final-screen visual parity remains outstanding.

- Time Easy finale: corrected ThumbsUp/ThumbsDown to the original 400 ms timers (previously300). NextExit0051d748 initializes three up phases; ThumbsUpExit0051d7a4 routes the third directly to ShowScore, retaining the visible thumb. Removed the invented final down phase and generic-result hiding of the thumb. ShowScore helper004fb050 only introduces the score display.

- Completed the remaining source-defined PauseAtStart500 routes: Words/Phrases Easy+Hard and Body/Shopping/Colours/Countries Easy now defer the first question by500 ms. All six original form state lists explicitly specify ettTimer/Duration500. This is startup-only; later question/reveal cadence remains a separate audit.

- Words and Phrases Hard now reveal ten images individually at 100 ms intervals before SayWord (004ff2ec, 004ff404). Native checks observed partial display with input blocked and all ten images visible when input opened in both topics. Exact original runtime cadence remains unverified.

- Words/Phrases Easy now blend the cover and four answers together between female preview and male prompt, then fade the words and cover out before the next preview (005008d0, 0050094c, 00500c58). Both routes passed speaker and input checks at blend completion. A fixed 650 ms sample initially failed, so exact wall-clock timing remains unverified.

- Live Words/Phrases Easy captures (--words-layout-test followed by an output directory) showed the cover obscuring the male speaker even though its visibility flag was true. Raised him above the cover at prompt entry. Repeated rendered captures confirmed the male speaker and four unobstructed answers in both topics.

- Inspected 18 sample question layouts via --game-layout-test with initial audio skipped. Removed the empty transliteration lozenge on Finnish Words/Phrases Hard. Original FormCreate checks the TLIT directory before showing field 0x3ac, which is absent on this target. Rechecked both renders after correction. This samples one question per route.

- Extended --game-layout-test to check the number of answer regions and resolve their centres using reverse draw order and canActivate. All 125 centres in the sampled 18 first questions resolved to their intended controls. This does not cover edges, all random permutations or semantic correctness of every target.

- Food Easy and Countries Easy passed all 24 four-item permutations each in --game-layout-test. The test drives the native shuffle methods with animations completed immediately and checks 192 picture positions, button tags and event bindings. It does not sample intermediate animation frames or pointer edges.

- Numbers Easy ShuffleEntry00522db0 and Hard StartQuestionEntry005185f4 start the two-frame spinner and spin.wav together. Added frame switching at 100 ms and scheduled Easy tile moves during playback. Both routes passed frame and prompt-boundary checks with explicit playback completion. Original frame phase remains unverified.

- Both Time StartQuestion forms specify ettEndAnim with no extra delay. Replaced longest-duration plus 50 ms timers with completion of all moving clock hands, preserving 10 ms per sprite step. Game feedback and result checks passed. Exact live Windows playback timing has not been measured.

- Shopping Easy NextEntry 00521c20 clears all four choices before Till. WizzEntry 00521d38 uses form width minus Shel10.Left (1024 - 247) over 1000 ms, with a separate 1200 ms form timer. Native feedback checks passed for Till audio selection, cleared choices, drawer and leftmost shelf at 1100 ms and score at 1350 ms after explicitly ending Till audio.

- SayScoreEntry SC selectors checked against executable immediates: Words/Phrases Easy 00500d4c uses male (0), Colours Hard 005101e8, Time Easy 0051d7f0 and shared Food Hard 00503a5c use female (1). Others outside Quiz use selector 3. --game-voice-test verified actual playback of score 42 on 18 routes plus 58 repeat/speaker actions. This checks file selection, not lip sync.

- Speech frame selection now uses AVAudioPlayer.currentTime for lessons, games and Speak. Yes/No retain independent movie timing. Voice checks passed 58 playback actions with simulated two-second timer skew and opposite actor idle, plus 18 score selections. Speak checks passed 27 strips and a four-card comparison. Timing checks do not establish phoneme correspondence or Windows visual parity.

- Speak Listen/Play1/Play2 now follow actual ettEndPlay via the player delegate. Restored original ClickEntry audio (byte-identical click.wav) and red light before Record. NextEntry 004faaa0 moves by 125px in 100ms and rewinds in 50ms per card. --speak-test passed paused replay, stale completion, cue and motion cancellation, 27 strips and a four-card comparison with prerecorded files. Live mic and original runtime motion not compared in this pass.

- Speak NewStripEntry 004fa3e4 draws from remaining cards until insufficient for the requested size and animates from count+1 slots over 50ms per card. Listen and Record appear after travel. --speak-test checked 27 button selections, remaining sets and readiness across nine topics. The source-language condition for FW IDs 16/17 is documented below.

- Disc Config.txt omits Filter1 and Filter1List. 00543c9d uses default 2, 00544958 stores "92", and 00547f04 calls 00547e7c with the source ID. langlist.txt identifies 92 as Arabic (modern standard). Only this source skips FW 16 and 17. Practice skips two IDs after 15 (004fe477), Speak drops four string characters at position 31 (004fa3e4). The same "1617" exclusion is passed to Easy/Hard (00545e69, 00545eea) and both Quiz pools (004fc298, 00504b60). Checks cover sources 92/7/2, audio at the boundary, Speak pools, Words choices and Quiz pool initialization and refill. Other categories retain their IDs.

- WordsPrint 004f875c and 004f7694 apply the FW source filter before pagination. Checked all 822 disc asset hashes for 274 print rows and matching numeric IDs across each triple. NumbersPrint uses 20 cards. --speak-test checked print rows for 7/92/2.
- Export 0054169b and 00541850 pass both voices, first a blank block of their combined length, then male, 22050 blank bytes, female, 22050 blank bytes. Verified PCM segments for 275 tracks and decoded duration on 18 encoded samples. Independent FFmpeg comparison against FW1 confirmed both voices (correlation above 0.99 after compensating for 1105 samples of MP3 delay, zero offset for M4A). Exact encoded metadata and track order vs Windows remain unverified.

- Audio export uses srcCategories and srcPhrases with English fallback (0053fa1c). Corrected category key order for 17 catalogs. Supplied the missing Romanian Shopping name. Verified track selection across 20 catalogs and read back title and album for 18 Russian MP3/M4A samples. Metadata byte parity remains unverified.

- Export list construction at 0053fe4f appends each phrase in catalog order. Verified ascending per-topic IDs against all 20 srcPhrases files, with 272 shared IDs. FW45–50 have no corresponding Finnish audio. Added M4A track numbers. Independent ffprobe readback of the final item in each of nine topics matched both MP3 and M4A numbers and titles. M4A uses numbered native filenames. Cross-album ordering follows lesson order.

- Matched integer half-width and half-height arithmetic in 004de83c for all 12 forms calling it in WrongEntry and RightEntry. Feedback checks passed, including explicit marker positions for Words and Phrases on both levels. Inspected one live preview and question for each Easy topic, with both human speakers clear of text. Other rounds and Windows visual comparison remain open.

- --word-rounds-test captures every question in a randomized ten-question run for Words and Phrases on each level. Passed 40 questions, 280 rendered answer asset references, 840 hit-region probes, 20 wrong-answer retries and four final scores. Inspected tenth-round snapshots on all four routes. Accelerated mode skips audio and transition timing. This is not exhaustive permutation coverage.

- --scene-rounds-test checked all 30 Food/Body/Shopping Hard backgrounds against disc filenames and 163 button positions/IDs against original game.ini files. Passed 815 rendered hit probes, 30 prompt file selections, 133 retries and 30 correct answers in accelerated mode. Inspected overview for gross overlaps. This does not verify audible quality or every randomized target.

- Time Hard ShowClockEntry 0051e774 inserts the round number at (priorCount+1) div 2 and positions clocks using integer half widths. ShowClockExit 0051e834 reveals the new clock after 200ms. Removed answer-ID sorting and the invented flight from the selected dial. --time-rounds-test passed 36 frame mappings, 80 hit centres, 20 prompt filenames, 55 reward positions and delayed visibility. Direction measurements on both hands across all 36 strip frames agree with EXE table 0054ffa8 and Practice times. Practice menu order alone differs from strip order in ten positions. Audio content not transcribed.

- Numbers audio audit. Recovered NumbersPractice handlers 00517940, 00517a24, 00517a58, 00517a98 and 00517ad8 use SC (number alone). Picture 005179c4 uses NU (number plus object). Corrected Easy preview, prompt and retry (00522d78, 00522f18, 005230c8) and Hard prompt and retry (005187bc, 00518994). Speak initialization 005465d6 selects SC for Listen, separately from NU artwork. Export still uses course phrases.
- Native checks passed for 0–20 selection, image, target, source and both speaker clicks, both Listen paths for 1–20, 27 Speak strips, 58 game voice actions and 18 score announcements. Speak comparison used prerecorded samples without live microphone input.
- Local grouped speech recognition screened both Finnish voices across the nine topics including Time and separate SC 0–20. Comparing with disc labels exposed the NU/SC distinction. Recognition differences including sh14 and sh21 are inconclusive. This does not certify every pronunciation or video sync. Original recordings unchanged.
- Corrected Russian export metadata for fw11, nu5, use12 and t34 to match disc cards. Verified encoded MP3 and M4A tags for all four and ran --export-test.

- Replaced the artificial male-on-preview overlay fixture with live Words and Phrases Easy transitions. Both --actor-overlay-test and --words-layout-test now verify voice, visible actor, playing file and frame clock for all four previews and the shuffled prompt per topic. Reviewed 10 captures with no opaque speaker rectangle over answers. This checks sampled frames, not phonetic lip sync.
- Compared default m2/f2 with Native 0.4 m/f. Both video SHA256 fields and cue maps match. RGB on fully opaque pixels matched in all 246 + 421 frames. The remaining 0.4 male frame 0246 was identical to 0245.

- Fixed inherited feedback markers rendering behind answer artwork. The compiled container had Cross/Tick at indices 11/12 before Word5 (21) and Card1 (19). Delphi WordsEasy places markers at 19/20 after Word5–8, Quiz at 36/37 above cards. Raise these two game overlays at creation. Checked 8 live feedback captures across Words and Phrases, both levels and outcomes. Set EUROTALK_FEEDBACK_CAPTURES to an existing directory with --game-feedback-test to reproduce. Audio callbacks in this check are simulated.
- --quiz-round-test now redraws before every selection and activates the topmost enabled control at the answer centre. Checked left/centre/right inside each remaining card, 630 Easy and 825 Hard probes, scores 45 and 55 on the pre-marker build. Post-fix checks covered Quiz reactions, clocks, undeal, finale, all 18 non-Quiz question layouts and game feedback.
- Tools/audit_form_geometry.py --forms <Windows/forms> compared 74 recovered Delphi forms, 1411 declared nodes and 5859 explicit layout, visibility, tag and event properties against the packaged forms.json. Runtime adds three aliases. This check compares declared values, not runtime stacking or every inherited default.

- Restored Award FinishedEntry 0052583c. The print control was permanently disabled even when shown. It now remains visible, enables at 900 after animation and selects the original localized WRDK or WRDN. Stop Scale.wav at finish. Restored dial position from 00525368, 1200 ms medal strips from 005255d0/00525698/00525760 and full four-digit score display. Replaced internal game keys with learner ranking per 00524cec and descending comparator 004c0670, 10 rows of 18 pixels, active learner red and bold, score right edge 40, name offset 60.
- --award-voice-test <folder> passed seven scenarios (0, 899, 900, 1200, 1500, 1800 and missing WRDN for 153). Checked print hit at (512,715), final medal frames, dial positions, 12-profile scrolling, muted player start and navigation cancellation. Inspected snapshots and English certificate rendering. No physical print or frame-by-frame Windows comparison.
- Language audio lookup preserves mixed-case disc filenames such as 102Help1.mp3 on case-sensitive volumes. Checked 330 greetings, 329 available help tracks and 110 praise tracks using AVAudioPlayer across all 110 installed IDs. Source 153 lacks help2. Source 60 is present on the disc but outside the chooser. Narration checks passed for Start and Menu including interruption and one-time playback.

- Records flag 00527da0 routes to Language with return state 4 (00545a3e, 005070d0). Fixed unintended course entry and session increment. --name-entry-test now exercises both the language round trip and a separate real Start/ChooseName confirmation. --label-test checks scroll limits, selected learner, empty state and cumulative medals. Interaction and learner-store tests passed on isolated data.
- Records uses the same descending ranking as Award (005459d0, 0054709c), with a separate index mapping so a row still references the stored learner. Matched FormCreate viewport, red bold selection (005271f0), disabled end arrows, shrinking name and small medal controls (00527978). The repeated Russian score label is embedded in the disc's studrec3.png.
- RecordsPrint 0052648c independently draws bronze, silver and gold at x=865/900/934. Tools/check_records_print.py on the --language-test output verified 252 medal slots over a 29-learner two-page print preview and blank report. No physical printing or live profile deletion performed.

- ChooseName now prepares the same descending score order as Records (calls 00545b3e/00545b45), resets its own twelve-row viewport and selects a sole learner without starting a session (0050c1d4). Corrected scroll buttons accidentally reading the Records offset. Matched selected red bold text per 0050c034 and flags 0050c1cc/0050c1d0. --name-entry-test exercised single and multiple learners, all five scroll steps in both directions for 17 profiles, last-row selection, reopening and login to the highest-scoring learner. Label, interaction and learner-store checks also passed in diagnostic storage.

- Language chooser (00506ca8, 00507184–00507358). Start at the selected row subject to the seven-row limit. Clip the cursor and use the actual remaining strip height on the last page. Arrow holds repeat with 400/300/200/100 ms steps. During motion clicks follow the visible pixels. Reviewed first and last page captures. Language, greeting, label and name-entry checks passed.
- Volume (005077b4, 005077f0 and corresponding Menu and Actor handlers). Keep the grab offset, ignore movement outside the track and release without jumping. Interaction checks covered all 151 positions on each form. Source and geometry audits passed for 275 entries and 74 forms. Physical playback and side-by-side Windows runtime parity remain unverified.

- Practice replay now ends on AVAudioPlayer completion. Detached players cannot clear newer replays. Starting a native speaker stops the learner replay even for the same card. --interaction-test checked both directions in all nine topics with an isolated WAV fixture, plus pause past nominal duration, resume, stale callback and card change. --recording-test passed without microphone access. --practice-audio-test observed both voices and advancement in the eight non-Food sections.
- --game-voice-test passed 58 replay/speaker actions and 18 score announcements. --actor-overlay-test captured eight previews and two questions with matching audio clocks. Visual inspection of Words and Phrases previews and questions showed human speakers clear of answer buttons. Clock agreement does not establish perceptual lip sync.

- Practice sequence. The Windows start and completion handlers 004e8e00 and 004e8e34 both dispatch virtual slot 0x104. Recovered next-card implementations 004e9d2c, 004fe4c8, 00514558, 005155c8, 005170b4, 005179c8, 00519a34 and 00520850 advance and wrap. Food now uses selector 3 (one alternating speaker) on card, picture and sequence actions. Explicit speaker choices update the previous voice as in 004e7bea.
- --practice-audio-test now uses the actual sequence control in all nine sections. Selected the penultimate card, chose the female speaker, started on the final card with the male speaker, observed automatic wrap to the first card with the female speaker and stopped. Food returned to page one. Interaction, help modal and self checks passed. The 600 ms inter-card pause remains an estimate.

- Removed the estimated 600 ms delay. TEtRamWav vtable 004bc874 slot d0 calls 004bdf0c. On completion 004bdf2a invokes the callback installed at 004e7a57. Both 004e8310 and EtMedia1MediaComplete 004e887c dispatch slot f4 to 004e8e34, which immediately checks the sequence flag and dispatches slot 104. No additional inter-card timer on this path.
- Two local runs and one run directly from the read-only DMG passed all nine practice wrap transitions, with estimated delays of 125–207 ms across 27 samples including audio latency, card loading and polling. These are native app timings, not acoustic measurements or Windows runtime timings. Verified DMG checksum, matching executable and bundle signature. Help, interaction and self checks passed.

- Words, Phrases and Countries Practice. Matched 004fe0bc and 00515560 hold acceleration (400/300/200/100 ms) and clipped moving rows, flags and cursor to the strip. Arrow limits now update Enabled, including the initially disabled country back arrow. Made all 32 pixels of each row clickable (004fe10c). Direct flag selection keeps the current strip. Sequential word selection moves one row at a time (004fe4c8).
- Separate --practice-scroll-test verified top and bottom controls, hit region sizes, intermediate and final scroll offsets and selection. Reviewed moving Words and Countries and stationary Phrases and Countries captures. Self-test now counts frames while loading them instead of printing a constant or counting an unrelated actor pair after switching thumbnails. Checked both JSON reports, 1979 human speaker frames and all 275 practice entries. Nine-topic practice sequence and interaction checks passed.

- Countries Practice. Corrected the magnifier handler at 005155b0, which repeats the selected country via 004e7b78 selector 3. The next-country routine begins separately at 005155c8 and passes false to 005149d0, bypassing rotation during sequential playback. Manual flag changes use the current movie position and the next of two equivalent cue positions (00514b63). Completion now restores the magnifier per 00514de8, independently of the game timer. A generation check rejects stale completions after selection changes or navigation.
- Matched the source MPEG hash and 24 cue pairs. Compared all 120 decoded RGB frame hashes with the original at 25 fps using FFmpeg framemd5. Practice scroll checks covered first rotation, magnifier replay, next rotation, sequence interruption, rapid re-entry and second revolution. Reviewed the Australian magnifier capture. Self-test, interaction and nine-topic audio checks passed. The original MCI position rounding at the cue boundary remains unverified.

- Time Practice. 00519718 shows only the hour hand and switches hints on the first hour selection. 00519784 reveals the minute hand and animates at 10 ms per minute of difference. 005198b4 uses whole degrees around (511,434). 00519a34 stops flashing and positions both hands immediately during sequence playback. New hour choices and navigation cancel movement.
- Compared the 36 minute/ID pairs byte-for-byte against TalkNow.exe at file offset 0x14e65c. Verified both hand angles for all entries, captured hour-only and 1:40 states, checked interruption and sequence startup. The precise interpolation between intermediate Windows frames has not been measured. Self, interaction, scroll and nine-topic audio checks passed.

- Time Practice animation timing. 004e79c4 passes 0x14 ms to the animation manager, installed at 004a6931. 004a6cdc measures elapsed milliseconds and 004a72d7 divides signed displacement before adding the start. Native ticks now follow a 20 ms schedule anchored to the start, using integer arithmetic and skipping missed ticks. Verified 1186 calculated positions over all 108 within-hour combinations plus two delayed ticks. Live movement, interruption and sequence checks passed. Hour-only and 1:40 dial crops match the previous native build. No Windows runtime frame capture was used.

- Practice participation. All nine topics now record participation on Quit after a selection, including Food (004e9cc4), and Numbers zero (00517944). Replaced the shared practiceIndex check with practiceSelectedID, which accounts for Food's separate selection. Before a selection, the inherited speaker handlers 004e8d8c and 004e8da4 call 004e7b78 without selecting a card. Numbers overrides both handlers at 00517a5c and 00517a9c to include zero.
- Isolated interaction test verified both speakers before selection, empty Escape exits, no early participation, selected Quit exits, all nine progress lights and persisted zero-point participation across the nine topics. Confirmed female zero resolves to fsc0.aif. Learner store, course self checks and sequence audio passed.

- Main menu lights. 0050de54 groups five lights per topic and 0050da54 reads only matrix columns 0 through 4. The print routine writes zero to column 4 after EndDoc (004f7ab2–004f7acf). Quiz scores occupy columns 5 and 6. Replaced the previous incorrect quiz-to-light mapping. Only a successful study print operation records participation for the active learner and section.
- Verified all 45 lamp states after simulated cancellation and completion, persisted nine print markers without affecting quiz totals, and ran interaction, language, learner-store and 18 game result checks. No physical print job was sent. 00548b68 replaces the previous score after an answer even if the new result is lower.

- Study print order. 004f7946 moves down five rows before shifting right. Restored column order, centered the footer number and matched the 56×57 section badge. The language test now renders all 31 study pages in English and checks the sequence of 274 picture/source/target triples. Matched 822 source hashes against the disc and checked all 310 page slots for expected occupancy, including 36 blanks. Reviewed Numbers page 1 and Countries page 3 visually. No physical print job sent.

- Localization. Replaced per-pixel NSColor construction with direct comparison of packed premultiplied RGBA bytes, preserving the original lower-left color key. --translation-test switched through 110 installed sources and decoded 30249 practice labels with transparent backgrounds without accepting Russian fallback. Only source 126 nu0 is absent. Independent disc scan found no flat RGB labels among the available entries. All 37 English comparison renders (including 31 study pages) remained pixel-identical to the preceding build. Number import, help and course title fallback checks passed. This checks artwork selection and decoding, not linguistic accuracy.

- Finnish/Russian vocabulary. Reviewed 275 picture and caption triples across nine topics. Tools/vocabulary_review.py checks each original file against the manifest SHA-256 and generates a local offline comparison with nine usage notes. Chrome decoded 825 images and correctly filtered all 275 rows, nine notes and 41 Food rows at 375 and 1100 px. This does not verify spoken audio.
- Food fd37. Both original Russian sources spell pizza with one ц. Preserved disc artwork and corrected the export title to пицца. Checked 275 tracks and decoded 18 samples. ffprobe confirmed the corrected title in MP3 and M4A. The original use15 Finnish smoking prohibition and Russian request for a nonsmoking seat remain different in the artwork.

- Male 2 shirt. The boundary-connected white key also removed the left side of the shirt. Protected the collar using the moving neck edge before flood fill. Compared all 246 frames with the prior extraction. RGB bytes matched, no formerly opaque pixels became transparent and all alpha differences were inside [69,125) × [110,135). Verified 8 previews and 2 prompts in Words and Phrases and inspected gameplay captures. The 58 repeat/speaker actions and 18 score announcements passed. Audio clock checks do not prove phoneme synchronization.

- Windows human presenters. Switched male2 and female2 from the shorter MOV edits to Male.wmv and Female.wmv with PCMale.txt and PCFemale.txt. Idle spans now last 5.13 and 8.43 seconds respectively. Dropped one near-black terminal frame from each movie, retaining the cue endpoints and clamping to the last visible frame. Tools/check_presenter_movies.py compares all 830 visible RGB frames against independent raw decoding, checks cue ranges, transparency in upper corners and the shirt. All 830 PNGs matched the app bundle byte-for-byte. The keyed edges can still show a narrow light fringe against dark colors.

- Live presenter feedback. --reaction-test played all 16 target13/common yes/no clips through gameAudio. All clips were shorter than their PC movie cues. Across 909 sampled positions, the actor frame advanced monotonically within one frame of the cue clock and the image was available. Each completion returned to Idle and was not early by more than 45 ms. This checks playback state, not display refresh or phoneme matching.

- Speech boundaries. Windows pushes 1 at 004e7c89 for end alignment. At 004e4a9c EDX contains the Speak cue start. The long-recording branch at 004e4aa4 preserves EDX for the setter at 004e37ec. The native player previously sought before the cue for 95 male and two female recordings. Clamped to the original start and verified all 550 positions with --reaction-test, independently confirmed from AIFF sample counts. The 16 feedback clips passed again. The disc reuses one speech segment per presenter, so these checks establish segment selection, not word-specific lip reading.

- Windows export selection supersedes earlier 275-track export checks. The srcPhrases reader and removal loop at 00540c2c omit missing labels and missing audio pairs. All 20 catalogs list NU1–20 and USE1–28. None lists NU0, USE29 or USE30. FW45–50 have no target recordings. Lithuanian USE19 is blank. Checked the resulting selection and sequence against 19 catalogs of 272 and one of 271. All 275 cards remain in practice and speech checks. Compared 84 NU and SC audio files byte for byte with target13 on the disc. Existing user exports are left untouched by the update.

- MP3 file layout. Windows builds the topic folder at 0054152b, card filename at 0054164b and album at 005416bb. Target 13 is Finnish in langlist.txt. The app now uses Music/EuroTalk/Talk Now! Finnish - <localized topic>/<card>.mp3 and matching album names. Retains corrected topic labels and lesson order. Checked path uniqueness across all 20 catalogs, replaced a temporary fd37.mp3 and verified nine encoded MP3 album, artist and track tags independently with ffprobe. M4A layout is unchanged.

- Resize and scrolling. Switching from 640×500 to 1536×1152 left the short licence at document origin –6. Retile after changing scale and restore the bounded reading position. Extended --document-layout-test to check the last line, short versus scrollable content, and preservation of the reading position. Inspected both panels at 640×500, 1024×768 and 1536×1152. Converted all 110 language row centers through the window coordinate system at each size and verified hit targets, selection and cursor position. Synthetic events exercise hit testing and activation, not physical mouse input.

- Distribution. Tools/build.sh stages a new app and skips the obsolete video/m and video/f caches. Two independent builds produced identical signed resource manifests. The self-test now decodes the four numbered movies once each (1475 frames). Tools/package_dmg.sh builds a compressed image with an Applications link, verifies the checksum and copies the app from the mounted image. With the image detached the copy passed strict local signature validation, nine lesson checks, Food Easy and Hard, interaction and export checks. This tests local arm64 installation. It does not establish notarization or Gatekeeper approval for downloaded copies.

- Narration follow-up. NewUser Help 00507f7c opens sheet 35 and sets +CB8 after dismissal. Menu FormCreate 0050de54 consumes that request once. Restored this separate request even when automatic menu narration was previously completed. The local Start route still follows the local learner count. Delayed welcome callbacks now check the originating screen and audio generation. --narration-test verified the Help button and dismissal path, interrupted welcome, duplicate calls, and natural AVAudioPlayer completion of Russian 7help1 and 7help3. Local speech transcription of 7help3 identified the 1800-point objective. The test does not measure speaker output.

- End-to-end score check. Windows 00548d78 sums positive entries in columns 2, 3, 5 and 6 (bytes at 005528cc). Ran --full-score-test with an isolated empty profile. It uses the actual answer handlers with shortened delays, muted playback and no quiz timeout. All 18 topic games yielded 50 each. Nine Easy quizzes yielded 45 each and nine Hard quizzes 55 each. After 1080 answers, reloading the learner store restored the exact 36 entries and 1800 points. Award displayed 1800, enabled printing and selected 7wrdk.mp3. This checks scoring and persistence, not physical mouse interaction, printing or real-time animation.

- Full-score mouse follow-up. Redrew the AppKit game view before every answer, alternating 640×500, 1024×768 and 1536×1152. Sent synthetic mouseDown and mouseUp events at the rendered answer centers, accepting either Quiz card layer only for its matching handler and tag. All 1080 answers led to exactly the same 36 stored scores and 1800 points as the previous direct-handler run. Also inspected snapshots of the 18 non-Quiz layouts. This checks centers at alternating sizes, without proving identical Windows artwork, edge behavior or wall-clock timing.

### Live TalkNow.exe comparison of StartNew

Ran the Windows executable against a private copy of the course disc in a separate CX23 prefix. Sent mouse messages to its visible TDIBImageContainer and enumerated the process's visible window classes, parent-relative bounds and client sizes. These are control measurements. The Windows capture buffers were black, so this run cannot verify artwork or text pixel equivalence.

| Click in the 1024 × 768 canvas | Observed Windows result |
| --- | --- |
| 157,404 | Read Me TRichEdit at 342,212, outer 341 × 265, client 324 × 265 |
| 518,505 | Return to StartNew, TRichEdit removed |
| 157,330 | Licence at the same bounds, client 341 × 265 |
| 518,505 then 795,696 | TypeName with TEdit at 359,469 measuring 306 × 32 on the empty profile |
| 157,294 | TForm_Records |
| 510,692 | TForm_Language |
| 265,694 | THelpDlg measuring 455 × 381 |
| 894,417 | TForm_iPod 403 × 119 at 282,514 after subtracting canvas origin 352,161 from 634,675 |

The native RTF layout now reserves the measured 17-unit gutter for Read Me only. DocumentLayoutChecks verifies both widths across window sizes. NameEntryChecks verifies the entire TypeName field rectangle.

### Window captures and first learner

Subsequent window-only capture succeeded for the running Windows program. The Russian StartNew and TypeName frames show the Finnish house and flag with Russian lettering. Fixed the disc layer to 13source/general/cdfront.png and restored DIBI_Label on Language. On the Russian StartNew canvas, mean absolute RGB error at 1024 × 768 fell from 3.170 to 0.501 on a 0–255 scale. This comparison excludes the OS frame and black surround. Language snapshots were taken with different scroll positions.

A fresh TypeName submission with the name Audit opened TForm_NewUser in TalkNow.exe. Restored that transition and the centered learner name above the flashing Help arrow. Verified the native name and arrow on a rendered frame. The Windows empty-name click also reached NewUser. The port still requires a name pending verification of anonymous profile persistence. The transition after closing the first help sheet still needs live comparison.

### Live first-help dismissal

Follow-up resolves the two pending items above. In a separate Windows test profile the empty submission persisted a [Student] section with Sessions=1. The native first TypeName now accepts an empty name. Records creation and returning-user selection retain their existing guards.

In another empty profile, submitted Review, clicked NewUser Help at 44,728 and dismissed THelpDlg via its inner TDIBImageContainer at 229,350. Windows showed TForm_Menu directly with Review and 0 points. Removed the extra ChooseName transition. The name-entry and narration tests passed, including natural completion of welcome and menu audio. Compared the settled Russian Windows menu to a native snapshot at 1024 × 768. Mean absolute RGB error was 0.670 on a 0–255 scale with different profile names. This is a static comparison only.

### First Words practice comparison

Captured the returning learner, WordsMenu, empty WordsPractice and the first selected word Да / Kyllä. Windows MCI failed to initialize in the comparison prefix. The empty screen was captured after dismissing that error. The selected frame has a media error at left, outside the measured text and bottom controls. These frames cannot verify speaker video or sound.

Removed the unused transliteration bar from the shared Words/Phrases form. Moved Record, Play and Seq left by 2, 1 and 2 canvas units respectively based on both Windows frames. After correction all three button crops have their lowest mean absolute RGB error at zero displacement within a ±5 pixel search. Mean errors for the target region, list and controls are 0.62, 0.69 and 3.03 on a 0–255 scale. Tested both forms before and after selection and checked scrolling including Countries. Phrases uses the same layout but still needs a separate live comparison.

### Nine section menus and Phrases

Captured all nine Windows submenus from the returning learner route and compared native screenshots at a common 1024 × 768. The original 176 × 47 strips contain four 44 × 47 cells. Matching opaque artwork against Windows confirmed top-left placement at (22,705) and (959,705) in WordsMenu. Preserved the 47 × 46 control rectangles for input and stopped stretching the icons. Re-rendered all nine menus. Across 80 × 80 crops of Help and Back, mean absolute RGB differences fell from 7.194–7.790 to 0.561–0.730 on a 0–255 scale. Whole-menu differences now range from 0.452 to 0.792. These are static comparisons and do not cover hover or pressed states.

The live PhrasesPractice capture confirms one empty target bar and seven visible rows. Record, Play and Seq have zero best-fit translation in a ±5 pixel search. Windows reported MCI initialization failure here too. This capture does not establish actor or audio parity.

### Cancelled mouse gestures

Sent Windows messages on WordsMenu at Help (44,728), Back (978,728) and Practice (440,274). Button-down changed the artwork. Moving out to (170,710) retained the down image. Releasing there restored the original screen pixel-for-pixel for all three. Posted movement alone showed no hover change, so this does not establish physical cursor hover fidelity.

Updated AppKit release handling to recompute the hover target even when drag events replaced mouseMoved. The interaction test now sends mouseMoved, leftMouseDown, leftMouseDragged and leftMouseUp through the rendered view at the measured locations. Verified press retention, cancellation, no dialog/navigation, and clearing the previous hover.

### First Words game shells and shared bottom controls

Captured separate Windows starts for TForm_WordsEasy and TForm_WordsHard. The MCI error prevented a live question from starting. Compare only the static backgrounds and controls. The 68 × 70 Play cell matches (479,683) in both games. In WordsPractice the 54 × 56 Record and Seq cells match (357,689) and (611,688). Their hit boxes are deliberately larger.

Removed the earlier manual offsets and preserved the original hit boxes. Rendered all three bottom strips at their intrinsic sizes. Mean absolute RGB differences in the sound crop (465,675)–(555,760) fell from 9.454 to 0.895 in each game. For the selected Да / Kyllä practice frame the combined controls crop fell from 3.03 to 0.48. Practice scroll and clock checks passed. Live actor playback, question progression and score animation remain unverified against Windows.

### Live WMV and scoring follow-up

Resolved the reference runtime MCI failure by pointing the isolated comparison environment at its bundled GStreamer plugins and library directory. The native app and media files are unchanged. Windows opened both original WMV streams, showing the human woman during Words Easy introduction, the human man on the answer panel and both in Words Hard. The live video controls measured 240 × 284 at (15,424) and (765,424). The Mac port intentionally removes their rectangular pale backgrounds to avoid obscuring content.

On Words Hard, selecting thumbs down for Ei showed a red tick and then 5 points. Two incorrect choices for hotelli removed the selected cards and reduced the score to 3 then 1. Selecting the correct image advanced to vasen with 6 points. This agrees with the native +5 and −2 rules. Randomized cards differ between sessions. No frame-by-frame synchronization or audio identity claim.

The installed native release captured all 18 topic/level layouts with introductory audio skipped. Its feedback checks passed using explicit audio completion callbacks. Live Windows comparisons for other topics are still pending.

### Live first-question frames across 18 modes

Compared one Windows question and one native question per topic and difficulty (nine topics × two levels). Both game variants of each topic were opened via the Windows menu. Pictures and answer order are randomized. This comparison checks placement and visible controls, not identical questions, animation timing or complete rounds.

Corrected the game score's Arial baseline and centering. The red zero now occupies x=933…954, y=48…82 at 1024 × 768. Mean absolute RGB error in the 52 × 65 score crop decreased for every mode, from 6.634 to 3.518 for 17 frames and 7.128 to 4.012 for Food Hard. Font rasterization still differs.

Countries Hard's bottom mask obscured Replay. Moved the button above the mask. Sound-region error dropped from 23.419 to 0.844. The layout test now checks the actual hit target at (513,718). The 18 layouts, 58 voice/repeat actions and 18 score announcements passed.

### First Words Hard result and topic menus

Completed a Windows round with ten correct first attempts. TalkNow13.ini contained a score of 50 and ten weights of 71. Compared its settled result and subsequent menu against native diagnostic renders with the same score. Both presenters remain visible and Replay is disabled during the result. At 1024 × 768 the yellow 50 now spans x442–578 and y332–428, the red 50 x920–968 and y48–82. Mean absolute RGB error in the central crop fell from 10.67 to 3.34. Presenter pose and glyph smoothing still differ. The Phrases route shares this form. Other game endings require separate visual comparisons.

The Windows menu showed a purple score disc. On macOS the correct white caption was drawn on white because its separate DIBI_HardScore was hidden. Restored both score backgrounds including for zero. Error in the 60 × 60 Hard badge crop fell from 56.87 to 1.79. The three nonnegative checks at 004ea1c7–004ea217 select columns 0, 1 and 4 for Practice, Speak and Print ticks. Both menus now use the same progress keys. Print checks simulate the print completion callback.

For code-only changes run python3 Tools/quick_check.py --interaction-test --quiz-learning-test. This caches debug compilation under ~/Library/Caches/EuroTalkChecks and reuses the local release resources. After changing assets or before distribution use Tools/build.sh and Tools/package_dmg.sh.

For the local WindowsReview captures, run the app with --game-layout-test and an absolute WindowsReview/Latest output directory, then run python3 Tools/compare_games.py ../WindowsReview/Latest. The contact sheet compares all 18 pairs and the CSV isolates stable control regions. Different random question content and video frames make a whole-frame equality test inappropriate. The tool assumes the recorded Windows desktop geometry and fails on missing inputs.

### Early exits and silent diagnostics

A captured Windows First Words Easy exit at zero shows the blue panel with all four choices behind the score. The macOS diagnostic render now has the same score bounds (yellow x480–541 y332–428 and red x933–954 y48–82). Help, exit, replay and counter crops all aligned at zero displacement. Answers differ across random draws.

In the 14 non-quiz SayWordExit/SpeakExit handlers, the exit path jumps to ShowScore without the ordinary Next cleanup. The picture-hard handler at 005039d8 explicitly clears the eight strips and restores BG.png. The other ShowScoreEntry handlers call 004fb050 directly. A pending manual exit now preserves scene visibility for the overlay. Quiz WaitUserExit (004fd0c8, 00505b58) likewise skips the full undeal sequence on exit. Normal completion still clears the cards. Compared 18 native early-exit snapshots and checked the four answer routes in quiz feedback. This is code-path evidence for the other topics, not a live Windows capture of every exit. Set EUROTALK_RESULT_CAPTURES to an absolute directory when running --game-result-test to regenerate the 18 frames.

Diagnostic launches use zero playback volume at player creation and on slider updates. The game result check requires active playback and zero volume in every non-quiz route. This preserves playback callbacks and does not assess audible quality. Normal launches retain the learner volume.

### Quiz waiting animations

Both Quiz forms include DIBIS_Head (offset 03d4), Timer_Idle (043c) and DIBIS_Drum (0440). The native port previously left the hand strip hidden while waiting. The Windows timer handlers at 004fcec4 and 00505954 supply seven cases with durations of 300, 500 or 900 ms. Cases 0 and 1 are identical. The entry and completion handlers rearm the random delay in [0,2500) ms. Repeat, answer, timeout and exit invalidate the waiting animation independently of the answer budget.

--quiz-clock-test exercises all seven cases for Easy and Hard and verifies interruption. EUROTALK_IDLE_CAPTURES accepts an optional directory for the two starting poses and 14 sample frames. Both original head.png files matched the manifest hashes. On Hard, frame 5 and frame 0 are pixel-identical on the disc. Frame ordering and duration come from Windows handlers. The exact timing of the Windows drawing loop has not been measured.

### Main menu timing and strip boundaries

The Windows idle handler 0050e704 schedules the next timer immediately, in parallel with a 500 ms flip. Starts are separated by 1000 ms, then 1000–5999 ms. Signed frame interpolation follows 004a714b. SectMouseEnter (0050e5d0) cancels idle motion. Moving into the background resets the five-second timer (0050e6c4). Interaction checks exercise both directions on all ten controls, including holding the pointer on Words.

The disc's nine 1199-pixel flip sheets contain ten 119-pixel frames separated by nine white key-color columns. Food Easy's 203-pixel button sheet uses the same convention with 50-pixel cells. Rendering now advances by 120 and 51 pixels respectively. Packed sheets, including 1200-pixel memflip.png, retain their old stride. Verified all eleven source hashes. Compared the central 73 × 73 area of frame 8 to the disc. Mean absolute RGB differences fell from 30.13–57.79 to 4.46–13.66 on the nine topic controls and stayed at 7.35 on Quiz. This measures source alignment, not identical Windows rasterization. Set EUROTALK_MENU_CAPTURES to a folder for frames 0, 4, 8 and hover from --interaction-test.

### Quiz menu side changes and idle motion

0050f644 resets both Deal strips to index 5 and both Head strips to 0 only on a side change. 0050f6e4 picks a delay below 2500 ms. 0050f724 selects a two-second deal (one case) or a 300 ms head gesture (two and four cases). 0050f7d8 maps steps 0–9 to the two strips. 004a72d7 uses signed interpolation over nine transitions. Native checks exercise both directions on each side, all six short choices, side cancellation, and all 18 button routes. Live Windows timing remains unmeasured.

### Quiz aggregate display

0050f0f8 skips negative entries in the two nine-row loops. After the second loop, 0050f1be writes and shows the aggregate unconditionally. The native menu now displays zero on a new profile and excludes missing entries. The quiz menu check verifies the running total for all 18 rows and a replay replacing 17 with zero while retaining the visible row.

### Quiz results after profile reload

The quiz menu check now reloads the diagnostic learner from disk after 18 scores and a replay replacing 17 with 0. Both Records and the reopened quiz menu showed 65, with no ordinary game scores in this profile. EUROTALK_SCORE_CAPTURES exports initial, replay and records snapshots. Russian sources/7source/general/studrec3.png contains two identical score captions. The last line corresponds to Award in 1source and Palkinto in 13source. Kept the original Russian artwork.

### Records scrolling

005277c0/005277f0 start an 18-pixel row transition at 400 ms. 00527820 decreases the duration by 100 ms down to 100. The native view now clips moving names to the 188 × 216 list and accepts a click on the visible portion of the thirteenth row. --label-test checks the halfway offset, repeat ramp, release, hit selection and navigation cancellation. 004c0670 subtracts scores without an explicit name comparison. The Windows sort order for tied scores remains unverified.

### ChooseName scrolling

The 188 × 216 viewport at (398,143) uses the same initial delay and 100 ms acceleration steps as Records (0050c588 and 0050c5b8). 0050c718 accepts the thirteenth partial row. The two forms now share interpolation and repeat handling but keep independent list offsets. The 17-profile chooser check selects the partially visible bottom row halfway through a downward movement and checks that the Records offset is unchanged.

### ChooseName confirmation

0050c94c delegates Return to 0050c92c, which only invokes the enabled confirmation button. The second mouse release now follows the same path without selecting a second row. --name-entry-test sends AppKit down/up pairs over empty space and across the first row boundary (y=160 to 162). The selected learner gains one session even when the pointer crosses into the next row.

### Duplicate learner names

0054718c compares typed names through 00409514, which calls CompareStringA via 00558440 with user locale 0400 and ignore-case flag 1. The native comparison uses the current locale and preserves Unicode names. Login and Records Create checks reject mixed-case duplicates after trimming surrounding whitespace, including Cyrillic and ÄÖ. The existing learner and session counts remain intact. No existing records are merged. Exact legacy code-page collation is not guaranteed.

### Recording isolation

--recording-test now uses two temporary profiles across all nine topics. For one item per topic it commits a fixture WAV in Practice and Speak under the first profile. After reload the second learner has neither file and no enabled Practice replay. After another reload the first learner has 18 unchanged files and enabled Practice replay. This checks paths, byte preservation and Practice availability, not microphone input or audible quality.

### Speak controls during listening and comparison

Windows component field offsets 0x374 through 0x380 identify Listen, Record, Play and Mike. Tape and Reels occupy 0x39c and 0x3a0. WaitButtonEntry (004fa238), ListenEntry (004fa5dc), RecordEntry (004fa6c0) and Play1Entry (004fa8ec) switch these groups. The native renderer now applies these states before rebuilding clickable regions. The muted Speak check exercised 27 strip selections and inspected paused Listen, a four-card comparison and restored controls. The recording check also exercised 54 transitions with distinct pending WAV data across two profiles. Hardware capture and visual comparison against a running Windows Speak session remain unverified.

### Speak replay and recording indicators

Play1Entry (004fa8ec) sets reel frame zero. Play2Entry (004fa974) starts a 300 ms animation spanning frames 0 through 2 and Play2Exit stops it. The native implementation follows learner playback time. The muted check activates both speaker controls, checks stationary reels during presenter audio and strip travel, and observes all three frames across four recorded fixtures. TFORM_SPEAK assigns Shape_RecBar to EtRecordWav.ProgressShape. RecordEntry and RecordExit show and hide field 0x398. The port fills this red 261 by 12 pixel area using recorder time. The fill direction and linear progression are inferred. Geometry was checked at zero, one third and beyond the allotted duration without microphone access.

### Practice microphone permission race

The new interaction assertion failed in Food before the fix. Requesting a presenter on the same card left a pending permission callback valid while presenter audio started. Both Practice playback paths now invalidate outstanding capture requests even when learner replay has not started. The recording bar follows recorder time over the original 7500 ms interval (004e8b90). Muted interaction checks covered all nine topics, followed by recording isolation and interruption checks. The permission callback guard was exercised through its generation state without requesting hardware access.

### Full Practice sequence traversal

The muted --practice-cycle-test starts each of nine topics from its initial screen with the Seq control and drives the playback completion handler for every card. All 275 selections matched catalog IDs, alternating speaker filenames and zero player volume. The check covered the Food and Shopping page boundaries, visibility within Words, Phrases and Countries lists, return to the first card and a second Seq press to stop. Completion events are simulated after pausing each clip. This checks navigation against the bundled catalog, not real-time playback or independent Windows ordering.

### Windows Practice sequence order

The earlier catalog-only traversal missed a separate Body sequence. The Delphi Seq dispatch at virtual offset 0x104 reaches 00514558, which looks up the current illustration in the 18-element table at 0054fe14. Body now follows that table while manual selections retain numeric IDs. Tools/audit_practice_sequence.py verifies handler addresses and compares the three irregular orders with executable data (Shopping 005500f8, Time 0054fe60 with stride 8, Body 0054fe14). The six regular orders use reviewed ranges for Russian. This is static evidence, not a Windows runtime capture. The muted cycle check covered all 275 selections and the visible Body overlay for each step. The separate real completion check passed wraparound in all nine topics, including Body 10 to 7 to 16.

### Manual Body practice hover

Windows 00514390 calls 005143bc with the control tag on mouse entry, 005143b0 restores the selected ID on exit. The loop switches visibility on exactly one of 18 illustrations. Before the fix a pointer test failed on DIBButtonStrip1. The updated interaction test passes all 18 rendered button centers, checks preview without changing selection or the current audio player, restores the prior selection on leave, then clicks and checks the selected overlay and Finnish audio filename. The pointer events are synthesized in AppKit with muted audio.

### Practice pointer coverage

The muted --practice-pointer-test renders each practice screen through AppKit, sends mouse down and up at the controls and checks the selected ID and actual player filename for all 275 cards. It presses page arrows in Food and Shopping and selects hours and minutes in Time. It moves the Words, Phrases and Countries viewports programmatically and independently checks the four corners of each of the 98 visible row or flag targets against the Windows form coordinates before selecting the center. All passed. This checks native input routing, not a pixel comparison of the entire screen.

### Practice replay controls

Extended --practice-pointer-test with 1,265 replay presses across all 275 selected items. Each press must replace the player, keep the selected ID, choose the expected voice and file and remain muted. Numbers uses NU on the picture (00517994) and SC on labels and speakers (00517a28, 00517a5c, 00517a9c). The test waits for the globe to finish before pressing the magnifier for each of the 24 countries. All nine sections passed. This checks file routing and player replacement without evaluating pronunciation by ear.

### Localized Help page dimensions and resource paths

THELPDLG.dfm.txt sets AutoSize=true and Stretch=false for DIBI_Help at (61,71). Six images differ from the 334 by 251 design size across source IDs 3, 9, 11, 15 and 57. Use their pixel dimensions when drawing. The muted --help-pages-test checks every installed language and page against the original PNG dimensions. It exposed a path mismatch when the resource folder was a symbolic link. File enumeration returned resolved URLs but the relative path used the unresolved prefix length. Resolve the folder first. All 4,283 available pages decoded in the linked build and the seven absent pages (108, pages 10 through 16) remained unavailable. These checks cover loading and geometry, not translation quality.

### Help routing through rendered controls

The muted --help-routes-test rendered and activated the Help control for 57 screen and topic combinations. This includes nine submenus, nine practice screens, eighteen games, nine Speak contexts, the quiz menu and both quiz modes, both name-entry contexts and other entry screens. The test checks the topmost enabled control at the center and the image in the constructed panel before presentation. It suppresses window presentation only under this diagnostic flag. A separate RGB and dimension comparison of all 39 prepared Russian help images against sources/7source/help/helpN.png found no differences. This does not compare the appearance of an open modal window against a live Windows capture.

### Name field keyboard paths

The original ChooseName Enter handler 0050c94c delegates to 0050c92c and TypeName 0050d134 checks the enabled state before confirming. The muted --name-keyboard-test sends insertNewline and cancelOperation commands through the native AppKit field editor on an isolated store. It passed first entry, returning selection, blank Records input retaining focus, adding a learner from Records, mixed Finnish and Cyrillic text truncated at 24 characters and cancellation from all three entry contexts. Escape navigation is a Mac convenience. The recovered Windows main FormKeyPress handler is empty.

### Profile persistence across processes

The muted --profile-restart-test saves 15 isolated profiles and starts another copy of the binary with the same temporary diagnostic UUID. The second process reads the current learner, session count, scores and adaptive weight from disk. It checks descending Records order and the last twelve visible names, then verifies selecting a row does not change the active learner. After a learner change the parent reloads the file and checks the session counters and all aggregate scores. Passed. The parent stays idle while the child runs, so this does not exercise concurrent writes.

### Confirmed learner deletion

Windows 00527de0 preserves the selected rank when another learner moves into that row, clears selection on deleting the last row, and moves the final viewport up one row. The native confirmation now targets the learner ID and saves the candidate list before changing the displayed rows or preferences. The panel closure holds a weak reference to avoid retaining dismissed panels. The isolated --profile-delete-test checks release after cancellation, refusal to overwrite a malformed store, confirmation after the lid delay, rank and scroll offset changes, removal of the final row and reloading an empty store. The panels are constructed offscreen.

### Records medal boundaries

00527b2c, 00527b40 and 00527b54 set each medal visible at or above 900, 1200 and 1500. Comparisons through 00527c37 choose the highest earned large medal. The expanded --label-test checks the original artwork paths, thresholds and return from 1800 to 899. Comparing 11 rendered Retina snapshots at the Windows control rectangles showed four distinct large medal states and exactly two states for each small medal. Their first differences from the zero-score image occurred at 900, 1200 and 1500 respectively.

### Records PDF pagination

--records-pdf-test uses the AppKit save job with temporary learners and no print dialog. Windows 005267a6 and 005269a7 use 28 rows per page. For 0, 1, 27, 28, 29, 56 and 57 learners, PDF page counts were 1, 1, 1, 1, 2, 2 and 3. Independent pdftotext extraction confirmed all 198 names in ranked order, including ties. Raster checks at 144 dpi verified medal presence or absence in all 594 cells at TFORM_RECORDSPRINT positions 865, 900 and 934. Physical printer margins were not tested.

### Study sheets saved through AppKit

--study-pdf-test saves all nine Russian study sections through the AppKit PDF save job. Tools/check_study_pdfs.py checks page numbering and image order with Poppler, compares embedded pictures and both labels against prepared images after compositing on white and checks original disc file hashes. All 31 pages, 274 cards and 822 image entries passed. NumbersPrint 00512154 sets its count to 20, unlike the 21 items in Practice. The PDF asset check does not establish exact printer positioning or physical margins.

### Certificate PDF layout and text

The first AppKit PDF save produced an extra blank page. With explicit single-page pagination the old text drawing still printed 180 for 1800 and only 18 of 24 wide W characters. The certificate now fits single-line score and learner text within the original TFORM_CERTIFICATE label boxes. --certificate-pdf-test uses the same page factory as Print, checks the 00524154 thresholds (899 blocked, 900 bronze, 1200 silver, 1500 gold), verifies one page per certificate and reads back the score and full name through PDFKit. Independent pdftotext extraction confirmed all eight PDFs. No physical printer was used.

### Printed learner names

A PDF saved with 24 wide characters lost ten W characters or nine Cyrillic Ш characters. Records printing now keeps the original font for ordinary names and fits wider entries within 380 design units from x=47, before the Windows date column at x=441. The expanded --records-pdf-test checks the full names, mixed Finnish and Cyrillic text and three 1800 scores with PDFKit. Poppler bounding boxes confirmed about 7.6 PDF points of separation before the date for both widest names. The fitting policy is a native layout choice to avoid truncation.

### Quiz retries

Windows WrongScoreEntry (004fd2a8, 00505ed0) calls 004fb2dc with 1 and clamps the score at zero. RightScoreEntry (004fd3a0, 00506158) adds one. The native --quiz-retry-test passed Easy, Hard memory and Hard timed with normal animation delays and muted playback. Each three-card spread went from 2 to 1, 0, 0 and 1. Wrong attempts retained the target and doubled its weight only once. Additional input during feedback and selecting a removed card had no effect. This exercises the answer handler directly, without mouse hit testing or an audible listening check.

### Timed Hard Quiz from seven through eleven cards

Checked the 12 cover angles against TalkNow.exe 0054fcf4 and the 31 degrees per second conversion in 005058a0. Timeout follows 00505b58 and 00506010. The bundled gong.wav matches the disc's memory/hard/gong.wav byte for byte. UndealCardExit at 00506388 advances the spread and routes to ShowScore after eleven cards.

--quiz-timeout-test ran five consecutive full timed spreads with normal deal, speech, gong and removal delays at zero output volume. Each repeat preserved the target and remaining time within 200 ms. Attempts during the gong left the seeded score of 12 and adaptive weights unchanged. Only the last timeout entered results. This starts directly at seven cards and does not check the preceding memory phase transition. --quiz-clock-test also passed with an independent Windows angle table assertion.

### Quiz phase change and main menu progress lights

--quiz-change-test passed the transition from six cards to seven with normal delays and zero volume. Windows 00505710 allows one second per card. Five correct selections left solved cards visible and advanced the seeded score from 10 to 15. ChangeGame (00506498) cleared the table and played dingding.wav, identical to the disc file. Deal2Exit (005056a8) then skipped the memory preview and all seven cards stayed face up with the answer clock running.

The native strip renderer ignored design-time ImageIndexX and ImageIndexY when no runtime ImageIndex was set. This gave 36 of the 45 main-menu progress lights the first red frame. The renderer now uses both original axes as the default. Explicit animation frames still take priority. For a rendered check, set EUROTALK_LAMP_AUDIT to an existing folder when running --quiz-learning-test, then run python3 Tools/check_menu_lights.py on its lights.png. The check compares profile-converted center pixels with the disc strip at the coordinates and indices in TFORM_MENU.json. Both debug and release passed all 45 colors. The diagnostic forces all lights on only after checking saved completion visibility.

### Volume slider mouse handling

The Windows DIBI_SliderMouseMove handlers accept x=432…582 in Menu and 427…577 in Language and Actor. --interaction-test now renders each screen and uses AppKit mouse events for all 453 slider positions, including a grab away from the center, dragging beyond the track, release outside, grabbing again at maximum and navigation during a drag. These checks passed with diagnostic playback volume held at zero. The test checks app state and event routing only.

### Actor chooser layout and animation

Windows FormCreate 00508fc6 loads the grid for the installed performer count. The Finnish disc has two choices per side. The port had retained the eight-slot grid, design-time thumbnail positions and offset portrait layers. The chooser now loads 2thumbs.png and uses the two-performer coordinates from 0050932e and 00508e50, with highlights tracking each thumbnail. Both layers move between thumbnail and PB_LTarget or PB_RTarget over 200 ms (00508df4). Reversing the selection invalidates the previous animation for that side.

The interaction test sends mouse events to all four thumbnails and checks rapid reversal, destination rectangles, asset paths and selected video objects. Set EUROTALK_ACTOR_AUDIT to an existing directory to export both pairs. Tools/check_actor_screen.py compares those images to disc portraits, thumbnails and exposed grid pixels with color management and a tolerance for resampling. This checks settled frames, not the exact intermediate Windows easing curve. The release --game-voice-test passed 58 repeat or speaker actions and 18 score prompts with output muted.

Both chooser snapshots from the detached installation passed the 14 image comparisons. The largest mean absolute channel difference was 5.18/255. The package self-test, interaction and export checks passed.

### Presenter selection across lessons and games

Windows 0050993c passes the two choices to 00548a90 and 005489d4 independently. --actor-route-test exercised the chooser and Exit handlers for m1/f2, m1/f1, m2/f1 and m2/f2. Each pair retained both choices in isolated preferences and through nine practice topics and 18 game routes. The muted run checked 72 practice prompts, 232 repeat/speaker actions and 72 score recording names. Practice and repeat checks require a decoded frame from the selected video folder and an active silent player. This covers selection within a session, not across relaunches or every frame during each word.

Tools/check_presenter_movies.py now covers both disc AVI sources at 25 fps as well as both human WMV sources. All 1,475 RGB frames, 16 cue intervals and transparent corner checks passed. The release video manifest and 1,475 PNG files matched the inspected resources byte for byte. No audible quality assessment was performed.

### Presenter settings after relaunch

--settings-restart-test launches five successive processes using a new diagnostic preferences suite and normal AppKit termination without a forced preferences flush. A fresh launch selected the two human presenters. After four exits the actor chooser restored m1/f2, m1/f1, m2/f1 and m2/f2, including portrait visibility and video folders. The source language alternated between IDs 1 and 7. The in-app volume slider restored 0, 37, 75 and 150 of 150. Diagnostic playback stayed muted. The separate 15-learner profile restart check also passed. This exercises the native preferences lifecycle, without attempting to read or overwrite the user's own settings.

### Windows question filters for First Words and mixed Quiz

The previous source-92 check covered only the conditional "1617" suffix. Windows 00545e52 and 00545ed3 first pass "0405060711" into Words Easy/Hard. The two-digit deletion loops at 00500254 and 004fef77 exclude IDs 4, 5, 6, 7 and 11 from the game, including distractors. Both Quiz catalog builders (004fc198, 00504a60) remove those IDs too. Practice, Speak and print retain their own source-specific lists.

Only the mixed Quiz recurses with extra flags (004fc1ee and 00504ab6). Zulu source 32 excludes Colours 2, 3 and 12 there. Swahili source 33 excludes Body 3 and 6 there. Standalone categories get zero flags (004fc435 and 00504d03). Russian uses 39 First Words game IDs and 239 mixed cards. Source 92 uses 37 and 237.

--quiz-menu-test compares exact membership, category isolation, uniqueness and maximum spreads for both levels, all nine routes and five source IDs. Tools/check_quiz_catalog.py reads both Windows category tables, prefixes, counts and exclusion constants. All 244 raw card images and corresponding male recordings matched the disc in the release resources. Raw catalog size includes cards omitted at draw time.

After the filter fix, the release full-score run passed 1,080 simulated answers, 36 saved results and 1,800 points after reload with accelerated transitions. Detached install checks passed for the self-test, interactions and export.

### Per-word learning history across modes

Disc Config.txt sets Weights=100,100,800,29,1. Windows 00549384 and 005493c8 use integer percentage changes and clamp the result. The enhanced --full-score-test recorded each requested word before the simulated click and independently calculated its next weight. All topic dictionaries matched after each of 36 saved results and a profile reload (1,080 correct answers, 1,800 points).

--quiz-learning-test also passed four runs of an Easy mistake in each of eight topics, followed by a correct mixed Quiz response on that same word and a disk reload into the corresponding Hard game. Each requested word moved from 100 to 200 to 142. The test deliberately selects that word from the eligible pool to isolate history transfer. It does not measure random draw frequencies in Windows.

### Full lesson rounds with repeated mistakes

The 13 Windows NoEntry handlers use 004fb2dc with a two-point penalty. Numbers Easy uses the equivalent chip count in 005230e8. Words Hard 004ff804 hides rejected pictures and 004ff88c sets five score increments on success.

--lesson-retry-test passed all 18 lesson games with AppKit mouse events at three view sizes. Each round included two errors at zero, three more to take 5 to 3 to 1 to 0, and one error each on questions five and ten. The check verifies the target and score before each retry, first-attempt learning history, and hidden Words/Phrases Hard pictures. All 306 clicks yielded 41 points per game, 738 in total, retained with learning history after profile reload. These are accelerated native rounds checked against recovered Windows rules. They do not compare live Windows animation timing or audio.

### Food Easy cauldron transition and drop geometry

Windows 00502564 hides both presenters and runs a 500 ms scene transition. 0050274c restores them before the first prompt. Added the missing blend. The native window could stall for over 650 ms while compositing a translucent full-screen frame. GameBlend now combines both scenes in an opaque 1024 by 768 bitmap. The debug run observed seven distinct progress samples through the half-second transition.

Drop controls auto-size to the original image, while callback 005028dc uses the fixed 125 by 130 anchor. The FD41 bitmap measures 125 by 107. Its rotating bounds and rendered dimensions now use the actual image size. --food-pot-test enters via the last correct answer, checks the presenter visibility, intermediate blend, all ten rotating heights, order and disappearance, and the final score state. Optional EUROTALK_POT_AUDIT captures the transition frames. This does not establish exact Windows rotation rasterization.

### Easy shuffle motion and map reveal

--shuffle-motion-test reverses four slots and samples layer order, button tags, in-flight positions, flag landing and map visibility. Windows 00501f54 specifies 250 ms for Food. 00516364 moves flags for 250 ms while lowering the screen for 500 ms. Three muted debug runs measured 265–279 ms and 505–539 ms respectively at the animation completion callback. Prompt startup and return to the test loop added 93–97 ms and 12–19 ms. These are native callback measurements, not displayed frame timestamps or live Windows measurements. The 80 ms scheduling tolerance is a regression guard only.

### Profile handoff across builds

Tools/check_upgrade.sh copies the packaged release to a temporary installation, detaches the image, verifies its signature and compares the executable with the local release. The debug build seeds 15 isolated profiles. The installed release opens Records and changes the active learner from Äiti 2 to Äiti 11. A fresh process of the candidate build restored Äiti 11, 110 points, three sessions and Words item 7 weight 275. All 15 totals survived. The same-build restart check also passed. macOS logged a sandbox extension warning but both child processes succeeded. This covers the current schema in isolated storage, not historical schema migration or an in-place replacement in Applications.

### Legacy Words results

Before d927f01, Words alone used TForm_WordsEasy and TForm_WordsHard. The shared Phrases routes introduced section suffixes. Bare scores still counted in Records but disappeared from the menu and could count twice after replay. Load now maps the two keys in memory and keeps an existing section-specific result, including zero. The detached installation passed legacy and mixed JSON round trips, unchanged bytes before save, corrupt file protection and the 15-learner restart check. These tests use synthetic records matching the historical schema.

### Quiz replay across the Bronze threshold

--quiz-menu-test combines the 18 quiz route results after a zero replay (65 points) with 835 seeded lesson points. Replacing the Easy category 1 result of 3 with 2 reduces the quiz subtotal to 64. After reloading each saved state the Records label and completed Award animation showed 900 then 899. The Records medal and Award print permission switched off together. This muted test injects result values and uses the normal game exit, persistence and award animation paths.

### Release control alignment

Re-captured all 18 first questions from the installed bac9f64 build using --game-layout-test. Tools/compare_games.py tested 49 integer translations per Windows/native pair in each of five crops (score, progress, help, replay, exit) at 1024 × 768. All 90 crops minimized mean absolute RGB difference at (0,0). See game-control-alignment.csv. This measures local alignment within ±3 pixels, not pixel identity, randomized question content or subsequent game states.

### Words Hard ten-question sequence

Set EUROTALK_ROUND_CAPTURES to the game capture folder while running --full-score-test, then run Tools/compare_games.py against win-complete-1 through 10. All ten progress strips aligned at zero offset. Score references show 0 through 45 in increments of five. At red minus green thresholds 120 and 165, the five trailing 5 glyphs span y=48…82 on Windows versus 49…82 on macOS. Their baselines agree, so moving the entire label would misalign the bottom. This one-pixel font difference remains. The accelerated run passed 1080 answers and 1800 points after reload.

### Round score glyph correction

The 66 × 55 game bubble now scales the 5 vertically from 34 to 35 pixels around its baseline without moving the adjacent digit. The release repeated the ten Words Hard captures. All five trailing 5 glyphs now span y=48…82 at red minus green >120. Score crop mean absolute RGB differences fell from 6.351–8.199 to 4.319–6.088 for the five affected frames, with unchanged errors for the others. All twenty score and progress regions align at zero offset. The full 1080-answer run and detached installation checks passed.

### Topic menu routing and alignment

--topic-menu-test uses fixed Windows submenu coordinates for seven controls across nine topics. AppKit down/up events reached the expected Practice, Speak, Easy, Hard, Help and Quit destinations (54 routes). Print was checked for hit, handler and catalog only, without invoking the system print panel. Set EUROTALK_MENU_CAPTURES to the same directory as the game frames and run Tools/compare_games.py. All 63 control crops had minimum RGB error at zero integer offset within ±3 pixels. This check covers the icon areas, not the localized captions.

### Russian topic menu captions

Tools/compare_menu_captions.py verifies the installed form references against the original 7source/general/submenu.png digest and compares 45 caption areas at 2048 × 1536. For both directions, every pixel darker than 120 had a corresponding pixel below 220 at the same coordinate. At threshold 155 the bounds match exactly for 36 labels. The nine Speak captions differ by one physical pixel on the left. The CSV measures thresholded ink overlap and unmatched pixels after one-pixel dilation. These differences in stroke intensity remain. No evidence of clipped dark strokes in this Russian set.

### Preserve submenu bitmap lettering at integral scales

Replaced double smoothing of DIBImage_Captions with nearest sampling at integer device scales. Fractional scales retain the existing interpolation. The release ran --topic-menu-test and compared all 104,148 non-white disc pixels at 2× against the Windows and Mac captures using the distinct Colours and Countries origins. All 45 Windows captions matched the disc exactly. The Mac matched 40 exactly and the five Words captions differed by at most one RGB level. This supersedes the earlier thresholded edge comparison. The DMG passed detached installation checks.

### Presenter overlap in Words and Phrases Easy

--actor-overlay-test now captures each preview and prompt with the current presenter both shown and hidden. Tools/check_actor_text.py compared ten pairs. No visible text row changed. The union of alpha masks across 1,475 packaged frames also clears every active label rectangle for the respective presenter. The male shoulder can touch the fourth left row only after the cover hides it. These checks cover Easy previews and prompts, not all game states. Fixed the separate --topic-menu-test to render before hit testing even without a snapshot directory. Two consecutive runs passed without saving captures.

### Colours Hard missing presenter

Windows win-Colours-Hard.png shows the woman on the right. 0051021c ends with 004faeb0(0) and 004fae84(1). The inherited female speaker has DIBButton_PlayClick. Both the visibility assertion and paired screenshots failed before the fix. Start now explicitly enables the female speaker and hides the male. Kept the transparent matte instead of copying the studio rectangle. The rebuilt app passed 59 voice actions and 18 score announcements. Run --game-layout-test with EUROTALK_COMPARE_SPEAKERS=1 and pass the output folder to Tools/check_answer_visibility.py. All 18 paired first-question frames showed presenter changes outside the 122 sampled answer rectangles, with no change inside. Random scene selection affects the number of rectangles. Detached DMG checks passed.

### Presenter and replay pointer routing

--game-voice-test now draws each question before sending AppKit mouse events to control centres. It uses both skeleton PaintBox targets in Body Easy and the visible DIBButton_PlayClick speaker on all seven single-presenter routes. All 36 replay and 29 presenter clicks started the expected file at zero volume. Releasing outside first cancelled each of those 65 presses without replacing audio or changing the answer, voice or score. The 18 score announcement checks also passed. Direct handler calls alone did not establish these hit targets.

### Interrupted prompt and immediate restart

--game-exit-test now starts a real muted two-file course queue on each of 20 routes. It injects a completion before Escape and a late failure after a second player starts. Easy routes reopen the same game and Hard routes switch through the main menu to the next topic, including Countries to Quiz and Quiz to Words. Both runs preserved the prior score on unanswered exit, detached the old player, kept the new voice and queue intact and stopped playback on return. The injected delegate events simulate races. The test does not measure Windows transition timing.

### One-shot explanation after NewUser help

Windows 0050de54 consumes +CB8 on that menu creation. The native request previously survived if a learner entered Words before the queued callback ran. --narration-test reproduced the unexpected help3 replay on return. Passing the request to that specific show call prevents leakage. The release passed the immediate exit case and natural muted help1 and help3 completion. Tools/check_intro_audio.py requires ffmpeg. It verified all 329 available help1/2/3 recordings across 110 source IDs byte-for-byte against the disc and decoded them to a null sink. ID 153 lacks help2 on both. Detached installation checks passed.

### Narration persistence across process exits

--narration-restart-test runs four child processes sharing only an isolated preferences domain. The first exited while the welcome was playing. The second finished the welcome naturally and exited during the menu explanation. The third skipped the welcome and finished the menu explanation. The fourth skipped both. All players had zero volume. Startup used the actual initial screen and the check explicitly opened the menu. This verifies native persistence without changing production narration behavior.

### Language changes during narration

--narration-test now interrupts Russian help1 from StartNew and English help3 from Menu via their own language controls. Selecting the new row saved the expected preference and resolved the greeting file. Returning started the localized track at zero output volume. A stale completion from the old player did not mark the replacement as heard. The check simulates completion of the replacement, then separately waits for natural Russian welcome and menu completion. Greeting playback itself is disabled in this diagnostic.

### Greeting time boundaries and interruption

--language-greeting-test resolves the exact recording stem for all 110 installed IDs at local 00:00:00, 11:59:59, 12:00:00, 17:59:59, 18:00:00 and 23:59:59. Muted AVAudioPlayers were started explicitly in the diagnostic and switched through IDs 7, 2, 102 and 7. A new selection stopped the last player, reselection kept it running and leaving stopped the final greeting. Tools/check_intro_audio.py now includes all three greetings and praise. All 769 available tracks matched the disc bytes and decoded with ffmpeg. Only 153help2 was absent on both.

### Speak comparisons and mid-pass strip changes

--comparison-strips-test verified 198 source/fixture pairs across 4, 8 and 10 cards in all nine topics. Checks cover original file selection, correct per-card WAV paths, reel visibility and rewind. The 27 replacement cases activate the Windows strip buttons during source playback, fixture replay or slide animation. Stale callbacks did not advance replacement strips or expose the previous Play button. The test starts muted players, simulates their end notifications and waits for real strip movement. It uses click.wav in isolated storage and does not assess microphone input or recording quality.

### Playback after switching learners

--recording-test now gives two temporary learners different WAV fixtures for the same card in all nine topics. After reopening each practice form and switching profiles 2 → 1 → 2, the Play controls started the expected file and matched its bytes across 54 muted playbacks in Practice and Speak. Leaving stopped both players. The comparison uses a simulated end of the course recording. Reopening after fixture creation is intentional because Numbers skips imports on same-number replay, while normal recorder completion updates Play directly.

### Speak recovery after missing or damaged learner audio

--comparison-recovery-test removes the first learner WAV from a four-card fixture and supplies a truncated second file. The first card advanced and the second reported an error, restoring controls without overwriting the damaged file. After replacing both fixtures, a simulated playback failure restored controls again. A final muted pass paired all four cards and rewound. This tests Mac recovery using isolated files and injected completion events. Windows error dialogs and physical microphone input were not compared.

### Speak progress requires RecordEntry

Windows QuitClick at 004fa071 tests byte +0x3f8 before writing the type-1 progress mark. The only write in the Speak methods is 004fa6c4 at RecordEntry, after the click cue. The previous native test incorrectly expected credit on strip selection. It failed with the revised expectation before the fix. Track this flag per Speak visit, retain it across replacement strips and save only on exit. Existing stored marks are left intact. Detached installation passed 36 exit scenarios across all nine topics, checking selection, Listen, cancelled cue and RecordEntry followed by strip replacement. Diagnostics stop before microphone access unless the dedicated capture test is explicitly invoked. The 198 comparison pairs and error recovery checks also passed.

### Speak clicks during capture and comparison

Windows Record (004fa7a6–004fa7d5) consumes a left press and calls 004e87bc, reaching the waveInReset import via 004e587c. Play2 (004faa3a–004faa69) consumes it and calls 004e8778. The native capture now stops through the recorder delegate. A click during the learner reply ends that reply and starts Next. The same press cannot activate the underlying control. The Record lamp stays lit during capture and the reels remain hidden.

Muted --interaction-test simulated stopping over Quit in nine topics, without microphone access. --comparison-strips-test covered 198 pairs, clicking the first learner reply of each of 27 strips and injecting a late callback. --comparison-recovery-test also passed. Hardware capture still needs verification. RecordEntry uses integer milliseconds at 004fa73a; the native floating-point duration still needs a rounding check.

### Speak recording duration

004e7d00 → 004e8678 → 004bde6c → 004bdddc converts PCM length to integer milliseconds. RecordEntry 004fa73a multiplies by 150, divides by 100 with integer truncation, then adds 1000 ms. Practice independently requests 7500 ms at 004e8bd7. Speak now computes from file frames and sample rate. Unreadable sources take the existing error path instead of assuming two seconds.

Compared 548 AIFFs byte for byte with Disc/data/targets/target13 and checked COMM frame counts at 22050 Hz. NewStripEntry 004fa3e4 starts at 01, excluding Numbers zero from the 274 Speak cards. Limits span 1591 ms (ffw11) to 4927 ms (ft27). Maximum old excess was 1.973 ms rounded. --comparison-recovery-test independently checks all 548 computed limits against player durations. This measures the requested interval, not hardware latency.

### Presenter switching during Speak comparison

Windows 004fa02c initializes the male voice, 004fac04/004fac0c set the selection byte, and 004fa94b reads it on each Play1 entry. The Play2 callback consumes left presses at 004faa3a–004faa69. The expanded --comparison-strips-test passed 198 source/fixture pairs in all nine topics. It rendered hit regions and sent 171 presenter clicks during source playback, checking player identity, both actor modes and the next file independently of the selected voice. Another 27 clicks on presenters during learner replies skipped the reply without changing the selection. New strips retained the selection and reopening the form restored the male voice. Muted with simulated playback completions. No frame-by-frame Windows timing comparison.

### Paused presenter frames

Tools/check_presenter_movies.py rechecked 1,475 frames and 16 original cue ranges against the disc. A new position check failed on m1/mco1.aif because a nonplaying player always selected the end frame. Speech now follows currentTime while paused. The finish delegate returns the presenter to Idle.

--reaction-test checked 296 files per presenter across m1/f1/m2/f2 (275 course stems plus 21 standalone SC numbers) and 978 samples across 16 responses. --speak-test verified that a paused Listen held the one-third frame beyond the original duration and resumed to completion. --game-voice-test covered 65 cancelled and 65 completed actions and 18 score announcements. These muted checks compare media and playback state. They do not measure Windows display scheduling or hardware interruptions.

### Body Easy side strips

The 18 first-question pairs retained zero translation for 90 common control crops. New frame.csv reports per-edge absolute differences and bounds for pixels with any channel more than 48 levels apart. Headers can contain randomized objects and are diagnostic only. At 1024 × 768 the two 12 px side crops of Body Easy had 297 and 294 such pixels at y=653–677 and 676–701. The native start code forced both hidden 240 px media controls visible at x=-221 and 1006. Their purple bases crossed the black margin. Windows win-Body-Easy.png has no such strips.

Restored hidden controls. Both counts dropped to zero, with mean absolute differences of 0.000 and 0.077. All 54 side/base crops had zero pixels over threshold in the second run. --game-voice-test verifies the absence of the hidden controls in hit testing and clicks both skeleton PaintBoxes. All 65 cancelled and 65 completed voice actions and 18 score announcements passed.

Mounted the published DMG read-only, compared its executable with the local release, verified the signature and recaptured all 18 layouts directly from the image. All 90 control translations were zero. The new Body Easy margin regression check rejected the pre-fix capture (297 pixels on the left) and passed the DMG capture (zero on both sides). The 24-pixel threshold allows isolated rendering noise.

### Words Hard score readback

Repeated --full-score-test on the release with ten captures. Verified 1,080 answers, 36 results and 1,800 points after reload plus the award. Tools/compare_games.py checks all ten indicator positions per question in both versions and matches the red score mask against all ten Windows examples. All scores from 0 to 45 matched, with intersection over union 0.7991–0.8752. All 90 incorrect pairings scored at most 0.6525. Threshold 0.75 separates these captures. All 20 translations minimized at zero. Some horizontal digit extents differ by one pixel. This covers the pre-answer Words Hard scores only.

### Shared lesson header across 180 captures

Set EUROTALK_LESSON_CAPTURES to an existing directory inside WindowsReview during --full-score-test. Run Tools/check_lesson_hud.py on that directory. Verified all 18 Windows starting headers against Words Hard zero, then classified all 180 Mac pre-answer scores against the ten Windows Words Hard masks. All 1,800 light states matched. One-point sampling falsely detected the inactive 7 in Colours, Numbers and Time, also on the corresponding Windows starts. The check now averages the interior. This establishes shared header behavior, not independent full-round Windows captures for every topic. The run completed with 1,080 answers, 36 results, saved per-word history and 1,800 points after reload.

### Artwork inside Words and Phrases Hard cards

Tools/check_hard_art.py matches each inner crop to the closest disc illustration, checks for ten distinct matches and searches offsets separately from the outer card border. All 100 Windows Words crops and ten Phrases crops matched a (1,1) sampling offset. Old native crops matched (0,0). Render the picture one pixel up and left inside its original clipped white area, preserving hit regions. The regression check failed on the old release and passed all 20 cards of the rebuilt native first questions. The 18 layout checks passed. This checks registration, not identical scaling filters or random selections.

### Words and Phrases answer content

Run Tools/check_hard_art.py and Tools/check_easy_labels.py on EUROTALK_LESSON_CAPTURES with Russian as the source language. On the rebuilt release all 200 hard illustrations matched the disc at the corrected offset. Each of the 20 Finnish prompts matched exactly one of ten distinct picture IDs. Neither round repeated a target. The same checks passed for ten Windows Words questions and one Phrases question. All 80 Mac and eight Windows Easy text choices matched Russian source bitmaps with four different IDs per screen. None of the excluded Words entries appeared. These checks identify rendered assets, not the spoken content or translation quality. The 180 shared header captures passed again.

### Countries flag and map readback

Tools/check_countries.py reads the 24 pin positions at file offset 0x14e838 in this disc's TalkNow.exe. All matched country-pins.json. Two independent lesson capture sets yielded 160 flags from 40 Mac questions and 20 Easy map prompts, with a matching choice for each map. Both Windows starts were checked too. In each Hard round the nine successive changes in the map matched 15×29 pins at distinct coordinates for a flag from the preceding question. The tenth placement has no subsequent question screenshot. The separate --lesson-retry-test checked all ten visible pin controls against the successful answers at result time, including the last. The 18 games passed 126 incorrect and 180 correct clicks and retained 738 points after reload.

### Time face readback

Tools/check_clock_faces.py reads the 36 indices from Windows file offset 1370024 and locates hands using the disc's 106×111 masks. Eight Windows first-question faces and 240 native faces from three runs aligned at zero offset. All four displayed choices were distinct and Easy used only whole hours. In the --time-rounds-test run the 80 visual IDs matched the four choice IDs in order, and each of the 20 prompt IDs occurred exactly once. The test checks the actual muted audio URL and writes the IDs alongside each screenshot. Verified 55 reward positions and delayed reveal. The two older runs contain no prompt metadata.

### Numbers choices after shuffle

--number-rounds-test writes screenshots and cell IDs for ten questions per level. Tools/check_number_faces.py matched 40 shuffled Easy digits to the disc and 200 Hard cell crops to Windows with the form's row-order tags. Maximum mean absolute RGB differences were 9.52 and 2.43 or less respectively. The native diagnostic verified the muted SC recording path per question, 2,160 hit probes in 240 cells and scores after activating the 20 correct controls. The shuffle and feedback use accelerated test timing.

### Colours palette and gallery readback

Tools/check_colour_rounds.py compares EUROTALK_LESSON_CAPTURES with the two Windows starts and disc images. Convert embedded display profiles to sRGB before matching paint, otherwise red can falsely classify as brown. Two runs passed 80 Easy choices, 20 distinct-within-round covered car prompts and 18 gallery transitions. Each Hard run starts with two occupied slots. Every next question shows the previous car in its designated slot. Non-hovered buttons match the Windows start. The final reveal after question ten is outside these pre-answer snapshots.

### Colours Hard tenth photograph

--colour-finale-test accelerates the first nine answers, then runs the last answer in real time at zero volume. Windows 005105c0 moves the camera over 500 ms, 005107a4 hides it and sets five increments, 0051086c requests a 500 ms flight and 00510894 reveals the album entry and hides the large photo. Two native runs detected camera.wav 622/616 ms after starting observation (including audio startup), all scores 45 through 50, monotonically shrinking photo widths over 513/501 ms and 12 occupied slots at result entry. These are native observations against Windows code, not live Windows timing measurements.

### Shuffled Food, Shopping and Body prompts

Run --scene-rounds-test with a capture directory and then Tools/check_scene_choices.py on it. The expanded run checked 30 Easy questions, 120 shuffled hit centres, Food button tags, 30 muted recording paths and the resulting scores. All 120 rendered choices matched the nearest disc template after colour conversion, with one matching target per question. Shopping 00521354 and 0052146c take 0x52 characters of two-digit IDs for both pools, so only 41 of 49 pictures belong to Easy. Hard passed 30 scenes, 163 mappings against game.ini, 815 hit probes and 133 wrong-answer retries. The diagnostic accelerates transitions.

### Quiz reentry across learners and source filters

Tools/check_quiz_catalog.py verified the two Windows tables, exclusion lists and 244 image/audio pairs. The muted --quiz-reentry-test loaded two synthetic profiles from disk in A/B/A order across source IDs 7, 32, 33 and 92, all eight categories and mixed, both levels. All 216 visits matched the expected filtered sets. Checked both ticket boundaries for every candidate with stored weights 800 or 1 for the first item, category-specific second items and default remaining items. Each direct final-size draw partitioned the catalog without duplicate cards. --quiz-learning-test also passed the eight actual mistake → mixed correction → Hard reload routes. These are native draws against recovered rules, not identical random sequences or Windows timing measurements.

### Quiz full-size deal timing

--quiz-deal-test starts the ten-card Easy and eleven-card timed Hard spreads directly with muted audio and normal delays. The first polling approach measured 268 ms on card two because it began timing after the event loop returned. Timestamping entry and exit inside dealQuizCard instead measured 300.2–304.3 ms across 21 cards (Windows 004fcbc0 / 005054bc request 300 ms). Checked arm selection and pose from 0054fbc0/0054fbec and 0054fc98/0054fcc4, three card states, number visibility, cover progression, Easy prompt paths and Hard inter-card pauses. Measures internal transitions, not display presentation times.

### Quiz Hard memory preview

Muted --quiz-memory-turn-test checked sizes 2 through 6 against Windows 00505710, 0050575c and 005057d8. Preview lasted 2.05, 3.05, 4.04, 5.00 and 6.05 seconds respectively. Verified sequential face hiding, intermediate frames, ignored early answers and first prompt selection before accepting answers. These are native event loop observations, not live Windows captures.

### Detached DMG copy, version 1.0

Mounted the release read-only, copied with ditto to a temporary directory, ejected the disk and verified the copy with codesign --verify --deep --strict. Executable SHA-256 fdb0ad236b31c0a8ca3f217d5f73c017a8509ff935ab0c2581028ff811a46fa0.

The installed binary passed --narration-restart-test (four launches), --practice-cycle-test (nine topics including wraparound), --game-result-test (18 non-Quiz routes), --profile-restart-test (15 learners) and --settings-restart-test (four restarts). macOS logged sandbox_extension_issue_file_to_process warnings on temporary bundle launches. All five diagnostics completed successfully. These runs used separate diagnostic stores. A single learner journey through study, actual scoring and relaunch remains open.

### One learner across two non-overlapping processes

Tools/quick_check.py --journey-test passed in a diagnostic build using release resources. A fresh store went through Start, typed name, NewUser help, nine practice cycles (275 items), practice exits and 18 scored games (126 errors, 180 correct). After the first process exited, the next opened Start and confirmed ChooseName. Session 2 restored the same ID, name, 27 marks, 738 points and exact adaptive history. Topic entry uses direct form setup and accelerated callbacks. This still needs a packaged run and normal UI quit coverage.

### Packaged cold restart with Start screen Quit

Release 1.0, DMG SHA-256 a31e020110e2c4e162e5f9d3a027d81830075bf4a59e60cb36b15b1d5b15b90a. Tools/package_dmg.sh now runs --journey-test after detaching the image and verifying the installed signature. Both sessions activated StartNew DIBBS_Quit and emitted NSApplication.willTerminateNotification before clean process exit, without explicit preferences synchronization. The second session restored all 27 marks, 738 points and exact learning history. This verifies the diagnostic journey above with direct setup of topic and Start screens. It does not cover every navigation click, normal-speed playback or Windows equivalence.

### Live speech clock against Windows cue ticks

--speech-clock-test sampled 1,317 positions in eight muted playbacks (mfd13, mt17, ffw11, ft27 on both presenter sets). Expected 25 fps frame indices came from the four Speak rows in Male.txt, PCMale.txt, Female.txt and PCFemale.txt and audio timestamps bracketing the index read. All matched, including long recordings spanning the shorter human speech segments. First and last samples were within 80 ms of the clip boundaries and each actor returned to Idle. This measures native frame selection, not display latency, phonemes or a running Windows player.

### Presenter drawing cost

--presenter-render-test requested full TimePractice draws every 40 ms into an offscreen NSImage while playing muted mt17 and ft27. A display request can cause multiple image lookups, so the probe records the final frame per requested draw. The m1/f1/m2/f2 runs made 58/67/58/67 requests, with 56/66/29/57 distinct nondecreasing frame indices. All returned to Idle. Shorter Speak segments plateau during the longer recordings. The 95th percentile draw costs were 34.35/33.59/33.33/33.76 ms and none exceeded 40 ms in this run. This samples AppKit drawing after initial layout, not actual on-screen presentation or a guarantee against skipped frames.

### Login screens against archived Windows pixels

Tools/quick_check.py --name-entry-test now supplies the required output directory. Pass the printed path to Tools/check_name_layout.py with the local WindowsReview captures available. TypeName, NewUser and ChooseName mean absolute RGB differences were 0.449, 0.364 and 0.507 on a 0–255 scale at 1024×768 after masking the differing name regions. Worst 32×32 tile mean 4.47. The light arrow in win-return2 matches mouse-down (1.117 mean error across 67×67 versus 50.89 at rest). An AppKit press followed by release outside the button retained the selected learner without starting a session. No change to the original button artwork or enabled state.

### NewUser help against the original Windows dialog

--name-entry-test activates NewUser Help, captures the complete panel including the exit control, then activates that control and requires Menu with one learner session. Tools/check_name_layout.py compares the captured panel against win-post-help.png at (568,670), independent of the main canvas. Mean absolute RGB errors on the 0–255 scale were 1.503 for the 455×381 dialog, 1.360 for page 35 and 3.108 for the 48×50 exit strip. The test captures the view before entering the modal loop. It does not compare the absolute desktop position or narration timing.

### Language screen against Windows and all 110 disc rows

Run Tools/quick_check.py --language-test then pass the printed snapshot directory to Tools/check_language_layout.py. The American first page compared to win-language.png had a mean absolute RGB error of 0.518/255. Across 16 viewports all 110 flag and text rows matched the expected disc strip position better than available offsets of ±1 and ±30 pixels. The first row excludes the green border. Comparing raw 1× strip pixels to downsampled Retina output initially exceeded the 6-unit threshold on rows 0 and 90. Applying equivalent 2× sampling and reduction to the reference yielded a worst row mean of 2.872 and 1.412 on the last 25-pixel row. Only the first viewport has a live Windows reference here.

### Start document hit regions and fractional resizing

The native start overlay left DIBBS_Quit and DIBBS_Help active behind Information, Licence and Read me. The control inventory failed before the fix. Hiding both with the other background controls leaves only BoxExit active, then restores the controls on return. This fixes a native click-through hazard. The Windows comparison covers recovered geometry, not clicks on obscured buttons.

--document-layout-test now relies on normal layout invalidation and checks five sizes including 937×703 and 1249×725, the arrow hit location, document position, scrolling, wrapping and cleanup. Passed on the detached copy, along with learner recovery and export. Release DMG SHA-256 361c55cc075bd231586c9f640e824bd3a701b41b78e55020e8b737243b79703e.

### Pointer input during score display

--game-result-test and --quiz-save-test render the early-exit result and dispatch AppKit mouse down/up events to distinct controls hit at region centres. The second run exercised 164 targets across 18 lesson results, both Quiz layouts and four deferred Quiz exits after correct and wrong answers. Question, score, saved results, game and audio generations remained unchanged and the finale stayed busy. Help and Quit were excluded from the sweep. Repeat Quit is checked separately. Counts vary with the deal. This tests immediate input response in the native diagnostic state, not Windows animation timing.

### Windows score flip

004fb050 sets 1000 ms and 360 degrees. Callback 004fb180 uses integer width, signed height rounded after cosine (00403000) and DIBVIL_Game indices 3/4. Replaced planar rotation with a vertically compressed flip and hide the text on ScoreBack. All lesson and Quiz forms share this renderer. Debug and release --score-flip-test renders passed Tools/check_score_flip.py at nine ticks including both edge-on instants. Compared with original PNG faces and archived Words Hard win-final1/2/3. Width-based height estimates differed from the two intermediate purple regions by 2.54 and 4.97 Retina pixels. These stills do not establish presentation timing. Game result, Quiz save and detached package checks passed. DMG SHA-256 493d476bb04cab95a9b7c9fe4fd4aabda20d165b5d043545d7ea2695a55bf199.

### Game to submenu wipe

All 16 recovered game Stop methods post transition 2 via 00542934. Main handler 005455f0 dispatches to 005456cf (TWipeTransition, 500 ms, BandWidth 50, direction 2). Tools/check_menu_wipe.py estimates 51.8 pixels from Windows Words Hard win-final6/7/9, with the old scene on the left. The native renderer now reveals the submenu from right to left. Input is gated during the transition without drawing disabled buttons.

--menu-wipe-test checks 20 routes and the midpoint alpha ramp, independently of display colour conversion. The detached release measured 532–563 ms until the polling loop observed input unlock, including scheduling and polling. No live Windows timing comparison. --game-exit-test now waits for unlock before reopening a game. Game results, Quiz persistence, exit/reentry checks and detached package checks passed. DMG SHA-256 397896b59907f4eca167fcbdb1565be2a7de464af64d78a4082e745b89a6efd0.

### Menu, practice, Speak and game entry transitions

0050e4e0 and topic menu Practice/Speak/Easy/Hard handlers select 1, including 0050f594/0050f5d4. Submenu, Practice and Speak exits select 2. Main 00545682 sets the opposite direction with the same 500 ms duration and 50-unit band. Reverse the mask only. Preserve the Speak strip when capturing the previous scene. Delay pending game callbacks until entry completes.

The detached release passed --lesson-wipe-test across 96 control-driven entries and exits in ten topics with no early prompt observed. --menu-wipe-test checked midpoint alpha in both directions. The normal route animation runs in the dedicated diagnostic and user launches. Other diagnostics retain immediate entry for fixture setup. This does not measure live Windows display latency. DMG SHA-256 fbc2eeea67a7f74a5a9e260fe5c8ce0843097ea2e8af727630de6305f2de847f.

### Awards, Records, Actor and Language transitions

Main dispatch 0054571c/00545769 uses 500 ms TWipeTransition directions tedOut/tedIn. 004cfc95 and 004cfb9e compute rectangular insets. Selector 5 at 005457b3 uses Alpha blend. Added these routes, including Records creation/cancellation and restoring the native text field after the transition. Capture includes Records and Award rows. Award now waits for reveal before starting the score sequence (00546c0d, 00545370 and 00525324).

Detached release passed --panel-transition-test (16 routes, midpoint masks, cancellation and creation, award track ordering), lesson and menu checks, restart and export. Debug --award-voice-test passed seven cases. These checks use recovered Windows handlers rather than timestamped Windows video. DMG SHA-256 cf735b125dfc2036d6e2cd301cb0abedf44a1b54f3cc93bd9d8901b75b270a14.

### Login transitions
Windows 0050b3a4, 0050cfdc and 0050c784 request effect 1. Cancel handlers 0050cf90 and 0050c514 and menu exit 0050e494 request effect 2. Capture the name list and field in the outgoing scene and delay field interaction until reveal. Never capture the uninitialized root at launch. Local login diagnostic passed nine animated steps including cancellation, first help dismissal, selection and session count 2 on a single profile. Panel transitions and name-entry checks passed separately.
00507f7c reads global +314, populated at 00543c2c from Defaults/Fancy (default true). Help dismissal requests effect 6 by default, effect 1 otherwise. 005457d0 constructs TRadialTransition, Style 3, SubStyle 1, duration 2000 ms. Delphi property names follow their records: +118 and +11a are read at 004d6474 and 004d64ac. The default path is now implemented. 004da3f4 uses a quarter perimeter, 004da729 dispatches to 004db998 which calls 004db784/004db874 at opposite edge midpoints. The native clip uses continuous edges on a 1024 by 768 canvas. Login checks require disabled menu actions until the two seconds elapse and restored actions after. Panel checks sample four frames. 00542b54 reads Config.txt on the disc and passes its integer default to 00409f38. The Finnish image omits Fancy. Tools/check_intro_config.py runs the login diagnostic with temporary disc configuration files. Verified Fancy=0 requests a right wipe (0.55 s observed), Fancy=1 the radial reveal (2.08 s). Pixel-level comparison to live Windows remains open.

### Ranking equal scores
00546fa4 iterates the learner list in ascending index order, 0054709c invokes 004c06a4. Class pointer 004c0520 resolves to 004c056c and slot +94 to 0042146c. Its 00421360 partition swaps ties around the midpoint pivot and tracks the pivot when moved. 004c0670 compares descending totals. The native index order now matches that partition without mutating persistent profiles. The chooser, Records, printed Records and award rows use the same ordering. For six zero scores the expected zero-based order is 3,4,5,0,1,2. For 10,20,10,20,0,10 it is 3,1,5,0,2,4. Label, name-entry and deletion checks passed locally. This resolves the earlier comparator uncertainty for a given input order. A Windows profile store with a different enumeration order can still produce different names on tied rows.

### Adaptive selection boundaries
Tools/audit_adaptive_weights.py checks the reviewed Windows draw and update routines against the recovered executable, pairs 32 first-attempt handlers by target and flag, and evaluates the native Swift arithmetic for 15 expressions at weights 1 through 800 and both outcomes. All 24,000 results matched the disc configuration. The ticket harness substitutes a fixed draw for Int.random and tests all ticket positions in three ordered populations with sparse history, extremes and fresh defaults. All 29,575 decisions matched the cumulative strict comparison at 005492f1. This verifies interval boundaries, not RNG sequence or population construction. The release executable also passed --quiz-learning-test and --lesson-retry-test (126 mistakes, 180 corrections, 738 points after reload).

### Lesson random draws and candidate order
004032c0 updates a 32-bit state and takes the upper product for the range. 004de258 draws one index before deleting an item. The native lesson stream now uses these operations for slot, ticket, distractors and position selection. Hard picture rounds draw one page immediately before the target (005033e8). Quiz pools now have deterministic numeric order within categories and remaining positions are ordered before selecting one. Tools/check_lesson_draws.py checks the generator bytes, nine sets of Windows limits, and 1,200 seeded helper cases including shared Words and Phrases sizes. The release passed 30 scenes, 163 button mappings, 815 hit points, 133 retries, 120 shuffled items, shuffle motion and 216 Quiz reentries. The packaged executable matched the installed build and passed signature verification. Exact live session sequences remain unproven: the starting seed, interleaved feedback and other non-question random draws can differ.

### Independent question and effect generators
The Delphi routines 004032c0 and 004de8fc use different states (+54b008 and +556ab0). The game-start handlers call 00402fb4 to read the low 32 bits of QueryPerformanceCounter. The app initialises effect state once via 005447f9 -> 004de8c0 using UTC milliseconds since midnight (GetSystemTime). Native game entry now samples the low 32 bits of macOS monotonic uptime in nanoseconds. Speech variants, pot sounds, chip jitter and idle choices use the second stream. Clock resolution and tick rates are platform-specific, so separate live sessions need not generate identical sequences.
Tools/check_lesson_draws.py checks both original routines, seed conversion, independent state and 1200 helper cases. Game feedback diagnostics now wait for the real return wipe, check the exact yes/no variant and unchanged question state on 11 routes, and check fresh question generator identity on re-entry. Game, Food, voice and Quiz menu diagnostics passed with audio callbacks simulated where indicated.

### Numbers Easy chip rendering
FormCreate assigns designs (index-1) mod 5 + 7. 005231ec stages five chips in reverse order. 00523310 places each earned chip on one of five heaps with 6-pixel vertical steps, subtracting Random(10)-5 from the centred X at 0052299c. 005230e8 caps a penalty at the current score or two and 00523138 hides the last chip per click. Tools/check_number_faces.py now compares exposed rims with disc PNGs and checks that existing chips stay put. At 40 and 45 points the fourth stack covers the lowest two rims of the first, so those samples check the foreground instead. Three release runs each passed 20 prompts, 240 choices, 2160 hit probes, 221 visible rim checks and four foreground checks. These are question frames through 45 points. The final safe transition and staged chips are separate checks, not covered by this image comparison.

### Numbers Easy final 50 points
The tenth Easy answer in --number-rounds-test now runs the live muted callbacks through the result, after nine accelerated rounds. Two runs advanced 45,46,47,48,49,50 and matched 005234fc's fourteen indices followed by 005235f0's frame 6 and 0052365c's dismissal. Measured phases (seconds) were 0.543/1.429/2.054/0.525 and 0.572/1.394/2.031/0.546 versus nominal 0.5/1.4/2/0.5. Tools/check_number_faces.py verified exact RGB equality for all seven 248x164 endpoint crops against safe.png, five fully raised stack tops, static stacks through frame 5 and cleared background on 6. These are native scene endpoints before display colour conversion. Intermediate blend pixels and live Windows wall-clock timing were not compared.

### Easy game transition cleanup
NextEntry 00523410 (Numbers), 005024b8 (Food) and 0051c4a4 (Body) hide and reset all choices before NextExit decides whether another question follows. The native last question skipped that cleanup. Moved it ahead of the round limit. The previous safe reveal showed 5,107 RGB channels outside a two-level tolerance and peak error 113 versus an empty-table blend. After the fix, sampled reveal, chip removal and dismissal had peak error 1 and zero outliers. The oracle uses the original table and safe artwork at the measured native progress, not live Windows timing. Scene diagnostics now check final item visibility and restored positions. Food pot, game feedback, 30 picture scenes and 120 shuffled items passed.

### Body spark and Food choice reference
BodyEasy SparkEntry (0051c550) schedules the two-row DIBIS_Spark at 100 ms. SparkExit (0051c5dc) unregisters and hides it. The muted scene check now observes 0/1/0/1 and verifies no advance after hiding. The debug runner now supplies its required snapshot folder.
Food Easy uses 125x130 Stretch=true for all four item controls. Disc fd41 alone is 125x107. The original unscaled reference misidentified chopsticks as sugar. Rechecking the same capture with the form dimensions passed all 120 cards including two fd41 instances. A fresh debug run also passed 30 scenes and 815 hit probes.

### Frank movie audio
0051c600 plays the whole Body Easy Frank media. The decoded PNG sequence previously omitted the AVI audio stream. The build now copies its PCM samples without re-encoding and playback uses the audio clock until media completion. The extracted and bundled 133770 mono samples match byte for byte (raw s16le SHA256 c3db852ab962b1d3bec067f46e9c9a1a23e799c0a5d2f4f40253e70a970f8656). The signed app passed muted playback (6.06667 seconds), completion, visibility and the 120-item scene comparison. AVI is the source for both streams. Which container Windows selects on each codec configuration remains unverified.

### Scene frame cadence
The supplied Globe MPEG contains 144 distinct frames across two 2.4 s rotations. The previous 25 fps conversion kept only 120. Frank AVI contained 91 distinct frames across its 6.06667 s soundtrack and had been expanded to 152. Native preparation now passes each decoded frame through once. The signed app matched all 235 RGB frames against the bundled disc, using the new check_scene_movies.py on Contents/Resources. Practice scroll checks passed globe start, stop, interruption, second revolution and sequence cancellation. Muted Frank playback completed and all 120 scene items matched. Physical display scheduling and Windows decoder choice remain separate from this comparison.

### Presenter source cadence
The numbered first pair uses the disc's AVI clips (196 and 191 frames, 15 fps). Removed conversion to 25 fps and now select frames using the rate of each movie. The second pair remains the default and uses the two PC WMV clips at 25 fps (308 and 522 visible frames). The checker compared all 1217 bundled RGB frames, matte borders, shirt collar and all 16 cue intervals against the disc. Muted signed-app speech clock checks passed for eight short and long samples. Render probes saw ordered frames for all four presenters. All four male/female combinations persisted through practice and games. Each combination passed 65 interrupted and 65 completed replay actions plus 18 result announcements. These checks do not compare Windows display latency.

### Quiz reentry and deterministic card order
Extended --quiz-reentry-test beyond membership and weight boundaries to compare the exact order, remaining catalog and random state for each spread size. Easy 004fc528 and Hard 00504df4 both use 004032c0 on the total weight, then choose the first cumulative limit greater than the ticket and remove the three-digit entry. A separate seeded calculation matched 12852 draws across 216 visits (languages 7/32/33/92, mixed and eight individual categories, both difficulties, two saved profiles in A/B/A order). This exercises card selection independently of real-time dealing, subsequent target draws and Windows rendering.

### Correction to Body spark and both Numbers spinners
The 100 ms value is a full cycle. The flag at 0051c5d8, 00518738 and 00522e98 is 1. Constructor 004a70a4 increases the end index for looping strips. 004a6cfd wraps elapsed time and 004a714b computes 2 * elapsed / 100 with integer division. Thus frame 1 starts at 50 ms. Quiz deal and memory turn flags are zero and their existing midpoint changes remain correct.
An initial callback implementation missed boundaries during audio initialization. Sampling the elapsed phase directly when rendering avoids accumulated lag. Debug and signed app sampled 13 changes in 650 ms on each difficulty. Scene checks sampled 401 virtual timestamps for the spark and confirmed stop. Game feedback checks passed. These are logic and render-index checks, not physical monitor frame counts.

### Award score animation
0052552c, 005255d0, 00525698 and 00525760 divide each point interval times the integer Scale.wav duration by 1800. Callback 004a72d7 uses elapsed whole milliseconds, integer division and then adds the stage start. The port previously rounded each intermediate score to nearest. The native counter now uses the same integer intervals, completes zero-length ranges immediately and limits its last scheduled delay to the remaining stage time.
The muted award check verified 9343 samples across four full stages, zero length and one point, plus seven award routes including score/marker endpoints, eligibility, missing speech and exit. It checks the source arithmetic independently of actual display scheduling.

### Award viewport with equal scores
Windows 00524df4 scrolls the 293 by 180 list at (138,546) by 18 times max(0, rank-9) using zero-based ranks. The label diagnostic now saves and reloads 15 synthetic equal-score learners and selects each in turn. It verifies all ten IDs in each viewport against the 00421360 partition order for that input. Tools/check_award_rows.py checked 300 score and name regions in 15 snapshots, with only the active row red. This assumes identical profile enumeration order. The signed release separately passed seven award scenarios and 9343 score samples.
