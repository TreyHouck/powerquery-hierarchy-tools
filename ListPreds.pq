/*
    Function: GetPredecessorIndexes

    Description:
    Adds a "Predecessors" column to a task table by combining:
    1. STR-based predecessors: Matches STRs from "Phase Values" to a lookup table.
    2. Sequential predecessor: Adds Index - 1 only if:
       - The current row is not the first or second.
       - "Phase Values" is not null.
       - The Outline Level of the predecessor row (Index - 1) equals the max Outline Level in the main table.

    Assumptions:
    - `mainTable` has columns: "Index", "Phase Values" (list or null), and "Outline Level".
    - `lookupTable` has columns: "Name" and "Index".
    - STRs are matched case-insensitively.
    - If "Phase Values" is null, the "Predecessors" column will be null.
    - If only the second predecessor is present, it will be returned without a leading comma.

    Output:
    - Returns `mainTable` with a new "Predecessors" column.
*/

let
    GetPredecessorIndexes = (mainTable as table, lookupTable as table) as table =>
        let
            // Step 1: Extract STR from Name column in lookupTable (case-insensitive)
            cleanedLookup = Table.AddColumn(lookupTable, "ExtractedSTR", each 
                let
                    nameText = Text.Lower([Name]),
                    parts = Text.Split(nameText, " "),
                    strIndex = List.PositionOf(parts, "str"),
                    extracted = if strIndex <> -1 and strIndex + 1 < List.Count(parts) then parts{strIndex + 1} else null
                in
                    extracted
            ),

            // Step 2: Get first and second Index values from mainTable
            firstIndex = try Record.Field(Table.FirstN(mainTable, 1){0}, "Index") otherwise null,
            secondIndex = try Record.Field(Table.FirstN(mainTable, 2){1}, "Index") otherwise null,

            // Step 3: Get max Outline Level from mainTable
            maxOutlineLevel = List.Max(Table.Column(mainTable, "Outline Level")),

            // Step 4: Add Predecessors column to mainTable
            result = Table.AddColumn(mainTable, "Predecessors", each 
                let
                    phaseValues = [Phase Values],
                    currentIndex = [Index],

                    // If Phase Values is null, skip all logic and return null
                    combinedPreds = if phaseValues = null then null else
                        let
                            // First predecessor logic (STR-based)
                            strList = List.Transform(phaseValues, each Text.Lower(_)),
                            filteredRows = Table.SelectRows(cleanedLookup, each List.Contains(strList, [ExtractedSTR])),
                            indexList = Table.Column(filteredRows, "Index"),
                            firstPred = Text.Combine(List.Transform(indexList, each Text.From(_)), ","),

                            // Sequential predecessor logic
                            predIndex = currentIndex - 1,
                            predRow = Table.SelectRows(mainTable, each [Index] = predIndex),
                            predOutline = if Table.RowCount(predRow) = 0 then null else Record.Field(predRow{0}, "Outline Level"),
                            secondPred = 
                                if currentIndex = firstIndex or currentIndex = secondIndex then null
                                else if predOutline <> maxOutlineLevel then null
                                else Text.From(predIndex),

                            // Combine both predecessor values cleanly
                            combined = 
                                if firstPred = "" and secondPred = null then null
                                else if firstPred <> "" and secondPred <> null then firstPred & "," & secondPred
                                else if firstPred <> "" then firstPred
                                else secondPred
                        in
                            combined
                in
                    combinedPreds
            )
        in
            result
in
    GetPredecessorIndexes