// Function: GetPredecessor
// Purpose: Adds a "Predecessor" column to the main table based on:
//   1. Matching identifier from reference table (with optional FS+leadTime).
//   2. A second predecessor based on current row's Index vs first two Indexes in main table.
// Assumptions:
// - Both tables have "Name" and "Index" columns.
// - Identifier is the first word after "STR" in "Name".
// - leadTime is a number (converted to text when needed).
// - Second predecessor is null if current Index = first or second Index in main table, else Index - 1.

let
    GetPredecessor = (mainTable as table, refTable as table, leadTime as number) =>
        let
            // Get the first and second Index values from the main table
            firstMainIndex = if Table.RowCount(mainTable) > 0 then mainTable{0}[Index] else null,
            secondMainIndex = if Table.RowCount(mainTable) > 1 then mainTable{1}[Index] else null,

            // Add the Predecessors column
            resultTable = Table.AddColumn(mainTable, "Predecessors", each
                let
                    // Extract identifier from main table row
                    mainName = [Name],
                    mainId = try Text.Middle(mainName, Text.PositionOf(mainName, "STR") + 4) otherwise "",
                    mainKey = Text.BeforeDelimiter(mainId, " "),

                    // Find matching row in reference table
                    matchRow = Table.SelectRows(refTable, each
                        let
                            refName = [Name],
                            refId = try Text.Middle(refName, Text.PositionOf(refName, "STR") + 4) otherwise "",
                            refKey = Text.BeforeDelimiter(refId, " ")
                        in
                            refKey = mainKey
                    ),

                    // First predecessor from reference table
                    refPredecessor = if Table.RowCount(matchRow) > 0 then
                        let
                            refRow = matchRow{0},
                            refIndex = Text.From(refRow[Index]),
                            isDrilledPier = Text.Contains(Text.Lower(refRow[Name]), "drilled pier")
                        in
                            if isDrilledPier then refIndex & "FS+" & Text.From(leadTime) else refIndex
                    else
                        null,

                    // Second predecessor based on main table Index
                    currentIndex = [Index],
                    secondPredecessor = 
                        if currentIndex = firstMainIndex or currentIndex = secondMainIndex then 
                            null 
                        else 
                            Text.From(currentIndex - 1),

                    // Combine both predecessors
                    combinedPredecessor = 
                        if refPredecessor <> null and secondPredecessor <> null then
                            refPredecessor & ", " & secondPredecessor
                        else if refPredecessor <> null then
                            refPredecessor
                        else if secondPredecessor <> null then
                            secondPredecessor
                        else
                            null
                in
                    combinedPredecessor
            )
        in
            resultTable
in
    GetPredecessor