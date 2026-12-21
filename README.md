# hxtGrid

hxtGrid is a grid widget for HyperXTalk (`com.hyperxtalk.widget.hxtgrid`, pure LCB, no engine
changes): a list view / data table first, and the same widget bent into a tree,
a popup menu, a tab bar, a segmented control or a carousel.

It covers the ground of LiveCode's PolyGrid with its own API. Where PolyGrid
has properties prefixed `pg`, hxtGrid has the same ones prefixed `hg`. It is written from scratch; no PolyGrid code or
assets are used.

## Build and try

    ./build.sh            # build/com.hyperxtalk.widget.hxtgrid.lce (needs a HyperXTalk checkout with lc-compile, HXT=...)
    test/run.sh           # headless checks and build/test/grids.png
    test/run-window.sh    # clicks and the popup menu, in a throwaway IDE instance

Install `build/com.hyperxtalk.widget.hxtgrid.lce` (Tools > Extension Manager),
then open `hxtGridDemo.hyperxtalk_project` in HyperXTalk. The demo is a
project-format stack: plain text, and it opens as a window like any stack.
The extension has to be installed first, because the project holds grids.
The carousel's pictures are in the project's `media` folder; the stack
points the carousel at them when it opens, so the project can be moved.

`hxtGridSpeedTest.hyperxtalk_project` puts an hxtGrid beside a DataGrid.
Choose the number of rows and whether they are loaded from an array or from
text, then click Run test: it times each grid loading the same rows and then
scrolling from top to bottom in 100 steps. Click Clear before saving it,
since the rows are saved with the stack.

## A table

    put "name,city,age" into tNames
    set the columnNames of widget "hxtGrid" to tNames
    put "Ada Lovelace" into tData[1]["name"]
    put "London" into tData[1]["city"]
    put 36 into tData[1]["age"]
    set the gridData of widget "hxtGrid" to tData

With no columns set, the grid makes one from each key of the first row.
`gridText` takes tab-separated lines instead.

Column types (`gridColumns[n]["type"]`): `text`, `number`, `boolean` (a
checkbox), `icon` (SVG path), `image`
(file path), `color`, `progress` (0 to 100), `badge` (text in a pill, coloured
per value with `badgeColors`), `button`, `index` (row number). A column with
no `width` shares the room left over.

Editing: in a column whose `editable` is true, a click ticks a checkbox and a
double-click on any other cell (not a button or index) puts a field over it.
Return, enter or a click elsewhere keeps the text and sends `cellEdited`;
escape cancels. Tab keeps the text and edits the next editable cell (the next
row's after the last one of a row); shift-tab goes back. `set the editCell of widget "hxtGrid" to "3,city"` starts an
edit from script, and to empty stops one. A number column keeps only numbers.

Built in: sorting on a header click (`autoSort`, `sortColumn`, `sortOrder`;
the selection follows the rows), column resizing by dragging a header's edge,
single and multiple selection, wheel and scrollbar-thumb scrolling both ways,
light and dark mode.

Messages: `cellClick pColumnNumber, pRow, pCellRect, pColumnName`,
`cellDoubleClick`, `cellAction pColumnName, pRow` (button columns),
`cellValueChanged pColumnName, pRow, pValue` (checkboxes),
`cellEdited pColumnName, pRow, pValue, pOldValue`,
`headerClick pColumnNumber, pColumnName`, `selectionChanged pRows, pPrevious`,
`rowToggled pRow, pExpanded`, `columnResized pColumnName, pWidth`.

## The other uses

| Use | How |
| --- | --- |
| Tree | give rows a `children` element (rows again) and `expanded`; rows are then named by path, e.g. `2.1.3` |
| Menu | `showHeader` false, rows with `separator` or `enabled` false; `popup widget` with `closeOnClick` true puts the chosen row in `it` |
| Tab bar / nav bar | `gridLayout` "strip", rows with `label`, `icon`, `badge`; `indicator` bottom, top, pill or none |
| Segmented control | strip layout, `gridData` a plain list of strings, `indicator` "pill" |
| Carousel | strip layout with an `itemWidth`, rows with `image` and `label`; drag or scroll sideways |

## The hg names

`hgData`, `hgColumns`, `hgColumnNames`, `hgColumnLabels`, `hgColumnWidths`,
`hgText`, `hgHilitedData`, `hgAutoHilite` and `hgHiliteColor` are the same
properties as `gridData`, `gridColumns`, `columnNames`, `columnLabels`,
`columnWidths`, `gridText`, `hilitedData`, `autoHilite` and `accentColor`.
`tsvData` and `mouseHoverHilite` are accepted too, as are the column keys
`contentType` (with `svg-path`, `imagefile`, `autoincrement`) and
`contentAlignment`. `cellClick`, `cellDoubleClick`, `headerClick` and
`selectionChanged` carry PolyGrid's parameters first. Not there: cell
accessors by pointer, `fixedFirstCol`,
`rowFirstDraw`.

## Rows and cells by number

LCB widgets cannot have commands, so these are properties, and the per-row ones use the `element` chunk:

```
set the addRow of widget "People" to tRow                       -- at the end
set the addRow of element 3 of widget "People" to tRow          -- before row 3
set the deleteRow of widget "People" to "3,5"
set the scrollToRow of widget "People" to 40
put the rowData of element 3 of widget "People" into tRow       -- like dgDataOfLine
set the rowData of element 3 of widget "People" to tRow
put the cellValue of element "city" of element 3 of widget "People" into tCity
set the cellValue of element "3,city" of widget "People" to "Paris"
```

A row number is the row's place as the grid shows it now (the datagrid's line, not its index): after a sort the same number names another row. In a tree use a path, `element "2.1"` or `element 1 of element 2`. The selection stays on its rows through adds and deletes. Setting a cell this way sends no message.

### Lasting row ids

Every row also has an id that stays with it through sorting, adds, deletes and saving, as the datagrid's index does. It is kept in the row under the key `rowID`, so it comes back with `gridData`, `rowData` and `hilitedData`, and rows set with a `rowID` keep it.

```
put the idOfRow of element 3 of widget "People" into tID        -- like dgIndexOfLine
put the rowOfID of element tID of widget "People" into tRowNumber -- like dgLineOfIndex
put the rowDataOfID of element tID of widget "People" into tRow -- like dgDataOfIndex
set the rowDataOfID of element tID of widget "People" to tRow
put the cellValueOfID of element "city" of element tID of widget "People" into tCity
set the hilitedID of widget "People" to tID                     -- like dgHilitedIndex
put the rowIDs of widget "People" into tIDs                     -- like dgIndexes
set the addRow of widget "People" to tRow
put the newRowID of widget "People" into tID                    -- the row just added
set the deleteID of widget "People" to tID
set the scrollToID of widget "People" to tID
```

## Coming from the DataGrid

Where the DataGrid has a custom property or a command, the grid has a property. Per-row and per-column ones use `element`.

| DataGrid | hxtGrid |
|---|---|
| `dgData`, `dgText` | `gridData`, `gridText` |
| `dgDataOfLine[n]`, `dgDataOfIndex[i]` | `rowData of element n`, `rowDataOfID of element i` |
| `GetDataOfLine`, `SetDataOfLine` (one key) | `cellValue of element "col" of element n` |
| `GetDataOfIndex`, `SetDataOfIndex` | `cellValueOfID of element "col" of element i` |
| `dgIndexOfLine`, `dgLineOfIndex`, `dgIndexes` | `idOfRow`, `rowOfID`, `rowIDs` |
| `dgHilitedLines`, `dgHilitedIndexes` | `hilitedRow`, `hilitedID` |
| `dgNumberOfRecords` | `numberOfRows` |
| `AddData`, `AddLine` | `addRow` (then `newRowID`), `addText` |
| `DeleteLine(s)`, `DeleteIndex(es)` | `deleteRow`, `deleteID` |
| `ScrollLineIntoView`, `ScrollIndexIntoView` | `scrollToRow`, `scrollToID` |
| `FindLine`, `FindIndex` | `findRow`, `findID` |
| `SelectAll` | `selectAll` |
| `EditCell`, `EditCellOfIndex` | `editCell`, `editID` |
| `SortByColumn`, `dgColumnSortDirection` | `sortColumn`, `sortOrder` |
| `dgVScroll`, `dgHScroll`, `dgVScrollPercent`, `dgHScrollPercent` | `scroll`, `hScroll`, `scrollPercent`, `hScrollPercent` |
| `dgFormattedHeight`, `dgFormattedWidth`, `dgVisibleLines` | `formattedHeight`, `formattedWidth`, `visibleRows` |
| `dgRectOfLine`, `dgRectOfIndex` | `rectOfRow`, `rectOfID` (and `rectOfCell`) |
| `columns`, `column labels`, `column widths`, `column alignments`, `visible columns` | `columnNames`, `columnLabels`, `columnWidths`, `columnAlignments`, `visibleColumns` (and `columnTypes`) |
| `dgColumnLabel`, `dgColumnWidth`, `dgColumnAlignment`, `dgHeaderAlignment`, `dgColumnIsVisible`, `dgColumnIsEditable`, `dgColumnIsResizable`, `dgColumnMinWidth`, `dgColumnMaxWidth`, `dgColumnName` | `columnLabel`, `columnWidth`, `columnAlign`, `columnHeaderAlign`, `columnVisible`, `columnEditable`, `columnResizable`, `columnMinWidth`, `columnMaxWidth`, `columnName` of element "col" (and `columnType`, `columnSortable`) |
| `allow editing`, `allow column resizing` | `allowEditing`, `allowColumnResizing` |
| `row height`, `header height`, `show header`, `alternate row colors`, `show column dividers`, `auto hilite`, `multiple lines` | `rowHeight`, `headerHeight`, `showHeader`, `alternateRowColors`, `vGrid`, `autoHilite`, `multiHilite` |
| `row color`, `alternate row color`, `text color`, `header background color`, `header text color`, `column divider color`, `hilite color` | `rowColor`, `alternateRowColor`, `cellTextColor`, `headerColor`, `headerTextColor`, `gridLineColor`, `accentColor` |
| `selectionChanged` | `selectionChanged` |

Not carried over, because the grid draws its own cells instead of cloning controls: row and column templates and behaviours (`FillInData`, `LayoutControl`, `dgDataControlOfLine`, `ColumnControlOfIndex`), `RefreshLine`/`RefreshList`/`ResetList` (the grid redraws itself), `cache controls`, `fixed row height` (rows always are), `persistent data` (data is always saved with the stack), `dgFocus`, the scrollbar properties, per-column tooltips and sort type, `dim on focusOut`, the database callbacks (`dgNumberOfRecords` with `GetDataForLine`), and the DataGrid 2 swipe and edit-mode actions.

## In the property inspector

The extension brings two panes of its own (in `editors/`, built by `build.sh`):

- **Columns**: one row per column. Name, label and width are edited in place, the type is picked from a menu, a tick makes the column editable, and the buttons add, remove and move columns. Renaming a column keeps its cells.
- **Contents**: the rows, in a grid with the same columns where every cell can be edited, with buttons to add and remove rows; below it the same rows as tab-separated text.

After reinstalling a new build in a running IDE, the panes keep their old script until the IDE is restarted.

## Not done yet (0.3.3)

- Inspector panes: not tried with tree rows (adding and removing work on top-level rows only); the other column keys (align, min/max width, badge colours) are script-only.

- Editing: no pickers (a menu or date in a cell).
- Keyboard: LCB widgets are never told about key presses. The demo's card script moves the selection on arrowKey; a small script layer could ship with the widget.
- Wheel scrolling, column-edge dragging, thumb dragging and carousel dragging have not been tried with a real mouse yet (they cannot be simulated in the tests).
- Frozen columns, wrapped text and per-row heights, drag reordering of rows and columns, swipe actions, lazy loading of rows.
- Only macOS has been tested.

## Licence

hxtGrid is free software, released under the GNU General Public License, version 3. See [LICENSE](LICENSE).

Copyright (c) 2026 Stam Kapetanakis
