# Game exit review

Original Stop handlers write the current score/weights only after an accepted answer, then call the shared form router. Shared Words forms receive the Words/Phrases destination during initialization; FoodHard receives Food/Body/Shopping. Native routes preserve the active section and save its result before rebuilding the menu.

| Original form | Stop address | Router arguments |
| --- | --- | --- |
| QuizEasy | `004fcacc` | `0x3c,2` |
| WordsHard | `004ff0e8` | `*(undefined1 *)(param_1 + 0x464),2` |
| WordsEasy | `00500500` | `*(undefined1 *)(param_1 + 0x44c),2` |
| FoodEasy | `00501c58` | `0x14,2` |
| FoodHard | `00503398` | `*(undefined1 *)(param_1 + 0x454),2` |
| QuizHard | `005053b0` | `0x3c,2` |
| ColoursHard | `005108f4` | `0x19,2` |
| CountriesEasy | `0051607c` | `0x37,2` |
| NumbersHard | `005185b0` | `0x28,2` |
| ColoursEasy | `0051a4d4` | `0x19,2` |
| BodyEasy | `0051bd94` | `0x23,2` |
| TimeEasy | `0051d1a0` | `0x2d,2` |
| TimeHard | `0051e2ac` | `0x2d,2` |
| CountriesHard | `0051f4c4` | `0x37,2` |
| ShoppingEasy | `00521428` | `0x32,2` |
| NumbersEasy | `00522ac8` | `0x28,2` |

`--game-exit-test` exercises the real menu and quit controls for all 20 section/difficulty combinations, checks the score key, audio cleanup, and rejection of queued callbacks after leaving. It does not establish exact original exit-animation timing. Quiz now defers an answered-game exit through the result presentation. The diagnostic completes its finale explicitly because it suppresses physical audio; real playback timing still requires runtime comparison.

## Quiz deferred exit: source trace (2026-11-19)

This is a confirmed native behavior gap, not merely a possible animation difference.

1. Quit (`004fc830` Easy / `005050fc` Hard) sets the pending-exit flag. With no accepted answer it stops immediately through `004f9818`; otherwise it submits mouse action -1 through `004f954c`.
2. `004f954c` only dispatches when the current trigger mask contains bit 0x10 (mouse action). A quit during narration/dealing therefore leaves the pending flag set and allows that phase to finish.
3. WaitUser entry (`004fce50` Easy / `005058a0` Hard) observes the pending flag and bypasses waiting. WaitUser exit (`004fd0c8` / `00505b58`) chooses ShowScore for pending exit or action -1. It does not jump directly to the menu.
4. The recovered forms define ShowScore -> SayScore -> WellDone -> Finished. SayScore exit (`004fd704` / `005065c0`) skips WellDone below the respective 45/55 perfect-score threshold. Finished has no explicit triggers or handler.
5. State dispatcher `004f956c` advances through states without a blocking trigger, and calls `004f97cc(..., 0)` when the next-state index is negative. `004f97cc` clears active state and invokes OnStop; `004f9818` invokes the same stop helper with parameter 1. Quiz OnStop saves eligible results and routes to QuizMenu (`0x3c,2`).

The native Quiz now keeps a pending exit while busy and consumes it on reaching WaitUser after the question recording. A waiting Quiz enters its result immediately; a repeated quit during the finale does not interrupt it. Quiz completion returns to QuizMenu after score/congratulation playback, without the previous extra one-second delay. Other games retain their current finale policy. Executable bytes at 004f9718, 004f9814 and 004fce94 are all zero: the dispatcher no-trigger sentinel, stopped mask, and pending-quit WaitUser override agree. Full original runtime timing remains unverified.

Required scenarios: untouched immediate exit; exit while waiting after an answer; exit during narration/feedback/dealing; repeated exit clicks during finale; normal perfect/non-perfect completion; result saved once and to the same selected category. The pending request must survive until the original state's transition point rather than cancel all animations at click time.

## Normal completion in all games (2026-11-19)

All 16 recovered game forms end with ShowScore -> SayScore -> optional WellDone -> Finished; shared forms account for the 20 native section/difficulty routes. The 14 non-Quiz forms specify ExtraTime=1000 on SayScore; Quiz specifies none. Initializer `004f9848` assigns -1 as the last state's next index; dispatcher `004f956c` then calls Stop. The native shared finale now automatically returns to the active section menu after playback, preserving the non-Quiz one-second delay. The 20-route diagnostic checks the completed score destination and the automatic-return method as well as the explicit quit route.

Separate remaining gap: non-Quiz manual quit still bypasses ShowScore. FoodEasy SayWord (`00501fe8` / `00502028`) uses a mouse-action trigger while narration is in progress, unlike Quiz's separate SaySelected/WaitUser states. A blanket copy of Quiz's audio-completion deferral would therefore be inaccurate. Native question audio currently keeps gameBusy true until playback ends; non-Quiz input/quit timing needs to be ported together from these state boundaries.

## Non-Quiz question/input boundary port (2026-11-19)

All 14 non-Quiz forms declare SayWord (ColoursHard: Speak) with ettMouseAction. FoodEasy ItemClick 00501b54 forwards the action directly to 004f954c; SayWordEntry 00501fe8 starts playback without changing the trigger mask; SayWordExit 00502028 stops playback through 004e8358 before processing an answer or quit. These boundaries differ from Quiz's separate end-play and wait-for-input states.

Native question playback now leaves answers enabled and has no completion callback that could unlock a later reaction. Accepted answers stop the current prompt immediately. An answered-game quit enters ShowScore immediately in the input state; during feedback/dealing it records a pending request consumed on the next question entry. Untouched games still leave immediately. Result presentation is idempotent and repeated quit does not interrupt it. Generic Food/Body/Shopping Hard now keeps input locked during its half-second question setup, matching the separate pre-question phase.

The older outstanding-gap note above describes the state before this change. Final runtime comparison remains outstanding; additional help/pot/speaker interaction timing is not established by the exit checks.
