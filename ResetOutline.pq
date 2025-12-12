// NormalizeOutlineLevelsToOne: Adjusts the "Outline Level" column so the minimum value becomes 1.
// Useful for aligning multiple task tables before appending.
//
// Parameters:
// - table: The input table containing an "Outline Level" column.
//
// Returns:
// - A table with the "Outline Level" column normalized so the smallest value is 1.
//   If the column doesn't exist, the original table is returned unchanged.

(table as table) as table =>
let
    // Check if the table has an "Outline Level" column
    hasOutlineLevel = List.Contains(Table.ColumnNames(table), "Outline Level"),

    // Get the minimum outline level if it exists
    minLevel = if hasOutlineLevel then List.Min(Table.Column(table, "Outline Level")) else 0,

    // Normalize the outline levels so the minimum becomes 1
    normalizedTable = if hasOutlineLevel then
        Table.TransformColumns(table, {{"Outline Level", each _ - minLevel + 1, type number}})
    else
        table
in
    normalizedTable