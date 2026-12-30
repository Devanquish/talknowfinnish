# EuroTalk Finnish native reconstruction — development log

## Open comparison plan

Use PARITY-REVIEW.md for the evidence behind these items. Older entries below are historical and include issues since resolved.

- [ ] Compare complete Windows and Mac rounds across all nine topics and both levels. Track wrong answers, retries, hints, early exits and result animations separately. First-question layouts and the native 1,080-answer run do not establish full Windows parity.
- [ ] Compare Quiz selection across categories and saved learning histories, including repeat visits. Check animation timing against Windows captures. The score floor, retries, memory-to-timed transition and five consecutive timeouts already have targeted checks.
- [ ] Check presenter changes across practice and game screens and compare speech timing with PC video cues. Separate silent playback checks from microphone capture and listening quality. Keep automated runs muted.
- [ ] Compare remaining profile, Records, award, help and language screens against Windows. Track localized layout, document output and transitions separately from file coverage.
- [ ] On the final detached installation, exercise a clean first launch, study, games, saved progress, quit and relaunch in one isolated profile. Record the build and results. Keep microphone and listening checks separately identified if unavailable.

## Historical implementation state — 2026-10-31
- The current source and DMG contain all recovered course sections, 18 native game routes, Quiz Easy/Hard, profiles and persisted scores, actor selection, Speak and learner recording, original help, printing, awards, language/volume screens, start/document/link dialogs, and native MP3/M4A export.
- The package is Apple Silicon native and self-contained: no Wine, Rosetta, Windows executable or emulator is used; the MP3 encoder is bundled under `Resources/bin`.
- Current evidence: all 69 non-modal forms snapshot successfully; the full native self-test passes from the read-only DMG, including 77 loaded forms, 2060 actor frames and 234 additional practice entries.
- The remaining parity work is comparative rather than missing-screen work: run side-by-side against the original Windows installation for exact animation timing, random/category weighting, Phrases generic-game mapping, Quiz Hard timeout behavior, print layout, award aggregation and language-screen behavior. The supplied single-language Finnish disc can only expose Finnish in its language chooser.

This is an incomplete native Apple Silicon reconstruction, not a finished 1:1 port.
No Wine, Windows executable, Rosetta, or emulator is used by the native application.

## Initial 0.2 implementation — 2026-10-20
- Original Delphi form inheritance, artwork, sprite button states and menu navigation.
- Food practice: all 41 original items, Russian/Finnish text, 82 Finnish recordings, pagination and sequential playback.
- Food hard game: original ten scene backgrounds and game.ini button positions, randomized scene order, question choice, wrong-answer repetition, score floor 0, -2 wrong, +5 correct, end screen.
- Session-local adaptive question weights (100 initial, x2 incorrect capped 800, x0.71 correct floored 1). Profile persistence is not implemented.
- Original male2/female2 movies decoded to 668 PNG frames. Playback is native AppKit at 25 fps. Cue timecode base 30 and palindrome idle behavior are recovered from Mac SuperTalk tc2frames/playvideoq/playfemaleidle/playmaleidle, not guessed from movie fps.
- ScoreFront rendering: centered yellow score and 5px black shadow; 1000ms scale/rotation.
- Native accessibility button actions.

## Evidence
- Windows pseudocode: FoodHard methods 0050332c through 00503ab4; score drawing 004faf3c and animation 004fb050.
- Mac script: ../EuroTalk Source Recovery/Mac/scripts/01ef3afa_updateVolume.supertalk.
- Resource manifest includes source hashes; original ISO unchanged.
- --self-test checks practice paging/audio, original movie frame decoding and idle frame selection, all ten hard-game questions, wrong/correct score paths and final display. Test output: ../../work/native/verification/checks.json.
- Static rendering of 74 forms does NOT mean 74 functional screens.

## Outstanding after 0.2
- Games outside Food, Quiz and Speak (all nine learning sections are implemented in 0.5).
- Full original profile management, persistent scores/awards, language/actor selection, microphone recording, print/help/settings.
- Persistent results, awards and remaining end-of-game behavior outside Food.
- Confirm Windows/Mac version differences in actor behavior, voices, scoring and final screen by comparison against an original running installation. Current game state logic comes from Windows; movie cue behavior comes from recovered Mac source.
- Full UI interaction and audio listening comparison; automated model tests alone do not prove equivalence.
- Installer image and final installation/launch validation for the completed app.

## Rebuild
Run Tools/prepare.py (requires Pillow), Tools/prepare_video.py (requires ffmpeg), then Tools/build.sh (Xcode command line tools and ffmpeg for the Frank PCM track). The data/recovery folders must remain beside this source folder. Runtime app is self-contained.

## Packaged preview
EuroTalk Finnish Native Preview 0.2.dmg (94,553,956 bytes), SHA256 e77ca0a93f832f8e86ce88e46b73705f1c33998582e3a3dc12283500271c5f78. Image checksum verified, 1554 app files match the build, self-tests also pass when executed from the read-only mounted DMG. The DMG remains an incomplete preview.

Live UI verification: native macOS window opened; AX button actions navigated Menu → FoodMenu → FoodHard. Answering all five first-scene choices exercised repeated wrong answers followed by correct answer; visible question indicator advanced from 1 to 2 and score became 5. Separate screenshots show different actor frames. Full live ten-question/audio-listening comparison is still pending.

## 0.3 additions — 2026-10-20
- Food Easy state flow ported from Windows methods 00501b84–005029f8: four unique choices, successive introductions, 250ms shuffle, 10 unique target words, first-attempt adaptive weights, -2 penalty, +5 in individual bing increments, 500ms door/fly animations, collected shelf items and cauldron finale.
- Shared per-point bing increments now used by Food Hard too.
- Native renderer now honors the transparency color stored in the original DIB resource. This fixes magenta interiors on the opening cupboard doors.
- Voice selector 3 is alternating, selector 2 retains the current voice (004e7ba0). Food Easy follows this instead of playing both recordings in sequence. Mac and Windows behavior differ; Windows state flow remains the implementation reference.
- Additional checks: both full ten-question games, unique targets/choices, penalties, cauldron completion, all 82 small/shelf images, 7 game effects. Timed test using actual audio/timers reached question 2 with score 5 in 13.6 seconds. Live window navigation Menu → Food → Easy also checked.

### Remaining differences within Food Easy
Exact equivalence is NOT established. Cauldron drop trajectory currently uses a native interpolated curve; original callback 005028dc needs instruction-level reconstruction/comparison. Intro speech default and transition timing need side-by-side verification. Final score narration/congratulations, persistent results and original help remain incomplete. This build does not complete the Food module or the whole course.

## 0.4 additions — 2026-10-20
- Food Easy drop motion now follows disassembled callback 005028dc: integer steps, squared descent, rotation and bounding-box compensation. Exact raster/rounding parity still needs comparison.
- Successive introduction words alternate actors (original voice selector 3).
- Original Finnish score recordings 0–50 for both voices and Russian congratulations at 50 points.
- Original Russian help sheets for Main Menu, Food Menu, Practice, Easy and Hard, displayed as native AppKit sheets without resetting game state. Help IDs 4/3/11/21/22; Hard ID confirmed at call 005460d4 into initializer 005030bc.
- State/resource tests pass for both full games, five help sheets, 668 actor frames, 82 food recordings and all score/effect recordings. Real audio/timer finale test completed ten drops, score 50 and congratulations in 24.8 seconds.
- Preview remains incomplete: other sections, Quiz, profiles/persistence, microphone recording, settings and printing are not implemented. Full side-by-side original behavior verification remains outstanding.

0.4 package verification: DMG checksum VALID; all 1734 bundled files match the build; full state/resource tests pass from the read-only mounted DMG. SHA256 417afdc632b40feab74873dc268d1c5ff28a86443e2f4cf02b28617ab85a0e78. Real first-question test advanced with score 5 in 12.1 seconds. Live main-menu help opened and closed correctly; original Russian content and exit button inspected in the native window.

## 0.5 — all learning sections, 2026-10-21
User priority: finish vocabulary/listening in every section, defer new games.
- Added Words (44), Phrases (30), Colours (12), Body (18), Numbers (21, including zero), Time (36), Shopping (49), Countries (24): 234 additional entries and 468 original Finnish recordings. With Food: 275 entries, 550 recordings.
- Original form layouts, Russian/Finnish bitmap text, illustrations, male/female actor playback, individual voice selection and automatic consecutive playback. Words/Phrases share the original WordsPractice form and seven-row list. Countries has a five-flag scrolling strip. Shopping uses the 49-item order read from EXE 005500f8; Time uses the 36 minute/recording pairs at 0054fe5c.
- Added original Russian learning help for all sections.
- Native code, no Wine. Source ISO remains unchanged.
- Deferred: remaining games/Quiz, profiles and saved progress, recording your own voice, settings and printing. Exact full parity remains unverified; list movement and globe transitions currently use static updates, without original scrolling/globe movie animation. Body highlights and clock hands are rendered natively.
- Validation: all learning-menu routes; every additional entry selected; all associated images and 468 recordings decoded; first/last screen snapshots inspected for all eight new sections. Existing Food checks retained. Actual two-voice automatic playback checked separately.

Actual playback verification passed for all eight added sections: both voices followed by automatic advance (22.7 seconds total). Live UI verified Phrases menu → learning → first phrase → list scroll. Blue repeat button now replays the course entry while learner recording remains deferred.

Final 0.5 DMG checksum verified; 2893 bundled files match the build. Food regression and all-section learning tests also pass from the read-only mounted image. SHA256 90830bb90441c3d53cba46b4cb0ef70c556d09ab2d5806568725f74801710da3.

## 0.6 in development — Colours Easy
- Reconstructed the Colours Easy question flow from Windows handlers 0051a400–0051ae64. The native screen now has four original colour choices, Finnish voice prompts, answer markers, adaptive weights, wrong-answer penalties, painted-car sequence and score finale.
- Prepared all 12 original colour, car and brush variants from the user's disc. The brush switches through the original image-list frames 6, 7 and 8 before its movement toward the car.
- This work is source-only. At the user's request, 0.6 has not been built or tested; the verified 0.5 app and DMG remain the usable preview. Timing and visual equivalence still need comparison with the original program.
- Added both First Words games from Windows handlers 004fefd4–004ff988 and 005003ec–00500c58. Hard shows ten original pictures, speaks a target and scores picture selection. Easy introduces four spoken words, covers the introduction, shuffles the four answer labels and asks for the repeated word. Both reuse the 44 original Words items, Finnish recordings, adaptive scoring and the shared finale.
- Added the matching original Russian help sheets 19 (Words Easy), 20 (Words Hard) and 23 (Colours Easy). The 0.6 source remains unbuilt and untested by request. Original category-selection and timing details still require comparison; full parity is not yet established.
- Prepared all 24 original flag/map pairs and help sheet 33 for Countries Easy. The native renderer now handles the source image's `OffsetY` so the map screen rolls from 235 to 0 and back over 500 ms, as in the recovered `ScreenDown`/`Next` handlers. The game state is connected: four flags, shuffled positions, target speech, answer markers, penalties, map reveal and score. This addition remains unbuilt and untested by request; exact visual equivalence awaits comparison.

## 0.6 continued — 2026-10-22
- Added native Numbers Easy/Hard, Time Easy/Hard, Body Easy and Shopping Easy screens using the original disc art and recordings. The recovered Windows state handlers supplied question counts, score rules and key animation tables. Decoded the original Frank finale movie for Body Easy.
- Added Quiz Easy/Hard with eight category catalogs and the combined category: 244 original picture cards, category icons, original Finnish word recordings, card dealing/turning, spoken recall prompts, score changes and finale. Hard mode reveals cards briefly and then turns them over. Exact animation, category weighting and timeout behavior still require original-side comparison.
- Added two male and two female performers from the supplied disc to the native actor selector. The first performer video uses the original AVI because its MOV has no readable movie header; both are decoded to native frames at build preparation time.
- Added local learner profiles and persisted per-game best scores in Application Support, with the original Records screen used for name, last-used date, sessions and score. The name-entry dialog is currently a native macOS sheet over the original welcome screen. Awards, record printing and full original profile semantics remain to be reconstructed.
- Help images 7–9, 27–30, 32, 35 and 39 are prepared where relevant. The source now includes all 16 observed game forms across the supplied disc, but this does **not** establish one-to-one parity or complete the program.
- Added the original Speak exercise route for all nine study sections: choose four/eight/ten original cards, listen, record with the macOS microphone, replay the source and your recording, and advance through the strip. Original help 6 is included. The recording workflow has not yet been run on this Mac, so microphone permission and timing still need verification.
- Added the Award view with the recovered 900/1200/1500/1800 score thresholds, original medal art, Russian award text and a native printable certificate. The Records screen can print a learner summary with original header/footer artwork. Also connected the original Licence and PCReadMe RTF files, Start information/help artwork and the Finnish disc selection. Printed layout and the exact award score aggregation are not yet verified against the Windows program.
- User requested no gameplay tests during this phase. Compiler checking and packaging are allowed as build work; no claim of gameplay validation is made for 0.6. The 0.5 DMG remains the last fully verified release.

### Work remaining for full parity
- Compare the generic Phrases Easy/Hard routes against a running original. The Phrases menu routes to screen IDs 33 and 34, but no dedicated phrase game forms or game art exists in the supplied recovery. The native port therefore uses the recovered generic Words game screens with the 30 original phrase pictures and recordings; the exact original screen factory mapping remains to be confirmed.
- Run systematic gameplay and visual/audio comparison against the original Windows version for every native game; resolve differences in random selection, animations, score effects, and transitions. In particular Quiz Hard timing and category weighting are still approximate.
- Compare and correct the new Award, printing, language and Start behavior against the Windows program. Verify microphone recording/playback, user profiles and score/award calculations. The single-disc language chooser currently exposes Finnish only.
- Produce and verify the final DMG from the completed app; test install and launch on the current macOS.

## 0.6 continuation — Body and Shopping hard modes
- Reconstructed two additional native game routes from the original `interface/body/hard` and `interface/shopping/hard` data. Each uses ten original scenes, its own four-frame button art and `game.ini` coordinates, plus the corresponding Finnish recordings. Their ten-question scoring state currently shares the Food Hard implementation; this reuse is provisional because no distinct Body Hard or Shopping Hard form/handler was found in the recovered Windows executable.
- All referenced scene art and spoken prompt files were found locally. Source typechecking and app packaging succeeded; gameplay and visual comparison were deferred at the user's request. The native source now has 18 game modes, but full one-to-one parity is not established.

## 0.6 continuation — section printing
- Connected the Print buttons in all nine study menus. Native macOS printing now builds multi-page sheets from the original printable page art, section icons, 274 original item pictures and their Russian/Finnish text images. Original Windows print form counts and print picture families determine the item selection; ten items are arranged on each page.
- Every generated print-catalog image resolves to a prepared asset. Swift typechecking and app packaging succeeded, but print preview/paper output and exact original layout have not been visually compared at the user's request.

## 0.6 continuation — voice recording in practice
- Restored the Record and Play buttons on every study practice screen, including Food. Record now captures the learner's microphone for up to 7.5 seconds, the duration passed by the recovered Windows Practice handler; Play replays that recording instead of the original word. The source word remains available from its picture/text and actor buttons. The original record, progress-bar and playback artwork is reused.
- Recordings are saved per learner and per study item in Application Support. Swift typechecking succeeded. Microphone permission, playback and visual timing remain untested at the user's request.

## 0.6 continuation — Phrases games
- Connected both Phrases game buttons. The recovered Phrases menu uses game routes 33 and 34, while the recovery contains no separate Phrases game class or screen data. The implementation reuses the original generic First Words Easy/Hard screen state machine and renders it with the 30 supplied phrase images, text bitmaps and Finnish recordings. Scores are stored separately from First Words.
- Swift typechecking succeeded. Gameplay equivalence, including whether the original used the same generic screen factory, has not been tested yet.

## 0.6 continuation — complete help artwork catalogue
- Prepared all 39 numbered Russian help sheets from the supplied disc. Phrases generic games use sheets 25/26. Body Hard and Shopping Hard use the shared picture-hard sheet 22, verified from original initializer calls at 0054651f and 0054690a; earlier mappings to 31/37 were incorrect. Other page mappings still need complete original-side comparison.

## 0.6 continuation — main-menu utilities
- Restored the original main-menu web button and volume-slider interaction. The web button opens EuroTalk's site in the default macOS browser; volume follows the original slider range, applies to course, game and learner-recording playback, and is retained in user preferences. Swift typechecking succeeded; UI comparison remains deferred.

## 0.6 continuation — saved adaptation and portable audio
- Adaptive question weights are now saved per learner and section alongside records. A word answered incorrectly remains more likely to recur after the app is relaunched; a repeatedly correct word becomes less frequent. This replaces the earlier session-only implementation.
- StartNew/iPod exports MP3 tracks under `Music/EuroTalk/Talk Now! Finnish - <topic>/<card>.mp3`. The Music/iTunes action writes numbered M4A files under `Music/EuroTalk Finnish Audio`. Both reveal the destination in Finder.
- Source typechecking and packaging succeeded. The current `EuroTalk Finnish Native Preview 0.6.dmg` was recreated and its disk-image checksum is valid. Per the user's request, no interactive game, microphone, printing, or export run was performed in this stage.

## 0.6 continuation — original startup and learner flow
- The native app now opens the supplied StartNew screen before the course menu, matching the recovered `TForm_Main__FormShow` path. It includes the original iPod controls, Start information box, Licence and ReadMe panel presentation.
- The native learner-name field is positioned over the recovered `TForm_ChooseName/Edit_Name` area. Existing learner names render in the original list area and can be selected; a typed name creates or selects a local learner. This replaces the interim system `NSAlert` dialog.
- `CustomStart`, `CustomEnd` and `TypeName` remain unlinked because this disc has no `start/CustomStart.txt` or `end/CustomEnd.txt`; their executable forms are shared fallback machinery for other product configurations, not an accessible branch of this Finnish course.

## 0.6 continuation — Quiz hard-state recovery
- Recovered the transition at the end of the six-card round from `TForm_QuizHard`: the original changes from a memory exercise to a timed visible-card exercise at the seven-card round, plays `dingding.wav`, and only then enables the answer timeout. The native state now follows that division.
- Timeout now follows the original `Timeout → Undeal → UndealCard → StartRound` path: it clears the current spread and continues to the next one rather than ending the whole game.
- Recovered distinct Quiz finale thresholds from the state handlers: Easy reaches WellDone at 45; Hard uses score speech below 51, applause from 51, and reaches WellDone at 55. The app's visible title and system alert text no longer describe it as a test build, and the development screen-picker was removed from the native menu.
- Source typechecking and packaging succeeded after these changes. The current `EuroTalk Finnish Native Preview 0.6.dmg` was recreated and its disk-image checksum is valid. Interactive game comparison remains intentionally deferred until the porting stage is complete.

## 0.6 continuation — Award state sequence
- The native Award screen now follows the recovered original stage sequence rather than showing a static score: it animates through 0–900–1200–1500–1800, reveals Bronze/Silver/Gold at their state boundaries, and uses the original `Scale.wav`, `BADing.wav`, `SADing.wav`, `GADing.wav` and applause recordings. The print button becomes available when the sequence reaches the original award threshold.
- The port is compiler-checked and packaged only; interactive award/printing comparison remains deferred with the rest of the test stage.

## 0.6 continuation — original score matrix
- Recovery of `FUN_00548b68` and `FUN_00548d78` confirmed that the Windows program maintains a 10×7 score matrix and aggregates score types 2, 3, 5 and 6 for every topic. Those cells represent the latest completed Easy, Hard, Quiz Easy and Quiz Hard results; they are not personal bests. Native profile persistence now overwrites the corresponding result after each completed game before recomputing Award/Records totals.
- The recovered Award flow treats 1800 as the Perfect threshold, rather than a clamp. Scores above it are retained and displayed, then proceed into the original Perfect/applause state.

## 0.6 continuation — New User flow and recovered menu timing
- Restored `TForm_NewUser` as a real intermediate screen for a first-time learner. The original 500 ms two-frame arrow timer is now reproduced, and `DIBBS_HelpClick` plays the supplied `7help2.mp3`, opens original help page 35 and continues to the recovered learner-name route after dismissal.
- Restored the `TForm_Menu` idle loop from 0050e6c4/0050e704: five seconds of pointer inactivity flips all ten topic tiles over 500 ms, pauses for one second, returns them, then waits the original randomized one-to-six-second interval. Pointer movement cancels the sequence and returns every tile to its ordinary frame.
- Recovered `TForm_QuizHard` timed-stage durations from `DAT_0054fcf4`: the original timer is `coverWidth * 1000 / 31`, producing approximately 7.7 through 11.6 seconds for the seven-to-eleven-card rounds, not a fixed 30-second timeout.

## 0.6 continuation — certificate print form
- Replaced the approximate native certificate composition with the original `TForm_Certificate` print canvas (1177×1519) and its exact component coordinates. Printing now starts from the supplied certificate layout, then overlays the original dynamic medal, score seal, localized labels, award text, learner name and signature/logo controls at their Delphi form positions. The original form uses `poPrintToFit`; the native view preserves that canvas ratio and centers it on the selected macOS paper.

## 0.6 continuation — learner-record print form
- Replaced the custom Records print table with `TForm_RecordsPrint`'s 1097×1474 form canvas and source layout. It now retains the original embedded rules/headings, overlays the localized source/target/title art, renders the original medal icons and uses the recovered 28-record pagination from `FUN_0052677c` rather than truncating the learner list to one native page.

## 0.6 continuation — records viewport
- Corrected Records-list arrow navigation from page jumps to the original one-row viewport movement. `FUN_005278e0` and `FUN_00527924` update the twelve-name view by one row (with hold-to-repeat in the original UI); the native arrow actions now use that same unit.

## 0.6 continuation — Speak-card state transitions
- Recovered `TForm_Speak`'s `EtStateList1` transition map. Its Listen state returns directly to the button state after course audio finishes; it does not advance the strip. Recording and the original-then-user comparison continue through the explicit Next state. The native Speak route now retains the selected card after Listen and advances only after those original Next paths.

## 0.6 continuation — name-list viewport
- Restored `TForm_ChooseName` arrow handling from `0050c558`–`0050c6bc`: each press moves the twelve-name viewport one row, and a held arrow waits 400 ms then repeats. This is separate from the name field and preserves the existing original list selection route.

## 0.6 continuation — name-screen help
- Added the original `TForm_ChooseName__DIBBS_HelpClick` route to help sheet 2. The native name-selection screen now opens the supplied original help artwork instead of falling through to a missing generic mapping.

## 0.6 continuation — double-click name selection
- Recovered `TForm_ChooseName__DIBI_ListDblClick` at `0050c92c`: once a list row is enabled, its double-click invokes the same confirmation route as the name button. Native selection now enters the course immediately on a double-click while a single click continues to only select the row.

## 0.6 continuation — learner deletion dialog
- Replaced the macOS system alert with a native reproduction of `TDeleteDlg` using the original 244×206 background, question-mark bin, lid and Tick/Cross button strips. Confirming opens the supplied lid frame for the original 250 ms interval before deleting the selected learner; Cross and Escape cancel.

## 0.6 continuation — duplicate learner names
- Recovered `FUN_0054718c` called by the original name-confirmation handler. It only appends a typed name not already in the student list; a duplicate beeps and clears the field rather than entering that learner. Native entry now follows this distinction, while list selection and its double-click route remain the way to reopen an existing learner.

## 0.6 continuation — actual MP3 audio export
- Restored the semantic split of the original `TForm_iPod` actions. MP3 now writes genuine `.mp3` files through a native macOS encoder: the bundled arm64 `lame` is preferred, followed by Homebrew, with Apple's `afconvert` retained as a fallback where its MP3 encoder is available. The destination folder opens after conversion, matching the original MP3/Explorer route. The Music/iTunes artwork retains a separate M4A export path for current macOS Music support; neither route uses Wine, Rosetta or a Windows converter.

## 0.6 continuation — Quiz canvas repeat action
- Restored `PaintBox1Click` for both Quiz forms. The original sends its mouse-action trigger to the active Quiz state list, which repeats the current target prompt; clicking the native Quiz play field now follows the same repeat route when an answer transition is not in progress.

## 0.6 continuation — practice-list arrow repeat
- Restored 400 ms hold-to-repeat scrolling for `TForm_WordsPractice` and `TForm_CountriesPractice`. The Words/Phrases and Countries practice lists now take an immediate one-item step on mouse-down, then repeat while the original arrow remains held, matching `004fde74`–`004fdf28` and `005154bc`–`005154ec`.

## 0.6 continuation — Records medal
- Restored `FUN_00527978`'s selected-learner medal update. Records now hides the large medal below 900 points and swaps the original supplied 94×94 Bronze, Silver and Gold artwork at 900, 1200 and 1500 points respectively.

## 0.6 continuation — Quiz selection dashboard
- Restored `TForm_QuizMenu`'s nine stored-result columns: the eight course buttons plus the all-courses button now show their last Easy/Hard result only after that exact route has been played, while the total follows `FUN_0050f0f8`. The original half-screen focus logic from `FUN_0050f644` also switches the supplied Easy/Hard light-off overlays as the pointer crosses the centre line.

## 0.6 continuation — main-menu aggregate
- Restored `TForm_Menu.FormCreate`'s learner-total label update (`FUN_005499d8`): reopening the main menu now draws the selected learner's current aggregate, rather than the form's static zero.

## 0.6 continuation — section-menu results
- Restored the Easy/Hard result labels from the shared `TForm_SubMenu` helper `FUN_004ea1a0`. Each course menu now reveals a result only after that exact game mode has produced one; a genuine zero is retained as a visible result. The shared Words game forms retain independent Words and Phrases values.

## 0.6 continuation — Countries globe movie
- Restored the country-selection movie from `TForm_CountriesPractice`. `prepare_video.py` now decodes the supplied MPEG-1 `Globe.mpg` natively and retains all 24 start/end ranges from `globe.txt`; selecting a new flag plays its original `Cy1`–`Cy24` cue before the supplied magnifier artwork returns. No legacy Windows media component is used.

## 0.6 continuation — Practice speaker selection
- Corrected the generic Practice word action to use selector 3 from `FUN_004e7b08`/`FUN_004e7ba0`: each item now speaks once with the alternating original speaker, rather than queuing male and female recordings back-to-back. The two on-screen speaker controls continue to select their corresponding single voice directly.

## 0.6 continuation — Countries magnifier advance
- Restored `TForm_CountriesPractice.DIBI_GlassClick`/`005155c8`: the magnifier now advances to the next country (wrapping after 24), follows the original one-step flag viewport rule, and speaks the new country without replaying the globe-movie transition.

## 0.6 continuation — Time Practice flashing prompts
- Restored `Timer_Flash`'s 500 ms two-stage prompt sequence. Blue hour arrows flash on entry, selecting an hour hides them and flashes the red minute arrows, and selecting a minute stops the timer and hides the prompt pair as in `00519718`, `00519784` and `00519980`.

## 0.6 continuation — Time hour transition
- Corrected `DIBBS_HourClick`: selecting an hour now moves the supplied clock hands to `hh:00` and reveals minute choices without prematurely selecting or speaking the hour's first vocabulary item. The item is selected only by the original minute-click route.

## 0.6 continuation — Time initial state
- Corrected `TForm_TimePractice.FormCreate`: the native form now opens at the original hour-selection stage, with minute controls and both clock hands hidden until the learner selects an hour.

## 0.6 continuation — main-menu progress lights
- Restored the Easy/Hard branches of `FUN_0050da54`: the nine topic groups on the main menu now illuminate their original result lamps when the selected learner has a corresponding completed result, while untouched result types remain hidden.

## Native verification after porting
- Added explicit self-test coverage for Phrases Easy/Hard: both routes must load exactly the 30 original phrase cards through the generic Words game form. The check also fixed an ambiguous Swift `String.init` in Debug Save and now compiles cleanly.
- Final regression snapshot sweep after all current service-form changes: all 69 non-modal original forms opened successfully; zero failures.
- Added the native `TForm_Debug` Save action using an `NSSavePanel` and UTF-8 text export, alongside the existing Clear action; the debug form still builds and snapshots successfully.
- Re-ran the full self-test from the read-only DMG after the debug-form change; packaged course, game, actor and practice checks remain passing.
- Added the recovered `TForm_Debug` clear action to the native dispatcher; its debug snapshot still opens successfully.
- Restored double-click selection in `TForm_Records`: a double-click now selects the learner and enters the native course menu, matching the original records-list interaction.
- Verified the latest distributed DMG read-only after the MultiStart routing change; mounted self-test passed with the full additional-practice sweep and packaged resources only.
- Connected inherited `TForm_MultiStart` to the native Start/StartNew action dispatcher; its launch, document, language and exit actions now follow the same macOS route, and its snapshot succeeds.
- Repeated the complete 69-form snapshot sweep after adding the shared practice recording route; all non-modal forms still open and render successfully.
- Extended the recording action bridge to the recovered shared `TForm_Practice` base form as well as `TForm_Screen`; its snapshot opens successfully with the native path available.
- Connected the recovered `TForm_Screen` recording window's mixer and exit actions to the native microphone recorder/player and start flow; its snapshot now builds successfully.
- Routed the original Practice mixer actions (`Recordmixer1Click` and `PlayMixer1Click`) into the native microphone recorder/player; the full self-test remains passing.
- Self-test now exercises the native `TForm_TypeName` path directly and asserts its macOS text field is created before returning to the menu; the full check remains passing.
- Connected the recovered `TForm_TypeName` to the native profile flow: it now creates the macOS name field, accepts the original button action, opens help and returns on exit; the form snapshot succeeds.
- Added the recovered `TForm_Link` action: its original link button opens the EuroTalk URL through `NSWorkspace`, and its exit button returns to the native start screen; the form snapshot succeeds.
- Added a native `TForm_InsertCD` route: Browse uses an `NSOpenPanel` for ISO/DMG/folder selection, while OK and Cancel return to the native start flow instead of falling through to an unhandled Windows dialog action.
- Restored the original Countries Practice flag-strip click path (`DIBI_FlagsClick`) with direct tagged selection and preserved double-click selection in the learner-name list; the native self-test remains passing.
- Ran a complete snapshot sweep over all 69 non-modal forms present in the recovered `forms.json`; every form opened and exported successfully from the native executable. The five skipped entries are modal/system forms that require a parent window (`TDeleteDlg`, `THelpDlg`, `TLoginDialog`, `TPasswordDialog`, `TNetManControlWindow`).
- Re-ran the final mounted-DMG self-test after the direct-Quiz-category fix; the distributed image reports `status: passed` and completes the 234-item additional-practice sweep from read-only packaged resources.
- Extended game smoke coverage to all 18 native game forms: every form must load its initial choices/question pool, not merely render its DFM; this caught and fixed direct Quiz launches with no selected category.
- Expanded self-test coverage to assert the original shared help page resolves for all eight additional course submenus (Words, Phrases, Colours, Countries, Numbers, Time, Body and Shopping); the rebuilt native self-test remains passing.
- Re-ran the complete self-test directly from the newly rebuilt DMG mounted read-only after bundling `lame`; all course, game, actor, audio and additional-practice checks passed from packaged resources (`formsLoaded` 77, `actorFramesDecoded` 2060, 468 additional practice recordings).
- Bundled the arm64 native MP3 encoder inside the application at `Resources/bin/lame`; export now prefers this self-contained encoder before checking system paths, so the DMG does not require Homebrew for the original MP3 action.
- Replaced the remaining generic Easy/Hard migration notice with a resource-backed native dispatcher: if a course form exists in the recovered DFM/resource set, the corresponding difficulty action now opens that form directly.
- Added native handling for the optional `TForm_CustomStart`/`TForm_CustomEnd` branded landing forms recovered from the original executable; their external-link action now uses `NSWorkspace` on macOS instead of Windows `ShellExecuteA`.
- Corrected the self-test to enter the real course menu before route assertions, cover all four decoded actor sets, and invoke the original-course audio route rather than the learner-recording replay button.
- Native self-test passed: 77 forms, 1979 actor frames, 82 Food recordings, both ten-question Food games, and all scoring paths.
- Automatic practice-audio test passed for Words, Phrases, Colours, Body, Numbers, Time, Shopping and Countries; both voices and automatic advance completed in 14.0 seconds.
- Timed Food Easy test passed at question 1 / score 5, and the ten-drop finale passed at score 50 with the original cauldron and congratulations sequence.
- Expanded the self-test to all 18 native game forms (Easy/Hard for eight courses plus Quiz Easy/Hard); every route opens through its native state machine and the full self-test remains passing.
- Snapshot launch sweep passed for all 18 game forms plus 17 Start, Records, Actor, Award, Speak, Practice, Language and iPod screens; every native process exited successfully and produced its PNG.
- Repeated the full self-test from the freshly built DMG mounted read-only; all checks passed using only the packaged app resources.
- Timed Food Easy and the complete ten-drop finale were also rerun from the read-only mounted DMG; audio/timer progression, score 50, cauldron and congratulations all passed.
- Native snapshot sweep also passed for all 12 Certificate, RecordsPrint, Print and section-print forms.
- Resource audit found all 39 numbered original help pages present in the native asset bundle; no help image is missing.
- Full asset-index audit passed: all 2,222 indexed packaged assets resolve to files in `Resources/assets`.
- Audio bundle audit passed: 690 non-empty original recordings are packaged (668 AIF, 20 WAV and 2 MP3); no packaged audio file is zero-byte.
- macOS AudioToolbox (`afinfo`) decoded all 690 packaged recordings successfully; no unreadable audio file remains.
- ImageIO (`sips`) decoded all 39 help pages successfully; no corrupt help bitmap remains.
- ImageIO decoded all 2,250 packaged bitmap assets successfully; no corrupt image resource remains.
- Native microphone smoke test passed with the current macOS permission: a one-second WAV was recorded and decoded by AudioToolbox (92,296 bytes).
- Native MP3 export smoke test passed with `/opt/homebrew/bin/lame`: source AIF converted to a valid 3,239-byte MP3 and decoded by `afinfo`; the rebuilt DMG checksum is valid (277,636,258 bytes).
