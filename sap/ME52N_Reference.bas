Attribute VB_Name = "ME52N_PR_Quantity_Date"
Option Explicit

Private Const SAP_DECIMAL_SEPARATOR As String = ","
Private Const MAT_FIELD As String = "wnd[0]/usr/subSUB0:SAPLMEGUI:0015/subSUB3:SAPLMEVIEWS:1100/subSUB2:SAPLMEVIEWS:1200/subSUB1:SAPLMEGUI:1301/subSUB2:SAPLMEGUI:3303/tabsREQ_ITEM_DETAIL/tabpTABREQDT4/ssubTABSTRIPCONTROL1SUB:SAPLMEGUI:3319/ctxtMEREQ3319-MATNR"
Private Const MAT_TAB As String = "wnd[0]/usr/subSUB0:SAPLMEGUI:0015/subSUB3:SAPLMEVIEWS:1100/subSUB2:SAPLMEVIEWS:1200/subSUB1:SAPLMEGUI:1301/subSUB2:SAPLMEGUI:3303/tabsREQ_ITEM_DETAIL/tabpTABREQDT4"
Private Const GRID_ID As String = "wnd[0]/usr/subSUB0:SAPLMEGUI:0015/subSUB2:SAPLMEVIEWS:1100/subSUB2:SAPLMEVIEWS:1200/subSUB1:SAPLMEGUI:3212/cntlGRIDCONTROL/shellcont/shell"
Private Const SELECT_ID As String = "wnd[1]/usr/subSUB0:SAPLMEGUI:0003/ctxtMEPO_SELECT-BANFN"
Private Const PR_LAYOUT As String = "/EXAMPLE"
Private Const LAYOUT_GRID_ID As String = "wnd[1]/usr/subSUB_CONFIGURATION:SAPLSALV_CUL_LAYOUT_CHOOSE:0500/cntlD500_CONTAINER/shellcont/shell"
Private mRunning As Boolean, layoutDone As Boolean, phase As String
Private mDocCol As Long, mQtyCol As Long, mDateCol As Long
Private mLogCol As Long, mMaterialCol As Long

Public Sub Update_PR_Quantity_Date_V5()
    Dim ws As Worksheet, sap As Object, engine As Object, ses As Object
    Dim r As Long, lastRow As Long, good As Long, bad As Long
    Dim oldCancel As Long, oldEvents As Boolean
    Dim reason As String, doc As String, stopped As Boolean
    ' Public source edition. Stop before accessing any worksheet or SAP session.
    MsgBox "Reference only. SAP automation is disabled.", vbInformation
    Exit Sub
    If mRunning Then Exit Sub
    oldCancel = Application.EnableCancelKey
    oldEvents = Application.EnableEvents
    phase = "Startup"
    On Error GoTo Fatal
    Set ws = ActiveSheet
    If ws.ProtectContents Then Err.Raise vbObjectError + 701, , "The worksheet is protected."
    ResolveColumns ws
    lastRow = ws.Cells(ws.Rows.count, mDocCol).End(xlUp).row
    If lastRow < 2 Then Err.Raise vbObjectError + 702, , "No PR numbers below the Document number header."
    Set sap = GetObject("SAPGUI")
    Set engine = sap.GetScriptingEngine
    Set ses = SingleSession(engine)
    WaitReady ses
    NoPopup ses
    layoutDone = False
    mRunning = True
    Application.EnableCancelKey = xlErrorHandler
    Application.EnableEvents = False
    For r = 2 To lastRow
        If IsError(ws.Cells(r, mDocCol).value) Then
            WriteLog ws, r, "ERROR - Invalid PR cell", False
            bad = bad + 1
        Else
            doc = Trim$(CStr(ws.Cells(r, mDocCol).Value2))
            If Len(doc) > 0 Then
                Application.StatusBar = "ME52N V5: Excel row " & r & " / " & lastRow & ", PR " & doc
                WriteLog ws, r, "PROCESSING", False, True
                reason = vbNullString
                If ProcessRow(ses, ws, r, doc, reason) Then
                    WriteLog ws, r, "GOOD", True
                    good = good + 1
                Else
                    WriteLog ws, r, "ERROR - " & reason, False
                    bad = bad + 1
                    If InStr(1, reason, "STOP:", vbTextCompare) > 0 Then
                        stopped = True
                        Exit For
                    End If
                End If
                DoEvents
            End If
        End If
    Next r
    GoTo Finish
Fatal:
    reason = phase & " [" & Err.number & "] " & Err.Description
    If Err.number = 18 Then reason = "Interrupted by user; check current PR in SAP before restarting."
    stopped = True
    If mRunning And r >= 2 And mLogCol > 0 Then
        On Error Resume Next
        WriteLog ws, r, "CHECK - " & reason, False
        On Error GoTo 0
    End If
Finish:
    Application.StatusBar = False
    Application.EnableCancelKey = oldCancel
    Application.EnableEvents = oldEvents
    mRunning = False
    If stopped Then
        MsgBox "Stopped. GOOD: " & good & "; ERROR: " & bad & vbCrLf & reason, vbExclamation
    Else
        MsgBox "Completed. GOOD: " & good & "; ERROR: " & bad, vbInformation
    End If
End Sub

Private Sub ResolveColumns(ByVal ws As Worksheet)
    Dim c As Long, lastCol As Long, header As String
    mDocCol = 0: mQtyCol = 0: mDateCol = 0: mLogCol = 0: mMaterialCol = 0
    lastCol = ws.Cells(1, ws.columns.count).End(xlToLeft).Column
    For c = 1 To lastCol
        If Not IsError(ws.Cells(1, c).value) Then
            header = HeaderKey(CStr(ws.Cells(1, c).Value2))
            Select Case header
                Case "documentnumber", "docnumber", "prnumber", "purchaserequisition"
                    AssignColumn mDocCol, c, "Document number"
                Case "quantity", "newquantity"
                    AssignColumn mQtyCol, c, "Quantity"
                Case "date", "deliverydate", "newdate"
                    AssignColumn mDateCol, c, "Date"
                Case "log", "status"
                    AssignColumn mLogCol, c, "LOG"
                Case "material", "materialnumber"
                    AssignColumn mMaterialCol, c, "Material"
            End Select
        End If
    Next c
    If mDocCol = 0 Then Fail "Missing header in row 1: Document number."
    If mQtyCol = 0 Then Fail "Missing header in row 1: Quantity."
    If mDateCol = 0 Then Fail "Missing header in row 1: Date."
    If mLogCol = 0 Then Fail "Missing header in row 1: LOG."
End Sub

Private Sub AssignColumn(ByRef target As Long, ByVal col As Long, ByVal label As String)
    If target <> 0 Then Fail "Duplicate column header: " & label & "."
    target = col
End Sub

Private Function HeaderKey(ByVal value As String) As String
    value = LCase$(Trim$(value))
    value = Replace(value, ChrW(160), "")
    value = Replace(value, " ", "")
    value = Replace(value, vbCr, "")
    value = Replace(value, vbLf, "")
    value = Replace(value, vbTab, "")
    value = Replace(value, "_", "")
    value = Replace(value, "-", "")
    HeaderKey = value
End Function

Private Function SingleSession(ByVal engine As Object) As Object
    Dim con As Object, s As Object, candidate As Object, n As Long
    For Each con In engine.children
        For Each s In con.children
            n = n + 1
            Set candidate = s
        Next s
    Next con
    If n <> 1 Then Err.Raise vbObjectError + 703, , _
        "Keep exactly one SAP session open, in the required system. Sessions found: " & n
    Set SingleSession = candidate
End Function

Private Function ProcessRow(ByVal ses As Object, ByVal ws As Worksheet, _
                            ByVal r As Long, ByVal doc As String, ByRef reason As String) As Boolean
    Dim qty As Double, targetDate As Date, grid As Object
    Dim material As String, sapMaterial As String, saveMessage As String
    Dim editing As Boolean
    Dim saveStarted As Boolean, saveConfirmed As Boolean, itemRow As Long
    On Error GoTo Failed
    phase = "Excel"
    If Not DigitsOnly(doc) Or Len(doc) > 10 Then Fail "Invalid PR number in Document number."
    If IsError(ws.Cells(r, mQtyCol).value) Then Fail "Invalid quantity in Quantity."
    If Len(Trim$(CStr(ws.Cells(r, mQtyCol).Value2))) = 0 Then Fail "Empty quantity in Quantity."
    If Not IsNumeric(ws.Cells(r, mQtyCol).Value2) Then Fail "Quantity must be numeric (Quantity)."
    qty = CDbl(ws.Cells(r, mQtyCol).Value2)
    If qty <= 0 Then Fail "Quantity must be greater than zero."
    targetDate = InputDate(ws.Cells(r, mDateCol))
    phase = "Open PR"
    OpenPR ses, doc
    phase = "Find grid before quantity"
    Set grid = ses.findById(GRID_ID)
    itemRow = SingleItemRow(grid)
    If mMaterialCol > 0 Then
        If IsError(ws.Cells(r, mMaterialCol).value) Then Fail "Invalid Material cell."
        material = Trim$(CStr(ws.Cells(r, mMaterialCol).Value2))
    End If
    If Len(material) > 0 Then
        phase = "Verify MATNR"
        sapMaterial = ReadMaterial(ses, grid)
        If NormalizeID(material) <> NormalizeID(sapMaterial) Then Fail "Material mismatch: SAP " & sapMaterial & "; Excel " & material
    End If
    phase = "Refresh grid after material check"
    Set grid = ses.findById(GRID_ID)
    phase = "Quantity"
    editing = True
    grid.ModifyCell itemRow, "MENGE", QuantityText(qty)
    grid.CurrentCellColumn = "MENGE"
    grid.PressEnter
    Settle ses
    phase = "Find grid after quantity"
    Set grid = ses.findById(GRID_ID)
    phase = "Date"
    grid.ModifyCell itemRow, "EEIND", Format$(targetDate, "dd.mm.yyyy")
    grid.CurrentCellColumn = "EEIND"
    grid.PressEnter
    Settle ses
    phase = "Check values"
    CheckValues ses, qty, targetDate
    phase = "Save"
    saveStarted = True
    ses.findById("wnd[0]").sendVKey 11
    Settle ses, True
    saveMessage = CStr(ses.findById("wnd[0]/sbar").text)
    saveConfirmed = True
    phase = "Open PR"
    OpenPR ses, doc
    phase = "Check values"
    CheckValues ses, qty, targetDate
    ProcessRow = True
    Exit Function
Failed:
    If Err.number = 18 Then Err.Raise 18, , "Interrupted by user."
    reason = phase & " [" & Err.number & "] " & Err.Description
    If editing And Not saveStarted Then reason = "STOP: Check unsaved PR. " & reason
    If saveStarted And Not saveConfirmed Then reason = "STOP: Save result is uncertain. " & reason
    If saveConfirmed Then reason = "STOP: Save completed, but reload verification failed. " & reason
    If Right$(reason, 2) = "] " Then reason = "STOP: " & reason & "No description"
    On Error Resume Next
    If ses.Busy Then reason = "STOP: SAP is still busy. " & reason
    If Not ses.findById("wnd[1]", False) Is Nothing Then reason = "STOP: SAP dialog needs inspection. " & reason
    On Error GoTo 0
End Function

Private Sub OpenPR(ByVal ses As Object, ByVal doc As String)
    WaitReady ses
    NoPopup ses
    If Not layoutDone Then
    phase = "Start ME52N"
    ses.findById("wnd[0]/tbar[0]/okcd").text = "/nme52n"
    ses.findById("wnd[0]").sendVKey 0
    Settle ses
    End If
    phase = "Select PR"
    ses.findById("wnd[0]/mbar/menu[0]/menu[0]").Select
    WaitReady ses
    phase = "Open PR"
    ses.findById(SELECT_ID).text = doc
    ses.findById("wnd[1]/tbar[0]/btn[0]").Press
    Settle ses
    If Not layoutDone Then
        phase = "Layout /EXAMPLE"
        ApplyPRLayout ses
        layoutDone = True
    End If
End Sub

Private Sub ApplyPRLayout(ByVal ses As Object)
    Dim chooser As Object, columns As Object, key As Variant
    Dim i As Long, foundRow As Long, matches As Long, foundColumn As String
    Dim nameColumn As String, rowMatched As Boolean, value As String
    Dim detail As String
    On Error GoTo Failed
    WaitReady ses
    NoPopup ses
    ses.findById(GRID_ID).PressToolbarButton "&MB_VARIANT"
    WaitReady ses
    Set chooser = ses.findById(LAYOUT_GRID_ID)
    Set columns = chooser.ColumnOrder
    For Each key In columns
        If StrComp(CStr(key), "VARIANT", vbTextCompare) = 0 Then
            nameColumn = CStr(key)
            Exit For
        End If
    Next key
    foundRow = -1
    For i = 0 To CLng(chooser.RowCount) - 1
        chooser.FirstVisibleRow = i
        rowMatched = False
        For Each key In columns
            If Len(nameColumn) = 0 Or CStr(key) = nameColumn Then
                value = Trim$(CStr(chooser.GetCellValue(i, CStr(key))))
                If StrComp(value, PR_LAYOUT, vbTextCompare) = 0 Then
                    rowMatched = True
                    foundColumn = CStr(key)
                    Exit For
                End If
            End If
        Next key
        If rowMatched Then
            matches = matches + 1
            foundRow = i
        End If
    Next i
    If matches = 0 Then Fail "STOP: Layout " & PR_LAYOUT & " is not available for this SAP user."
    If matches > 1 Then Fail "STOP: Multiple layouts named " & PR_LAYOUT & "; resolve duplicate variants in SAP."
    chooser.FirstVisibleRow = foundRow
    chooser.SetCurrentCell foundRow, foundColumn
    chooser.ClickCurrentCell
    Settle ses
    Exit Sub
Failed:
    If Err.number = 18 Then Err.Raise 18, , "Interrupted by user."
    detail = Err.number & " " & Err.Description
    Fail "STOP: Could not apply layout " & PR_LAYOUT & ". No new changes made to this PR. " & detail
End Sub

Private Sub Settle(ByVal ses As Object, Optional ByVal saving As Boolean = False)
    Dim n As Long, bar As Object, kind As String
    For n = 1 To 8
        WaitReady ses
        NoPopup ses
        Set bar = ses.findById("wnd[0]/sbar")
        kind = CStr(bar.MessageType)
        If kind = "E" Or kind = "A" Then Fail "SAP " & kind & " " & CStr(bar.text)
        If kind = "W" Or kind = "I" Then
            ses.findById("wnd[0]").sendVKey 0
        Else
            If saving And kind <> "S" Then Fail "STOP: SAP did not confirm saving: " & CStr(bar.text)
            Exit Sub
        End If
    Next n
    Fail "Repeated SAP warning: " & CStr(bar.text)
End Sub

Private Sub CheckValues(ByVal ses As Object, ByVal qty As Double, ByVal d As Date)
    Dim g As Object, actual As Double, actualDate As Date, itemRow As Long
    Set g = ses.findById(GRID_ID)
    itemRow = SingleItemRow(g)
    phase = "Check MENGE"
    actual = SAPQuantity(CStr(g.GetCellValue(itemRow, "MENGE")))
    If Abs(actual - qty) > 0.0000001 * (1 + Abs(qty)) Then _
        Fail "Quantity verification failed: SAP " & CStr(g.GetCellValue(itemRow, "MENGE")) & "; expected " & CStr(qty)
    phase = "Check EEIND"
    actualDate = ParseDateText(CStr(g.GetCellValue(itemRow, "EEIND")))
    If actualDate <> d Then Fail "Date verification failed: SAP " & Format$(actualDate, "dd.mm.yyyy")
End Sub

Private Function ReadMaterial(ByVal ses As Object, ByVal g As Object) As String
    Dim k As Variant, key As String, names As String
    Dim fld As Object, detailTab As Object
    phase = "Find Material column"
    For Each k In g.ColumnOrder
        key = CStr(k)
        names = names & " " & key
        Select Case UCase$(key)
            Case "MATNR", "MATNR_LONG", "MATNR_EXTERNAL"
                phase = "Read " & key
                ReadMaterial = Trim$(CStr(g.GetCellValue(0, key)))
                Exit Function
        End Select
    Next k
    phase = "Item Detail MATNR"
    Set fld = ses.findById(MAT_FIELD, False)
    If fld Is Nothing Then
        Set detailTab = ses.findById(MAT_TAB, False)
        If detailTab Is Nothing Then Fail "STOP: Expand Item Detail and open Material Data in ME52N."
        detailTab.Select
        Settle ses
        Set fld = ses.findById(MAT_FIELD, False)
    End If
    If fld Is Nothing Then Fail "STOP: MEREQ3319-MATNR unavailable. Check Material Data."
    ReadMaterial = Trim$(CStr(fld.Text))
    If Len(ReadMaterial) = 0 Then Fail "STOP: Empty Material in Item Detail."
End Function

Private Function SingleItemRow(ByVal grid As Object) As Long
    Dim i As Long, n As Long, v As String
    phase = "Count items"
    n = CLng(grid.RowCount)
    If n < 1 Then Fail "STOP: Empty PR."
    For i = 0 To n - 1
        If n > 1 Then ShowItem grid, i
        phase = "Read MENGE row " & (i + 1)
        v = Trim$(CStr(grid.GetCellValue(i, "MENGE")))
        If i = 0 And Len(v) = 0 Then Fail "STOP: First quantity is blank."
        If i > 0 And Len(v) > 0 Then Fail "Multiple quantities. Check PR manually."
    Next i
    If n > 1 Then ShowItem grid, 0
    SingleItemRow = 0
End Function

Private Sub ShowItem(ByVal grid As Object, ByVal idx As Long)
    Dim topRow As Long, pageSize As Long
    phase = "Scroll to row " & (idx + 1)
    topRow = CLng(grid.FirstVisibleRow)
    pageSize = CLng(grid.VisibleRowCount)
    If pageSize < 1 Then Fail "STOP: Expand Item Overview."
    If idx < topRow Or idx >= topRow + pageSize Then
        grid.FirstVisibleRow = idx
        DoEvents
        topRow = CLng(grid.FirstVisibleRow)
        If idx < topRow Or idx >= topRow + pageSize Then Fail "STOP: Item is outside visible area."
    End If
End Sub

Private Sub WaitReady(ByVal ses As Object)
    Dim started As Date
    started = Now
    Do While ses.Busy
        DoEvents
        If DateDiff("s", started, Now) > 90 Then Fail "STOP: SAP did not respond within 90 seconds."
    Loop
End Sub

Private Sub NoPopup(ByVal ses As Object)
    Dim pop As Object
    Set pop = ses.findById("wnd[1]", False)
    If Not pop Is Nothing Then Fail "STOP: Unexpected SAP dialog: " & CStr(pop.text)
End Sub

Private Function QuantityText(ByVal value As Double) As String
    Dim s As String
    If value = Fix(value) Then
        s = Format$(value, "0")
    Else
        s = Format$(value, "0.###############")
    End If
    QuantityText = Replace(s, Application.International(xlDecimalSeparator), SAP_DECIMAL_SEPARATOR)
End Function

Private Function SAPQuantity(ByVal value As String) As Double
    Dim groupSep As String, s As String
    groupSep = ","
    If SAP_DECIMAL_SEPARATOR = "," Then groupSep = "."
    s = Replace(Replace(Replace(Trim$(value), " ", ""), ChrW(160), ""), groupSep, "")
    s = Replace(s, SAP_DECIMAL_SEPARATOR, Application.International(xlDecimalSeparator))
    If Not IsNumeric(s) Then Fail "Cannot read SAP quantity: " & value
    SAPQuantity = CDbl(s)
End Function

Private Function InputDate(ByVal cell As Range) As Date
    If IsError(cell.value) Then Fail "Invalid date in Date column."
    If IsNumeric(cell.Value2) And Len(CStr(cell.Value2)) > 0 Then
        If Not IsDate(cell.value) Then
            InputDate = DateSerial(1899, 12, 30) + CDbl(cell.Value2)
            If cell.Worksheet.Parent.Date1904 Then InputDate = InputDate + 1462
        Else
            InputDate = CDate(cell.value)
        End If
    Else
        InputDate = ParseDateText(CStr(cell.Value2))
    End If
    If Year(InputDate) < 1900 Or Year(InputDate) > 2100 Then Fail "Invalid delivery date in Date column."
    If InputDate <> DateValue(InputDate) Then Fail "Date column must not contain a time."
End Function

Private Function ParseDateText(ByVal value As String) As Date
    Dim parts As Variant, dd As Long, mm As Long, yy As Long, d As Date
    parts = Split(Replace(Replace(Trim$(value), "/", "."), "-", "."), ".")
    If UBound(parts) <> 2 Then Fail "Use a date in dd.mm.yyyy format: " & value
    If Not DigitsOnly(CStr(parts(0))) Or Not DigitsOnly(CStr(parts(1))) Or Not DigitsOnly(CStr(parts(2))) Then _
        Fail "Invalid date: " & value
    If Len(parts(0)) = 4 Then
        yy = CLng(parts(0)): mm = CLng(parts(1)): dd = CLng(parts(2))
    Else
        If Len(parts(2)) <> 4 Then Fail "Use a four-digit year: " & value
        dd = CLng(parts(0)): mm = CLng(parts(1)): yy = CLng(parts(2))
    End If
    If yy < 1900 Or yy > 2100 Or mm < 1 Or mm > 12 Or dd < 1 Or dd > 31 Then Fail "Invalid date: " & value
    d = DateSerial(yy, mm, dd)
    If Day(d) <> dd Or Month(d) <> mm Or Year(d) <> yy Then Fail "Invalid date: " & value
    ParseDateText = d
End Function

Private Function DigitsOnly(ByVal value As String) As Boolean
    If Len(value) = 0 Then Exit Function
    DigitsOnly = Not (value Like "*[!0-9]*")
End Function

Private Function NormalizeID(ByVal value As String) As String
    value = Trim$(value)
    Do While Len(value) > 1 And Left$(value, 1) = "0"
        value = Mid$(value, 2)
    Loop
    NormalizeID = UCase$(value)
End Function

Private Sub WriteLog(ByVal ws As Worksheet, ByVal r As Long, ByVal value As String, _
                     ByVal ok As Boolean, Optional ByVal processing As Boolean = False)
    With ws.Cells(r, mLogCol)
        .value = value
        If processing Then
            .Interior.color = RGB(255, 235, 156)
            .Font.color = RGB(156, 101, 0)
        ElseIf ok Then
            .Interior.color = RGB(198, 239, 206)
            .Font.color = RGB(0, 97, 0)
        Else
            .Interior.color = RGB(255, 199, 206)
            .Font.color = RGB(156, 0, 6)
        End If
    End With
End Sub

Private Sub Fail(ByVal message As String)
    Err.Raise vbObjectError + 710, "ME52N PR update", message
End Sub
