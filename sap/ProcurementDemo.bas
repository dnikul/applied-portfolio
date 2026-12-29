Attribute VB_Name = "ProcurementDemo"
Option Explicit

' Offline decision rules. No SAP session, network calls or file writes.
Public Function Decide(ByVal flow, ByVal expected, ByVal observed, ByVal matches, ByVal amount, ByVal phase)
    Decide = "REVIEW"
    If phase = "Confirmed" Then
        Decide = "SKIP"
        Exit Function
    End If
    If phase = "Timeout" Then
        Decide = "RECONCILE"
        Exit Function
    End If
    If phase <> "New" Or matches <> 1 Then Exit Function
    If Len(Trim(expected)) = 0 Or expected <> observed Then Exit Function
    Select Case flow
        Case "PR"
            If amount > 0 And amount = Int(amount) Then Decide = "READY"
        Case "PO"
            If amount = 0 Then Decide = "CHECK CLOSURE"
        Case "Report"
            If amount > 0 And amount = Int(amount) Then Decide = "INCLUDE"
    End Select
End Function

Public Sub BuildProcurementDemo()
    Dim book As Workbook, sheet As Worksheet, samples, item, rowNo As Long, colNo As Long
    Dim decision As String, grid As ListObject
    samples = Array( _
        Array("PR", "R01/10", "M-01", "M-01", 1, 24, "New", "READY"), _
        Array("PR", "R02/10", "M-02", "M-03", 1, 12, "New", "REVIEW"), _
        Array("PR", "R03/10", "M-03", "M-03", 1, 0, "New", "REVIEW"), _
        Array("PR", "R04/10", "M-04", "M-04", 1, 6, "Timeout", "RECONCILE"), _
        Array("PO", "P01/10", "P01/10", "P01/10", 1, 0, "New", "CHECK CLOSURE"), _
        Array("PO", "P02/10", "P02/10", "P02/10", 2, 0, "New", "REVIEW"), _
        Array("PO", "P03/10", "P03/10", "P03/10", 1, 6, "New", "REVIEW"), _
        Array("PO", "P04/10", "P04/10", "P04/10", 1, 0, "Confirmed", "SKIP"), _
        Array("Report", "E01", "P01/10", "P01/10", 1, 24, "New", "INCLUDE"), _
        Array("Report", "E02", "P02/10", "", 0, 12, "New", "REVIEW"), _
        Array("Report", "E03", "P03/10", "P03/10", 2, 8, "New", "REVIEW"))
    Set book = Application.Workbooks.Add(xlWBATWorksheet)
    Set sheet = book.Worksheets(1)
    sheet.Name = "Decision log"
    sheet.Range("A1").Value = "Procurement review  /  Fictional data"
    sheet.Range("A2").Value = "Units = requested (PR), outstanding (PO) or exported (Report). No SAP changes are made."
    sheet.Range("A4:I4").Value = Array("Flow", "Record", "Expected key", "Observed key", "Matches", "Units", "Prior state", "Decision", "Test")
    rowNo = 5
    For Each item In samples
        For colNo = 0 To 6
            sheet.Cells(rowNo, colNo + 1).Value = item(colNo)
        Next colNo
        decision = Decide(item(0), item(2), item(3), item(4), item(5), item(6))
        sheet.Cells(rowNo, 8).Value = decision
        sheet.Cells(rowNo, 9).Value = IIf(decision = item(7), "PASS", "FAIL")
        rowNo = rowNo + 1
    Next item
    Set grid = sheet.ListObjects.Add(xlSrcRange, sheet.Range("A4:I" & (rowNo - 1)), , xlYes)
    grid.TableStyle = "TableStyleMedium2"
    sheet.Columns("A:I").ColumnWidth = 17
    sheet.Columns("H").ColumnWidth = 22
    sheet.Range("A1").Font.Size = 16
    sheet.Range("A1").Font.Bold = True
    sheet.Rows(1).RowHeight = 28
End Sub
