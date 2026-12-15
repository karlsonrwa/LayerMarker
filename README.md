# layer_marker

A SKILL add-on for Allegro PCB Editor that places a layer order marker on a
multilayer board: the digit N in copper on the N-th conductor layer of the
cross-section, the digits standing in a row. Seen together (by X-ray, against
the light, or the two outer ones by eye) they show that the layers of the
built board are in the right order.

**What it draws.** The digits 1..N in the ESKD stroke font (GOST 2.304,
type B), one per conductor layer, TOP first. Around them, a rounded shape on
`ROUTE KEEPOUT/ALL`, so that nothing is routed into the marker and dynamic
shapes void around it, and two soldermask openings, top and bottom, inside
that keepout. All of it is one group, `LMARK<N>`, moved and deleted as one.

**Use.** Add one line to `allegro.ilinit`:

    load("C:\\path\\to\\layer_marker.il")

Then choose Add > Layer Marker, or type `add_layer_marker`. Set Height, Width
and Rotate in the Options pane; the preview follows the cursor. Click to
place a marker; the right-click menu has Done, Oops and Cancel. The sizes of
the keepout and the openings are at the top of the file; each load sets them
back to the values there. After an edit, this in the command line loads the
file again:

    skill load("C:\\path\\to\\layer_marker.il")

Write decimals with a point: `0,25` is read as 0, without a word. After an
edit, look at the console. A value that does not evaluate stops the load of
the file at its line, and the console names the line. A parenthesis left open
inside a call, as in `max( 0.25`, does not stop it: the rest of the file runs,
the banner still says loaded, and that value keeps the one it had before (none
after a start of Allegro). The console then shows an error of that call and
"error while loading file" with the last line of the file; only a warning of
the reader names the line of the parenthesis. Either way the rest of
`allegro.ilinit` still runs. A closing quote missing after a string value
does not stop the load either: the reader ends the string at the end of its
line (the console says "string terminated by end-of-line" and names the
line), so the value takes in the comment after it. The command then refuses
to start and the console names the setting; so it does for a class the
design has no layers of, as a misspelt `LM_EtchClass`, and for a blank at
either end of the class.

**Not supported.** Negative-artwork planes, designs with more than one
stackup (rigid-flex) and a cross-section without conductor layers: the
command refuses and says why in the console. A marker that does not fit
inside the design extents is not placed. Allegro reports keepout DRC errors
on the marker's own copper; waive them.

The digit programs and the pen interpreter that draws them come from
Alexander Akulin's `addeskd.il` (Copyright (C) 2012-2020 PCB SOFT), whose
licence reads "Free use and free modification. No support."; the rest is
under the MIT licence.

Tested without a window in Allegro 24.1 and 25.1. Not affiliated with
Cadence.
