script "com.hyperxtalk.widget.hxtgrid.editor.columns.behavior"
-- The Columns pane of the hxtGrid inspector: the columns of the grid shown
-- in a grid of their own, one row per column. Name, label and width are
-- edited in place, the type is picked from a menu, and the buttons below
-- add, remove and reorder columns.
-- (The IDE finds an extension's editors by these file names, so the files
-- keep the .livecode / .livecodescript extensions.)

constant kKind = "com.hyperxtalk.widget.hxtgrid"
constant kTypes = "text,number,boolean,icon,image,color,progress,badge,button,index"
constant kGridHeight = 176
constant kButtonHeight = 24
constant kGap = 6

constant kStripNote = "A strip has no columns. Each item is a row, and the strip draws these keys of it: label, icon, image and badge. Set them in the Contents pane or with the gridData. Columns are used when the layout is table."

local sColumns
local sPushing
local sStrip

-- The grid being inspected.
function inspectedGrid
   local tObject
   put line 1 of the cSelectedObjects of revIDEStackOfObject(the long id of me) into tObject
   -- a new inspector fills its panes before it records what it shows
   if tObject is empty or not exists(tObject) then put line 1 of revIDESelectedObjects() into tObject
   return tObject
end inspectedGrid

-- True when the inspected grid is a strip, which uses no columns.
function isStrip
   local tLayout
   try
      put the gridLayout of inspectedGrid() into tLayout
   end try
   return tLayout is "strip"
end isStrip

on editorInitialize
   local tCols
   set the rowShowLabel of me to false
   set the editorMinWidth of me to 300
   put "name" into tCols[1]["name"]
   put "Name" into tCols[1]["label"]
   put true into tCols[1]["editable"]
   put "label" into tCols[2]["name"]
   put "Label" into tCols[2]["label"]
   put true into tCols[2]["editable"]
   put "type" into tCols[3]["name"]
   put "Type" into tCols[3]["label"]
   put 84 into tCols[3]["width"]
   put "width" into tCols[4]["name"]
   put "Width" into tCols[4]["label"]
   put "number" into tCols[4]["type"]
   put true into tCols[4]["editable"]
   put 62 into tCols[4]["width"]
   put "editable" into tCols[5]["name"]
   put "Edit" into tCols[5]["label"]
   put "boolean" into tCols[5]["type"]
   put true into tCols[5]["editable"]
   put 46 into tCols[5]["width"]
   lock messages
   set the gridColumns of widget "grid" of me to tCols
   set the autoSort of widget "grid" of me to false
   set the gridData of widget "grid" of me to empty
   set the toolTip of button "add" of me to "Add a column"
   set the toolTip of button "remove" of me to "Remove the selected column"
   set the toolTip of button "up" of me to "Move the selected column left"
   set the toolTip of button "down" of me to "Move the selected column right"
   unlock messages
end editorInitialize

on editorUpdate
   if sPushing is true then exit editorUpdate
   if the editCell of widget "grid" of me is not empty then exit editorUpdate
   put the editorValue of me into sColumns
   if isStrip() is not (sStrip is true) then
      put isStrip() into sStrip
      showColumns
      editorResize
      dispatch "inspectorLayout"
   else
      showColumns
   end if
end editorUpdate

command showColumns pHilite
   local tRows, tIndex
   if pHilite is empty then put the hilitedRow of widget "grid" of me into pHilite
   repeat with tIndex = 1 to the number of elements of sColumns
      put sColumns[tIndex]["name"] into tRows[tIndex]["name"]
      put sColumns[tIndex]["label"] into tRows[tIndex]["label"]
      put sColumns[tIndex]["type"] into tRows[tIndex]["type"]
      put sColumns[tIndex]["width"] into tRows[tIndex]["width"]
      put sColumns[tIndex]["editable"] is true into tRows[tIndex]["editable"]
   end repeat
   lock screen
   lock messages
   set the gridData of widget "grid" of me to tRows
   set the hilitedRow of widget "grid" of me to pHilite
   unlock messages
   unlock screen
end showColumns

on editorResize
   local tLeft, tTop, tWidth, tX, tName, tHigh
   lock screen
   lock messages
   put the left of me into tLeft
   put the top of me into tTop
   put the width of me into tWidth
   set the visible of field "note" of me to (sStrip is true)
   set the visible of widget "grid" of me to (sStrip is not true)
   repeat for each item tName in "add,remove,up,down"
      set the visible of button tName of me to (sStrip is not true)
   end repeat
   if sStrip is true then
      put kStripNote into field "note" of me
      set the rect of field "note" of me to tLeft, tTop, tLeft + tWidth, tTop + 40
      put the formattedHeight of field "note" of me into tHigh
      set the rect of field "note" of me to tLeft, tTop, tLeft + tWidth, tTop + tHigh
      unlock messages
      set the editorHeight of me to tHigh
      unlock screen
      exit editorResize
   end if
   set the rect of widget "grid" of me to tLeft, tTop, tLeft + tWidth, tTop + kGridHeight
   put tLeft into tX
   repeat for each item tName in "add,remove,up,down"
      set the rect of button tName of me to tX, tTop + kGridHeight + kGap, tX + 30, tTop + kGridHeight + kGap + kButtonHeight
      add 34 to tX
   end repeat
   unlock messages
   set the editorHeight of me to kGridHeight + kGap + kButtonHeight
   unlock screen
end editorResize

-- Hands the columns to the inspector, which sets them on the grid.
command pushColumns pHilite
   put true into sPushing
   set the editorValue of me to sColumns
   updateProperty true
   put false into sPushing
   if the editCell of widget "grid" of me is empty then showColumns pHilite
end pushColumns

function nameInUse pName, pExcept
   local tIndex
   repeat with tIndex = 1 to the number of elements of sColumns
      if tIndex is not pExcept and sColumns[tIndex]["name"] is pName then return true
   end repeat
   return false
end nameInUse

on cellEdited pName, pRow, pValue, pOldValue
   if pRow is not a number or pRow > the number of elements of sColumns then exit cellEdited
   if pName is "name" then
      -- a column needs a name of its own
      if pValue is empty or nameInUse(pValue, pRow) then
         if the editCell of widget "grid" of me is empty then showColumns
         exit cellEdited
      end if
      if sColumns[pRow]["label"] is pOldValue then put pValue into sColumns[pRow]["label"]
   end if
   if pName is "width" and pValue is not a number then put 0 into pValue
   put pValue into sColumns[pRow][pName]
   pushColumns
end cellEdited

on cellValueChanged pName, pRow, pValue
   if pRow is not a number or pRow > the number of elements of sColumns then exit cellValueChanged
   put pValue into sColumns[pRow][pName]
   pushColumns
end cellValueChanged

on cellClick pColumn, pRow, pRect, pName
   if pName is "type" and pRow is a number then pickType pRow, pRect
end cellClick

-- The types in a menu under the cell: the grid itself, popped up.
command pickType pRow, pRect
   local tProps, tItems, tCols, tType, tIndex, tStack
   put 0 into tIndex
   repeat for each item tType in kTypes
      add 1 to tIndex
      put tType into tItems[tIndex]["label"]
   end repeat
   put "label" into tCols[1]["name"]
   put 110 into tCols[1]["width"]
   put tCols into tProps["gridColumns"]
   put false into tProps["showHeader"]
   put false into tProps["hGrid"]
   put true into tProps["closeOnClick"]
   put tItems into tProps["gridData"]
   put revIDEStackOfObject(the long id of me) into tStack
   set the defaultStack to the short name of tStack
   popup widget kKind at (item 1 of pRect, item 4 of pRect) with properties tProps
   if the result is "Cancel" or it is not a number then exit pickType
   put item it of kTypes into sColumns[pRow]["type"]
   pushColumns
end pickType

on mouseUp
   local tRow, tCount, tName, tNumber, tIndex, tNew, tSwap
   if word 1 of the name of the target is not "button" then pass mouseUp
   put item 1 of the hilitedRow of widget "grid" of me into tRow
   put the number of elements of sColumns into tCount
   switch the short name of the target
      case "add"
         put tCount + 1 into tNumber
         repeat while nameInUse("column" & tNumber)
            add 1 to tNumber
         end repeat
         put "column" & tNumber into sColumns[tCount + 1]["name"]
         put "Column" && tNumber into sColumns[tCount + 1]["label"]
         put "text" into sColumns[tCount + 1]["type"]
         put 0 into sColumns[tCount + 1]["width"]
         pushColumns tCount + 1
         break
      case "remove"
         if tRow is not a number or tRow < 1 or tRow > tCount then exit mouseUp
         put 0 into tNumber
         repeat with tIndex = 1 to tCount
            if tIndex is tRow then next repeat
            add 1 to tNumber
            put sColumns[tIndex] into tNew[tNumber]
         end repeat
         put tNew into sColumns
         pushColumns min(tRow, tCount - 1)
         break
      case "up"
      case "down"
         if tRow is not a number or tRow < 1 or tRow > tCount then exit mouseUp
         if the short name of the target is "up" then
            put tRow - 1 into tSwap
         else
            put tRow + 1 into tSwap
         end if
         if tSwap < 1 or tSwap > tCount then exit mouseUp
         put sColumns[tSwap] into tNew
         put sColumns[tRow] into sColumns[tSwap]
         put tNew into sColumns[tRow]
         pushColumns tSwap
         break
   end switch
end mouseUp
