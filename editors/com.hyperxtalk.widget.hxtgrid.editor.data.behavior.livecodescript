script "com.hyperxtalk.widget.hxtgrid.editor.data.behavior"
-- The Data pane of the hxtGrid inspector: the rows of the grid in a grid of
-- their own, with the same columns, every cell editable. The buttons below
-- add a row and remove the selected rows.
-- (The IDE finds an extension's editors by these file names, so the files
-- keep the .livecode / .livecodescript extensions.)

constant kGridHeight = 236
constant kButtonHeight = 24
constant kGap = 6

local sPushing

on editorInitialize
   set the rowShowLabel of me to false
   set the editorMinWidth of me to 300
   lock messages
   set the autoSort of widget "grid" of me to false
   set the multiHilite of widget "grid" of me to true
   set the alternateRowColors of widget "grid" of me to true
   set the gridData of widget "grid" of me to empty
   set the toolTip of button "add" of me to "Add a row"
   set the toolTip of button "remove" of me to "Remove the selected rows"
   unlock messages
end editorInitialize

-- The columns of the grid being inspected, every one editable. A grid with
-- no columns of its own gets one for each element of its first row.
function editorColumns pRows
   local tStack, tObject, tCols, tIndex, tKeys, tKey
   put revIDEStackOfObject(the long id of me) into tStack
   put line 1 of the cSelectedObjects of tStack into tObject
   -- a new inspector fills its panes before it records what it shows
   if tObject is empty or not exists(tObject) then put line 1 of revIDESelectedObjects() into tObject
   try
      put the gridColumns of tObject into tCols
   end try
   if tCols is not an array then
      put the keys of pRows[1] into tKeys
      sort lines of tKeys
      put 0 into tIndex
      repeat for each line tKey in tKeys
         if tKey is among the items of "children,expanded,separator,enabled,rowID" then next repeat
         add 1 to tIndex
         put tKey into tCols[tIndex]["name"]
      end repeat
   end if
   repeat with tIndex = 1 to the number of elements of tCols
      if tCols[tIndex]["type"] is not among the items of "button,index" then put true into tCols[tIndex]["editable"]
      -- every cell as its text, so that it can be typed
      if tCols[tIndex]["type"] is among the items of "icon,image,color,progress,badge,button" then put "text" into tCols[tIndex]["type"]
      put true into tCols[tIndex]["visible"]
      put false into tCols[tIndex]["sortable"]
      if tCols[tIndex]["width"] is not a number or tCols[tIndex]["width"] < 60 then put 0 into tCols[tIndex]["width"]
      put 90 into tCols[tIndex]["minWidth"]
   end repeat
   return tCols
end editorColumns

on editorUpdate
   local tRows, tHilite
   if sPushing is true then exit editorUpdate
   if the editCell of widget "grid" of me is not empty then exit editorUpdate
   put the editorValue of me into tRows
   put the hilitedRow of widget "grid" of me into tHilite
   lock screen
   lock messages
   set the gridColumns of widget "grid" of me to editorColumns(tRows)
   set the gridData of widget "grid" of me to tRows
   set the hilitedRow of widget "grid" of me to tHilite
   unlock messages
   unlock screen
end editorUpdate

on editorResize
   local tLeft, tTop, tWidth
   lock screen
   lock messages
   put the left of me into tLeft
   put the top of me into tTop
   put the width of me into tWidth
   set the rect of widget "grid" of me to tLeft, tTop, tLeft + tWidth, tTop + kGridHeight
   set the rect of button "add" of me to tLeft, tTop + kGridHeight + kGap, tLeft + 30, tTop + kGridHeight + kGap + kButtonHeight
   set the rect of button "remove" of me to tLeft + 34, tTop + kGridHeight + kGap, tLeft + 64, tTop + kGridHeight + kGap + kButtonHeight
   unlock messages
   set the editorHeight of me to kGridHeight + kGap + kButtonHeight
   unlock screen
end editorResize

-- Hands the rows to the inspector, which sets them on the grid.
command pushRows pRows
   put true into sPushing
   set the editorValue of me to pRows
   updateProperty true
   put false into sPushing
end pushRows

on cellEdited
   pushRows the gridData of widget "grid" of me
end cellEdited

on cellValueChanged
   pushRows the gridData of widget "grid" of me
end cellValueChanged

on mouseUp
   local tRows, tCount, tCols, tNew, tNumber, tIndex, tHilited
   if word 1 of the name of the target is not "button" then pass mouseUp
   put the gridData of widget "grid" of me into tRows
   put the number of elements of tRows into tCount
   switch the short name of the target
      case "add"
         put the gridColumns of widget "grid" of me into tCols
         if tCols is not an array then exit mouseUp
         put empty into tRows[tCount + 1][tCols[1]["name"]]
         lock messages
         set the gridData of widget "grid" of me to tRows
         set the hilitedRow of widget "grid" of me to tCount + 1
         unlock messages
         pushRows tRows
         -- ready to type in the new row
         if tCols[1]["editable"] is true then set the editCell of widget "grid" of me to (tCount + 1) & comma & tCols[1]["name"]
         break
      case "remove"
         put the hilitedRow of widget "grid" of me into tHilited
         if tHilited is empty then exit mouseUp
         put 0 into tNumber
         repeat with tIndex = 1 to tCount
            if tIndex is among the items of tHilited then next repeat
            add 1 to tNumber
            put tRows[tIndex] into tNew[tNumber]
         end repeat
         lock messages
         set the gridData of widget "grid" of me to tNew
         unlock messages
         pushRows tNew
         break
   end switch
end mouseUp
