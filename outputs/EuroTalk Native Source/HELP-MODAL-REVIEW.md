# Original help presentation

Recovered THelpDlg has BorderStyle=bsNone, Position=poScreenCenter, ClientWidth=455, ClientHeight=381. Content is at (61,71), size 334x251; close button at (205,326), size 48x50.

Help entry 004e909c loads the selected source-language help image and invokes virtual slot +0xec. The recovered VMT is 004e8ecc; its slot contains 0047e2ec. That routine runs the modal message loop until the form's field +0x24c becomes nonzero. Exit handler 004e9090 sets that field to 1. The helper does not explicitly pause audio or the game state machine.

The native help previously used an attached macOS sheet. It now opens the original-sized borderless panel centred on the full frame of the game window's screen, using a modal loop. Entering the loop from a run-loop timer preserves dispatch-based animation callbacks; entering it from a main dispatch block prevented nested queued callbacks in the first diagnostic and was replaced. Document sheets retain their existing presentation.

This source trace verifies geometry and modality, not every original audio/timer interaction. A focused native diagnostic checks the actual modal loop, queued callback progress, close-button action and unchanged game question/score. A side-by-side Windows runtime comparison remains outstanding.
