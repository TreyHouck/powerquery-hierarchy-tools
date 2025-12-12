( mainTable as table,refTable as table) as table =>
let
    IndexList = Table.Column(refTable, "Index"),
    MaxIndexValue = if List.IsEmpty(IndexList) then 0 else List.Max(IndexList),
    IndexedTable = Table.AddIndexColumn(mainTable, "Index", MaxIndexValue + 1, 1, Int64.Type),
    ReorderedTable = Table.ReorderColumns(IndexedTable, List.InsertRange(List.RemoveItems(Table.ColumnNames(IndexedTable), {"Index"}), 0, {"Index"}))
in
    ReorderedTable