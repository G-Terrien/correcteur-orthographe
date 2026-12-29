#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================
;  Correcteur d'orthographe (clé API)
;  Correction orthographique et reformulation via une clé API
;  Déclencheur : Ctrl + clic droit sur un texte sélectionné
;  Raccourcis : Ctrl+Alt+C (corriger), Ctrl+Alt+R (reformuler),
;               Ctrl+Alt+Z (annuler), Ctrl+Alt+S (statistiques)
; ============================================================

; ------------------- CONFIGURATION -------------------
; Clé API lue dans le fichier cle-api.txt placé à côté du script.
KEY_FILE   := "cle-api.txt"
PREVIEW    := true          ; aperçu avant remplacement
LOG_FILE   := "JournalCorrections.txt"
STATS_FILE := "StatsCorrections.txt"
MODEL_SMALL := "mistral-small-latest"   ; correction, traduction, résumé
MODEL_LARGE := "mistral-large-latest"   ; reformulation, ton

API_KEY := ReadApiKey()
LAST_ERROR := ""
A_IconTip := "Correcteur d'orthographe (actif)"

; Mode fichier : CorrecteurOrthographe.ahk corriger "C:\chemin\fichier.txt"
if (A_Args.Length >= 2 && A_Args[1] = "corriger") {
    CorrecterFichier(A_Args[2])
    ExitApp
}

; ------------------- RACCOURCIS -------------------
^RButton::ShowMenu()
; Avale le relâchement du bouton droit, même si Ctrl a été relâché
; entre-temps : empêche le menu contextuel Windows de s'ouvrir aussi.
*^RButton up::Return
^!c::RunAction("corriger")
^!r::RunAction("reformuler")
^!z::Undo()
^!s::ShowStats()

; ------------------- MENU -------------------
ShowMenu() {
    global API_KEY
    if (API_KEY = "") {
        ErrorTip("Clé API absente (cle-api.txt)")
        return
    }
    myGui := Gui()
    m := Menu()
    m.Add("Corriger l'orthographe", (*) => RunAction("corriger"))
    m.Add("Reformuler", (*) => RunAction("reformuler"))
    m.Add()
    m.Add("Traduire en anglais", (*) => RunAction("traduire_en"))
    m.Add("Traduire en français", (*) => RunAction("traduire_fr"))
    m.Add()
    m.Add("Ton plus formel", (*) => RunAction("ton_formel"))
    m.Add("Version plus concise", (*) => RunAction("concis"))
    m.Add("Résumer", (*) => RunAction("resume"))
    m.Add()
    m.Add("Statistiques du jour", (*) => ShowStats())
    m.Show()
}

CorrecterFichier(path) {
    global API_KEY
    if (API_KEY = "") {
        MsgBox("Clé API absente (cle-api.txt).", "Correcteur d'orthographe", "Icon!")
        return
    }
    if !FileExist(path) {
        MsgBox("Fichier introuvable : " path, "Correcteur d'orthographe", "Icon!")
        return
    }
    text := FileRead(path, "UTF-8")
    result := AskApi("corriger", text)
    if (result = "") {
        MsgBox("La correction a échoué.", "Correcteur d'orthographe", "Icon!")
        return
    }
    FileCopy(path, path ".bak", 1)
    FileAppend(result, path ".tmp", "UTF-8")
    FileMove(path ".tmp", path, 1)
    MsgBox("Fichier corrigé (copie de secours : " path ".bak).", "Correcteur d'orthographe")
}

; ------------------- ACTIONS -------------------
RunAction(action) {
    global PREVIEW, API_KEY
    if (API_KEY = "") {
        ErrorTip("Clé API absente (cle-api.txt)")
        return
    }
    original := GetSelection()
    if (original = "") {
        ErrorTip("Aucun texte sélectionné")
        return
    }
    result := AskApi(action, original)
    if (result = "")
        return
    if (PREVIEW) {
        result := PreviewBox(original, result)
        if (result = "")
            return
    }
    PasteReplacement(result)
    Journaliser(action, original, result)
    IncrementStats()
}

GetSelection() {
    clipSaved := ClipboardAll()
    A_Clipboard := ""
    Send("^c")
    if !ClipWait(1, 1)
        return ""
    text := A_Clipboard
    A_Clipboard := clipSaved
    clipSaved := ""
    return Trim(text)
}

PasteReplacement(text) {
    clipSaved := ClipboardAll()
    A_Clipboard := text
    ClipWait(2)
    Send("^v")
    Sleep 300
    A_Clipboard := clipSaved
    clipSaved := ""
}

Undo() {
    Send("^z")
    Tip("Annulation demandée")
}

; ------------------- APPEL API -------------------
AskApi(action, text) {
    global MODEL_SMALL, MODEL_LARGE
    model := MODEL_SMALL
    instruction := ""
    switch action {
        case "corriger":
            instruction := "Corrige uniquement les fautes d'orthographe et de grammaire de ce texte, dans sa langue d'origine. Réponds uniquement avec le texte corrigé, sans commentaire."
        case "reformuler":
            model := MODEL_LARGE
            instruction := "Reformule ce texte en gardant exactement le même sens, dans sa langue d'origine. Réponds uniquement avec le texte reformulé, sans commentaire."
        case "traduire_en":
            instruction := "Traduis ce texte en anglais. Réponds uniquement avec la traduction, sans commentaire."
        case "traduire_fr":
            instruction := "Traduis ce texte en français. Réponds uniquement avec la traduction, sans commentaire."
        case "ton_formel":
            model := MODEL_LARGE
            instruction := "Réécris ce texte dans un ton plus formel et professionnel, en gardant le même sens. Réponds uniquement avec le texte, sans commentaire."
        case "concis":
            model := MODEL_LARGE
            instruction := "Réécris ce texte de façon plus concise, en gardant toutes les idées essentielles. Réponds uniquement avec le texte, sans commentaire."
        case "resume":
            instruction := "Résume ce texte en quelques phrases, dans sa langue d'origine. Réponds uniquement avec le résumé, sans commentaire."
    }
    body := BuildJson(model, instruction, text)
    http := ComObject("WinHttp.WinHttpRequest.5.1")
    http.Open("POST", "https://api.mistral.ai/v1/chat/completions", true)
    http.SetRequestHeader("Content-Type", "application/json; charset=utf-8")
    http.SetRequestHeader("Accept", "application/json")
    http.SetRequestHeader("Authorization", "Bearer " API_KEY)
    try {
        http.Send(Utf8Bytes(body))
        http.WaitForResponse(60)
    } catch as e {
        ErrorTip("Erreur réseau : " e.Message)
        return ""
    }
    if (http.Status != 200) {
        ErrorTip("Erreur API (" http.Status ")")
        return ""
    }
    return ParseContent(http.ResponseText)
}

BuildJson(model, instruction, text) {
    sys := JsonEscape("Tu es un assistant de correction de texte. " instruction)
    usr := JsonEscape(text)
    return '{"model":"' model '","messages":[{"role":"system","content":"' sys '"},{"role":"user","content":"' usr '"}],"temperature":0.2}'
}

JsonEscape(s) {
    s := StrReplace(s, "\", "\\")
    s := StrReplace(s, "`"", "\`"")
    s := StrReplace(s, "`r", "\r")
    s := StrReplace(s, "`n", "\n")
    s := StrReplace(s, "`t", "\t")
    return s
}

Utf8Bytes(s) {
    buf := Buffer(StrPut(s, "UTF-8") - 1)
    StrPut(s, buf, "UTF-8")
    return buf
}

ParseContent(jsonText) {
    start := InStr(jsonText, '"content":"')
    if (start = 0)
        return ""
    start += 12
    end := InStr(jsonText, '"', true, start) - 1
    content := SubStr(jsonText, start, end - start + 1)
    content := StrReplace(content, "\n", "`n")
    content := StrReplace(content, "\r", "`r")
    content := StrReplace(content, "\`"", "`"")
    content := StrReplace(content, "\t", "`t")
    content := StrReplace(content, "\\", "\")
    content := StrReplace(content, "\/", "/")
    content := StrReplace(content, "\u00e9", "é")
    content := StrReplace(content, "\u00e8", "è")
    content := StrReplace(content, "\u00ea", "ê")
    content := StrReplace(content, "\u00e0", "à")
    content := StrReplace(content, "\u00e2", "â")
    content := StrReplace(content, "\u00ee", "î")
    content := StrReplace(content, "\u00f4", "ô")
    content := StrReplace(content, "\u00fb", "û")
    content := StrReplace(content, "\u00e7", "ç")
    content := StrReplace(content, "\u00c9", "É")
    content := StrReplace(content, "\u00c8", "È")
    content := StrReplace(content, "\u00c0", "À")
    content := StrReplace(content, "\u00e4", "ä")
    content := StrReplace(content, "\u00ef", "ï")
    content := StrReplace(content, "\u00fc", "ü")
    content := StrReplace(content, "\u00f6", "ö")
    content := StrReplace(content, "\u0153", "œ")
    return Trim(content)
}

; ------------------- APERÇU -------------------
PreviewBox(original, proposed) {
    choice := ""
    g := Gui("+AlwaysOnTop +OwnDialogs", "Aperçu — Correcteur d'orthographe")
    g.SetFont("s10")
    g.AddText("w600", "Texte original :")
    g.AddEdit("xm w600 h120 ReadOnly -Wrap", original)
    g.AddText("xm w600", "Texte proposé (modifiable) :")
    edit := g.AddEdit("xm w600 h150", proposed)
    g.AddButton("xm w190 Default", "Appliquer").OnEvent("Click", (*) => ApplyPreview(g, edit, &choice))
    g.AddButton("x+20 w190", "Annuler").OnEvent("Click", (*) => (choice := "", g.Destroy()))
    g.OnEvent("Escape", (*) => (choice := "", g.Destroy()))
    g.OnEvent("Close", (*) => (choice := "", g.Destroy()))
    g.Show()
    while WinExist("Aperçu — Correcteur d'orthographe ahk_class AutoHotkeyGUI")
        Sleep 50
    return choice
}

ApplyPreview(g, edit, &choice) {
    choice := edit.Value
    g.Destroy()
}

; ------------------- JOURNAL & STATS -------------------
Journaliser(action, original, result) {
    global LOG_FILE
    try {
        line := "=== " FormatTime(, "yyyy-MM-dd HH:mm:ss") " — " action " ===`nAVANT :`n" original "`nAPRÈS :`n" result "`n`n"
        FileAppend(line, LOG_FILE, "UTF-8")
    }
}

IncrementStats() {
    global STATS_FILE
    today := FormatTime(, "yyyy-MM-dd")
    count := ReadTodayCount() + 1
    FileDelete(STATS_FILE)
    FileAppend(today "=" count "`n", STATS_FILE, "UTF-8")
}

ReadTodayCount() {
    global STATS_FILE
    today := FormatTime(, "yyyy-MM-dd")
    try {
        loop read STATS_FILE {
            parts := StrSplit(A_LoopReadLine, "=")
            if (parts.Length = 2 && parts[1] = today)
                return Integer(parts[2])
        }
    }
    return 0
}

ShowStats() {
    Tip("Corrections du jour : " ReadTodayCount())
}

; ------------------- UTILITAIRES -------------------
ReadApiKey() {
    global KEY_FILE
    if !FileExist(KEY_FILE)
        return ""
    try {
        key := Trim(FileRead(KEY_FILE, "UTF-8"))
        key := StrReplace(key, "`r", "")
        key := StrReplace(key, "`n", "")
        return key
    } catch {
        return ""
    }
}

Tip(msg) {
    TrayTip("Correcteur d'orthographe", msg)
    SetTimer(() => TrayTip(), -2500)
}

ErrorTip(msg) {
    TrayTip("Correcteur d'orthographe — ERREUR", msg, 3)
    SetTimer(() => TrayTip(), -4000)
}
