Attribute VB_Name = "ImportPQFilestoPowerQuery"

Sub ImportPQFilestoPowerQuery()
    Dim fd As FileDialog
    Dim selectedFiles As Variant
    Dim filePath As String
    Dim fileContent As String
    Dim fileName As String
    Dim pqEditor As Object
    Dim ws As Worksheet
    Dim qt As QueryTable
    Dim i As Integer

    ' Create FileDialog to select multiple .pq files
    Set fd = Application.FileDialog(msoFileDialogFilePicker)
    With fd
        .Title = "Select .pq Files to Import"
        .Filters.Clear
        .Filters.Add "Power Query Files", "*.pq"
        .AllowMultiSelect = True

        If .Show <> -1 Then Exit Sub ' User cancelled
        Set selectedFiles = .SelectedItems
    End With

    ' Loop through selected files
    For i = 1 To selectedFiles.Count
        filePath = selectedFiles(i)
        fileName = Mid(filePath, InStrRev(filePath, "\") + 1)
        fileName = Replace(fileName, ".pq", "")

        ' Read file content
        fileContent = ReadTextFile(filePath)

        ' Create a new query using M code
        Application.ActiveWorkbook.Queries.Add Name:=fileName, Formula:=fileContent
    Next i

    MsgBox "Imported " & selectedFiles.Count & " queries successfully!", vbInformation
End Sub

Function ReadTextFile(filePath As String) As String
    Dim fso As Object
    Dim ts As Object
    Set fso = CreateObject("Scripting.FileSystemObject")
    Set ts = fso.OpenTextFile(filePath, 1)
    ReadTextFile = ts.ReadAll
    ts.Close
End Function

