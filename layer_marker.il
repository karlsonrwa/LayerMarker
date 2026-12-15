; layer_marker.il   version 1.4, 15.12.2026
;
; Authors: Karlson_RWA and Claude
; SPDX-License-Identifier: MIT
; The licence text is the LICENSE file of the repository.
;
; The digit programs (_LMDigitProgram) and the pen interpreter that draws them
; (_LMGlyph) come from Alexander Akulin's addeskd.il (Copyright (C) 2012-2020
; PCB SOFT), whose licence reads "Free use and free modification. No support."
; The programs are his as they are. The interpreter keeps only the pen commands
; the digits use; that it joins each pen-down run into one path (_LMPathLine,
; _LMPathArc) is ours. Everything else is under the MIT licence.
;
; A layer order marker for Allegro PCB Editor. The command ADD_LAYER_MARKER
; (Add - Layer Marker) draws the digit N in copper on the N-th conductor layer
; of the cross-section, TOP first, the digits standing in a row as one string
; in the ESKD stroke font (GOST 2.304, type B). Seen together - by X-ray,
; against the light, or the two outer ones by eye - they show that the layers
; of the built board are in the right order.
;
; Around the digits: a filled shape on ROUTE KEEPOUT/ALL, so that nothing is
; routed into the marker and dynamic shapes void around it, and inside it two
; soldermask openings, top and bottom, LM_MaskInset smaller on every side, so
; that misregistered layers never uncover foreign copper. The three shapes have
; rounded corners with shared centres. All of it is one group, LMARK<N>, moved
; and deleted as one (Find filter: Groups). The sizes are in the GEOMETRY block
; below.
;
; Install: one line in allegro.ilinit,
;     load("C:\\path\\to\\layer_marker.il")
; and after an edit the same in the Allegro command line reloads the file:
;     skill load("C:\\path\\to\\layer_marker.il")
; A value of yours in GEOMETRY that does not evaluate stops the load of the
; file at its line, and the console names the file and the line. A parenthesis
; left open inside a call, as in max( 0.25, does not stop it: the rest of the
; file runs as the call's arguments, the banner still says loaded, and the
; value keeps the one it had before the load - none after a start of Allegro.
; The console then shows an error of that call and "error while loading file"
; with the last line of the file; only a warning of the reader names the line
; of the parenthesis. Either way the lines after the load line in
; allegro.ilinit still run (measured at the start of Allegro 24.1 and 25.1
; without a window).
; Use: Add - Layer Marker, or type add_layer_marker. The console lists the
; digit -> layer mapping. Set Height, Width and Rotate in the Options pane; the
; preview under the cursor shows the copper, the box around the digits and the
; outline of the keepout - the real footprint of the marker. Click to place.
; Right-click menu: Done; Oops - take back the last marker; Cancel - end and
; take back the last marker placed. The first marker or preview of a session
; can also print Allegro's own line "Loading apt_utils.cxt": the box of the
; digits is axlGeoGetBBox, which Allegro loads from that context at its first
; call (seen without a window in 24.1 and 25.1).
;
; Not supported - the command refuses and says why in the console:
;   - negative-artwork planes: there the digit would become clearance and the
;     keepout would void nothing, so the marker would lie about the stackup;
;   - designs with more than one stackup (rigid-flex): which stackup a marker
;     belongs to depends on where it is placed;
;   - a cross-section without conductor layers.
; A marker Allegro does not take whole - it refuses whatever lies beyond the
; edge of the design extents (Setup - Design Parameters - Extents), copper or
; keepout - is not placed at all, and the console says why. Allegro reports keepout DRC errors on the
; marker's own copper: that is by design, waive them.
;
; Tested without a window (allegro -nograph) in Allegro 24.1 and 25.1.
;
; History:
;   1.0  (15.12.2026) the standalone version of addlayermarker 1.6 of the
;        ESKD_TEXT repository.
;   1.1  (15.12.2026) after the first acceptance round: the box of the digits is
;        Allegro's axlGeoGetBBox, no function of its own (its first call in a
;        session prints Allegro's "Loading apt_utils.cxt"); the header writes
;        the reload as skill load(...) and says what an error in the file does,
;        and that a decimal comma is read without a word.
;   1.2  (15.12.2026) after the second acceptance round: the header and README
;        say what a parenthesis left open inside a call does; the comment on
;        Allegro's own lines for a refused marker no longer says "once a session".
;   1.3  (15.12.2026) after the third acceptance round: that comment gives no
;        count of those lines (1.2 still said a few for each refused marker,
;        while two markers refused for their keepout got one line between them);
;        the header and README name the errors the console shows for a
;        parenthesis left open, and the header says Allegro refuses whatever of
;        a marker lies beyond the edge, not only its copper.
;   1.4  (15.12.2026) the string settings are checked at the start of the
;        command, and the console names the setting: a value that took in its
;        comment (its closing quote is missing), a class in LM_EtchClass the
;        design has no layers of, a blank at either end of the class. 1.3 drew
;        on, and Allegro refused every marker - with a question about the edge
;        of the extents for the class, with a group it could not create for the
;        prefix. The header and README say what a missing closing quote does.

; ==================== GEOMETRY (design units, mm on a metric board) ====================
; Plain assignments: they are re-applied on every load, so edit / reload / re-run. One value
; can also be set from the command line:   skill LM_CornerRadius = 0.3
; A decimal point, never a comma: LM_KeepoutGap = 0,25 sets 0, and nothing is printed
; (measured in 24.1 and 25.1).
; A closing quote missing after a string value does not stop the load either: the reader
; ends the string at the end of its line and says so after the banner ("W- *WARNING*
; (Parser): string terminated by end-of-line", the line named just above), so the value
; takes in the comment after it. The command then refuses to start and the console names
; the setting; so it does for a class the design has no layers of (a misspelt one) and for
; a blank at either end of the class (measured in 24.1 and 25.1).
; The three boxes are nested: text copper -> keepout -> mask opening. The KEEPOUT is the
; outer one and the sizes hang off it; the openings are stepped back INSIDE it.
LM_KeepoutGap    = 0.25		; copper edge of the text -> edge of the ROUTE KEEPOUT shape;
							; raise it and everything grows outwards
LM_MaskInset     = 0.05		; the soldermask opening is this much SMALLER than the keepout
							; on every side, so it never reaches past the copper-free zone
							; the keepout guarantees (the margin for misregistration). The
							; text-to-opening clearance is LM_KeepoutGap - LM_MaskInset.
LM_CornerRadius  = 0.25		; corner radius of the ROUTE KEEPOUT shape. The openings are its
							; inward offset by LM_MaskInset, which keeps the corner centres
							; and shrinks the radius by the same amount (_LMMaskRadius);
							; with LM_MaskInset >= LM_CornerRadius their corners are square
LM_EtchClass     = "ETCH"			; class of the digits; each digit's subclass comes from
									; the cross-section
LM_MaskTopLayer  = "BOARD GEOMETRY/SOLDERMASK_TOP"
LM_MaskBotLayer  = "BOARD GEOMETRY/SOLDERMASK_BOTTOM"
LM_KeepoutLayer  = "ROUTE KEEPOUT/ALL"
LM_GroupPrefix   = "LMARK"			; group names: LMARK1, LMARK2, ...
; Starting values of the Options pane
LM_DefHeight     = 3.0		; text height
LM_DefWidth      = 0.2		; pen width
LM_DefRotate     = 0.0		; degrees
; Mouse preview
LM_ShowBBox      = t		; the box around the digits (their copper extents)
LM_ShowOutline   = t		; the outline of the route keepout, the outermost shape
; ======================================================================================

; ==================== OPTIONS PANE LAYOUT ====================
; Form units: x grows right, y down.
LM_UI_boxX      = 1			; group box left edge
LM_UI_boxW      = 28		; group box width
LM_UI_labelX    = 3			; labels ("Height:", ...)
LM_UI_fieldX    = 10		; where every field starts
LM_UI_fieldW    = 8			; the fields' own width; past 8 Allegro hardly widens them. No
							; FSIZE line: in the Options pane it makes a field three times
							; as tall
LM_UI_unitsX    = 20		; the mm / deg column
LM_UI_rowStep   = 2			; rows between controls
LM_UI_boxPadTop = 1			; rows between the box title and its first control
; A group box declared at (gy h) ends at gy + h - 2, so a box whose contents reach gy + N
; needs h = N + LM_UI_boxSlack to keep a row of padding.
LM_UI_boxSlack  = 3
LM_UI_formW     = 44		; PORT width
; ============================================================

  defvar( LM_TextHeight,	LM_DefHeight)
  defvar( LM_PenWidth,		LM_DefWidth)
  defvar( LM_Rotate,		LM_DefRotate)
  defvar( LM_formID,		nil)
  defvar( LM_layers,		nil)		; etch subclass names, stackup order, of this run
  defvar( LM_id,			nil)		; group of the last marker placed
  defvar( LM_placed,		nil)		; markers placed by THIS invocation, newest first (Oops)
  defvar( LM_Cancel,		nil)
  LM_ScriptVersion = "1.4"		; plain assignment: a reload reports the version it loaded

defvar( LM_CommandName1, "ADD_LAYER_MARKER")
defvar( LM_CommandVisible1, "Layer Marker")

/****************************************************************/
/***** Allegro, the menu ****************************************/
/****************************************************************/
; One line on load when this Allegro is not one the tool was tested in. The list holds
; numbers, as axlVersion( 'version) returns them (24.1, 25.1).
procedure( _LMCheckAllegro( t_tool l_tested)
	let( (v)
		v = axlVersion( 'version)
		if( exists( x l_tested numberp( v) && (abs( v - x) < 0.001))
		then t
		else
			printf( "!WARNING - %s was tested in Allegro %s; this is %L.\n" t_tool
				buildString( foreach( mapcar x l_tested sprintf( nil "%g" x)) ", ") v)
			nil
		)
	)
)

; Is a menu item already there? By its command, which is what axlUIMenuFind's second
; argument means per the docs, then by the label it shows ('displayText). Either lookup
; may raise when there is no menu.
procedure( _LMMenuFound( t_command t_label)
	let( (found)
		found = nil
		errset( found = axlUIMenuFind( nil t_command))
		unless( found
			errset( found = axlUIMenuFind( nil t_label 'displayText))
		)
		found && t
	)
)

; Insert items - a list of (label command) - just above the item that runs t_anchor (a
; stock command such as "add text"), unless the first of them is already in the menu: a
; reload must not add the items again. Returns t when it inserted.
procedure( _LMMenuInsertOnce( t_anchor l_items)
	prog( (q)
		when( _LMMenuFound( cadr( car( l_items)) car( car( l_items)))  return( nil))
		q = nil
		errset( q = axlUIMenuFind( nil t_anchor))
		unless( q  return( nil))
		foreach( it l_items
			axlUIMenuInsert( q car( it) cadr( it))
		)
		return( t)
	)
)

; The menu item: above the stock "Text" item of Add, once. Also the 'menu trigger, so the
; item comes back after a menu reload.
procedure( LM_menuTrig1( t_menufile)
	_LMMenuInsertOnce( "add text" list( list( LM_CommandVisible1 LM_CommandName1)))
)

/****************************************************************/
/***** Groups and paths *****************************************/
/****************************************************************/
; The group of that name (any case), or nil - asked of the database each time, through
; axlSelectByName, which sees a group created a moment ago (axlDBGetDesign()->groups,
; once read inside a transaction, does not). It also SELECTS what it finds, so the select
; set is put back as it was.
procedure( _LMGroupFind( t_name)
	let( (old r)
		old = axlGetSelSet()
		r = car( errset( axlSelectByName( "GROUP" t_name)))
		axlClearSelSet()
		when( old  axlAddSelectObject( old))
		car( r)
	)
)

; The first free "<prefix><N>", N = 1, 2, ... A name in use makes axlDBCreateGroup fail
; and the objects would stay ungrouped; every candidate is asked of the database.
procedure( _LMGroupFreeName( t_prefix)
	prog( (nm)
		for( i 1 100000
			nm = sprintf( nil "%s%d" t_prefix i)
			unless( _LMGroupFind( nm)  return( nm))
		)
		return( strcat( t_prefix "_" symbolToString( gensym())))
	)
)

; A new empty generic group under a free name, or nil with a warning.
procedure( _LMGroupCreate( t_prefix)
	let( (nm grp)
		nm = _LMGroupFreeName( t_prefix)
		grp = axlDBCreateGroup( nm "generic" nil)
		unless( grp
			printf( "!WARNING - could not create group '%s'.\n" nm)
		)
		grp
	)
)

; Delete a group's members and disband it, each step under errset: half a group is
; still worth cleaning up.
procedure( _LMGroupDelete( o_group)
	when( o_group
		errset( axlDeleteObject( o_group->groupMembers))
		errset( axlDBDisbandGroup( o_group))
	)
	t
)

; One path on a layer, added to a group (nil = no group). Returns the new objects, or nil
; when Allegro refused the path: it does that beyond the edge of the design extents, and
; copper may end on the edge (where the extents start at x 0, a path 0.2 wide from x 0.1
; is made, one 0.3 wide is refused). Without a window Allegro also prints lines of its own
; for what it refused - "E- (SPMHA1-68): Line segments are outside of the extents." for
; lines, "E- (SPMHA1-66): Arc segment is outside of the extents." for arcs - but not one
; for each refused object or marker: two markers whose keepout crossed the edge got one
; line between them. The tool's own warning comes with each refused marker (measured in
; 24.1 and 25.1).
procedure( _LMCreatePath( r_path t_layer o_group)
	let( (r)
		r = axlDBCreatePath( r_path t_layer 'line)
		when( r && car( r) && o_group
			axlDBAddGroupObjects( o_group car( r))
		)
		r && car( r)
	)
)

/****************************************************************/
/***** Geometry *************************************************/
/****************************************************************/
; A local point (x y), measured from base in the un-rotated frame -> absolute.
procedure( _LMLocalPt( x y base rot)
	axlGeoRotatePt( rot (xCoord( base) + x):(yCoord( base) + y) base nil)
)

; A closed rectangle (x0 y0)-(x1 y1) with corners rounded by r, in the local frame of base
; turned by rot, as a path of width 0 running counter-clockwise. The corner arcs are built
; from their centres, exact by construction. r is clamped to half the smaller side; r = 0
; gives a plain rectangle.
procedure( _LMRoundRectPath( x0 y0 x1 y1 r base rot)
	let( (p)
		when( r > (x1 - x0)/2.0  r = (x1 - x0)/2.0)
		when( r > (y1 - y0)/2.0  r = (y1 - y0)/2.0)
		when( r < 0.0  r = 0.0)
		if( r <= 0.0
		then
			p = axlPathStart( list( _LMLocalPt( x0 y0 base rot)
									_LMLocalPt( x1 y0 base rot)
									_LMLocalPt( x1 y1 base rot)
									_LMLocalPt( x0 y1 base rot)
									_LMLocalPt( x0 y0 base rot)) 0.0)
		else
			p = axlPathStart( list( _LMLocalPt( x0 + r  y0  base rot)) 0.0)
			axlPathLine(		p nil _LMLocalPt( x1 - r  y0      base rot))
			axlPathArcCenter(	p nil _LMLocalPt( x1      y0 + r  base rot) nil _LMLocalPt( x1 - r  y0 + r  base rot))
			axlPathLine(		p nil _LMLocalPt( x1      y1 - r  base rot))
			axlPathArcCenter(	p nil _LMLocalPt( x1 - r  y1      base rot) nil _LMLocalPt( x1 - r  y1 - r  base rot))
			axlPathLine(		p nil _LMLocalPt( x0 + r  y1      base rot))
			axlPathArcCenter(	p nil _LMLocalPt( x0      y1 - r  base rot) nil _LMLocalPt( x0 + r  y1 - r  base rot))
			axlPathLine(		p nil _LMLocalPt( x0      y0 + r  base rot))
			axlPathArcCenter(	p nil _LMLocalPt( x0 + r  y0      base rot) nil _LMLocalPt( x0 + r  y0 + r  base rot))
		)
		p
	)
)

/****************************************************************/
/***** The digits: the ESKD stroke font, codes 48..57 ***********/
/****************************************************************/
; Font units: the nominal height of the text is 40 units. A digit's ink spans 2..38 of
; them; the pen adds half its width around the ink.
;
; The ink box and the advance of each digit, in font units: (xmin xmax ymin ymax advance),
; measured from the programs themselves (pen commands fully interpreted, arcs included).
procedure( _LMDigitMetrics( code)
	caseq( code
		(48 (list 5.97 22.03 1.98 38.02 28.00))
		(49 (list 6.00 14.00 2.00 38.00 20.00))
		(50 (list 6.00 22.01 2.00 38.00 28.00))
		(51 (list 6.00 22.00 2.00 38.00 28.00))
		(52 (list 6.00 26.00 2.00 38.00 32.00))
		(53 (list 6.00 22.00 2.00 38.00 28.00))
		(54 (list 6.00 22.06 2.00 38.00 28.00))
		(55 (list 6.00 22.00 2.00 38.00 28.00))
		(56 (list 6.00 22.00 2.00 38.00 28.00))
		(57 (list 6.15 22.15 2.00 38.02 28.15))
	)
)

; The pen programs of the digits, Akulin's, as they are. The commands they use:
; 1 pen down, 2 pen up, 3 n / 4 n the numbers after it are divided / multiplied by n,
; 5 / 6 push / pop the pen position, 8 move dX dY, 10 arc R 0xSN (S the starting octant,
; N the number of octants, 0 a full circle, minus clockwise), 11 arc with shifted ends,
; 12 arc dX dY h, 13 a sequence of arcs dX dY h ... 0 0; a number above 15 is a short
; move: the high nibble the length, the low one the direction.
procedure( _LMDigitProgram( code)
  caseq( code

; *48 25 0 DIGIT ZERO
    (48 (list 2 8 10 4 1 13 0 32 -32 8 0 -64 0 -32 -32 -8 0 -64 0 0 2 8 18 -4 0))

; *49 14 1 DIGIT ONE
    (49 (list 2 8 14 2 1 8 0 36 0x8A 2 8 14 -30 0))

; *50 32 2 DIGIT TWO
    (50 (list 2 8 6 32 1 12 8 6 -43 3 10 12 68 -122 -75 4 2 8 -74 -119 4 10 3 2 8 16 0 2 8 6
 -2 0))

; *51 25 3 DIGIT THREE
    (51 (list 2 8 6 38 1 0x80 10 8 -0x24 5 0x48 6 10 8 -0x22 0x4C 10 8 -0x02 0x88 2 8 22 -2 0))

; *52 24 4 DIGIT FOUR
    (52 (list 2 8 14 38 1 8 -8 -28 8 20 0 2 8 -6 8 1 8 0 -16 2 8 12 -2 0))

; *53 23 5 DIGIT FIVE
    (53 (list 2 8 6 2 1 0x80 10 8 0x62 0x44 10 8 0x02 0x88 8 0 16 0xE0 2 8 8 -38 0))

; *54 25 6 DIGIT SIX
    (54 (list 2 8 18 38 1 12 -12 -16 38 0xCC 12 16 0 127 0x44 12 -8 8 63 0x88 2 8 22 -22 0))

; *55 17 7 DIGIT SEVEN
    (55 (list 2 8 14 2 1 8 8 36 8 -16 0 0x4C 2 8 22 -34 0))

; *56 24 8 DIGIT EIGHT
    (56 (list 2 8 14 22 1 10 8 0x60 2 0x8A 1 10 8 -0x44 0x4C 10 8 -0x04 0x44 2 8 22 -14 0))

; *57 25 9 DIGIT NINE
    (57 (list 2  8 10 2 1     11 108 0 0 18 0x62    0xB4    10 8 0x04   0x4C   10 8 0x42  
  0x80 2    8 6 -18 0))
  )
)

; Stroke stitching: extend the open path instead of starting a new one per segment, so a
; continuous pen-down run becomes ONE connected path. 'cur' is the open path (nil = none
; yet); returns the (possibly new) open path.
procedure( _LMPathLine( cur txy1 txy2 width )
	unless( cur  cur = axlPathStart( list( txy1 ) ) )
	axlPathLine( cur width txy2 )
	cur
)
procedure( _LMPathArc( cur txy1 txy2 width cw big r )
	unless( cur  cur = axlPathStart( list( txy1 ) ) )
	axlPathArcRadius( cur width txy2 cw big r )
	cur
)

; The pen interpreter (Akulin's), kept to the commands of the digit programs: no sub-glyph
; (7), no move sequence (9), no mirror, the scale divisor starting at 1. A command kept is
; kept whole: 10 knows all eight octants, though the digits start and end their arcs on the
; even ones only. code: the digit;
; text_XY0: its origin (absolute); size: the text height; rot: degrees; width: the path
; width. Returns (paths endPoint).
procedure( _LMGlyph( code text_XY0 size rot width)
    let( (char_graphics TXY1 TXY2 Xscale Yscale path_list
          (font_upper 40) (stage 0) (scale_coef 1.0)
	    (X1 0.0) (X2 0.0) (Y1 0.0) (Y2 0.0) 		; local XY of line segment
	    (cmd_pen 1)
		(stack_X nil)  (stack_Y nil) (cur_path nil)
 	    clock_wise (Arc_H 0.0) (Arc_L 0.0) ( Arc_R 0.0) (Move_Value 0.0) (Move_Dir 0)
	    (Arc_OctStart 0.0) ( Arc_OctNum 0.0) ( Arc_CenterX 0.0) ( Arc_CenterY 0.0) Arc_BIG  (Arc_Finish 0.0)
	    (Shift_Start 0.0) (Shift_End 0.0) )

	Xscale = size/float(font_upper)
	Yscale = Xscale		; should depend on text block width parameter
	path_list = nil		; will contain the whole graphics of character

      ; take the graphical description of character from the library
      char_graphics = _LMDigitProgram( code)
      if( char_graphics
	foreach( graph_cmd  char_graphics
	  caseq( stage
	  (0 				; read the command
	    if( graph_cmd <=15
	    then
	      caseq( graph_cmd
		(1
			cmd_pen=1	; pen down
		)
		(2
			cmd_pen=2	; pen up
			when( cur_path  path_list = cons( cur_path, path_list)  cur_path = nil )	; flush stitched stroke
		)
		(3
			stage=3	; scale coef to divide by
		)
		(4
			stage=4	; scale coef to multiply by
		)
		(5
			stack_X = cons( X1, stack_X)		;save current XY in stack
			stack_Y = cons( Y1, stack_Y)
			stage=0
		)
		(6
			when( cur_path  path_list = cons( cur_path, path_list)  cur_path = nil )	; flush before position jump
			X1 = car( stack_X)		; restore current XY from stack
			Y1 = car( stack_Y)
			stack_X = cdr( stack_X)
			stack_Y = cdr( stack_Y)
			stage=0
		)
		(8
			stage=8	; move with dX dY
		)
		(10
			stage=10	; arc R 0xSN
		)
		(11
			stage=11	; arc
		)
		(12
			stage=12	; arc with dX dY h
		)
		(13
			stage=13	; sequence of arcs with dX dY h, ..., 0,0
		)
		)	; graph_cmd
	    else
		Move_Dir = graph_cmd & 0x0F
		Move_Value = (graph_cmd & 0xF0)/16 / scale_coef
		caseq( Move_Dir
		( (0 2 14)
			X2 = X1+Move_Value
		)
		( (6 8 10)
			X2 = X1-Move_Value
		))
		caseq( Move_Dir
		( (2 4 6)
			Y2 = Y1+Move_Value
		)
		( (10 12 14)
			Y2 = Y1-Move_Value
		))

		TXY1 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X1)*Xscale : yCoord(text_XY0)+float(Y1)*Yscale text_XY0 nil)
		TXY2 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X2)*Xscale : yCoord(text_XY0)+float(Y2)*Yscale text_XY0 nil)

		when( cmd_pen==1
			cur_path = _LMPathLine( cur_path, TXY1, TXY2, width )
		)
		X1 = X2
		Y1 = Y2
	    )		; graph_cmd > 15
	  )		; (0
	  (3
		scale_coef = scale_coef*graph_cmd
		stage=0
	  )
	  (4
		scale_coef = scale_coef/graph_cmd
		stage=0
	  )
	  (8 					; dX parameter of dX dY
		X2 = X1+graph_cmd/scale_coef
		stage=81
	  )
	  (81					; dY parameter of dX dY
		Y2 = Y1+graph_cmd/scale_coef
		stage=0
		TXY1 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X1)*Xscale : yCoord(text_XY0)+float(Y1)*Yscale text_XY0 nil)
		TXY2 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X2)*Xscale : yCoord(text_XY0)+float(Y2)*Yscale text_XY0 nil)

		; draw the lines according to the entered string characters
		when( cmd_pen==1
			cur_path = _LMPathLine( cur_path, TXY1, TXY2, width )
		)
		X1 = X2
		Y1 = Y2
	  )
; 10, radius, arc code: 0x... starting octant (0...7), number of octants (0 - a circle),
; minus - clockwise
	  (10					; arc R (-)0xSN
		Arc_R = graph_cmd/scale_coef
		stage=101
	  )
	  (101					; (-)0xSN
		stage=0
		if( graph_cmd<0
		then
			clock_wise = t			; minus - clockwise arc
			graph_cmd = abs( graph_cmd)
		else
			clock_wise = nil
		)
		Arc_OctNum = graph_cmd & 0x0F		; N
		if( Arc_OctNum == 0
		then
			Arc_OctNum = 8		; N=0 - full circle
		)
		Arc_OctStart = (graph_cmd & 0xF0)/16	; S

		caseq( Arc_OctStart
		( 0
		  Arc_CenterX = X1-Arc_R
		  Arc_CenterY = Y1
		)
		( 1
		  Arc_CenterX = X1-0.707*Arc_R
		  Arc_CenterY = Y1-0.707*Arc_R
		)
		( 2
		  Arc_CenterX = X1
		  Arc_CenterY = Y1-Arc_R
		)
		( 3
		  Arc_CenterX = X1+0.707*Arc_R
		  Arc_CenterY = Y1-0.707*Arc_R
		)
		( 4
		  Arc_CenterX = X1+Arc_R
		  Arc_CenterY = Y1
		)
		( 5
		  Arc_CenterX = X1+0.707*Arc_R
		  Arc_CenterY = Y1+0.707*Arc_R
		)
		( 6
		  Arc_CenterX = X1
		  Arc_CenterY = Y1+Arc_R
		)
		( 7
		  Arc_CenterX = X1-0.707*Arc_R
		  Arc_CenterY = Y1+0.707*Arc_R
		)
		) ; Arc_Start

		Arc_BIG = (Arc_OctNum > 4)		; ? I'm not sure: >4 or >=4?

		if( clock_wise
		then
			Arc_OctNum = (-Arc_OctNum)	; clockwise direction is negative angle
		)
		Arc_Finish = 0x7 & (Arc_OctStart+Arc_OctNum)		; normalize the octant number by 7

		caseq( Arc_Finish
		( 0
		  X2 = Arc_CenterX+Arc_R
		  Y2 = Arc_CenterY
		)
		( 1
		  X2 = Arc_CenterX+0.707*Arc_R
		  Y2 = Arc_CenterY+0.707*Arc_R
		)
		( 2
		  X2 = Arc_CenterX
		  Y2 = Arc_CenterY+Arc_R
		)
		( 3
		  X2 = Arc_CenterX-0.707*Arc_R
		  Y2 = Arc_CenterY+0.707*Arc_R
		)
		( 4
		  X2 = Arc_CenterX-Arc_R
		  Y2 = Arc_CenterY
		)
		( 5
		  X2 = Arc_CenterX-0.707*Arc_R
		  Y2 = Arc_CenterY-0.707*Arc_R
		)
		( 6
		  X2 = Arc_CenterX
		  Y2 = Arc_CenterY-Arc_R
		)
		( 7
		  X2 = Arc_CenterX+0.707*Arc_R
		  Y2 = Arc_CenterY-0.707*Arc_R
		)
		) ; Arc_Finish

		TXY1 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X1)*Xscale : yCoord(text_XY0)+float(Y1)*Yscale text_XY0 nil)
		TXY2 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X2)*Xscale : yCoord(text_XY0)+float(Y2)*Yscale text_XY0 nil)

		Arc_R = Arc_R*size/font_upper 		; we suppose that Xscale == Yscale, and we draw circle, not oval
		when( cmd_pen==1
		    if( ( (Arc_OctNum == 8) || (Arc_OctNum == (-8) ) )
		    then
			  TXY1 = axlGeoRotatePt( rot xCoord(text_XY0)+float(Arc_CenterX)*Xscale : yCoord(text_XY0)+float(Arc_CenterY)*Yscale text_XY0 nil)
			  when( cur_path  path_list = cons( cur_path, path_list)  cur_path = nil )
			  path_list = cons( axlPathStartCircle( (list TXY1 Arc_R), width), path_list)
		    else
			  cur_path = _LMPathArc( cur_path, TXY1, TXY2, width, clock_wise, Arc_BIG, Arc_R )
		    )
		)
		X1 = X2
		Y1 = Y2
	  )
; 11, shift of start, of end, hundreds of the radius, its tens and ones, arc code:
; - the shift of the start: from the start of the previous octant to the arc's start, in
;   degrees / 45 * 256; the shift of the end: the same, to the last octant crossed;
; - R = 325: hundreds 3, the rest 25; R = 75: 0 and 75.
; 11,(108,0,0,18,062): start shifted by 108/256*45 degrees, end not, R = 18, arc code 062
; (6th octant, 2 octants)
	  (11					; arc Shift_Start Shift_End Rad_100 Rad_001 Arc_Code
		Shift_Start = float( graph_cmd)/256.*45./180*3.1415	; in degrees -> in Radian
		stage=111
	  )
	  (111					; Shift_End
		Shift_End = float( graph_cmd)/256.*45./180*3.1415	; in degrees -> in Radian
		stage=112
	  )
	  (112					; Rad_100 Rad_001 Arc_Code
		Arc_R = graph_cmd*100/scale_coef
		stage=113
	  )
	  (113					; Rad_001 Arc_Code
		Arc_R = Arc_R+graph_cmd/scale_coef
		stage=114
	  )
	  (114					; 0xSN
		stage=0
		if( graph_cmd<0
		then
			clock_wise = t			; minus - clockwise arc
			graph_cmd = abs( graph_cmd)
		else
			clock_wise = nil
		)
		Arc_OctNum = graph_cmd & 0x0F		; N
		if( Arc_OctNum == 0
		then
			Arc_OctNum = 8		; N=0 - full circle
		)
		Arc_OctStart = (graph_cmd & 0xF0)/16	; S

; may be, if arc is clockwise, we should subtract Shift_Start
		  Arc_CenterX = X1-Arc_R*cos(Arc_OctStart*3.1415/4+Shift_Start)
		  Arc_CenterY = Y1-Arc_R*sin(Arc_OctStart*3.1415/4+Shift_Start)

		Arc_BIG = (Arc_OctNum > 4)		; ? I'm not sure: >4 or >=4?

		if( clock_wise
		then
			Arc_OctNum = (-Arc_OctNum)	; clockwise direction is negative angle
		)
		Arc_Finish = 0x7 & (Arc_OctStart+Arc_OctNum)		; normalize the octant number by 7

; may be if arc is clockwise we need to subtract  Shift_End
		  X2 = Arc_CenterX+Arc_R*cos(Arc_Finish*3.1415/4+Shift_End)
		  Y2 = Arc_CenterY+Arc_R*sin(Arc_Finish*3.1415/4+Shift_End)

		TXY1 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X1)*Xscale : yCoord(text_XY0)+float(Y1)*Yscale text_XY0 nil)
		TXY2 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X2)*Xscale : yCoord(text_XY0)+float(Y2)*Yscale text_XY0 nil)

		Arc_R = Arc_R*size/font_upper
		if( cmd_pen==1
		  then
		    if( ( (Arc_OctNum == 8) || (Arc_OctNum == (-8) ) )
		    then
			  TXY1 = axlGeoRotatePt( rot xCoord(text_XY0)+float(Arc_CenterX)*Xscale : yCoord(text_XY0)+float(Arc_CenterY)*Yscale text_XY0 nil)
			  when( cur_path  path_list = cons( cur_path, path_list)  cur_path = nil )
			  path_list = cons( axlPathStartCircle( (list TXY1 Arc_R), width), path_list)
		    else
			  cur_path = _LMPathArc( cur_path, TXY1, TXY2, width, clock_wise, Arc_BIG, Arc_R )
		    )
		)
		X1 = X2
		Y1 = Y2

	  )
	  (12					; arc dX of dX dY h
		X2 = X1+graph_cmd/scale_coef
		stage=121
	  )
	  (121				; arc dY of dX dY h
		Y2 = Y1+graph_cmd/scale_coef
		stage=122
	  )
	  (13					; arc dX of dX dY h in sequence
		X2 = X1+graph_cmd/scale_coef
		stage=131
	  )
	  (131				; arc dY of dX dY h
		Y2 = Y1+graph_cmd/scale_coef
		if( X1==X2 && Y1==Y2
		  then
			stage=0		; 0,0 - end of arc sequence
		  else
			stage=132
		)
	  )
	  (132				; arc h of dX dY h sequence
		stage=13			; sequence not finished

; The h is given as S=2 * H / L * 127
;  H = S*L/2/127
; we here don't manage the case if H > R (big arc: angle > 180)
		Arc_L = sqrt( float((X2-X1)**2 + (Y2-Y1)**2) )
		Arc_H = float(abs(graph_cmd ))*Arc_L/2/127
		clock_wise = (graph_cmd<0)
		Arc_R = ((Arc_L/2)**2/Arc_H + Arc_H)/2
		TXY1 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X1)*Xscale : yCoord(text_XY0)+float(Y1)*Yscale text_XY0 nil)
		TXY2 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X2)*Xscale : yCoord(text_XY0)+float(Y2)*Yscale text_XY0 nil)
		Arc_R = Arc_R*size/font_upper

		; draw the lines according to the entered string characters
		when( cmd_pen==1
			cur_path = _LMPathArc( cur_path, TXY1, TXY2, width, clock_wise, nil, Arc_R )
		)
		X1 = X2
		Y1 = Y2
	  )
	  (122				; arc h of dX dY h
		stage=0

; The h is given as S=2 * H / L * 127
;  H = S*L/2/127
; we here don't manage the case if H > R (big arc: angle > 180)
		Arc_L = sqrt( float((X2-X1)**2 + (Y2-Y1)**2) )
		Arc_H = float(abs(graph_cmd ))*Arc_L/2/127
		clock_wise = (graph_cmd<0)

		Arc_R = ((Arc_L/2)**2/Arc_H + Arc_H)/2
		TXY1 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X1)*Xscale : yCoord(text_XY0)+float(Y1)*Yscale text_XY0 nil)
		TXY2 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X2)*Xscale : yCoord(text_XY0)+float(Y2)*Yscale text_XY0 nil)
		Arc_R = Arc_R*size/font_upper

		; draw the lines according to the entered string characters
		when( cmd_pen==1
			cur_path = _LMPathArc( cur_path, TXY1, TXY2, width, clock_wise, nil, Arc_R )
		)
		X1 = X2
		Y1 = Y2
	  )
	  )	; stage
      ))	; graph_cmd
	text_XY0 = axlGeoRotatePt( rot xCoord(text_XY0)+float(X1)*Xscale : yCoord(text_XY0)+float(Y1)*Yscale text_XY0 nil)
	when( cur_path  path_list = cons( cur_path, path_list)  cur_path = nil )	; final flush
	list( path_list, text_XY0)
))

; Where each digit of 'text' goes, set straight from 'origin' at rot degrees, height size,
; spaced for the pen width pen. Each digit starts where the pen of the one before ended,
; less what the end has off the baseline (9 ends 0.0218 font units high); where two
; digits' ink would come closer than one pen width, the next one moves on by the
; difference. Returns (glyphs box): glyphs ((code origin rot) ...); box (minx maxx miny
; maxy) of the ink centrelines, un-rotated, from the origin - add pen/2 for the copper.
; The box is axlGeoGetBBox's of the corners of every digit's ink box, put in 1.6's order
; (minx maxx miny maxy); an empty text has none.
procedure( _LMLayout( text origin size pen rot)
	let( (codes k dir perp point s corners bb glyphs code nxt end dx dy off adv ia ib need extra)
		codes = foreach( mapcar c parseString( text "") charToInt( stringToSymbol( c)))
		k = size / 40.0
		dir = axlGeoRotatePt( rot 1.0:0.0 0.0:0.0 nil)
		perp = axlGeoRotatePt( rot 0.0:1.0 0.0:0.0 nil)
		point = origin
		s = 0.0
		corners = nil
		glyphs = nil
		while( codes
			code = car( codes)
			nxt = cadr( codes)
			glyphs = cons( list( code point rot) glyphs)
			end = cadr( _LMGlyph( code point size rot 0.0))
			dx = xCoord( end) - xCoord( point)
			dy = yCoord( end) - yCoord( point)
			off = dx*xCoord( perp) + dy*yCoord( perp)
			; on the line: the distance, as the font has always taken it; off it: the projection
			adv = if( abs( off) < 1.0e-9  axlDistance( point end)  dx*xCoord( dir) + dy*yCoord( dir))
			ia = _LMDigitMetrics( code)
			corners = cons( (s + car( ia)*k):(caddr( ia)*k) corners)
			corners = cons( (s + cadr( ia)*k):(cadddr( ia)*k) corners)
			point = (xCoord( end) - off*xCoord( perp)):(yCoord( end) - off*yCoord( perp))
			s = s + adv
			when( nxt
				ib = _LMDigitMetrics( nxt)
				need = pen + (cadr( ia) - car( ib))*k
				extra = if( need > adv  need - adv  0.0)
				when( extra > 0.0
					s = s + extra
					point = (xCoord( point) + extra*xCoord( dir)):(yCoord( point) + extra*yCoord( dir))
				)
			)
			codes = cdr( codes)
		)
		list( reverse( glyphs)
			when( corners
				bb = axlGeoGetBBox( corners)
				list( xCoord( car( bb)) xCoord( cadr( bb)) yCoord( car( bb)) yCoord( cadr( bb)))
			)
		)
	)
)

; The strokes of one placed digit - (code origin rot) as _LMLayout gives it - at pen width.
procedure( _LMGlyphPaths( glyph size width)
	car( _LMGlyph( car( glyph) cadr( glyph) size caddr( glyph) width))
)

/****************************************************************/
/***** The stackup **********************************************/
/****************************************************************/
procedure( _LMPosLess( a b )
	a->position < b->position
)

; The conductor layers of the cross-section, in stackup order (TOP .. BOTTOM), as xsection
; dbids. axlXSectionGet(nil 'all) is the only source that carries the ORDER - the ETCH class
; member list does not. 'position starts at 0 for the SURFACE (air) entry; dielectrics and
; masks have no 'conductor, so they drop out here. Plane layers ARE conductors and are
; numbered.
procedure( _LMEtchLayers()
	let( (xs res)
		xs = nil
		unless( errset( xs = axlXSectionGet( nil 'all))
			printf( "!ERROR: could not read the cross-section (axlXSectionGet failed).\n")
			xs = nil
		)
		when( xs
			res = setof( x xs  x->conductor && x->name)
			res = sort( res '_LMPosLess)
		)
		res
	)
)

; The design's stackups (nil when Allegro cannot say). A procedure of its own so a test can
; give _LMCheckDesign two of them.
procedure( _LMStackups()
	let( (stacks)
		errset( stacks = axlXSectionGet( nil 'stackups))
		stacks
	)
)

; Checks this script cannot cope with. Returns t if it is safe to go on.
; The string settings are checked here too, before anything is drawn (measured in 24.1 and
; 25.1, bench/probe_quote.il):
; - a closing quote missing after a value makes the SKILL reader end the string at the end
;   of its line, with a warning ("string terminated by end-of-line"), so the value takes in
;   the comment after it; a ";" in a value says so. With such a prefix Allegro would refuse
;   every group (SPMHUT-1, illegal characters), with such a class every stroke;
; - the digits go on LM_EtchClass/<subclass> of each conductor layer. A class the design
;   does not have makes Allegro refuse every stroke with its own "No match for class
;   name", and the marker was refused with a question about the extents. axlIsLayer finds
;   "ETCH /TOP" and "ETCH\t/TOP" where axlDBCreatePath matches no class, so a blank at
;   either end of the class is refused by its own test; "etch" is found and drawn on.
procedure( _LMCheckDesign( xlayers )
	let( ((ok t) stacks negs missing bad)
		stacks = _LMStackups()
		when( stacks && (length( stacks) > 1)
			printf( "!ERROR: this design has %d stackups (rigid-flex).\n", length( stacks))
			printf( "        The Layer Marker script does not support multi-stackup designs - it cannot\n")
			printf( "        tell which stackup the marker belongs to. Command aborted.\n")
			ok = nil
		)
		negs = setof( x xlayers  x->negativeArtwork)
		when( negs
			printf( "!ERROR: negative-artwork plane(s) found:")
			foreach( x negs  printf( " %s", x->name))
			printf( "\n")
			printf( "        The Layer Marker script does not support negative planes: on such a layer the\n")
			printf( "        drawn digit becomes clearance instead of copper and the route keepout voids\n")
			printf( "        nothing, so the marker would lie about the stackup. Command aborted.\n")
			ok = nil
		)
		unless( xlayers
			printf( "!ERROR: no conductor layers found in the cross-section. Command aborted.\n")
			ok = nil
		)
		when( xlayers
			foreach( v '(LM_EtchClass LM_MaskTopLayer LM_MaskBotLayer LM_KeepoutLayer LM_GroupPrefix)
				when( stringp( symeval( v)) && index( symeval( v) ";")
					printf( "!ERROR: %L is %L:\n" v symeval( v))
					printf( "        it took in what follows it on its line - is its closing quote missing?\n")
					bad = t
				)
			)
			cond(
				( !stringp( LM_EtchClass)
					printf( "!ERROR: LM_EtchClass is %L; it must be a class name in quotes, \"ETCH\".\n" LM_EtchClass)
					bad = t)
				( bad  nil)
				( rexMatchp( "^[ \t]" LM_EtchClass) || rexMatchp( "[ \t]$" LM_EtchClass)
					printf( "!ERROR: LM_EtchClass is %L: a blank at its start or end - Allegro draws on no such class.\n" LM_EtchClass)
					bad = t)
				( missing = setof( x xlayers  !axlIsLayer( strcat( LM_EtchClass "/" x->name)))
					printf( "!ERROR: the design has no layer %L: LM_EtchClass is %L, the default is \"ETCH\".\n"
						strcat( LM_EtchClass "/" car( missing)->name) LM_EtchClass)
					bad = t)
			)
			when( bad
				printf( "        Mend it in layer_marker.il and load the file again. Command aborted.\n")
				ok = nil
			)
		)
		ok
	)
)

/****************************************************************/
/***** The marker ***********************************************/
/****************************************************************/
; The corner radius of the soldermask openings: the keepout outline offset inwards by
; LM_MaskInset keeps its corner centres and shrinks the radius by the offset. Clamped at 0.
procedure( _LMMaskRadius()
	max( LM_CornerRadius - LM_MaskInset, 0.0)
)

; Returns the shape, 'refused when Allegro did not make it on a layer the design has (the
; edge of the design extents), or nil when the layer is missing (said in the console).
procedure( _LMCreateShape( x0 y0 x1 y1 r base rot layer group )
	let( (p res id)
		p = _LMRoundRectPath( x0 y0 x1 y1 r base rot)
		res = nil
		unless( errset( res = axlDBCreateShape( p t layer))
			printf( "!WARNING: could not create the shape on %s.\n", layer)
		)
		id = car( res)
		cond(
			( id  when( group  axlDBAddGroupObjects( group, id))  id)
			( axlIsLayer( layer)  'refused)
			( t  printf( "!WARNING: nothing was created on %s - is that layer present in the design?\n", layer)
				 nil)
		)
	)
)

; The marker's text - the numbers 1..n written one after another - and, for every digit of
; it, the layer it goes on. A number above 9 puts both of its digits on its own layer.
procedure( _LMText( layers)
	let( ((text "") (owners nil) (i 0))
		foreach( lay layers
			i = i + 1
			foreach( ch parseString( sprintf( nil "%d" i) "")
				text = strcat( text ch)
				owners = cons( lay owners)
			)
		)
		list( text reverse( owners))
	)
)

; One walk, used for both the mouse preview and the real thing.
;   preview = t   -> the strokes go to the dynamics, 'mypoint' should be 0:0 and 'group' nil
;   preview = nil -> the strokes go to the database, digit N on the N-th layer of 'layers'
; The digits are laid out exactly as one string would be; only the layer changes from
; number to number. Returns (box lost): box - the extents of the INK in local (un-rotated)
; coordinates, (minx maxx miny maxy), or nil if nothing was drawn; lost - how many strokes
; Allegro refused. The stroke width is NOT in the box - the callers add it.
procedure( _LMDrawMarker( mypoint layers group preview )
	let( (tx lay (lost 0))
		tx = _LMText( layers)
		lay = _LMLayout( car( tx) mypoint LM_TextHeight LM_PenWidth LM_Rotate)
		foreach( (g layer) car( lay) cadr( tx)
			foreach( path _LMGlyphPaths( g LM_TextHeight LM_PenWidth)
				if( preview
				then
					axlAddSimpleMoveDynamics( 0:0 path "path" ?ref_point 0:0)
				else
					unless( _LMCreatePath( path strcat( LM_EtchClass "/" layer) group)
						lost = lost + 1
					)
				)
			)
		)
		list( cadr( lay) lost)
	)
)

; The three nested rectangles, from the ink box outwards: text copper -> keepout (the
; outer one, LM_KeepoutGap off the copper) -> the openings (LM_MaskInset inside it).
; Returns (tx0 ty0 tx1 ty1 kx0 ky0 kx1 ky1 mx0 my0 mx1 my1) in local coordinates.
procedure( _LMFrames( bb )
	let( (h tx0 ty0 tx1 ty1 kx0 ky0 kx1 ky1)
		h = LM_PenWidth / 2.0				; the ink box is the stroke CENTRELINE
		tx0 = car( bb) - h		tx1 = cadr( bb) + h
		ty0 = caddr( bb) - h	ty1 = cadddr( bb) + h
		kx0 = tx0 - LM_KeepoutGap	kx1 = tx1 + LM_KeepoutGap
		ky0 = ty0 - LM_KeepoutGap	ky1 = ty1 + LM_KeepoutGap
		list( tx0 ty0 tx1 ty1
			  kx0 ky0 kx1 ky1
			  kx0 + LM_MaskInset  ky0 + LM_MaskInset  kx1 - LM_MaskInset  ky1 - LM_MaskInset)
	)
)

; Place a complete marker at 'mypoint'. Returns the group, or nil when Allegro refused part
; of it: then nothing of it stays (the edge of the design extents).
procedure( _LMCreateMarker( mypoint )
	let( (o_group res bb lost f mark)
		mark = axlDBTransactionStart()
		o_group = _LMGroupCreate( LM_GroupPrefix)
		res = _LMDrawMarker( mypoint LM_layers o_group nil)
		bb = car( res)
		lost = cadr( res)
		if( bb
		then
			f = _LMFrames( bb)
; keepout first, then the two openings - order is cosmetic, they are independent
			foreach( r list(
					_LMCreateShape( nth(4 f) nth(5 f) nth(6 f) nth(7 f)  LM_CornerRadius   mypoint LM_Rotate LM_KeepoutLayer o_group)
					_LMCreateShape( nth(8 f) nth(9 f) nth(10 f) nth(11 f) _LMMaskRadius()  mypoint LM_Rotate LM_MaskTopLayer o_group)
					_LMCreateShape( nth(8 f) nth(9 f) nth(10 f) nth(11 f) _LMMaskRadius()  mypoint LM_Rotate LM_MaskBotLayer o_group))
				when( r == 'refused  lost = lost + 1)
			)
		else
			printf( "!WARNING: the marker is empty - nothing was drawn.\n")
		)
		when( lost > 0
			if( mark
			then axlDBTransactionRollback( mark)
			else _LMGroupDelete( o_group)
			)
			printf( "!WARNING: Allegro refused %d object(s) of the marker - is it beyond the edge of the design extents (Setup - Design Parameters - Extents)? Nothing placed.\n" lost)
			o_group = nil
		)
		when( mark && o_group  axlDBTransactionCommit( mark))
		o_group
	)
)

/************************************************************************************/
/*** The mouse preview: the copper, the box around the text, the keepout outline ****/
/************************************************************************************/
procedure( _LMCreateCursor()
	let( (bb f mypath)
		axlClearDynamics()
		bb = car( _LMDrawMarker( 0:0 LM_layers nil t))
		when( bb
			f = _LMFrames( bb)
			when( LM_ShowBBox
				mypath = _LMRoundRectPath( nth(0 f) nth(1 f) nth(2 f) nth(3 f) 0.0 0:0 LM_Rotate)
				axlAddSimpleMoveDynamics( 0:0 mypath "path" ?ref_point 0:0)
			)
; the keepout, not the opening: it is the outermost shape, so it is the footprint that has
; to be placed clear of everything else
			when( LM_ShowOutline
				mypath = _LMRoundRectPath( nth(4 f) nth(5 f) nth(6 f) nth(7 f) LM_CornerRadius 0:0 LM_Rotate)
				axlAddSimpleMoveDynamics( 0:0 mypath "path" ?ref_point 0:0)
			)
		)
		t
	)
)

/*****************************************/
/*** TERMINATING FUNCTIONS ***/
/*****************************************/
(defun LM_MyOops ()
	let( (grp)
		if( LM_placed
		then
			grp = car( LM_placed)
			LM_placed = cdr( LM_placed)
			_LMGroupDelete( grp)
			LM_id = car( LM_placed)
			printf( "Oops - the last layer marker has been removed.\n")
		else
			printf( "Oops - nothing to take back.\n")
		)
	)
	nil)

(defun LM_MyCancel ()
	LM_Cancel = t
	axlClearDynamics()
	axlCancelEnterFun()
	axlUIPopupSet( nil)
	nil)

(defun LM_MyDone ()
	axlClearDynamics()
	axlFinishEnterFun()
	axlUIPopupSet( nil)
	nil)

/****************************************************************/
/***** The Options pane *****************************************/
/****************************************************************/
; A height the layout can use: a positive number.
procedure( _LMValidSize( v)
	numberp( v) && (v > 0.0)
)

defun( LM_formAction (form)
	let( (v (Change_Flag nil))
		case( form->curField
			("txtsize",
				v = axlFormGetField( form, "txtsize")
				if( _LMValidSize( v)
				then LM_TextHeight = v, Change_Flag = t
				else
					printf( "!WARNING - the height must be above 0; kept %g.\n" LM_TextHeight)
					axlFormSetField( form, "txtsize", LM_TextHeight)
				)
			)
			("linwidth", LM_PenWidth   = axlFormGetField( form, "linwidth"), Change_Flag = t)
			("rotate",   LM_Rotate     = axlFormGetField( form, "rotate"),   Change_Flag = t)
		)
		when( Change_Flag  _LMCreateCursor())
	)
)

; One TEXT of the pane's form definition.
procedure( _LMFormLabel( txt label x y)
	sprintf( nil "TEXT \"%s\" %s\n\tTLOC %d %d\nENDTEXT\n" txt label x y)
)

; One numeric field of the pane, with its title on the left and its units on the right;
; upper: its upper limit or nil, popup: the popup it offers or nil.
procedure( _LMFormFillin( name title y units upper popup)
	strcat(
		_LMFormLabel( title "" LM_UI_labelX y)
		sprintf( nil "FIELD %s\n\tFLOC %d %d\n\tREALFILLIN %d %d\n" name LM_UI_fieldX y LM_UI_fieldW 7)
		sprintf( nil "\tMIN %L\n" 0)
		if( upper  sprintf( nil "\tMAX %L\n" upper)  "")
		sprintf( nil "\tDECIMAL %d\n" cadr( axlDBGetDesignUnits()))
		if( popup  sprintf( nil "\tPOP %s\n" popup)  "")
		"ENDFIELD\n"
		_LMFormLabel( units strcat( name "Units") LM_UI_unitsX y))
)

; The Options pane's form definition for n digits, as a string: Allegro reads it as it is
; (axlMiniStatusLoad), so no form file is written.
procedure( _LMFormText( n)
	let( (units gy y)
		units = car( axlDBGetDesignUnits())
		when( units == "millimeters"  units = "mm")
		gy = 1 + LM_UI_rowStep
		y = gy + LM_UI_boxPadTop
		strcat(
			sprintf( nil "FILE_TYPE=FORM_DEFN VERSION=2\nFORM\nFIXED\nPORT %d 10\nHEADER \"%s\"\nTILE\n"
				LM_UI_formW "Add Layer Marker")
			sprintf( nil "POPUP <ANGLES>%s.\n"
				buildString( foreach( mapcar a '(0.0 45.0 90.0 135.0 180.0 225.0 270.0 315.0)
					sprintf( nil " \"%g\" \"%g\"" a a)) ","))
			_LMFormLabel( sprintf( nil "Digits 1..%d, one per etch layer" n) "" LM_UI_boxX + 1 1)
			sprintf( nil "GROUP \"%s\" %s\n\tFLOC %d %d\n\tFSIZE %d %d\nENDGROUP\n" "Marker" ""
				LM_UI_boxX gy LM_UI_boxW LM_UI_boxPadTop + 2*LM_UI_rowStep + LM_UI_boxSlack)
			_LMFormFillin( "txtsize" "Height:" y units nil nil)
			_LMFormFillin( "linwidth" "Width:" y + LM_UI_rowStep units nil nil)
			_LMFormFillin( "rotate" "Rotate:" y + 2*LM_UI_rowStep "deg" 359.0 "ANGLES")
			"ENDTILE\nENDFORM\n")
	)
)

/****************************************************************/
/***** Main routine *********************************************/
/****************************************************************/
; The command's window side: the Options pane for n layers, the RMB menu, the mouse
; preview. Kept apart from LM_start, so the headless tests run LM_start itself with a
; stand-in for it.
procedure( _LMOpenPane( n)
	let( (mp)
;---- the mini-form, from a string. arg5 t_restrict MUST be a string; b_reload = t or the
;     pane is cached
		LM_formID = axlMiniStatusLoad( gensym() list( "layer_marker" _LMFormText( n)) 'LM_formAction nil "" t)

		axlFormSetField( LM_formID, "txtsize", LM_TextHeight)
		axlFormSetField( LM_formID, "linwidth", LM_PenWidth)
		axlFormSetField( LM_formID, "rotate", LM_Rotate)
		axlFormDisplay( LM_formID)

;---- RMB menu, stock order. The labels must stay single plain words - Allegro dispatches a
;     pick through the command line as "pop <label>".
		mp = axlUIPopupDefine( nil list( list( "Done" 'LM_MyDone) list( "Oops" 'LM_MyOops) list( "Cancel" 'LM_MyCancel)))
		axlUIPopupSet( mp)

		_LMCreateCursor()
		axlControlRaise( 'options)
		t
	)
)

; The next click of the mouse loop, nil when the user ends it (RMB Done or Cancel, F6, F9).
procedure( _LMEnterPoint()
	axlEnterPoint( ?prompts list( "Add Layer Marker - enter XY point") ?gridSnap t)
)

procedure( LM_start()
; prog, not let, so the aborts below can return early. NOTE: prog's local list takes BARE
; SYMBOLS only - a (var value) pair is a let-ism and prog rejects it.
prog( (mypoint xlayers n i id)

	xlayers = _LMEtchLayers()
	unless( _LMCheckDesign( xlayers)  return( nil))

	LM_layers = foreach( mapcar x xlayers  x->name)
	LM_Cancel = nil
	LM_id = nil
	LM_placed = nil
	n = length( LM_layers)

	printf( "\nLayer marker - %d conductor layers found in the cross-section:\n", n)
	i = 0
	foreach( x LM_layers
		i = i + 1
		printf( "    %2d -> %s\n", i, x)
	)

	_LMOpenPane( n)
	printf( "Set the marker parameters in the Options pane, then click to place it.\n")

	while( (mypoint = _LMEnterPoint())
		printf( "Draw the layer marker at XY = %f %f\n", car( mypoint) cadr( mypoint))
		id = _LMCreateMarker( mypoint)
		when( id								; a click that placed nothing leaves LM_id alone
			LM_id = id
			LM_placed = cons( id, LM_placed)
		)
		_LMCreateCursor()
	)

;---- Cancel takes the last marker placed back - the top of the Oops stack
	when( (LM_Cancel && LM_placed)
		_LMGroupDelete( car( LM_placed))
		LM_placed = cdr( LM_placed)
		LM_id = nil
	)

	axlClearDynamics()
	return( t)
))

/****************************************************************/
/***** Registration *********************************************/
/****************************************************************/
; Last in the file, so everything it calls is defined. Loading again registers the same
; command and trigger and finds the menu item there. An error is reported and stops here:
; one escaping load() would stop the allegro.ilinit that loads this file.
unless( errset( progn(
		axlCmdRegister( LM_CommandName1 'LM_start ?cmdType "interactive" ?undo t)
		LM_menuTrig1( "none")
		errset( axlTriggerClear( 'menu 'LM_menuTrig1))		; else axlTriggerSet warns "already registered"
		axlTriggerSet( 'menu 'LM_menuTrig1)
		printf( "\n*** %s  -  version %s  -  loaded ***\n\n" "Layer Marker script" LM_ScriptVersion)
		_LMCheckAllegro( "Layer Marker" '(24.1 25.1))) t)
	printf( "!ERROR - Layer Marker %s: the error above stopped its registration; the command may be missing.\n"
		LM_ScriptVersion)
)
