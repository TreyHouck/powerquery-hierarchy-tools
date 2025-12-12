// Adds a new column computed from primary/fallback, then moves it to the far right.
let
    Coalesce = (tbl as table, primaryCol as text, fallbackCol as text, newColName as text) as table =>
        let
            Added = Table.AddColumn(
                tbl,
                newColName,
                (row as record) =>
                    let
                        v = Record.Field(row, primaryCol)
                    in
                        if v = null or (Value.Is(v, type text) and Text.Trim(v) = "")
                        then Record.Field(row, fallbackCol)
                        else v,
                type text
            ),
            // Put new column last using a simple list expression
            Reordered = Table.ReorderColumns(
                Added,
                               List.Combine({
                    List.RemoveItems(Table.ColumnNames(Added), { newColName }),
                    { newColName }
                })
            )
        in
            Reordered
in
    Coalesce