# Game question voices

Source helper 004e7ba0 resolves voice modes: 0 male, 1 female, 2 retain current, 3 alternate, 4 randomly choose. The resolved voice is stored at +0x360. Playback helper 004e7bf4 uses that voice for both the recording prefix and the actor animation.

Question-entry modes:
- WordsEasy 00500988: 0 (male); this shared form also serves Phrases.
- TimeEasy 0051d3ec, ColoursHard 00510404, shared FoodHard 005036ec: 1 (female). FoodHard also serves Body/Shopping.
- FoodEasy 00501fe8, WordsHard 004ff438, ColoursEasy 0051a878, BodyEasy 0051c108, ShoppingEasy 00521798, NumbersEasy 00522edc, NumbersHard 00518760, CountriesEasy 0051649c, CountriesHard 0051f72c, TimeHard 0051e4fc: 3 (alternate).

FoodEasy PlayClick 00501af4 sends -2, MaleSpeakerClick 00501b08 sends -3, FemaleSpeakerClick 00501b1c sends -4. SayWordExit 00502028 repeats the alternating entry unchanged for -2; -3/-4 first set the stored voice opposite to the requested voice, so the subsequent mode-3 playback resolves to the explicitly chosen speaker.

Native --game-voice-test passed 58 real button actions across all 18 non-Quiz routes: two repeats per route plus male/female selection in the 11 alternating routes. AVAudioPlayer was actually playing the expected recording filename; prompts retained the current answer/question/score and did not mark the game answered. No product correction was required for these exercised voice-selection rules. This does not verify initial-voice choice before the first prompt, actor lip synchronization, audible pronunciation, or full original runtime parity.
