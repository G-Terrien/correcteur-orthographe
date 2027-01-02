#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================
;  Correcteur d'orthographe (clé API)
;  Correction orthographique et reformulation via une clé API
;  Déclencheur : Ctrl + clic droit sur un texte sélectionné
;  Raccourcis : Ctrl+Alt+C (corriger), Ctrl+Alt+R (reformuler),
;               Ctrl+Alt+Z (annuler), Ctrl+Alt+S (statistiques),
;               Ctrl+Alt+H (historique)
; ============================================================

; ------------------- CONFIGURATION -------------------
; Clé API lue dans le fichier cle-api.txt placé à côté du script.
KEY_FILE   := "cle-api.txt"
PREVIEW    := true          ; aperçu avant remplacement
LOG_FILE   := "JournalCorrections.txt"
STATS_FILE := "StatsCorrections.txt"
MODEL_SMALL := "mistral-small-latest"   ; correction, traduction, résumé
MODEL_LARGE := "mistral-large-latest"   ; reformulation, ton
VERSION    := "0.5"
NB_TENTATIVES := 3          ; tentatives d'appel API avant erreur
DEBUG := false              ; diagnostic : mettre à true pour enregistrer la réponse
                            ; brute de l'API dans reponse-brute.txt

API_KEY := ReadApiKey()
LAST_ERROR := ""
if FileExist("icone.ico")
    TraySetIcon("icone.ico")
A_IconTip := "Correcteur d'orthographe v" VERSION " (actif)"

; Mode fichier : CorrecteurOrthographe.ahk corriger "C:\chemin\fichier.txt"
if (A_Args.Length >= 2 && A_Args[1] = "corriger") {
    CorrecterFichier(A_Args[2])
    ExitApp
}

; ------------------- RACCOURCIS -------------------
; Appui avalé sans rien faire, menu ouvert au relâchement :
; l'appui ET le relâchement sont captés par les raccourcis, aucun des deux
; n'atteint l'application, son menu contextuel ne peut donc pas s'ouvrir.
^RButton::Return
^RButton up::ShowMenu()
^!c::RunAction("corriger")
^!r::RunAction("reformuler")
^!z::Undo()
^!s::ShowStats()
^!h::ShowHistory()
; Coller et corriger : corrige le contenu du presse-papiers et y remet
; le résultat — utile là où la sélection ne marche pas (PDF, etc.)
^!v::CorrigerPressePapiers()

; Menu de l'icône : double-clic = état de l'outil
A_TrayMenu.Add("État de l'outil", (*) => ShowStatus())
A_TrayMenu.Add("Historique", (*) => ShowHistory())
A_TrayMenu.Default := "État de l'outil"

; ------------------- MENU -------------------
ShowMenu() {
    global API_KEY
    if !EnsureApiKey()
        return
    m := Menu()
    m.Add("Corriger l'orthographe", (*) => RunAction("corriger"))
    m.Add("Reformuler", (*) => RunAction("reformuler"))
    m.Add()
    m.Add("Traduire (détection auto)", (*) => RunAction("traduire_auto"))
    m.Add("Traduire en anglais", (*) => RunAction("traduire_en"))
    m.Add("Traduire en français", (*) => RunAction("traduire_fr"))
    m.Add("Traduire en allemand", (*) => RunAction("traduire_de"))
    m.Add("Traduire en espagnol", (*) => RunAction("traduire_es"))
    m.Add()
    m.Add("Ton plus formel", (*) => RunAction("ton_formel"))
    m.Add("Version plus concise", (*) => RunAction("concis"))
    m.Add("Version pédagogique", (*) => RunAction("pedago"))
    m.Add("Version courriel", (*) => RunAction("courriel"))
    m.Add("Résumer", (*) => RunAction("resume"))
    m.Add()
    m.Add("Historique", (*) => ShowHistory())
    m.Add("Statistiques du jour", (*) => ShowStats())
    m.Show()
}

; ------------------- ACTIONS -------------------
RunAction(action) {
    global PREVIEW, API_KEY
    if !EnsureApiKey()
        return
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

; ------------------- APPEL API (avec réessais) -------------------
AskApi(action, text) {
    global NB_TENTATIVES, LAST_ERROR
    pair := InstructionFor(action)
    instruction := pair[1]
    model := pair[2]
    attempt := 0
    while (attempt < NB_TENTATIVES) {
        attempt++
        response := TryRequest(model, instruction, text)
        if (Type(response) = "String")
            return response
        if (attempt < NB_TENTATIVES)
            Sleep 2000
    }
    LAST_ERROR := response.error
    ErrorBox(action, text, LAST_ERROR)
    return ""
}

InstructionFor(action) {
    global MODEL_SMALL, MODEL_LARGE
    switch action {
        case "corriger":
            return ["Corrige uniquement les fautes d'orthographe et de grammaire de ce texte, dans sa langue d'origine. Réponds uniquement avec le texte corrigé, sans commentaire.", MODEL_SMALL]
        case "reformuler":
            return ["Reformule ce texte en gardant exactement le même sens, dans sa langue d'origine. Réponds uniquement avec le texte reformulé, sans commentaire.", MODEL_LARGE]
        case "traduire_auto":
            return ["Traduis ce texte. Si le texte est en français, traduis-le en anglais. Sinon, traduis-le en français. Réponds uniquement avec la traduction, sans commentaire.", MODEL_SMALL]
        case "traduire_en":
            return ["Traduis ce texte en anglais. Réponds uniquement avec la traduction, sans commentaire.", MODEL_SMALL]
        case "traduire_fr":
            return ["Traduis ce texte en français. Réponds uniquement avec la traduction, sans commentaire.", MODEL_SMALL]
        case "traduire_de":
            return ["Traduis ce texte en allemand. Réponds uniquement avec la traduction, sans commentaire.", MODEL_SMALL]
        case "traduire_es":
            return ["Traduis ce texte en espagnol. Réponds uniquement avec la traduction, sans commentaire.", MODEL_SMALL]
        case "ton_formel":
            return ["Réécris ce texte dans un ton plus formel et professionnel, en gardant le même sens. Réponds uniquement avec le texte, sans commentaire.", MODEL_LARGE]
        case "concis":
            return ["Réécris ce texte de façon plus concise, en gardant toutes les idées essentielles. Réponds uniquement avec le texte, sans commentaire.", MODEL_LARGE]
        case "pedago":
            return ["Réécris ce texte dans un style pédagogique, clair et accessible à un élève de lycée, en gardant le même sens. Réponds uniquement avec le texte, sans commentaire.", MODEL_LARGE]
        case "courriel":
            return ["Réécris ce texte sous la forme d'un courriel professionnel et courtois (formule d'appel et de politesse incluses), en gardant le même sens. Réponds uniquement avec le texte, sans commentaire.", MODEL_LARGE]
        case "resume":
            return ["Résume ce texte en quelques phrases, dans sa langue d'origine. Réponds uniquement avec le résumé, sans commentaire.", MODEL_SMALL]
    }
    return ["", MODEL_SMALL]
}

TryRequest(model, instruction, text) {
    global API_KEY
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
        return {error: "Erreur réseau : " e.Message}
    }
    if (http.Status != 200)
        return {error: "Erreur API (code " http.Status ")"}
    brut := ReponseUtf8(http)
    global DEBUG
    if (DEBUG) {
        if FileExist("reponse-brute.txt")
            FileDelete("reponse-brute.txt")
        FileAppend(brut, "reponse-brute.txt", "UTF-8")
    }
    content := ParseContent(brut)
    if (content = "")
        return {error: "Réponse de l'API vide ou illisible."}
    return content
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

ParseContent(jsonText) {
    ; forme chaîne : "content":"..." — en ignorant "reasoning_content"
    start := 0
    while (start := InStr(jsonText, '"content":"', false, start + 1)) {
        prev := (start > 1) ? SubStr(jsonText, start - 1, 1) : ""
        if RegExMatch(prev, "[_a-zA-Z0-9]")
            continue
        return Trim(ExtraireChaine(jsonText, start + 11))
    }
    ; forme tableau : parcourir les éléments de premier niveau de "content":[...]
    ; en ignorant les éléments "thinking" (raisononnement du modèle)
    arr := InStr(jsonText, '"content":[')
    if (arr = 0)
        return ""
    i := arr + 11
    len := StrLen(jsonText)
    out := ""
    while (i <= len) {
        c := SubStr(jsonText, i, 1)
        if (c = "]")
            break
        if (c != "{") {
            i += 1
            continue
        }
        ; trouver la fin de l'élément (profondeur d'accolades, hors chaînes)
        d := 1
        j := i + 1
        estChaine := false
        while (j <= len && d > 0) {
            cj := SubStr(jsonText, j, 1)
            if (estChaine) {
                if (cj = "`"" && SubStr(jsonText, j - 1, 1) != "\")
                    estChaine := false
            } else if (cj = "`"") {
                estChaine := true
            } else if (cj = "{") {
                d += 1
            } else if (cj = "}") {
                d -= 1
            }
            if (d > 0 || estChaine)
                j += 1
        }
        element := SubStr(jsonText, i, j - i + 1)
        if !InStr(element, '"type":"thinking"') {
            tpos := InStr(element, '"text":"')
            if (tpos > 0)
                out .= ExtraireChaine(element, tpos + 8)
        }
        i := j + 1
    }
    return Trim(out)
}

; Extrait une chaîne JSON en partant de l'indice de son premier caractère,
; en gérant les séquences d'échappement (guillemets, \, \n, \t, \uXXXX).
ExtraireChaine(jsonText, i) {
    out := ""
    len := StrLen(jsonText)
    while (i <= len) {
        c := SubStr(jsonText, i, 1)
        if (c = "`"")
            break
        if (c = "\") {
            n := SubStr(jsonText, i + 1, 1)
            i += 2
            if (n = "n")
                out .= "`n"
            else if (n = "r")
                out .= "`r"
            else if (n = "t")
                out .= "`t"
            else if (n = "b" || n = "f")
                out .= ""
            else if (n = "u") {
                hex := SubStr(jsonText, i, 4)
                i += 4
                out .= Chr(Integer("0x" hex))
            }
            else
                out .= n
        } else {
            out .= c
            i += 1
        }
    }
    return out
}

; Décode les octets bruts de la réponse HTTP explicitement en UTF-8,
; sans dépendre de l'encodage annoncé par le serveur.
ReponseUtf8(http) {
    stream := ComObject("ADODB.Stream")
    stream.Open()
    stream.Type := 1
    stream.Write(http.ResponseBody)
    stream.Position := 0
    stream.Type := 2
    stream.Charset := "utf-8"
    return stream.ReadText()
}

; Encode une chaîne en octets UTF-8 (sans BOM) sous forme de tableau
; d'octets COM, accepté par WinHttpRequest même une fois compilé en exe.
Utf8Bytes(s) {
    stream := ComObject("ADODB.Stream")
    stream.Open()
    stream.Type := 2
    stream.Charset := "utf-8"
    stream.WriteText(s)
    stream.Position := 0
    stream.Type := 1
    stream.Position := 3
    return stream.Read()
}

; ------------------- FENÊTRES -------------------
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

ErrorBox(action, original, message) {
    g := Gui("+AlwaysOnTop +OwnDialogs", "Erreur — Correcteur d'orthographe")
    g.SetFont("s10")
    g.AddText("w480", "L'opération a échoué :")
    g.AddText("xm w480 cRed", message)
    g.AddButton("xm w150 Default", "Réessayer").OnEvent("Click", (*) => (g.Destroy(), RunAction(action)))
    g.AddButton("x+10 w150", "Fermer").OnEvent("Click", (*) => g.Destroy())
    g.OnEvent("Escape", (*) => g.Destroy())
    g.OnEvent("Close", (*) => g.Destroy())
    g.Show()
}

ShowStatus() {
    global VERSION, API_KEY, LOG_FILE
    if (API_KEY = "")
        etat := "NON chargée — créez cle-api.txt à côté du script, puis relancez."
    else
        etat := "chargée (" SubStr(API_KEY, 1, 4) "…, " StrLen(API_KEY) " caractères)"
    g := Gui("+AlwaysOnTop", "État de l'outil — Correcteur d'orthographe")
    g.SetFont("s10")
    g.AddText("", "Version : v" VERSION)
    g.AddText("xm", "Clé API : " etat)
    g.AddText("xm", "Corrections du jour : " ReadTodayCount())
    g.AddText("xm", "Journal : " LOG_FILE)
    g.AddButton("xm w150 Default", "Fermer").OnEvent("Click", (*) => g.Destroy())
    g.OnEvent("Escape", (*) => g.Destroy())
    g.OnEvent("Close", (*) => g.Destroy())
    g.Show()
}

ShowHistory() {
    global LOG_FILE
    content := ""
    if FileExist(LOG_FILE) {
        content := FileRead(LOG_FILE, "UTF-8")
        blocks := StrSplit(content, "=== ")
        if (blocks.Length > 21) {
            recent := ""
            i := blocks.Length - 20
            while (i < blocks.Length) {
                recent .= "=== " blocks[i]
                i++
            }
            content := "(20 dernières opérations)`n`n" recent
        }
    }
    if (content = "")
        content := "Aucune opération enregistrée pour l'instant."
    g := Gui("+AlwaysOnTop", "Historique — Correcteur d'orthographe")
    g.SetFont("s10")
    edit := g.AddEdit("w700 h400 ReadOnly", content)
    btn := g.AddButton("xm w250 Default", "Copier tout l'historique affiché")
    btn.OnEvent("Click", (*) => (A_Clipboard := edit.Value, Tip("Historique copié")))
    g.AddButton("x+10 w150", "Fermer").OnEvent("Click", (*) => g.Destroy())
    g.OnEvent("Escape", (*) => g.Destroy())
    g.OnEvent("Close", (*) => g.Destroy())
    g.Show()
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

; ------------------- PRESSE-PAPIERS -------------------
CorrigerPressePapiers() {
    global PREVIEW
    if !EnsureApiKey()
        return
    texte := Trim(A_Clipboard)
    if (texte = "") {
        ErrorTip("Presse-papiers vide")
        return
    }
    result := AskApi("corriger", texte)
    if (result = "")
        return
    if (PREVIEW) {
        result := PreviewBox(texte, result)
        if (result = "")
            return
    }
    A_Clipboard := result
    Tip("Texte corrigé placé dans le presse-papiers")
    Journaliser("corriger-presse-papiers", texte, result)
    IncrementStats()
}

; ------------------- MODE FICHIER -------------------
CorrecterFichier(path) {
    global API_KEY
    if !EnsureApiKey()
        return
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

; ------------------- UTILITAIRES -------------------
EnsureApiKey() {
    global API_KEY, KEY_FILE
    if (API_KEY != "")
        return true
    ib := InputBox("Collez ici votre clé API (une seule ligne, sans guillemets).`n`nElle sera enregistrée dans cle-api.txt à côté du script.", "Clé API — Correcteur d'orthographe", "w480 h190")
    if (ib.Result != "OK")
        return false
    key := Trim(ib.Value)
    key := StrReplace(key, "`r")
    key := StrReplace(key, "`n")
    if (key = "")
        return false
    API_KEY := key
    try FileAppend(key "`n", KEY_FILE, "UTF-8")
    return true
}

ReadApiKey() {
    global KEY_FILE
    if !FileExist(KEY_FILE)
        return ""
    try {
        key := Trim(FileRead(KEY_FILE, "UTF-8"))
        key := StrReplace(key, "`r", "")
        key := StrReplace(key, "`n", "")
        return key
    }
    catch {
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
