#Requires AutoHotkey v2.0
#SingleInstance Force

commandNames := LoadCommandNames()
autocompleteEnabled := true

ToolTip("AI Writing Assistant is now running.", , , 4)
SetTimer(HideStartupStatus, -3000)

^+Enter::
{
    KeyWait("Ctrl")
    KeyWait("Shift")
    KeyWait("Enter")

    targetWindow := WinGetID("A")
    capturedText := CaptureText()

    if capturedText = ""
    {
        return
    }

    if SubStr(LTrim(capturedText), 1, 1) != "/"
    {
        return
    }

    try
    {
        ; Testing Time
        SetTimer(ShowWorking, -300)
        
        try
        {
            result := TransformText(capturedText)
        }
        finally
        {
            SetTimer(ShowWorking, 0)
            ToolTip("", , , 3)
        }

        if Trim(result) = ""
        {
            MsgBox("The AI returned an empty response.")
            return
        }

        if !WinActive("ahk_id " targetWindow)
        {
            MsgBox("The active window has changed.")
            return
        }

        currentText := CaptureText()

        if !(currentText == capturedText)
        {
            MsgBox("The original text has changed.")
            return
        }

        if !WinActive("ahk_id " targetWindow)
        {
            return
        }

        ReplaceText(result)
    }
    catch Error as err
    {
        MsgBox(err.Message "`nLine: " err.Line)
    }
}

#HotIf Autocompleteallowed()

~/::
{
    ShowAutocomplete()
}

#HotIf 

; Shows current process name (Ctrl + Alt + i)
^!i::
{
    MsgBox(WinGetProcessName("A"))
}

; Enables or disable autocomplete (Ctrl + Alt + u)
^!u::
{
    global autocompleteEnabled

    autocompleteEnabled := !autocompleteEnabled

    if autocompleteEnabled
    {
        ToolTip("Autocomplete: ON", , , 2)
    }
    else
    {
        ToolTip("Autocomplete: OFF", , , 2)
    }

    SetTimer(HideStatus, -2000)
}

HideStatus()
{
    ToolTip("", , , 2)
}

CaptureText()
{
    ;Saves the previous content of the clipboard
    savedClipboard := ClipboardAll()

    ;Captured Text
    capturedText := ""

    try 
    {
        A_Clipboard := ""

        ;Wait for the keys
        Send("^a")
        Sleep(100)
        Send("^c")

        if ClipWait(1)
        {
            ;Grabs clipboard contents
            capturedText := A_Clipboard
        }
    }
    finally
    {
        ;Resets to original clipboard contents
        A_Clipboard := savedClipboard
    }

    return capturedText
}

ReplaceText(text)
{
    savedClipboard := ClipboardAll()

    try 
    {
        A_Clipboard := text

        Send("^v")
        Sleep(200)
    }

    finally
    {
        A_Clipboard := savedClipboard
    }
}

TransformText(text)
{
    ; Locates Python script path
    pythonPath := A_ScriptDir "\.venv\Scripts\python.exe"
    scriptPath := A_ScriptDir "\main.py"

    ; Defines temporary file paths
    tempDir := A_Temp "\AIWritingAssistant-" A_TickCount     ; This is to create a temp dictionary for input and output
    inputPath := tempDir "\input.txt"
    outputPath := tempDir "\output.txt"

    DirCreate(tempDir)

    try
    {
        ; Appending the text to the input.txt
        FileAppend(text, inputPath, "UTF-8-RAW")
        
        ; Concatenating strings to construct a command-line instruction
        /* Same as writing: python main.py --files input.txt output.txt */
        command := '"' pythonPath '" "' scriptPath
        . '" --files "' inputPath '" "' outputPath '"'

        ; Excutes Python code
        exitCode := RunWait(command, A_ScriptDir, "Hide")

        if exitCode != 0
        {
            throw Error("Python could not transform the text.")
        }

        return FileRead(outputPath, "UTF-8")
    }

    finally
    {
        DirDelete(tempDir, true)
    }
}

ShowAutocomplete()
{

    state :={
        targetWindow: WinGetID("A"),
        prefix: "",
        matches: [],
        selected: 1
    }

    hook := InputHook(
        "V T10 L32",
        "{Space}{Enter}{Esc}{Left}{Right}{Home}{End}{Delete}{LControl}{RControl}{LAlt}{RAlt}{LWin}{RWin}"
    )

    ;Event callbacks that can call a function in response to keyboard events
    hook.OnChar := RefreshSuggestions.Bind(state)
    hook.OnKeyDown := NavigateSuggestions.Bind(state)

    hook.KeyOpt("{BackSpace}", "+N")

    hook.Start()

    try
    {
        RefreshSuggestions(state, hook)

        while hook.InProgress
        {
            if !WinActive("ahk_id " state.targetWindow)
            {
                break
            }

            if GetKeyState("LButton", "P")
            {
                break
            }

            if !AutocompleteAllowed()
            {
                break
            }

            Sleep(50)
        }
    }
    finally
    {
        hook.Stop()
        ToolTip
    }
}
GetCommandMatches(prefix)
{
    global commandNames

    ; Stores suggestions in an array
    matches := []

    for command in commandNames
    {
        if prefix = "" || InStr(command, prefix) = 1
        {
            matches.Push(command)
        }
    }

    return matches
}

RenderSuggestions(state)
{
    if state.matches.Length = 0
    {
        ToolTip("No matching commands")
        return
    }

    suggestions := ""

    for index, command in state.matches
    {
        ;Tracks which suggestion is currently selected by adding an >
        if index = state.selected
        {
            suggestions .= "> /" command "`n"
        }

        else
        {
            suggestions .= "  /" command "`n"
        }
    }

    suggestions .= "`nTab to complete"

    ToolTip(suggestions)
}

RefreshSuggestions(state, hook, character := "")
{
    if !hook.InProgress || !WinActive("ahk_id " state.targetWindow)
    {
        hook.Stop()
        return
    }

    state.prefix := StrLower(hook.Input)

    if !RegExMatch(state.prefix, "^[a-z0-9_-]*$")
    {
        hook.Stop()
        return
    }

    if !AutocompleteAllowed()
    {
        hook.Stop()
        return
    }

    state.matches := GetCommandMatches(state.prefix)
    state.selected := 1

    if state.matches.Length > 0
    {
        hook.KeyOpt("{Tab}{Up}{Down}", "-E+NS")
    }
    else
    {
        hook.KeyOpt("{Tab}{Up}{Down}", "-NS+E")
    }

    RenderSuggestions(state)
}

NavigateSuggestions(state, hook, vk, sc)
{
    if !hook.InProgress || !WinActive("ahk_id " state.targetWindow)
    {
        hook.Stop()
        return
    }

    ; Backspace
    if vk = 8
    {
        if state.prefix = ""
        {
            hook.Stop()
            return
        }

        RefreshSuggestions(state, hook)
        return
    }

    if state.matches.Length = 0
    {
        return
    }

    if !AutocompleteAllowed()
    {
        return
    }

    ; Up arrow
    if vk = 38
    {
        state.selected -= 1

        if state.selected < 1
        {
            state.selected := state.matches.Length
        }
    }

    ; Down arrow
    else if vk = 40
    {
        state.selected += 1

        if state.selected > state.matches.Length
        {
            state.selected := 1
        }
    }

    ; Tab
    else if vk = 9
    {
        command := state.matches[state.selected]

        suffix := SubStr(
            command,
            StrLen(state.prefix) + 1
        )

        hook.Stop()
        ToolTip()

        if WinActive("ahk_id " state.targetWindow)
        {
            SendText(suffix " ")
        }

        return
    }

    RenderSuggestions(state)
}

LoadCommandNames()
{
    pythonPath := A_ScriptDir "\.venv\Scripts\python.exe"
    scriptPath := A_ScriptDir "\main.py"

    outputPath := A_Temp "\AIWritingAssistant-commands-" A_TickCount "-" Random(100000, 999999) ".txt"

    try
    {
        command := '"' pythonPath '" "' scriptPath
            . '" --list-commands "' outputPath '"'

        exitCode := RunWait(command, A_ScriptDir, "Hide")

        if exitCode != 0
        {
            throw Error("Unable to load command names.")
        }

        content := Trim(FileRead(outputPath, "UTF-8"), "`r`n")

        if content = ""
        {
            return []
        }

        return StrSplit(content, "`n", "`r")
    }
    finally
    {
        if FileExist(outputPath)
        {
            FileDelete(outputPath)
        }
    }
}

AutocompleteAllowed()
{
    global autocompleteEnabled

    return autocompleteEnabled 
        && (WinActive("ahk_exe notepad.exe")
        || WinActive("ahk_exe Discord.exe"))
}

ShowWorking()
{
    ToolTip("AI is rewriting your text...", , , 3)
}

HideStartupStatus()
{
    ToolTip("", , , 4)
}