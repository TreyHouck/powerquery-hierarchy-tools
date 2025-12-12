let
    PhaseList = (MainTable as table, ReferenceTable as table, ReferenceColumnName as text) =>
        let
            AddPhaseValues = Table.AddColumn(MainTable, "Phase Values", each 
                let
                    startStr = [Start STR],
                    finishStr = [Finish STR],
                    
                    // Find rows in ReferenceTable where ReferenceColumnName matches startStr and finishStr
                    startRow = Table.SelectRows(ReferenceTable, each Record.Field(_, ReferenceColumnName) = startStr),
                    finishRow = Table.SelectRows(ReferenceTable, each Record.Field(_, ReferenceColumnName) = finishStr),
                    
                    // Extract Index values
                    startIndex = if Table.IsEmpty(startRow) then null else Record.Field(startRow{0}, "Index"),
                    finishIndex = if Table.IsEmpty(finishRow) then null else Record.Field(finishRow{0}, "Index"),

                    // Determine bounds
                    lowerBound = List.Min({startIndex, finishIndex}),
                    upperBound = List.Max({startIndex, finishIndex}),

                    // Filter rows between bounds
                    filteredRows = if startIndex <> null and finishIndex <> null then
                        Table.SelectRows(ReferenceTable, each [Index] >= lowerBound and [Index] <= upperBound)
                    else
                        null,

                    // Sort rows based on direction
                    sortedRows = if filteredRows <> null then
                        if startIndex <= finishIndex then
                            Table.Sort(filteredRows, {{"Index", Order.Ascending}})
                        else
                            Table.Sort(filteredRows, {{"Index", Order.Descending}})
                    else
                        null,

                    // Extract values from the dynamic column
                    valueList = if sortedRows <> null then
                        List.Transform(Table.ToRecords(sortedRows), each Record.Field(_, ReferenceColumnName))
                    else
                        null
                in
                    valueList
            )
        in
            AddPhaseValues
in
    PhaseList