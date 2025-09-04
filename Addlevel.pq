// AddLevel: Adds hierarchical outline levels to a table based on header inputs.
// Parameters:
// - tbl: The input table.
// - headerTable: A table with a "Header" column containing header names.
// - headerText: A single header name as text.
// - reverseOutlineOrder: Optional. Reverses the outline level numbering.

(tbl as table,
 headerTable as nullable table,
 headerText as nullable text,
 optional reverseOutlineOrder as nullable logical) as table =>
let
    // Step 0: Set default value for optional logical parameter
    reverseOutlineOrder = if reverseOutlineOrder = null then false else reverseOutlineOrder,

    // Step 1: Detect max existing outline level
    colNames = Table.ColumnNames(tbl),
    hasOutlineLevel = List.Contains(colNames, "Outline Level"),
    existingOutlineLevels = if hasOutlineLevel then Table.Column(tbl, "Outline Level") else {},
    maxExistingLevel = if List.Count(existingOutlineLevels) > 0 then List.Max(existingOutlineLevels) else 0,
    parentLevel = maxExistingLevel + 1,

    // Step 2: Normalize headers input to a list
    headerListFromTable = if headerTable <> null then Table.Column(headerTable, "Header") else {},
    headerListFromText = if headerText <> null then {headerText} else {},
    headerList = List.Distinct(List.Combine({headerListFromTable, headerListFromText})),

    // Step 3: Remove any rows where Name matches a header
    filteredTbl = Table.SelectRows(tbl, each not List.Contains(headerList, Record.Field(_, "Name"))),

    // Step 4: Generate expanded rows for each header
    expandedRecords = List.Combine(
        List.Transform(headerList, (headerName) =>
            let
                // Create a blank parent row with header name
                blankRow = Record.FromList(List.Repeat({null}, List.Count(colNames)), colNames),
                parentRow = Record.TransformFields(blankRow, {{"Name", each headerName}}),
                parentRowWithOutline = if Record.HasFields(parentRow, "Outline Level") then
                    Record.TransformFields(parentRow, {{"Outline Level", each parentLevel}})
                else
                    Record.AddField(parentRow, "Outline Level", parentLevel),

                // Adjust child outline levels
                childRowsWithAdjustedOutline = if hasOutlineLevel then
                    Table.TransformColumns(
                        filteredTbl,
                        {{"Outline Level", each parentLevel + _, type number}}
                    )
                else
                    Table.AddColumn(filteredTbl, "Outline Level", each parentLevel + 1, type number),

                // Combine parent and children
                combined = Table.Combine({Table.FromRecords({parentRowWithOutline}), childRowsWithAdjustedOutline})
            in
                Table.ToRecords(combined)
        )
    ),

    // Step 5: Convert back to table
    hierarchyTable = Table.FromRecords(expandedRecords),

    // Step 6: Reverse outline levels if requested
    finalTable = if reverseOutlineOrder then
        let
            maxLevel = List.Max(Table.Column(hierarchyTable, "Outline Level")),
            reversed = Table.TransformColumns(hierarchyTable, {{"Outline Level", each maxLevel - _, type number}})
        in
            reversed
    else
        hierarchyTable
in
    finalTable