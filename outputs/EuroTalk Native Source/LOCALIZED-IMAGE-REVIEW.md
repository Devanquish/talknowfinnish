# Missing localized image recovery

## Course title: resolved

00548f00 constructs <selected source>/general/learn<TargetID>.png and checks existence. If absent it returns <target text directory>/general/default<TargetID>.png. Target setup 00548094 chooses targets/target<ID>/TEXT if present, otherwise sources/<ID>source. The supplied Finnish disc (ID13) has no TEXT directory, so the fallback is sources/13source/general/default13.png. This file is byte-identical to sources/2source/general/learn13.png: the fallback label is English despite residing in the Finnish source directory.

The missing general/learn13.png references in source77 and source106 therefore have an explicit fallback. Native localization now uses the original default13 rather than the prepared Russian title. Existing translated labels are kept. This applies to the shared title asset in start and print/certificate forms. A failure to decode an existing file must not be mistaken for a missing-file fallback.

## Help: resolved loading policy

See HELP-MODAL-REVIEW.md. Source108 lacks pages10...16. Original import raises before ShowModal, and native help now reports failed import instead of substituting Russian.

## Number zero: source-defined recovery implemented

Source126 lacks nu/nu0.png. Used by Numbers Practice. The destination image import loads a temporary image before modifying the existing bitmap, but the caller can already have updated other image slots. Exact partial-update/error recovery still needs inspection; the course-title fallback rule must not be applied to this path.

### Number-zero caller trace

NumbersPractice DIBButtonClick 005178d0 first disables sequencing via 004e8dbc, assigns the selected number at +0x440, then calls 005175c4 only when the number changed. 005175c4 imports target label (slot2), source label (slot1), then picture (slot3), and only after those imports enables their visibility. Therefore missing source126/nu/nu0.png raises after target-label replacement, retaining the old source/picture and their existing visibility; the subsequent audio call in DIBButtonClick is not reached. A second click on the same number bypasses the import and reaches audio playback. Native selectPractice currently updates all assets on every selection and substitutes Russian for the missing label. An exact correction must cover this partial state and repeated-click behavior together.

### Native correction and checks (2026-11-20)

Numbers Practice now imports the target label before validating/importing the source label. A failed source import reports its original path, retains prior source/picture assets and visibility, and returns before narration. An unchanged selection skips imports, matching 005178d0, so a repeated zero can be pronounced after the failure. The offscreen diagnostic exercised source126's actual missing file after selecting one, repeated-zero live audio, recovery to one, and initially hidden content. All checks passed. This reproduces the traced error path; the platform-specific exception suffix and error-dialog appearance remain unverified.
