# Game exit review

Original Stop handlers write the current score/weights before calling the shared form router. Shared Words forms receive the Words/Phrases destination during initialization; FoodHard receives Food/Body/Shopping. Native routes preserve the active section and save its result before rebuilding the menu.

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

`--game-exit-test` exercises the real menu and quit controls for all 20 section/difficulty combinations, checks the score key, audio cleanup, and rejection of queued callbacks after leaving. It does not establish exact original exit-animation timing. The original Quiz quit handlers signal the state machine when active; native exit is immediate. The original timing/interrupt policy still requires closer state-machine or runtime verification.
