Attribute VB_Name = "MergePendingWords"
Option Explicit

' ============================================================
' 并入待加词（清风输入法 快捷加词 配套宏，v25）
' 作用：把 待加词.txt（和本 Excel 在同一文件夹，每行 编码<Tab>词）里的词，
'       写进「第一个工作表（主码表）」对应编码那一行最后一个候选的后面，
'       新写入的单元格填充黄色；然后清空（或只保留没写进去的词）待加词.txt。
' 规则：
'   1. 已存在：所有 A1 为「编码」的工作表里，该编码下已有这个词，就跳过。
'   2. 编码行已存在：写在这一行最后一个候选后面一格；候选格已满的词保留在待加词.txt 里。
'   3. 编码行不存在：在主码表最后一行新增一行（A 列编码，B 列词）。
'   4. 宏不会自动保存文件，请检查后自己按 Ctrl+S；保存后输入法会自动重新读取。
' 用法：打开码表 Excel -> 按 Alt+F8 -> 选 并入待加词 -> 运行。
' ============================================================

Private Const PENDING_NAME As String = "待加词.txt"

Public Sub 并入待加词()
    Dim wb As Workbook
    Set wb = ActiveWorkbook
    If wb.Path = "" Then
        MsgBox "请先保存本工作簿，再运行。", vbExclamation
        Exit Sub
    End If

    Dim pendPath As String
    pendPath = wb.Path & "\" & PENDING_NAME
    If Dir(pendPath) = "" Then
        MsgBox "没有找到待加词文件：" & vbCrLf & pendPath, vbExclamation
        Exit Sub
    End If

    Dim codes() As String, words() As String, n As Long
    n = LoadPending(pendPath, codes, words)
    If n = 0 Then
        MsgBox "待加词文件是空的，没有要并入的词。", vbInformation
        Exit Sub
    End If

    Dim main As Worksheet
    Set main = wb.Worksheets(1)
    If CStr(main.Cells(1, 1).Value) <> "编码" Then
        MsgBox "第一个工作表的 A1 不是「编码」，不是主码表，已停止。", vbExclamation
        Exit Sub
    End If

    If MsgBox("待加词有 " & n & " 个词。" & vbCrLf & vbCrLf & _
              "并入前建议先把本 Excel 另存一份备份。" & vbCrLf & _
              "现在并入吗？", vbQuestion + vbYesNo, "并入待加词") <> vbYes Then Exit Sub

    Dim oldScreen As Boolean, oldEvents As Boolean, oldCalc As XlCalculation
    oldScreen = Application.ScreenUpdating
    oldEvents = Application.EnableEvents
    oldCalc = Application.Calculation
    Application.ScreenUpdating = False
    Application.EnableEvents = False
    Application.Calculation = xlCalculationManual
    On Error GoTo Fin

    ' 只关心待加词里出现过的编码
    Dim need As Object
    Set need = CreateObject("Scripting.Dictionary")
    Dim i As Long
    For i = 1 To n
        need(codes(i)) = True
    Next i

    ' 扫描所有「编码」工作表：记录已有的「编码|词」，以及主码表里各编码所在的行
    Dim exists As Object, mainRow As Object
    Set exists = CreateObject("Scripting.Dictionary")
    Set mainRow = CreateObject("Scripting.Dictionary")
    Dim ws As Worksheet, lastRow As Long, lastCol As Long
    Dim colA As Variant, rowVals As Variant, r As Long, c As Long, key As String
    Dim mainLastRow As Long, mainLastCol As Long
    For Each ws In wb.Worksheets
        If CStr(ws.Cells(1, 1).Value) = "编码" Then
            lastRow = ws.Cells(ws.Rows.Count, 1).End(xlUp).Row
            lastCol = ws.UsedRange.Column + ws.UsedRange.Columns.Count - 1
            If lastCol < 3 Then lastCol = 3
            If lastRow >= 2 Then
                colA = ws.Range(ws.Cells(1, 1), ws.Cells(lastRow, 1)).Value
                For r = 2 To lastRow
                    key = LCase(Trim(CStr(colA(r, 1))))
                    If need.exists(key) Then
                        rowVals = ws.Range(ws.Cells(r, 2), ws.Cells(r, lastCol)).Value
                        For c = 1 To UBound(rowVals, 2)
                            If CStr(rowVals(1, c)) <> "" Then exists(key & "|" & CStr(rowVals(1, c))) = True
                        Next c
                        If ws.Name = main.Name Then mainRow(key) = r
                    End If
                Next r
            End If
            If ws.Name = main.Name Then
                mainLastRow = lastRow
                mainLastCol = lastCol
            End If
        End If
    Next ws

    ' 逐个并入
    Dim added As Long, skipped As Long, newCodes As Long, full As Long
    Dim skippedList As String, keepCodes() As String, keepWords() As String, keep As Long
    ReDim keepCodes(1 To n): ReDim keepWords(1 To n)
    Dim cl As Long, target As Long
    For i = 1 To n
        key = codes(i) & "|" & words(i)
        If exists.exists(key) Then
            skipped = skipped + 1
            If skipped <= 10 Then skippedList = skippedList & "  " & words(i) & " (" & codes(i) & ")" & vbCrLf
        ElseIf mainRow.exists(codes(i)) Then
            r = mainRow(codes(i))
            cl = 1
            For c = mainLastCol To 2 Step -1
                If CStr(main.Cells(r, c).Value) <> "" Then cl = c: Exit For
            Next c
            target = cl + 1
            If target > mainLastCol Then
                full = full + 1
                keep = keep + 1: keepCodes(keep) = codes(i): keepWords(keep) = words(i)
            Else
                With main.Cells(r, target)
                    .Value = words(i)
                    .Interior.Color = RGB(255, 255, 0)
                End With
                exists(key) = True
                added = added + 1
            End If
        Else
            mainLastRow = mainLastRow + 1
            main.Cells(mainLastRow, 1).Value = codes(i)
            With main.Cells(mainLastRow, 2)
                .Value = words(i)
                .Interior.Color = RGB(255, 255, 0)
            End With
            mainRow(codes(i)) = mainLastRow
            exists(key) = True
            added = added + 1
            newCodes = newCodes + 1
        End If
    Next i

    ' 清空待加词文件（候选格已满的词保留）
    SavePending pendPath, keepCodes, keepWords, keep

    Dim msg As String
    msg = "并入 " & added & " 个词（其中新编码 " & newCodes & " 个，已填黄色）。"
    If skipped > 0 Then msg = msg & vbCrLf & "已存在、跳过 " & skipped & " 个：" & vbCrLf & skippedList
    If full > 0 Then msg = msg & vbCrLf & "候选格已满、保留在待加词.txt 里：" & full & " 个。"
    msg = msg & vbCrLf & "请检查后按 Ctrl+S 保存，保存后输入法会自动重新读取。"

Fin:
    Application.Calculation = oldCalc
    Application.EnableEvents = oldEvents
    Application.ScreenUpdating = oldScreen
    If Err.Number <> 0 Then
        MsgBox "并入过程出错：" & Err.Description & vbCrLf & _
               "待加词文件未被改动或只改了一部分，请检查后重试。", vbCritical
    Else
        MsgBox msg, vbInformation, "并入待加词"
    End If
End Sub

' 读待加词文件（UTF-8，每行 编码<Tab>词）。返回词数，数据放进 codes()/words()（1 起）。
Private Function LoadPending(ByVal path As String, ByRef codes() As String, ByRef words() As String) As Long
    Dim st As Object, text As String
    Set st = CreateObject("ADODB.Stream")
    st.Type = 2
    st.Charset = "utf-8"
    st.Open
    st.LoadFromFile path
    text = st.ReadText
    st.Close
    If Len(text) > 0 Then
        If AscW(Left(text, 1)) = &HFEFF Then text = Mid(text, 2)
    End If
    text = Replace(text, vbCr, "")
    Dim lines() As String, parts() As String, i As Long, n As Long
    lines = Split(text, vbLf)
    ReDim codes(1 To UBound(lines) + 1)
    ReDim words(1 To UBound(lines) + 1)
    For i = 0 To UBound(lines)
        If InStr(lines(i), vbTab) > 0 Then
            parts = Split(lines(i), vbTab)
            If Trim(parts(0)) <> "" And Trim(parts(1)) <> "" Then
                n = n + 1
                codes(n) = LCase(Trim(parts(0)))
                words(n) = Trim(parts(1))
            End If
        End If
    Next i
    LoadPending = n
End Function

' 重写待加词文件：keep=0 就写成空文件，否则只写保留的词（UTF-8，带 BOM，输入法能读）。
Private Sub SavePending(ByVal path As String, ByRef codes() As String, ByRef words() As String, ByVal keep As Long)
    If keep = 0 Then
        Dim f As Integer
        f = FreeFile
        Open path For Output As #f
        Close #f
        Exit Sub
    End If
    Dim s As String, i As Long
    For i = 1 To keep
        s = s & codes(i) & vbTab & words(i) & vbCrLf
    Next i
    Dim st As Object
    Set st = CreateObject("ADODB.Stream")
    st.Type = 2
    st.Charset = "utf-8"
    st.Open
    st.WriteText s
    st.SaveToFile path, 2
    st.Close
End Sub
