(tbl as table,
 headerTable as nullable table,
 headerText as nullable text,
 optional appendHeaderToName as nullable logical) as table =>
let
    // Step 0: Set default value for optional logical parameter
    appendHeaderToName = if appendHeaderToName = null then false else appendHeaderToName,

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

                // Adjust child outline levels and optionally append header name
                childRowsWithAdjustedOutline = 
                    if hasOutlineLevel then
                        Table.TransformColumns(
                            filteredTbl,
                            {
                                {"Outline Level", each parentLevel + _, type number},
                                {"Name", each if appendHeaderToName then _ & " - " & headerName else _, type text}
                            }
                        )
                    else
                        Table.TransformColumns(
                        Table.AddColumn(filteredTbl, "Outline Level", each parentLevel + 1, type number),
                        {{"Name", each if appendHeaderToName then _ & " - " & headerName else _, type text}}),

                // Combine parent and children
                combined = Table.Combine({Table.FromRecords({parentRowWithOutline}), childRowsWithAdjustedOutline})
            in
                Table.ToRecords(combined)
        )
    ),

    // Step 5: Convert back to table
    finalTable = Table.FromRecords(expandedRecords)
in
    finalTable