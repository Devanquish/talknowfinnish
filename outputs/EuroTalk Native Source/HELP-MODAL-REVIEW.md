# Original help presentation

Recovered THelpDlg has BorderStyle=bsNone, Position=poScreenCenter, ClientWidth=455, ClientHeight=381. Content is at (61,71), size 334x251; close button at (205,326), size 48x50.

Help entry 004e909c loads the selected source-language help image and invokes virtual slot +0xec. The recovered VMT is 004e8ecc; its slot contains 0047e2ec. That routine runs the modal message loop until the form's field +0x24c becomes nonzero. Exit handler 004e9090 sets that field to 1. The helper does not explicitly pause audio or the game state machine.

The native help previously used an attached macOS sheet. It now opens the original-sized borderless panel centred on the full frame of the game window's screen, using a modal loop. Entering the loop from a run-loop timer preserves dispatch-based animation callbacks; entering it from a main dispatch block prevented nested queued callbacks in the first diagnostic and was replaced. Document sheets retain their existing presentation.

This source trace verifies geometry and modality, not every original audio/timer interaction. A focused native diagnostic checks the actual modal loop, queued callback progress, close-button action and unchanged game question/score. A side-by-side Windows runtime comparison remains outstanding.

## Missing localized help images

004e909c calls import helper 004e1de0 before invoking ShowModal. Import helper 00499d00 creates a temporary picture and loads it via 0042db8c before changing the destination bitmap; its exception path raises `Import of %s failed. %s`. Thus a failed help import does not reach the modal-show call. Native help now disables the generic Russian fallback and reports the failed source path without displaying a substitute page. The test uses all seven actually missing pages 10...16 in source108, verifies page17 still loads, then verifies Russian page10 and the working modal close path. Exact platform-specific exception suffix and application error-dialog appearance remain unverified. Generic non-help missing-image recovery is still outstanding.

## Practice help sequencing

All eight recovered Practice help handlers (Words is shared with Phrases) call 004e8dbc(form,0) before opening help: Food004e9d00, Words004fe3b4, Body0051452c, Countries0051559c, Colours00517088, Numbers00517980, Time005196b4, Shopping00520824. Helper004e8dbc changes the sequential flag and repeat-button image index (3 off / 5 on), without calling the audio-stop helper004e8358. Native showHelp now turns off sequential advance on Practice screens while leaving current audio untouched.
