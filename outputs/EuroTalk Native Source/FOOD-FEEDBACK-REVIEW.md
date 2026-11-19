# Food Easy feedback boundaries

Recovered TForm_FoodEasy state list:
- PauseAtStart: timer 500 ms before StartQuestion.
- Wrong: ends on playback completion. WrongExit005021d8 hides the cross.
- No: NoEntry005021e4 starts the negative response and calls score subtraction004fb2dc(2), clamped at zero. ExtraTime500 delays the transition to SayWord.
- Right: RightEntry00502204 shows the tick. ExtraTime500 precedes RightExit00502274 hiding it, then OpenDoors/Fly/CloseDoors/IncScore.
- WrongEntry0050215c and RightEntry00502204 use centering helper004de83c for their markers.

Native corrections: added the initial half-second pause; split wrong-word and negative-response playback so the cross disappears and the penalty is applied at No entry; retained the tick through Right's extra pause; replaced approximate marker offsets with exact centering.

The focused diagnostic invokes audio-end callbacks explicitly, then waits for the existing movie/audio completion gate and exercises the real delayed transitions. It checks both feedback boundaries and initial delay. It is not a side-by-side measurement of the original executable, nor a complete animation audit. Shuffle timing, other games' reaction boundaries and all rendering still require independent comparison.

## Shared pattern extended to eight additional routes

WordsEasy/Hard (also Phrases), BodyEasy, ShoppingEasy, ColoursEasy and CountriesEasy all use WrongExit to hide the cross, NoEntry to subtract two points, and No/Right ExtraTime500. Native shared helpers now preserve these boundaries. WordsHard NoExit004ff804 hides the wrong picture only after No's delay. WordsEasy retains its additional Next ExtraTime500; WordsHard NextEntry004ff954 only hides controls and has no extra timer; CountriesEasy NextEntry005167b4 begins its 500ms lift animation immediately. Removed the native extra pause before those last two Next actions.

Focused checks passed for all eight routes: wrong-word versus No score/marker boundary and Right's delayed tick removal. The existing 18-route result/exit checks also passed. Audio-end delegate callbacks were invoked explicitly, and the actor/audio completion gate and timers ran normally. Other games' timing and full runtime comparison remain outstanding.
