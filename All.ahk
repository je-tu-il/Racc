; UTF-8 with BOM
#NoEnv
#SingleInstance Force
FileEncoding, UTF-8
SendMode Input
SetWorkingDir %A_ScriptDir%
SetTitleMatchMode, 2
#Persistent
SetBatchLines, -1
SetMouseDelay, -1
SetDefaultMouseSpeed, 0

; ==============================================================================
; ========================= ⚙️ CONFIGURATION GLOBALE ⚙️ =========================
; ==============================================================================
Global ConfigFile     := A_ScriptDir . "\config.ini"
Global FichierAide    := A_ScriptDir . "\Aide.ahk"
Global FichierKeylog  := A_ScriptDir . "\keylogger.txt"
Global FichierPresse  := A_ScriptDir . "\historique_presse_papier.txt"
Global FichierConvers := A_ScriptDir . "\gemini_conversations.json"

#Include *i %A_ScriptDir%\JSON.ahk

; --- Chemins des applications configurées ---
IniRead, WinRarExe, %ConfigFile%, Paths, WinRarExe, %A_Space%
if (WinRarExe = "" || !FileExist(WinRarExe)) {
    WinRarExe := "E:\Reste\winrar-x64-723fr\WinRAR.exe"
    if FileExist(WinRarExe)
        IniWrite, %WinRarExe%, %ConfigFile%, Paths, WinRarExe
}

IniRead, WinRarExe, %ConfigFile%, Paths, WinRarExe, %A_Space%
if (WinRarExe = "" || !FileExist(WinRarExe)) {
    WinRarExe := "E:\App\All\Stocké\App\winrar713\WinRAR.exe"
    if FileExist(WinRarExe)
        IniWrite, %WinRarExe%, %ConfigFile%, Paths, WinRarExe
}

IniRead, BraveExe, %ConfigFile%, Paths, BraveExe, %A_Space%
if (BraveExe = "" || !FileExist(BraveExe)) {
    BraveExe := "E:\App\All\Navigateur\brave.exe.lnk"
    if FileExist(BraveExe)
        IniWrite, %BraveExe%, %ConfigFile%, Paths, BraveExe
}

IniRead, NotepadExe, %ConfigFile%, Paths, NotepadExe, notepad.exe
if (NotepadExe = "auto" || NotepadExe = "")
    NotepadExe := "notepad.exe"

IniRead, FichierNotes, %ConfigFile%, Paths, FichierNotes, E:\Reste\Docs\Notes\1ere session.txt

; --- Contrôleur VLC (Détection robuste multi-chemins) ---
Global VLC_Exe   := ObtenirCheminVlc()
Global Ctrl_Exe  := ObtenirCheminVlcCtrl()
Global Ctrl_Name := "VLC_Ctrl.exe"
Global VLC_Args  := "--intf=dummy --extraintf http --http-password vlc"

; --- Dossiers Médias ---
Global Src_Musique  := ["E:\Musique\Artiste", "E:\Musique\Film", "E:\Musique\Game"]
Global Src_Focus    := ["E:\Musique\Focus", "E:\Musique\Game\Relax", "E:\Musique\Film\Relax", "E:\Musique\Artiste\Relax"]
Global Src_Podcast  := ["E:\Reste\Podcast"]
Global Src_Livre    := ["E:\Reste\Podcast\Livre"]
Global Src_Discover := ["E:\Musique\Discover"]

; --- Quotidien (AltGr+G) ---
Global Liste_Quotidien := [ "https://rewards.bing.com/?signin=1&pc=U523"
                          , "https://www.youtube.com/"
                          , "https://www.zone-telechargement.surf/?p=films"
                          , "https://www.zone-telechargement.surf/?p=ebooks&s=audiobooks"
                          , "https://www.zone-telechargement.surf/?p=ebooks&s=magazines"
                          , "https://www.zone-telechargement.surf/?p=logiciels"
                          , FichierNotes ]

; --- Identifiants Minecraft ---
Global Email_MC1 := "jules.lili.reymond@gmail.com"
Global Email_MC2 := "jules.reymond0509@gmail.com"
Global Email_MC3 := "jules.reymond54@gmail.com"
Global Email_MC4 := "julesreymond3@gmail.com"
Global Email_MC5 := "patrickeudes3@gmail.com"


; ==============================================================================
; ===================== 🚀 INITIALISATION DES VARIABLES ========================
; ==============================================================================
Global ActifLogs          := True
Global KeyBuffer          := ""
Global LastWindow         := ""
Global PreviousWindowHwnd := 0
Global MatrixActive       := False
Global VlcOverlayActive   := False
Global WinRarOK           := False
Global KeepAwakeState     := False
Global FreezeMode         := False
Global BlockAltF4         := False
Global MouseHoldState     := False
Global ClickActive        := False
Global ClickBatch         := 3
Global PosActive          := False
Global ToggleArrowState   := False

; Surveillance de Zone (Alt+X)
Global WZ_Active          := False
Global WZ_X := 0, WZ_Y := 0, WZ_W := 0, WZ_H := 0
Global WZ_InitColors     := []
Global WZ_BlackHwnd      := 0

; Assistant IA Gemini (Alt+N)
Global GeminiActiveConvId    := 0
Global GeminiConvs           := []
Global GeminiFilteredIndices := []
Global GeminiLastResponse    := ""
Global GeminiLastActiveTick  := 0
Global GeminiActiveMode      := ""
Global GeminiActivePrePrompt := ""
Global SlashListVisible      := False
Global SlashCommandsList     := []
Global GeminiCurPromptH      := 44
Global hGeminiDiscussion     := 0
Global hGeminiPrompt         := 0
Global hGeminiSearch         := 0
Global hSlashListBox         := 0
Global hPresseSearch         := 0
Global hKeylogSearch         := 0

; Timers initiaux
SetTimer, StartKeylogger, -1
SetTimer, CheckVlcOverlay, 4000
OnMessage(0x0006, "All_WM_ACTIVATE")

; Groupes de fenêtres pour les raccourcis contextuels
GroupAdd, ExplorerGroup, ahk_class CabinetWClass
GroupAdd, ExplorerGroup, ahk_class ExploreWClass
GroupAdd, ExplorerGroup, ahk_class Progman
GroupAdd, ExplorerGroup, ahk_class WorkerW

; ==============================================================================
; =================== ⌨️ ENREGISTREMENT DYNAMIQUE DES RACCOURCIS ================
; ==============================================================================
EnregistrerRaccourcisDynamiques()
return ; ------------- FIN DE L'AUTO-EXÉCUTION -------------
; --- Raccourcis Multimédias (Forçage d'événement matériel) ---
Home::SendEvent, {Media_Prev}
End::SendEvent, {Media_Play_Pause}
Insert::SendEvent, {Media_Next}
All_WM_ACTIVATE(wParam, lParam, msg, hwnd) {
    static WA_INACTIVE := 0
    if (wParam = WA_INACTIVE) {
        WinGetTitle, curTitle, ahk_id %hwnd%
        WinGetClass, newClass, ahk_id %lParam%
        if (newClass = "#32768" || newClass = "#32770")
            return
        if InStr(curTitle, "Presse-Papier")
            Gui, Presse:Destroy
        else if InStr(curTitle, "Keylogger")
            Gui, KeyLog:Destroy
        else if InStr(curTitle, "Gemini") {
            GoSub, GeminiSauvegarderBrouillonActif
            Gui, GeminiChat:Destroy
        }
    }
}


; ==============================================================================
; FONCTIONS DE CHARGEMENT ET DÉTECTION
; ==============================================================================
ObtenirCheminVlc() {
    global ConfigFile
    IniRead, pathCfg, %ConfigFile%, Paths, VlcExe, %A_Space%
    if (pathCfg != "" && FileExist(pathCfg))
        return pathCfg
    candidats := [ "E:\App\All\Media\App\VLC\vlc.exe"
                 , "C:\Program Files\VideoLAN\VLC\vlc.exe"
                 , "C:\Program Files (x86)\VideoLAN\VLC\vlc.exe" ]
    for _, p in candidats {
        if FileExist(p) {
            IniWrite, %p%, %ConfigFile%, Paths, VlcExe
            return p
        }
    }
    return "vlc.exe"
}

ObtenirCheminVlcCtrl() {
    global ConfigFile
    IniRead, pathCfg, %ConfigFile%, Paths, VlcCtrlExe, %A_Space%
    if (pathCfg != "" && FileExist(pathCfg))
        return pathCfg
    candidats := [ "E:\Reste\Faut_trier\Vlc-musique-controler\VLC_Ctrl.exe"
                 , A_ScriptDir . "\VLC_Ctrl.exe"
                 , A_ScriptDir . "\backup\VLC_Ctrl.exe"
                 , "E:\App\Pc\Installer\Cmd\Playlist\VLC_Ctrl.exe" ]
    for _, p in candidats {
        if FileExist(p) {
            IniWrite, %p%, %ConfigFile%, Paths, VlcCtrlExe
            return p
        }
    }
    return "VLC_Ctrl.exe"
}

EnregistrerRaccourcisDynamiques() {
    ; Nouveautés IA & Veille
    BindHk("AiChat",           "!n",    "Action_AiChat")
    BindHk("KeepAwake",        "!c",    "Action_KeepAwake")
    BindHk("WatchZone",        "!x",    "Action_WatchZone")

    ; Musique & Médias
    BindHk("MusicAll",         "!a",    "Action_MusicAll")
    BindHk("MusicPodcast",     "!z",    "Action_MusicPodcast")
    BindHk("MusicLivre",       "!e",    "Action_MusicLivre")
    BindHk("MusicFocus",       "!r",    "Action_MusicFocus")
    BindHk("MusicStop",        "!t",    "Action_MusicStop")
    BindHk("MusicDiscover",    "<^>!a", "Action_MusicDiscover")

    ; Raccourcis complémentaires AltGr pour la musique
    try Hotkey, <^>!z, Action_MusicPodcast, On
    try Hotkey, <^>!e, Action_MusicLivre, On
    try Hotkey, <^>!r, Action_MusicFocus, On
    try Hotkey, <^>!t, Action_MusicStop, On

    ; Presse-papier & Logs
    BindHk("ClipboardHistory", "<^>!s", "Action_ClipboardHistory")
    BindHk("KeylogHistory",    "<^>!q", "Action_KeylogHistory")
    BindHk("SecurityLogs",     "<^>!y", "Action_SecurityLogs")

    ; Sécurité & Contrôle
    BindHk("FreezeKeyboard",   "<^>!k", "Action_FreezeKeyboard")
    BindHk("BlockAltF4",       "<^>!f", "Action_BlockAltF4")

    ; Affichage & Écrans
    BindHk("ScreenBlack",      "<^>!b",  "Action_ScreenBlack")
    BindHk("ScreenBlack2",     "^<^>!b", "Action_ScreenBlack2")
    BindHk("ScreenWhite",      "^!b",    "Action_ScreenWhite")
    BindHk("ScreenMatrix",     "!b",     "Action_ScreenMatrix")

    ; Explorateur Windows & Outils
    BindHk("Help",             "!s",    "Action_Help")
    BindHk("ExplorerPath",     "!l",    "Action_ExplorerPath")
    BindHk("ExplorerNewFolder","<^>!n", "Action_ExplorerNewFolder")
    BindHk("ExplorerRefresh",  "!k",    "Action_ExplorerRefresh")
    BindHk("DailyWeb",         "<^>!g", "Action_DailyWeb")
    BindHk("AutoClick",        "<^>!w", "Action_AutoClick")
    BindHk("MousePos",         "<^>!c", "Action_MousePos")
    BindHk("EditScript",       "<^>!p", "Action_EditScript")
    BindHk("CreateShortcut",   "<^>!j", "Action_CreateShortcut")
    BindHk("ToggleMouseHold",  "^!d",   "Action_ToggleMouseHold")
    BindHk("Shutdown2m",       "!p",    "Action_Shutdown2m")
    BindHk("CancelShutdown",   "!i",    "Action_CancelShutdown")
    BindHk("Shutdown2h",       "<^>!o", "Action_Shutdown2h")
    BindHk("ToggleArrowDown",  "!y",    "Action_ToggleArrowDown")
}

BindHk(iniKey, defaultVal, targetLabel) {
    global ConfigFile
    IniRead, keyVal, %ConfigFile%, Hotkeys, %iniKey%, %defaultVal%
    if (keyVal != "" && keyVal != "Off" && keyVal != "0") {
        Hotkey, %keyVal%, %targetLabel%, On UseErrorLevel
        if (ErrorLevel) {
            TrayTip, Avertissement, Raccourci invalide : %keyVal% (%iniKey%), 3
        }
    }
}


; ==============================================================================
; 🛡️ MODULE 1 : SÉCURITÉ ET LOGS
; ==============================================================================
Action_SecurityLogs:
    ActifLogs := !ActifLogs
    if (!ActifLogs) {
        Gui, LedLog:Destroy
        Gui, LedLog:New, +AlwaysOnTop -Caption +ToolWindow +LastFound +E0x20
        Gui, LedLog:Color, C0392B
        Gui, LedLog:Font, s8 bold cWhite, Segoe UI
        Gui, LedLog:Add, Text, x0 y2 w90 Center, 🛡️ LOGS OFF
        SysGet, monW, 0
        posX := monW - 95
        Gui, LedLog:Show, x%posX% y5 w90 h18 NoActivate
        SoundBeep, 400, 150
        TrayTip, Sécurité 🔒, Surveillance et Keylogger DÉSACTIVÉS, 2
    } else {
        Gui, LedLog:Destroy
        SoundBeep, 800, 150
        TrayTip, Sécurité 🛡️, Surveillance et Keylogger RÉACTIVÉS, 2
    }
return

OnClipboardChange:
    if (A_EventInfo = 1 && ActifLogs)
    {
        FormatTime, DateHeure, , dd/MM/yy HH:mm:ss
        TexteCopie := Clipboard
        ; Préserve le texte brut sans écraser les retours à la ligne
        FileAppend, -----Copie %DateHeure%-----`n%TexteCopie%`n-----Fin Copie-----`n, %FichierPresse%
    }
return

StartKeylogger:
Loop
{
    Input, Touche, V L1 I, {Space}{Enter}{Tab}{Backspace}
    if (!ActifLogs)
        continue
    WinGetTitle, CurrentWindow, A
    if (CurrentWindow != LastWindow && KeyBuffer != "") {
        GoSub, FlushKeylogger
    }
    LastWindow := CurrentWindow
    SetTimer, FlushKeylogger, 60000
    if InStr(ErrorLevel, "EndKey:") {
        ToucheFin := SubStr(ErrorLevel, 8)
        if (ToucheFin = "Space" || ToucheFin = "Enter")
            KeyBuffer .= " "
        else if (ToucheFin = "Backspace")
            KeyBuffer := SubStr(KeyBuffer, 1, -1)
    } else {
        KeyBuffer .= Touche
    }
}
return

FlushKeylogger:
    SetTimer, FlushKeylogger, Off
    if (KeyBuffer != "" && ActifLogs) {
        FormatTime, DateHeure, , dd/MM/yy HH:mm:ss
        FileAppend, ---logs du %DateHeure% [%LastWindow%]---`n%KeyBuffer%`n, %FichierKeylog%
        KeyBuffer := ""
    }
return


; ==============================================================================
; 📋 MODULE 2 : HISTORIQUE PRESSE-PAPIER & PARAMÈTRES IA (AltGr + S)
; ==============================================================================
Action_ClipboardHistory:
    WinGet, PreviousWindowHwnd, ID, A
    Gui, Presse:Destroy
    Gui, Presse:Font, s10, Segoe UI
    Gui, Presse:Color, F4F6F9, FFFFFF

    Gui, Presse:Add, Tab3, x10 y8 w840 h498 vPresseTabs, 📋 Presse-Papier|⚡ Paramètres & Commandes IA

    ; ================= ONGLET 1 : PRESSE-PAPIER =================
    Gui, Presse:Tab, 1

    ; Barre supérieure : Recherche fluide et compteur
    Gui, Presse:Font, s10 normal c333333, Segoe UI
    Gui, Presse:Add, Edit, x20 y42 w580 h28 vRecherchePresse hwndhPresseSearch gLiveFilterPresse
    Gui, Presse:Font, s9 c7F8C8D, Segoe UI
    Gui, Presse:Add, Text, x610 y47 w100 Right vPresseCount, 0 élément(s)
    Gui, Presse:Font, s9 normal, Segoe UI
    Gui, Presse:Add, Button, x720 y42 w120 h28 gOuvrirParametresAide, ⚙️ Centre Aide (Alt+S)

    ; Panneau divisé : Liste à gauche, Aperçu intégral à droite
    Gui, Presse:Font, s9 normal, Segoe UI
    Gui, Presse:Add, ListView, x20 y78 w460 h375 vListePresse gClicPresse Grid +AltSubmit, Date / Heure|Aperçu du contenu|Caractères
    
    Gui, Presse:Font, s9 bold c555555, Segoe UI
    Gui, Presse:Add, Text, x490 y78 w350 h18 vApercuHeader, 📄 Aperçu intégral :
    Gui, Presse:Font, s9 normal c222222, Consolas
    Gui, Presse:Add, Edit, x490 y98 w350 h355 vApercuPresse ReadOnly Multi, (Sélectionnez une entrée pour voir le texte intégral)

    ; Barre d'actions inférieure
    Gui, Presse:Font, s9 bold, Segoe UI
    Gui, Presse:Add, Button, x20 y460 w160 h36 Default gCollerDirectPresse, 📋 Coller (Entrée)
    Gui, Presse:Font, s9 normal, Segoe UI
    Gui, Presse:Add, Button, x185 y460 w110 h36 gCopierPresse, 📄 Copier
    Gui, Presse:Add, Button, x300 y460 w120 h36 gSupprimerSelPresse, ❌ Supprimer (Suppr)
    Gui, Presse:Add, Button, x425 y460 w115 h36 gClearPresseAll, 🗑️ Tout vider
    Gui, Presse:Add, Button, x545 y460 w120 h36 gExporterPresse, 💾 Exporter (.txt)
    Gui, Presse:Add, Button, x670 y460 w170 h36 gFermerPresse, ✕ Fermer (Échap)

    ; ================= ONGLET 2 : PARAMÈTRES & COMMANDES IA =====
    Gui, Presse:Tab, 2

    ; Colonne Gauche : Gestion des Commandes Slash (ex: /corriger, /resumer, /traduire)
    Gui, Presse:Font, s11 bold c2C3E50, Segoe UI
    Gui, Presse:Add, Text, x25 y40 w390 h22, ⚡ Commandes Slash / pour l'IA :
    Gui, Presse:Font, s9 normal, Segoe UI
    Gui, Presse:Add, ListView, x25 y66 w390 h220 vPresseAiList gOnSelectPresseAiCmd Grid +AltSubmit, Commande|Pré-prompt associé

    Gui, Presse:Font, s9 bold c555555, Segoe UI
    Gui, Presse:Add, Text, x25 y296 w390 h18, Nom de la commande (ex: corriger ou /corriger) :
    Gui, Presse:Font, s10 normal, Segoe UI
    Gui, Presse:Add, Edit, x25 y316 w390 h26 vPresseAiCmdNom, 

    Gui, Presse:Font, s9 bold c555555, Segoe UI
    Gui, Presse:Add, Text, x25 y350 w390 h18, Pré-prompt secret injecté :
    Gui, Presse:Font, s9 normal, Segoe UI
    Gui, Presse:Add, Edit, x25 y370 w390 h80 vPresseAiCmdPrompt Multi, 

    Gui, Presse:Font, s9 bold, Segoe UI
    Gui, Presse:Add, Button, x25 y460 w190 h36 gSavePresseAiCommand, 💾 Ajouter / Modifier
    Gui, Presse:Font, s9 normal, Segoe UI
    Gui, Presse:Add, Button, x225 y460 w190 h36 gDeletePresseAiCommand, 🗑️ Supprimer

    ; Colonne Droite : Configuration API Gemini & Modèle
    Gui, Presse:Font, s11 bold c2C3E50, Segoe UI
    Gui, Presse:Add, Text, x445 y40 w390 h22, 🤖 Configuration IA Google Gemini :
    Gui, Presse:Font, s9 normal c333333, Segoe UI

    IniRead, pKey, %ConfigFile%, Gemini, ApiKey, %A_Space%
    IniRead, pModel, %ConfigFile%, Gemini, Model, gemini-2.5-flash
    IniRead, pPrompt, %ConfigFile%, Gemini, PrePrompt, Réponds toujours en français. Sois concis et direct.

    Gui, Presse:Add, Text, x445 y68 w75 h20, Clé API :
    Gui, Presse:Add, Edit, x520 y66 w225 h26 vPresseApiKey Password, %pKey%
    Gui, Presse:Add, Button, x755 y65 w80 h28 gTestPresseGeminiKey, 🧪 Tester

    allPresseModels := ObtenirModelesGeminiDisponibles()
    comboPresse := ""
    for _, m in StrSplit(allPresseModels, "|") {
        if (m = pModel)
            comboPresse .= (comboPresse = "" ? "" : "|") . m . "||"
        else
            comboPresse .= (comboPresse = "" ? "" : "|") . m
    }
    if (!InStr(comboPresse, "||"))
        comboPresse := pModel . "||" . comboPresse

    Gui, Presse:Add, Text, x445 y105 w60 h20, Modèle :
    Gui, Presse:Add, DropDownList, x510 y103 w245 vPresseModelChoice, %comboPresse%
    Gui, Presse:Add, Button, x760 y102 w75 h27 gActualiserModelesPresse, 🔄 Actu

    Gui, Presse:Add, Text, x445 y145 w390 h20, Consignes générales (Pré-prompt système) :
    Gui, Presse:Add, Edit, x445 y168 w390 h118 vPresseSysPrompt Multi, %pPrompt%

    Gui, Presse:Font, s10 bold, Segoe UI
    Gui, Presse:Add, Button, x445 y300 w390 h38 gSavePresseGeminiSettings, 💾 Enregistrer réglages IA

    Gui, Presse:Font, s9 normal c7F8C8D, Segoe UI
    Gui, Presse:Add, Text, x445 y360 w390 h40, 💡 Les commandes créées ci-dessus apparaissent immédiatement quand vous tapez / dans le chat (Alt+N).
    Gui, Presse:Font, s9 normal, Segoe UI
    Gui, Presse:Add, Button, x445 y460 w390 h36 gOuvrirParametresAide, ⌨️ Centre de Contrôle & Clavier Visuel (Alt+S)

    ; Fin de définition
    Gui, Presse:Tab

    ; Placeholder dans la boîte de recherche
    DllCall("SendMessage", "Ptr", hPresseSearch, "UInt", 0x1501, "Ptr", 1, "WStr", "🔍 Filtrer par mot-clé ou date...")

    GoSub, ChargerPresse
    GoSub, ChargerPresseAiCommands
    Gui, Presse:Show, Center w860 h520, 📋 Presse-Papier & Paramètres IA
    GuiControl, Focus, RecherchePresse
return

ChargerPresseAiCommands:
    Gui, Presse:Default
    GuiControl, -Redraw, PresseAiList
    LV_Delete()
    IniRead, secAi, %ConfigFile%, AiCommands
    if (secAi != "" && secAi != "ERROR") {
        Loop, Parse, secAi, `n, `r
        {
            l := Trim(A_LoopField)
            if (l = "" || SubStr(l, 1, 1) = ";")
                continue
            eq := InStr(l, "=")
            if (!eq)
                continue
            nom := Trim(SubStr(l, 1, eq - 1))
            val := Trim(SubStr(l, eq + 1))
            valAff := StrReplace(val, "\n", " ")
            LV_Add("", "/" . nom, valAff)
        }
    }
    LV_ModifyCol(1, 95)
    LV_ModifyCol(2, 275)
    GuiControl, +Redraw, PresseAiList
return

OnSelectPresseAiCmd:
    if (A_GuiEvent = "Normal" || A_GuiEvent = "K") {
        row := LV_GetNext()
        if (row = 0)
            return
        LV_GetText(cNom, row, 1)
        cNom := RegExReplace(cNom, "^/+", "")
        IniRead, rawVal, %ConfigFile%, AiCommands, %cNom%, %A_Space%
        rawVal := StrReplace(rawVal, "\n", "`r`n")
        GuiControl, Presse:, PresseAiCmdNom, %cNom%
        GuiControl, Presse:, PresseAiCmdPrompt, %rawVal%
    }
return

SavePresseAiCommand:
    Gui, Presse:Submit, NoHide
    nomClean := RegExReplace(Trim(PresseAiCmdNom), "^\s*/+", "")
    nomClean := Trim(RegExReplace(nomClean, "[\s=]", ""))
    if (nomClean = "") {
        MsgBox, 48, Erreur, Veuillez indiquer un nom de commande valide (ex: corriger, resumer, traduire).
        return
    }
    promptClean := Trim(PresseAiCmdPrompt)
    if (promptClean = "") {
        MsgBox, 48, Erreur, Le pré-prompt ne peut pas être vide.
        return
    }
    promptToSave := StrReplace(promptClean, "`r`n", "\n")
    promptToSave := StrReplace(promptToSave, "`n", "\n")
    IniWrite, %promptToSave%, %ConfigFile%, AiCommands, %nomClean%
    GoSub, ChargerPresseAiCommands
    GuiControl, Presse:, PresseAiCmdNom, 
    GuiControl, Presse:, PresseAiCmdPrompt, 
    TrayTip, Commande Enregistrée ⚡, Commande /%nomClean% prête dans l'IA (Alt+N) !, 2
return

DeletePresseAiCommand:
    Gui, Presse:Submit, NoHide
    nomClean := RegExReplace(Trim(PresseAiCmdNom), "^\s*/+", "")
    nomClean := Trim(RegExReplace(nomClean, "[\s=]", ""))
    if (nomClean = "") {
        row := LV_GetNext()
        if (row > 0) {
            LV_GetText(t, row, 1)
            nomClean := RegExReplace(t, "^\s*/+", "")
            nomClean := Trim(RegExReplace(nomClean, "[\s=]", ""))
        }
    }
    if (nomClean = "") {
        MsgBox, 48, Info, Sélectionnez une commande à supprimer dans la liste.
        return
    }
    IniDelete, %ConfigFile%, AiCommands, %nomClean%
    GoSub, ChargerPresseAiCommands
    GuiControl, Presse:, PresseAiCmdNom, 
    GuiControl, Presse:, PresseAiCmdPrompt, 
    TrayTip, Supprimé 🗑️, Commande /%nomClean% supprimée., 2
return

SavePresseGeminiSettings:
    Gui, Presse:Submit, NoHide
    if (PresseApiKey != "")
        IniWrite, %PresseApiKey%, %ConfigFile%, Gemini, ApiKey
    if (PresseModelChoice != "")
        IniWrite, %PresseModelChoice%, %ConfigFile%, Gemini, Model
    if (PresseSysPrompt != "")
        IniWrite, %PresseSysPrompt%, %ConfigFile%, Gemini, PrePrompt
    TrayTip, Réglages Enregistrés ⚙️, Configuration Gemini sauvegardée !, 2
return

TestPresseGeminiKey:
    Gui, Presse:Submit, NoHide
    if (PresseApiKey = "") {
        MsgBox, 48, Clé manquante, Veuillez d'abord renseigner une clé API.
        return
    }
    urlTest := "https://generativelanguage.googleapis.com/v1beta/models/" . PresseModelChoice . ":generateContent?key=" . PresseApiKey
    jsonPayload := "{""contents"":[{""parts"":[{""text"":""ping""}]}]}"
    
    adoSend := ComObjCreate("ADODB.Stream")
    adoSend.Type := 2
    adoSend.Charset := "utf-8"
    adoSend.Open()
    adoSend.WriteText(jsonPayload)
    adoSend.Position := 0
    adoSend.Type := 1
    adoSend.Position := 3
    safeBytes := adoSend.Read()
    adoSend.Close()

    try {
        whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        whr.Open("POST", urlTest, false)
        whr.SetRequestHeader("Content-Type", "application/json; charset=utf-8")
        whr.Send(safeBytes)
        
        status := whr.Status
        errResp := whr.ResponseText
        if (status = 200) {
            MsgBox, 64, Succès ✅, Connexion réussie ! Votre clé API est valide et opérationnelle.
        } else {
            MsgBox, 48, Erreur API (%status%), La requête a retourné une erreur :`n%errResp%
        }
    } catch err {
        errMsg := err.message
        MsgBox, 16, Erreur Réseau, Impossible de contacter l'API Google Gemini :`n%errMsg%
    }
return

ActualiserModelesPresse:
    allPresseModels := ObtenirModelesGeminiDisponibles(True)
    IniRead, curModel, %ConfigFile%, Gemini, Model, gemini-2.5-flash
    comboPresse := ""
    for _, m in StrSplit(allPresseModels, "|") {
        if (m = curModel)
            comboPresse .= (comboPresse = "" ? "" : "|") . m . "||"
        else
            comboPresse .= (comboPresse = "" ? "" : "|") . m
    }
    GuiControl, Presse:, PresseModelChoice, |%comboPresse%
    nbM := StrSplit(allPresseModels, "|").Length()
    TrayTip, Modèles Actualisés 🤖, %nbM% modèles disponibles récupérés depuis l'API !, 2
return

OuvrirParametresAide:
    Gui, Presse:Destroy
    Run, "%FichierAide%"
return

PresseGuiEscape:
FermerPresse:
    Gui, Presse:Destroy
return

ChargerPresse:
    Gui, Presse:Default
    GuiControl, -Redraw, ListePresse
    LV_Delete()
    GuiControl,, ApercuPresse, 
    GuiControl,, ApercuHeader, 📄 Aperçu intégral :
    if !FileExist(FichierPresse) {
        GuiControl, +Redraw, ListePresse
        GuiControl,, PresseCount, 0 élément
        return
    }

    FileRead, FichierPP, %FichierPresse%
    DateActuelle := ""
    TexteActuel := ""
    nbElements := 0
    Entries := []

    Loop, Parse, FichierPP, `n, `r
    {
        if InStr(A_LoopField, "-----Copie ") {
            DateActuelle := Trim(StrReplace(StrReplace(A_LoopField, "-----Copie "), "-----"))
            TexteActuel := ""
        } else if InStr(A_LoopField, "-----Fin Copie-----") {
            if (DateActuelle != "" && TexteActuel != "") {
                Entries.Push({date: DateActuelle, texte: TexteActuel})
            }
            DateActuelle := ""
            TexteActuel := ""
        } else if (DateActuelle != "") {
            TexteActuel .= (TexteActuel != "" ? "`n" : "") . A_LoopField
        }
    }

    ; Plus récent en haut
    maxIndex := Entries.Length()
    Loop, %maxIndex%
    {
        idx := maxIndex - A_Index + 1
        e := Entries[idx]
        taille := StrLen(e.texte)
        previewText := RegExReplace(e.texte, "[\r\n\t]+", " ")
        if (StrLen(previewText) > 75)
            previewText := SubStr(previewText, 1, 72) . "..."
        LV_Add("", e.date, previewText, taille)
        nbElements++
    }

    LV_ModifyCol(1, 130)
    LV_ModifyCol(2, 265)
    LV_ModifyCol(3, 65)
    GuiControl, +Redraw, ListePresse
    GuiControl,, PresseCount, %nbElements% entrée(s)
return

LiveFilterPresse:
    Gui, Presse:Default
    Gui, Presse:Submit, NoHide
    GuiControl, -Redraw, ListePresse
    LV_Delete()
    GuiControl,, ApercuPresse, 

    if !FileExist(FichierPresse) {
        GuiControl, +Redraw, ListePresse
        return
    }

    FileRead, FichierPP, %FichierPresse%
    DateActuelle := ""
    TexteActuel := ""
    nbElements := 0
    Entries := []

    Loop, Parse, FichierPP, `n, `r
    {
        if InStr(A_LoopField, "-----Copie ") {
            DateActuelle := Trim(StrReplace(StrReplace(A_LoopField, "-----Copie "), "-----"))
            TexteActuel := ""
        } else if InStr(A_LoopField, "-----Fin Copie-----") {
            if (DateActuelle != "" && TexteActuel != "") {
                if (RecherchePresse = "" || InStr(DateActuelle, RecherchePresse) || InStr(TexteActuel, RecherchePresse))
                    Entries.Push({date: DateActuelle, texte: TexteActuel})
            }
            DateActuelle := ""
            TexteActuel := ""
        } else if (DateActuelle != "") {
            TexteActuel .= (TexteActuel != "" ? "`n" : "") . A_LoopField
        }
    }

    maxIndex := Entries.Length()
    Loop, %maxIndex%
    {
        idx := maxIndex - A_Index + 1
        e := Entries[idx]
        taille := StrLen(e.texte)
        previewText := RegExReplace(e.texte, "[\r\n\t]+", " ")
        if (StrLen(previewText) > 75)
            previewText := SubStr(previewText, 1, 72) . "..."
        LV_Add("", e.date, previewText, taille)
        nbElements++
    }

    LV_ModifyCol(1, 130)
    LV_ModifyCol(2, 265)
    LV_ModifyCol(3, 65)
    GuiControl, +Redraw, ListePresse
    GuiControl,, PresseCount, %nbElements% résultat(s)
return

ClicPresse:
    Gui, Presse:Default
    row := LV_GetNext()
    if (row = 0)
        return

    LV_GetText(DateCible, row, 1)
    texteComplet := ObtenirTextePresseParDate(DateCible)
    nbCar := StrLen(texteComplet)
    nbLignes := 1
    Loop, Parse, texteComplet, `n
        nbLignes++
    GuiControl,, ApercuHeader, 📄 Aperçu [%nbCar% car. | %nbLignes% lig.] :
    GuiControl,, ApercuPresse, %texteComplet%

    if (A_GuiEvent = "DoubleClick") {
        GoSub, CollerDirectPresse
    }
return

ObtenirTextePresseParDate(cibleDate) {
    global FichierPresse
    if !FileExist(FichierPresse)
        return ""
    FileRead, FichierPP, %FichierPresse%
    capture := False
    texteComplet := ""
    Loop, Parse, FichierPP, `n, `r
    {
        if (InStr(A_LoopField, "-----Copie ") && InStr(A_LoopField, cibleDate)) {
            capture := True
            continue
        }
        if (capture && InStr(A_LoopField, "-----Fin Copie-----"))
            break
        if (capture) {
            texteComplet .= (texteComplet != "" ? "`n" : "") . A_LoopField
        }
    }
    return texteComplet
}

CollerDirectPresse:
    Gui, Presse:Default
    row := LV_GetNext()
    if (row = 0)
        return
    LV_GetText(DateCible, row, 1)
    texte := ObtenirTextePresseParDate(DateCible)
    if (texte = "")
        return

    Clipboard := texte
    Gui, Presse:Destroy
    Sleep, 80
    if (PreviousWindowHwnd)
        WinActivate, ahk_id %PreviousWindowHwnd%
    Sleep, 100
    Send, ^v
    TrayTip, Collé 📋, Texte inséré dans votre application., 1
return

CopierPresse:
    Gui, Presse:Default
    row := LV_GetNext()
    if (row = 0)
        return
    LV_GetText(DateCible, row, 1)
    texte := ObtenirTextePresseParDate(DateCible)
    if (texte != "") {
        Clipboard := texte
        TrayTip, Copié 📋, Texte copié dans le presse-papier., 2
    }
return

SupprimerSelPresse:
    Gui, Presse:Default
    row := LV_GetNext()
    if (row = 0) {
        MsgBox, 48, Info, Sélectionnez d'abord une entrée à supprimer.
        return
    }
    LV_GetText(DateCible, row, 1)
    FileRead, FichierPP, %FichierPresse%
    NouveauContenu := ""
    Skip := False
    Loop, Parse, FichierPP, `n, `r
    {
        if (InStr(A_LoopField, "-----Copie ") && InStr(A_LoopField, DateCible)) {
            Skip := True
            continue
        }
        if (Skip && InStr(A_LoopField, "-----Fin Copie-----")) {
            Skip := False
            continue
        }
        if (!Skip && A_LoopField != "")
            NouveauContenu .= A_LoopField . "`n"
    }
    FileDelete, %FichierPresse%
    FileAppend, %NouveauContenu%, %FichierPresse%
    GoSub, LiveFilterPresse
return

ClearPresseAll:
    MsgBox, 36, Confirmation, Supprimer l'intégralité de l'historique du presse-papier ?
    IfMsgBox, Yes
    {
        FileDelete, %FichierPresse%
        GoSub, ChargerPresse
    }
return

ExporterPresse:
    FileSelectFile, ExportPath, S16,, Exporter l'historique du presse-papier, Fichier texte (*.txt)
    if (ExportPath != "")
        FileCopy, %FichierPresse%, %ExportPath%, 1
return


; ==============================================================================
; ⌨️ MODULE 3 : KEYLOGGER MODERNE AVEC RECHERCHE (AltGr + Q)
; ==============================================================================
Action_KeylogHistory:
    Gui, KeyLog:Destroy
    Gui, KeyLog:Font, s10, Segoe UI
    Gui, KeyLog:Color, F4F6F9, FFFFFF

    Gui, KeyLog:Font, s11 bold c2C3E50, Segoe UI
    Gui, KeyLog:Add, Text, x15 y12 w140 h22, ⌨️ Keylogger
    Gui, KeyLog:Font, s10 normal c333333, Segoe UI
    Gui, KeyLog:Add, Edit, x160 y10 w330 h28 vRechercheLog hwndhKeylogSearch gLancerRechercheLog
    Gui, KeyLog:Add, Text, x500 y14 w70 h20, Fenêtre :
    Gui, KeyLog:Add, DropDownList, x575 y11 w270 vFiltreLogFenetre gLancerRechercheLog, Toutes||

    Gui, KeyLog:Font, s9 normal, Segoe UI
    Gui, KeyLog:Add, ListView, x15 y48 w490 h405 vListeKeylog gClicKeylog Grid +AltSubmit, Date / Heure|Fenêtre / Application|Extrait de frappe
    
    Gui, KeyLog:Font, s9 bold c555555, Segoe UI
    Gui, KeyLog:Add, Text, x515 y48 w330 h18 vKeylogHeader, 📄 Saisie complète :
    Gui, KeyLog:Font, s9 normal c222222, Consolas
    Gui, KeyLog:Add, Edit, x515 y70 w330 h383 vApercuKeylog ReadOnly Multi, (Sélectionnez une ligne pour afficher)

    Gui, KeyLog:Font, s9 bold, Segoe UI
    Gui, KeyLog:Add, Button, x15 y465 w160 h36 Default gCopierSelLog, 📋 Copier (Entrée)
    Gui, KeyLog:Font, s9 normal, Segoe UI
    Gui, KeyLog:Add, Button, x180 y465 w140 h36 gSupprimerSelLog, ❌ Supprimer (Suppr)
    Gui, KeyLog:Add, Button, x325 y465 w140 h36 gSupprimerLog, 🗑️ Tout effacer
    Gui, KeyLog:Add, Button, x470 y465 w140 h36 gExporterLog, 💾 Exporter (.txt)
    Gui, KeyLog:Add, Button, x690 y465 w155 h36 gFermerKeyLog, ✕ Fermer (Échap)

    ; Placeholder
    DllCall("SendMessage", "Ptr", hKeylogSearch, "UInt", 0x1501, "Ptr", 1, "WStr", "🔍 Chercher dans les frappes...")

    if FileExist(FichierKeylog) {
        FileRead, ContenuLog, %FichierKeylog%
        listeFenetres := "Toutes|"
        Loop, Parse, ContenuLog, `n, `r
        {
            if InStr(A_LoopField, "---logs du") {
                RegExMatch(A_LoopField, "\[(.+)\]", fenMatch)
                if (fenMatch1 != "" && !InStr(listeFenetres, fenMatch1))
                    listeFenetres .= fenMatch1 . "|"
            }
        }
        GuiControl,, FiltreLogFenetre, %listeFenetres%
    }
    GoSub, LancerRechercheLog
    Gui, KeyLog:Show, Center w860 h515, ⌨️ Historique Keylogger
return

KeyLogGuiEscape:
FermerKeyLog:
    Gui, KeyLog:Destroy
return

LancerRechercheLog:
    Gui, KeyLog:Default
    Gui, KeyLog:Submit, NoHide
    GuiControl, -Redraw, ListeKeylog
    LV_Delete()
    GuiControl,, ApercuKeylog, 
    GuiControl,, KeylogHeader, 📄 Saisie complète :

    if !FileExist(FichierKeylog) {
        GuiControl, +Redraw, ListeKeylog
        return
    }

    FileRead, ContenuLog, %FichierKeylog%
    EnteteDate := ""
    EnteteFenetre := ""
    Entries := []

    Loop, Parse, ContenuLog, `n, `r
    {
        if InStr(A_LoopField, "---logs du") {
            RegExMatch(A_LoopField, "---logs du (.+?) \[", dateMatch)
            RegExMatch(A_LoopField, "\[(.+)\]", fenMatch)
            EnteteDate := dateMatch1
            EnteteFenetre := fenMatch1
        } else if (A_LoopField != "") {
            if (FiltreLogFenetre != "" && FiltreLogFenetre != "Toutes" && EnteteFenetre != FiltreLogFenetre)
                continue
            if (RechercheLog = "" || InStr(A_LoopField, RechercheLog) || InStr(EnteteDate, RechercheLog))
                Entries.Push({date: EnteteDate, fen: EnteteFenetre, texte: A_LoopField})
        }
    }

    maxIndex := Entries.Length()
    Loop, %maxIndex%
    {
        idx := maxIndex - A_Index + 1
        e := Entries[idx]
        LV_Add("", e.date, e.fen, e.texte)
    }

    LV_ModifyCol(1, 120)
    LV_ModifyCol(2, 160)
    LV_ModifyCol(3, 190)
    GuiControl, +Redraw, ListeKeylog
return

ClicKeylog:
    Gui, KeyLog:Default
    row := LV_GetNext()
    if (row = 0)
        return
    LV_GetText(texte, row, 3)
    LV_GetText(fen, row, 2)
    LV_GetText(dt, row, 1)
    GuiControl,, KeylogHeader, 📄 [%fen%] - %dt% :
    GuiControl,, ApercuKeylog, %texte%

    if (A_GuiEvent = "DoubleClick") {
        GoSub, CopierSelLog
    }
return

CopierSelLog:
    Gui, KeyLog:Default
    row := LV_GetNext()
    if (row = 0)
        return
    LV_GetText(texte, row, 3)
    Clipboard := texte
    TrayTip, Copié 📋, Frappes copiées dans le presse-papier., 2
return

SupprimerSelLog:
    Gui, KeyLog:Default
    row := LV_GetNext()
    if (row = 0)
        return
    LV_GetText(dateSel, row, 1)
    LV_GetText(texteSel, row, 3)
    FileRead, ContenuLog, %FichierKeylog%
    NouveauLog := ""
    currentHeader := ""
    Loop, Parse, ContenuLog, `n, `r
    {
        if InStr(A_LoopField, "---logs du") {
            currentHeader := A_LoopField
            NouveauLog .= A_LoopField . "`n"
            continue
        }
        if (InStr(currentHeader, dateSel) && A_LoopField = texteSel)
            continue
        if (A_LoopField != "")
            NouveauLog .= A_LoopField . "`n"
    }
    FileDelete, %FichierKeylog%
    FileAppend, %NouveauLog%, %FichierKeylog%
    GoSub, LancerRechercheLog
return

SupprimerLog:
    MsgBox, 36, Confirmation, Supprimer l'intégralité des logs du keylogger ?
    IfMsgBox, Yes
    {
        FileDelete, %FichierKeylog%
        Gui, KeyLog:Default
        LV_Delete()
        GuiControl,, ApercuKeylog, 
    }
return

ExporterLog:
    FileSelectFile, ExportLogPath, S16,, Exporter les logs, Fichier texte (*.txt)
    if (ExportLogPath != "")
        FileCopy, %FichierKeylog%, %ExportLogPath%, 1
return


; ==============================================================================
; 📁 MODULE 4 : EXPLORATEUR WINDOWS ET WINRAR
; ==============================================================================
GroupAdd, ExplorerGroup, ahk_class CabinetWClass
GroupAdd, ExplorerGroup, ahk_class Progman
GroupAdd, ExplorerGroup, ahk_class WorkerW

CheckWinRAR:
    WinRarOK := False
    if (WinRarExe != "" && FileExist(WinRarExe)) {
        WinRarOK := True
        return
    }
    MsgBox, 36, WinRAR introuvable, WinRAR introuvable. Voulez-vous le localiser ?
    IfMsgBox, Yes
    {
        FileSelectFile, WinRarExe, 3,, Sélectionnez WinRAR.exe, Exécutable (*.exe)
        if (WinRarExe != "") {
            IniWrite, %WinRarExe%, %ConfigFile%, Paths, WinRarExe
            WinRarOK := True
        }
    }
return

Action_ExplorerRefresh:
    Send, {F5}
return

Action_ExplorerNewFolder:
    Send, {Ctrl Down}{Shift Down}n{Shift Up}{Ctrl Up}
return

Action_ExplorerPath:
    cheminTrouve := ""
    WinGet, activeHwnd, ID, A
    for window in ComObjCreate("Shell.Application").Windows {
        if (window.HWND == activeHwnd) {
            try sel := window.Document.SelectedItems
            if (sel && sel.Count > 0) {
                Loop, % sel.Count {
                    p := sel.Item(A_Index - 1).Path
                    cheminTrouve .= (cheminTrouve ? "`n" : "") . p
                }
            } else {
                try p := window.Document.Folder.Self.Path
                if (p)
                    cheminTrouve := p
            }
            break
        }
    }

    if (cheminTrouve = "") {
        ClipSaved := ClipboardAll
        Clipboard := ""
        Send, ^c
        ClipWait, 0.8
        if (!ErrorLevel) {
            cheminTrouve := Trim(Clipboard, " `t`r`n""")
        }
        Clipboard := ClipSaved
    }

    if (cheminTrouve != "") {
        Clipboard := cheminTrouve
        TrayTip, Chemin copié 📋, %cheminTrouve%, 2
    } else {
        TrayTip, Info, Aucun élément sélectionné., 2
    }
return

; Raccourcis WinRAR (actifs dans l'Explorateur et Bureau)
#If WinActive("ahk_group ExplorerGroup") || WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") || WinActive("ahk_class Progman") || WinActive("ahk_class WorkerW")
!f::
    GoSub, CheckWinRAR
    if (!WinRarOK)
        return
    cibleTrouvee := ""
    ClipSaved := ClipboardAll
    Clipboard := ""
    Send, ^c
    ClipWait, 0.3
    if (!ErrorLevel) {
        cibleTrouvee := Trim(Clipboard, " `t`r`n""")
    }
    Clipboard := ClipSaved

    if (cibleTrouvee = "") {
        if (WinActive("ahk_class Progman") || WinActive("ahk_class WorkerW")) {
            cibleTrouvee := A_Desktop
        } else {
            WinGet, activeHwnd, ID, A
            try {
                for window in ComObjCreate("Shell.Application").Windows {
                    if (window.HWND = activeHwnd) {
                        p := window.Document.Folder.Self.Path
                        if (p != "") {
                            cibleTrouvee := p
                            break
                        }
                    }
                }
            }
        }
    }

    if (cibleTrouvee != "") {
        premiereCible := StrSplit(cibleTrouvee, "`n", "`r")[1]
        Run, "%WinRarExe%" "%premiereCible%"
    } else {
        TrayTip, WinRAR 📦, Aucun élément sélectionné ou détecté., 2
    }
return

!g::
    GoSub, CheckWinRAR
    if (!WinRarOK)
        return
    ClipSaved := ClipboardAll
    Clipboard := ""
    Send, ^c
    ClipWait, 0.4
    if (ErrorLevel) {
        Clipboard := ClipSaved
        TrayTip, WinRAR 📦, Aucun élément sélectionné à extraire., 2
        return
    }
    elementsExtraire := Clipboard
    Clipboard := ClipSaved

    Loop, Parse, elementsExtraire, `n, `r
    {
        cheminArchive := Trim(A_LoopField, " `t`r`n""")
        if (cheminArchive = "")
            continue
        SplitPath, cheminArchive, , dossierParent, , nomSansExt
        Run, "%WinRarExe%" x "%cheminArchive%" "%dossierParent%\%nomSansExt%\"
    }
return

!h::
    GoSub, CheckWinRAR
    if (!WinRarOK)
        return
    dossierActuel := ""
    if (WinActive("ahk_class Progman") || WinActive("ahk_class WorkerW")) {
        dossierActuel := A_Desktop
    } else {
        WinGet, activeHwnd, ID, A
        try {
            for window in ComObjCreate("Shell.Application").Windows {
                if (window.HWND = activeHwnd) {
                    p := window.Document.Folder.Self.Path
                    if (p != "") {
                        dossierActuel := p
                        break
                    }
                }
            }
        }
        if (dossierActuel = "") {
            ClipSaved := ClipboardAll
            Clipboard := ""
            Send, ^c
            ClipWait, 0.3
            if (!ErrorLevel) {
                selPath := StrSplit(Trim(Clipboard, " `t`r`n"""), "`n", "`r")[1]
                if (selPath != "") {
                    if InStr(FileExist(selPath), "D")
                        dossierActuel := selPath
                    else
                        SplitPath, selPath, , dossierActuel
                }
            }
            Clipboard := ClipSaved
        }
    }

    if (dossierActuel = "") {
        TrayTip, WinRAR 📦, Impossible de déterminer le dossier actuel., 2
        return
    }

    dossierActuel := RTrim(dossierActuel, "\")
    SplitPath, dossierActuel, nomDossier, dossierParent
    if (dossierParent = "")
        zipCible := dossierActuel . "\" . nomDossier . ".zip"
    else
        zipCible := dossierParent . "\" . nomDossier . ".zip"

    TrayTip, WinRAR 📦, Compression de %nomDossier% en .zip en arrière-plan..., 2
    Run, "%WinRarExe%" a -afzip -ibck -r -ep1 "%zipCible%" "%dossierActuel%",, Hide
return
#If


; ==============================================================================
; 🎵 MODULE 5 : MÉDIAS ET CONTRÔLE SYSTÈME
; ==============================================================================
Action_Help:
    IfWinExist, Aide & Clavier Visuel des Raccourcis
        WinClose, Aide & Clavier Visuel des Raccourcis
    else
        Run, "%FichierAide%"
return

LancerPlaylist(SourcesArray, NomFichierM3U, VlcPath, VlcArgs, Speed:="") {
    if (VlcPath = "" || !FileExist(VlcPath)) {
        global ConfigFile
        IniRead, VlcPath, %ConfigFile%, Paths, VlcExe, %A_Space%
        if (VlcPath = "" || !FileExist(VlcPath))
            VlcPath := "E:\App\All\Media\App\VLC\vlc.exe"
    }
    TempFile := A_Temp . "\" . NomFichierM3U
    FileDelete, %TempFile%
    SpeedArg := (Speed != "") ? "--rate=" . Speed : ""
    for index, Element in SourcesArray {
        Attributs := FileExist(Element)
        if (Attributs = "")
            continue
        if InStr(Attributs, "D") {
            Loop, Files, %Element%\*, R
            {
                if A_LoopFileExt in mp3,ogg,flac,wav,m4a
                    FileAppend, %A_LoopFileFullPath%`n, %TempFile%
            }
        } else {
            FileAppend, %Element%`n, %TempFile%
        }
    }
    Run, "%VlcPath%" --random %SpeedArg% %VlcArgs% "%TempFile%",, Hide
}

NettoyageVLC:
    RunWait, powershell -NoProfile -WindowStyle Hidden -Command "Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'vlc.exe' -and $_.CommandLine -like '*--intf=dummy*' } | Invoke-CimMethod -MethodName Terminate",, Hide
return

VerifController:
    if (Ctrl_Exe != "" && FileExist(Ctrl_Exe)) {
        Process, Exist, %Ctrl_Name%
        if (ErrorLevel = 0)
            Run, "%Ctrl_Exe%",, Hide
    }
return

Action_MusicAll:
    GoSub, NettoyageVLC
    LancerPlaylist(Src_Musique, "ahk_music_full.m3u", VLC_Exe, VLC_Args)
    TrayTip, Musique 🎵, Playlist globale lancée., 2
    GoSub, VerifController
return

Action_MusicPodcast:
    GoSub, NettoyageVLC
    LancerPlaylist(Src_Podcast, "ahk_podcast_flat.m3u", VLC_Exe, VLC_Args, "1.7")
    GoSub, VerifController
return

Action_MusicLivre:
    GoSub, NettoyageVLC
    LancerPlaylist(Src_Livre, "ahk_livre.m3u", VLC_Exe, VLC_Args, "1.5")
    GoSub, VerifController
return

Action_MusicFocus:
    GoSub, NettoyageVLC
    LancerPlaylist(Src_Focus, "ahk_focus_relax.m3u", VLC_Exe, VLC_Args)
    GoSub, VerifController
return

Action_MusicStop:
    GoSub, NettoyageVLC
    Process, Close, %Ctrl_Name%
return

Action_MusicDiscover:
    GoSub, NettoyageVLC
    LancerPlaylist(Src_Discover, "ahk_discover.m3u", VLC_Exe, VLC_Args)
    GoSub, VerifController
return

Action_Shutdown2m:
    Run, shutdown.exe -s -t 120,, Hide
    TrayTip, Arrêt programmé ⏳, Le PC s'arrêtera dans 2 minutes. (Alt+I pour annuler), 3
return

Action_CancelShutdown:
    Run, shutdown.exe /a,, Hide
    TrayTip, Arrêt annulé ✅, L'arrêt automatique a été annulé., 2
return

Action_Shutdown2h:
    Run, shutdown.exe /s /t 7200,, Hide
    TrayTip, Arrêt programmé ⏳, Le PC s'arrêtera dans 2 heures., 3
return


; ==============================================================================
; 🖥️ MODULE 7 : ÉCRANS NOIR / BLANC / LAMPE TORCHE / MATRIX
; ==============================================================================
Action_ScreenMatrix:
    if (MatrixActive) {
        MatrixActive := False
        SetTimer, MatrixTick, Off
        Gui, MatrixScreen:Destroy
        return
    }
    MatrixActive := True
    SysGet, Mon, Monitor, 1
    Global mW := MonRight - MonLeft
    Global mH := MonBottom - MonTop
    Global mX := MonLeft
    Global mY := MonTop

    Gui, MatrixScreen:New, +AlwaysOnTop -Caption +ToolWindow +LastFound +E0x80000
    Gui, MatrixScreen:Color, 0A0A0A
    WinSet, Transparent, 215

    Global MatCols := {}
    colW := 18
    numCols := mW // colW
    if (numCols > 85)
        numCols := 85
    Loop, %numCols% {
        Random, startY, -600, 0
        Random, spd, 3, 9
        px := (A_Index - 1) * colW
        Gui, MatrixScreen:Font, s11 bold, Consolas
        Gui, MatrixScreen:Add, Text, x%px% y%startY% w%colW% h22 c2ECC71 BackgroundTrans vMT%A_Index%, 1
        MatCols[A_Index] := {y: startY, speed: spd}
    }
    Gui, MatrixScreen:Add, Text, x0 y0 w%mW% h%mH% gFermerMatrix BackgroundTrans
    Gui, MatrixScreen:Show, x%mX% y%mY% w%mW% h%mH%
    SetTimer, MatrixTick, 50
return

MatrixTick:
    if (!MatrixActive)
        return
    colW := 18
    numCols := mW // colW
    if (numCols > 85)
        numCols := 85
    Loop, %numCols% {
        if !MatCols.HasKey(A_Index)
            continue
        col := MatCols[A_Index]
        col.y += col.speed
        if (col.y > mH) {
            Random, newStart, -200, -20
            col.y := newStart
            Random, newSpd, 3, 9
            col.speed := newSpd
        }
        Random, ci, 0, 1
        ny := col.y
        GuiControl, MatrixScreen:Move, MT%A_Index%, y%ny%
        GuiControl, MatrixScreen:, MT%A_Index%, %ci%
    }
return

FermerMatrix:
    MatrixActive := False
    SetTimer, MatrixTick, Off
    Gui, MatrixScreen:Destroy
return

Action_ScreenBlack:
    SysGet, Mon, Monitor, 1
    MonW := MonRight - MonLeft
    MonH := MonBottom - MonTop
    Gui, BlackScreen:Destroy
    Gui, BlackScreen:New, +AlwaysOnTop -Caption +ToolWindow +LastFound
    Gui, BlackScreen:Color, 000000
    Gui, BlackScreen:Add, Text, x0 y0 w%MonW% h%MonH% gFermerEcranNoir BackgroundTrans
    Gui, BlackScreen:Show, x%MonLeft% y%MonTop% w%MonW% h%MonH%
return

FermerEcranNoir:
    Gui, BlackScreen:Destroy
return

Action_ScreenBlack2:
    SysGet, MonCount, MonitorCount
    if (MonCount < 2) {
        MsgBox, 48, Info, Aucun second moniteur détecté.
        return
    }
    SysGet, Mon, Monitor, 2
    MonW := MonRight - MonLeft
    MonH := MonBottom - MonTop
    Gui, BlackScreen2:Destroy
    Gui, BlackScreen2:New, +AlwaysOnTop -Caption +ToolWindow
    Gui, BlackScreen2:Color, 000000
    Gui, BlackScreen2:Add, Text, x0 y0 w%MonW% h%MonH% gFermerEcranNoir2 BackgroundTrans
    Gui, BlackScreen2:Show, x%MonLeft% y%MonTop% w%MonW% h%MonH%
return

FermerEcranNoir2:
    Gui, BlackScreen2:Destroy
return

Action_ScreenWhite:
    SysGet, Mon, Monitor, 1
    MonW := MonRight - MonLeft
    MonH := MonBottom - MonTop
    Gui, WhiteScreen:Destroy
    Gui, WhiteScreen:New, +AlwaysOnTop -Caption +ToolWindow
    Gui, WhiteScreen:Color, FFFFFF
    Gui, WhiteScreen:Add, Text, x0 y0 w%MonW% h%MonH% gFermerEcranBlanc BackgroundTrans
    Gui, WhiteScreen:Show, x%MonLeft% y%MonTop% w%MonW% h%MonH%
    RunWait, powershell -NoProfile -WindowStyle Hidden -Command "try { $m = Get-WmiObject -Namespace root/WMI -Class WmiMonitorBrightnessMethods; $m.WmiSetBrightness(1`, 100) } catch {}",, Hide
return

FermerEcranBlanc:
    Gui, WhiteScreen:Destroy
return


; ==============================================================================
; 🎵 MODULE 8 : OVERLAY VLC ÉLÉGANT & ANIMÉ
; ==============================================================================
CheckVlcOverlay:
    Process, Exist, vlc.exe
    if (ErrorLevel != 0 && !VlcOverlayActive) {
        VlcOverlayActive := True
        GoSub, CreateVlcOverlay
    } else if (ErrorLevel = 0 && VlcOverlayActive) {
        VlcOverlayActive := False
        Gui, VlcOvl:Destroy
        SetTimer, UpdateVlcTitle, Off
        SetTimer, VlcBars, Off
        SetTimer, VlcOvlVis, Off
    }
return

CreateVlcOverlay:
    Gui, VlcOvl:Destroy
    Gui, VlcOvl:New, +AlwaysOnTop -Caption +ToolWindow +LastFound +E0x20
    Gui, VlcOvl:Color, 12151E
    WinSet, Transparent, 225

    ; Titre du morceau avec icône musicale
    Gui, VlcOvl:Font, s10 bold c4ECCA3, Segoe UI
    Gui, VlcOvl:Add, Text, x12 y6 w390 h22 vOvlTitre, 🎵 VLC en lecture...

    ; Barres d'égaliseur animées avec couleurs dégradées
    bColors := ["4ECCA3","45B7D1","6C5CE7","A29BFE","FD79A8","FF7675","FAB1A0","FFEAA7","55E6C1","00D2D3"]
    Loop, 10 {
        bx := 12 + (A_Index - 1) * 39
        bc := bColors[A_Index]
        Gui, VlcOvl:Add, Progress, x%bx% y30 w35 h14 c%bc% Background202434 vOvlBar%A_Index%, 0
    }

    SysGet, Mon, Monitor, 1
    ox := MonRight - 425
    oy := MonBottom - 70
    Gui, VlcOvl:Show, x%ox% y%oy% w415 h52 NoActivate, VLC_Overlay
    SetTimer, UpdateVlcTitle, 3000
    SetTimer, VlcBars, 150
    SetTimer, VlcOvlVis, 1000
return

UpdateVlcTitle:
    try {
        whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        whr.Open("GET", "http://127.0.0.1:8080/requests/status.json", false)
        whr.SetRequestHeader("Authorization", "Basic OnZsYw==")
        whr.Send()
        resp := whr.ResponseText
        RegExMatch(resp, """filename""\s*:\s*""(.+?)""", fm)
        if (fm1 != "") {
            titre := RegExReplace(fm1, "\.(mp3|ogg|flac|wav|m4a)$", "")
            if (StrLen(titre) > 42)
                titre := SubStr(titre, 1, 39) . "..."
            GuiControl, VlcOvl:, OvlTitre, 🎵 %titre%
        }
    }
return

VlcBars:
    Loop, 10 {
        Random, bv, 8, 98
        GuiControl, VlcOvl:, OvlBar%A_Index%, %bv%
    }
return

VlcOvlVis:
    WinGet, ahwnd, ID, A
    WinGetClass, acls, ahk_id %ahwnd%
    WinGetTitle, atitle, ahk_id %ahwnd%
    if (acls = "Progman" || acls = "WorkerW" || acls = "Shell_TrayWnd" || acls = "" || atitle = "VLC_Overlay")
        Gui, VlcOvl:Show, NoActivate
    else
        Gui, VlcOvl:Hide
return


; ==============================================================================
; 🌐 MODULE 9 : WEB ET OUTILS DIVERS
; ==============================================================================
Action_DailyWeb:
    IniRead, sectionDW, %ConfigFile%, DailyWeb
    if (sectionDW != "" && sectionDW != "ERROR") {
        Loop, Parse, sectionDW, `n, `r
        {
            line := Trim(A_LoopField)
            if (line = "" || SubStr(line, 1, 1) = ";")
                continue
            eqPos := InStr(line, "=")
            if (eqPos)
                cible := Trim(SubStr(line, eqPos + 1))
            else
                cible := line
            if InStr(cible, "http")
                Run, "%BraveExe%" "%cible%"
            else if InStr(cible, ".txt")
                Run, "%NotepadExe%" "%cible%"
            else
                Run, "%cible%"
            Sleep, 350
        }
    }
return

Action_AutoClick:
    ClickActive := !ClickActive
    if (ClickActive) {
        ; Cadence de clic optimisée (Batch = clics par salve de 10ms)
        IniRead, cfgBatch, %ConfigFile%, AutoClicker, Batch, 3
        ClickBatch := (cfgBatch > 0) ? cfgBatch : 3
        IniRead, cfgInterval, %ConfigFile%, AutoClicker, Interval, 10
        clickInterval := (cfgInterval > 0) ? cfgInterval : 10
        
        ; Horloge Windows haute précision 1ms
        DllCall("timeBeginPeriod", "UInt", 1)
        SetTimer, SpamClick, %clickInterval%
        
        approxCPS := Round(ClickBatch * 55)
        ToolTip, ⚡ AutoClicker ACTIF (~%approxCPS% CPS) - AltGr+W pour stopper, , , 4
        SetTimer, RetirerToolTipClick, -1500
    } else {
        SetTimer, SpamClick, Off
        ; Rétablissement de l'horloge et relâchement préventif du bouton gauche
        DllCall("timeEndPeriod", "UInt", 1)
        DllCall("mouse_event", "UInt", 0x04, "UInt", 0, "UInt", 0, "UInt", 0, "UPtr", 0)
        ToolTip, 🛑 AutoClicker DÉSACTIVÉ, , , 4
        SetTimer, RetirerToolTipClick, -1500
    }
return

RetirerToolTipClick:
    ToolTip,,,, 4
return

SpamClick:
    Loop, %ClickBatch% {
        DllCall("mouse_event", "UInt", 0x02, "UInt", 0, "UInt", 0, "UInt", 0, "UPtr", 0)
        DllCall("mouse_event", "UInt", 0x04, "UInt", 0, "UInt", 0, "UInt", 0, "UPtr", 0)
    }
return

Action_MousePos:
    PosActive := !PosActive
    if (!PosActive) {
        SetTimer, ShowPos, Off
        ToolTip
    } else {
        SetTimer, ShowPos, 80
    }
return
ShowPos:
    MouseGetPos, xpos, ypos
    ToolTip, 📍 Position : X = %xpos% | Y = %ypos%`n(AltGr+C pour masquer)
return

Action_EditScript:
    Run, "%NotepadExe%" "%A_ScriptFullPath%"
return

Action_CreateShortcut:
    Send, ^c
    Sleep, 100
    FileGetShortcut, %Clipboard%, shortcutTarget
    if (shortcutTarget = "") {
        selected := Clipboard
        SplitPath, selected, name, dir, ext
        linkPath := dir "\" name ".lnk"
        FileCreateShortcut, %selected%, %linkPath%
        TrayTip, Raccourci créé ✅, %linkPath%, 2
    }
return

Action_ToggleMouseHold:
    MouseHoldState := !MouseHoldState
    if (MouseHoldState) {
        Click, Down
        TrayTip, Souris 🖱️, Clic gauche MAINTENU enfoncé., 1
    } else {
        Click, Up
        TrayTip, Souris 🖱️, Clic gauche RELÂCHÉ., 1
    }
return

^+p::
    for window in ComObjCreate("Shell.Application").Windows {
        try sel := window.Document.SelectedItems
        if (sel.Count > 0) {
            itemPath := sel.Item(0).Path
            break
        }
    }
    if !itemPath
        return
    RegRead, oldPath, HKCU\Environment, Path
    IfNotInString, oldPath, %itemPath%
    {
        newPath := oldPath . ";" . itemPath
        RegWrite, REG_EXPAND_SZ, HKCU\Environment, Path, %newPath%
        TrayTip, PATH Mis à jour ✅, %itemPath% ajouté aux variables PATH., 2
    }
return


; ==============================================================================
; 🧱 MODULE 10 : MINECRAFT & OBSIDIAN
; ==============================================================================
#IfWinNotActive ahk_exe javaw.exe
#IfWinNotActive ahk_exe Minecraft.Windows.exe
F1::Send, %Email_MC1%
F2::Send, %Email_MC2%
F7::Send, %Email_MC3%
F8::Send, %Email_MC4%
F6::Send, %Email_MC5%
#IfWinNotActive

Action_ToggleArrowDown:
    ToggleArrowState := !ToggleArrowState
    if (ToggleArrowState) {
        SetTimer, PressDown, 4000
        TrayTip, Flèche Bas ⬇️, Maintien automatique activé., 1
    } else {
        SetTimer, PressDown, Off
        TrayTip, Flèche Bas ⬇️, Maintien désactivé., 1
    }
return
PressDown:
    Send, {Down}
return

; Inclusion des raccourcis texte globaux et Obsidian (éditables depuis Aide.ahk)
#Include *i %A_ScriptDir%\raccourcis_texte.ahk


; ==============================================================================
; 🔒 MODULE 11 : FREEZE TOTAL & BLOCAGE ALT+F4
; ==============================================================================
Action_FreezeKeyboard:
    FreezeMode := !FreezeMode
    if (FreezeMode) {
        Gui, FreezeCage:New, +AlwaysOnTop -Caption +ToolWindow +LastFound +E0x20 +hwndCageHwnd
        Gui, FreezeCage:Color, 000000
        Gui, FreezeCage:Show, x0 y0 w%A_ScreenWidth% h%A_ScreenHeight% NoActivate
        WinSet, Transparent, 1, ahk_id %CageHwnd%

        Gui, FreezeInd:New, +AlwaysOnTop -Caption +ToolWindow +Owner
        Gui, FreezeInd:Color, 990000
        Gui, FreezeInd:Font, s11 bold cWhite, Segoe UI
        Gui, FreezeInd:Add, Text, x0 y6 w320 Center, 🔒 CLAVIER VERROUILLÉ (AltGr+K pour débloquer)
        PosX := (A_ScreenWidth // 2) - 160
        Gui, FreezeInd:Show, x%PosX% y0 w320 h36 NoActivate
        SoundBeep, 350, 200
    } else {
        Gui, FreezeCage:Destroy
        Gui, FreezeInd:Destroy
        SoundBeep, 750, 200
        TrayTip, Sécurité 🔓, Clavier déverrouillé., 2
    }
return

#If (FreezeMode)
    k::return
    a::return
    b::return
    c::return
    d::return
    e::return
    f::return
    g::return
    h::return
    i::return
    j::return
    l::return
    m::return
    n::return
    o::return
    p::return
    q::return
    r::return
    s::return
    t::return
    u::return
    v::return
    w::return
    x::return
    y::return
    z::return
    1::return
    2::return
    3::return
    4::return
    5::return
    6::return
    7::return
    8::return
    9::return
    0::return
    Space::return
    Enter::return
    Backspace::return
    Delete::return
    Esc::return
    Tab::return
    LWin::return
    RWin::return
    Alt::return
    Ctrl::return
    Shift::return
#If

Action_BlockAltF4:
    BlockAltF4 := !BlockAltF4
    if (BlockAltF4)
        TrayTip, Sécurité 🔒, Alt+F4 est désormais BLOQUÉ., 2
    else
        TrayTip, Sécurité 🔓, Alt+F4 est RÉACTIVÉ., 2
return

#If (BlockAltF4)
!F4::return
#If


; ==============================================================================
; ☕ MODULE 12 : BLOQUEUR DE MISE EN VEILLE DE L'ÉCRAN (Alt+C)
; ==============================================================================
Action_KeepAwake:
    KeepAwakeState := !KeepAwakeState
    if (KeepAwakeState) {
        DllCall("Kernel32.dll\SetThreadExecutionState", "UInt", 0x80000003)
        SoundBeep, 650, 150
        TrayTip, Veille Bloquée ☕, L'écran et le PC resteront allumés en continu., 2
    } else {
        DllCall("Kernel32.dll\SetThreadExecutionState", "UInt", 0x80000000)
        SoundBeep, 450, 150
        TrayTip, Veille Normale 💤, La mise en veille automatique est rétablie., 2
    }
return


; ==============================================================================
; 👁️ MODULE 13 : EXTINCTION ET RÉVEIL SUR CHANGEMENT DE ZONE (Alt+X)
; ==============================================================================
Action_WatchZone:
    if (WZ_Active) {
        WZ_Arreter()
        return
    }
    WZ_DemarrerSelection()
return

WZ_DemarrerSelection() {
    ToolTip, 🖱️ Cliquez et glissez pour sélectionner la zone à surveiller (Échap pour annuler)., 30, 30
    CoordMode, Mouse, Screen
    CoordMode, Pixel, Screen

    Gui, WZ_Sel:New, +AlwaysOnTop -Caption +ToolWindow +LastFound +Border +hwndhSelBox
    Gui, WZ_Sel:Color, 0078D7
    WinSet, Transparent, 80, ahk_id %hSelBox%

    KeyWait, LButton, D
    MouseGetPos, StartX, StartY

    Loop {
        if !GetKeyState("LButton", "P")
            break
        if GetKeyState("Esc", "P") {
            Gui, WZ_Sel:Destroy
            ToolTip
            return
        }
        MouseGetPos, CurX, CurY
        SelX := Min(StartX, CurX)
        SelY := Min(StartY, CurY)
        SelW := Abs(CurX - StartX)
        SelH := Abs(CurY - StartY)
        if (SelW > 2 && SelH > 2)
            Gui, WZ_Sel:Show, x%SelX% y%SelY% w%SelW% h%SelH% NoActivate
        Sleep, 25
    }
    Gui, WZ_Sel:Destroy
    ToolTip

    if (SelW < 10 || SelH < 10) {
        TrayTip, Annulé, Zone sélectionnée trop petite., 2
        return
    }

    WZ_X := SelX, WZ_Y := SelY, WZ_W := SelW, WZ_H := SelH
    WZ_EchantillonnerInitial()

    WZ_Active := True
    SysGet, VLeft, 76
    SysGet, VTop, 77
    SysGet, VWidth, 78
    SysGet, VHeight, 79
    if (VWidth = "" || VWidth = 0) {
        VLeft := 0, VTop := 0, VWidth := A_ScreenWidth, VHeight := A_ScreenHeight
    }

    Gui, WZ_Black:Destroy
    Gui, WZ_Black:New, +AlwaysOnTop -Caption +ToolWindow +LastFound +hwndWZ_BlackHwnd
    Gui, WZ_Black:Color, 000000
    Gui, WZ_Black:Add, Text, x0 y0 w%VWidth% h%VHeight% gWZ_Annuler BackgroundTrans
    Gui, WZ_Black:Show, x%VLeft% y%VTop% w%VWidth% h%VHeight%

    ; Permet de capturer la zone malgré la fenêtre noire (WDA_EXCLUDEFROMCAPTURE = 0x11)
    DllCall("user32.dll\SetWindowDisplayAffinity", "Ptr", WZ_BlackHwnd, "UInt", 0x11)

    SoundBeep, 750, 150
    SetTimer, WZ_VerifierZone, 400
}

WZ_EchantillonnerInitial() {
    CoordMode, Pixel, Screen
    WZ_InitColors := []
    Loop, 5 {
        row := A_Index
        Loop, 5 {
            col := A_Index
            px := WZ_X + Round((col - 0.5) * WZ_W / 5)
            py := WZ_Y + Round((row - 0.5) * WZ_H / 5)
            PixelGetColor, pcol, %px%, %py%, RGB
            WZ_InitColors.Push({x: px, y: py, col: pcol})
        }
    }
}

WZ_VerifierZone:
    if (!WZ_Active) {
        SetTimer, WZ_VerifierZone, Off
        return
    }
    CoordMode, Pixel, Screen
    changements := 0
    for idx, pt in WZ_InitColors {
        PixelGetColor, curCol, % pt.x, % pt.y, RGB
        if (curCol != pt.col) {
            changements++
        }
    }

    if (changements >= 2) {
        WZ_Reveil()
    }
return

WZ_Reveil() {
    WZ_Arreter()
    SoundBeep, 850, 200
    SoundBeep, 1100, 300
    TrayTip, 🔔 Réveil !, Changement détecté dans la zone surveillée., 3
}

WZ_Annuler:
    WZ_Arreter()
    TrayTip, Surveillance Annulée, Écran restauré., 2
return

WZ_Arreter() {
    WZ_Active := False
    SetTimer, WZ_VerifierZone, Off
    Gui, WZ_Black:Destroy
}


; ==============================================================================
; 🤖 MODULE 14 : ASSISTANT IA GEMINI MODERNE (Alt + N)
; ==============================================================================
Action_AiChat:
    WinGet, PreviousWindowHwnd, ID, A

    maintenantTick := A_TickCount
    GeminiLastActiveTick := maintenantTick

    Gui, GeminiChat:Destroy
    Gui, GeminiChat:Font, s10, Segoe UI
    Gui, GeminiChat:Color, F4F6F9, FFFFFF

    ; Colonne de gauche : Discussions
    Gui, GeminiChat:Font, s10 bold, Segoe UI
    Gui, GeminiChat:Add, Button, x15 y12 w210 h34 gGeminiNouveauChat, ➕ Nouvelle discussion
    Gui, GeminiChat:Font, s10 normal, Segoe UI
    Gui, GeminiChat:Add, Edit, x15 y52 w210 h28 vGeminiSearchText hwndhGeminiSearch gGeminiFiltrerConversations
    Gui, GeminiChat:Add, ListView, x15 y86 w210 h496 vGeminiChatList gGeminiSelectChat -Hdr +AltSubmit, Titre

    ; Colonne de droite : Zone principale du Chat
    Gui, GeminiChat:Font, s12 bold c2C3E50, Segoe UI
    Gui, GeminiChat:Add, Text, x240 y14 w665 h26 vGeminiChatTitle, 🤖 Discussion avec Gemini
    
    ; Zone de texte des échanges (Grand espace aéré de lecture, clic pour copier)
    Gui, GeminiChat:Font, s10 normal c1E293B, Segoe UI
    Gui, GeminiChat:Add, Edit, x240 y44 w665 h460 vGeminiDiscussion hwndhGeminiDiscussion ReadOnly Multi -Wrap, 

    ; Barre de Mode Actif (Commandes Slash : /corriger, /resumer...)
    Gui, GeminiChat:Font, s10 bold c1D4ED8, Segoe UI
    Gui, GeminiChat:Add, Text, x240 y510 w520 h22 vGeminiModeBadge Hidden, ⚡ Mode actif : AUCUN
    Gui, GeminiChat:Font, s9 normal, Segoe UI
    Gui, GeminiChat:Add, Button, x765 y508 w140 h22 vBtnResetMode gDesactiverMode Hidden, ✕ Quitter le mode

    ; Menu contextuel flottant de suggestions des commandes /
    Gui, GeminiChat:Font, s10 normal, Segoe UI
    Gui, GeminiChat:Add, ListBox, x240 y380 w350 h125 vSlashListBox hwndhSlashListBox gOnSlashListClick Hidden +AltSubmit

    ; Zone de saisie principale : Adaptative, démarre compacte (hauteur 44px)
    Gui, GeminiChat:Font, s10 normal c0F172A, Segoe UI
    Gui, GeminiChat:Add, Edit, x240 y538 w445 h44 vGeminiPrompt hwndhGeminiPrompt gGeminiPromptChange, 

    ; Contrôles à droite : Modèle ComboBox (tous les modèles de l'API) & Bouton Envoyer compact (44px)
    allModelsStr := ObtenirModelesGeminiDisponibles()
    IniRead, prefModel, %ConfigFile%, Gemini, Model, gemini-2.5-flash
    if (prefModel = "" || prefModel = "ERROR")
        prefModel := "gemini-2.5-flash"
    
    comboItems := ""
    for _, m in StrSplit(allModelsStr, "|") {
        if (m = prefModel)
            comboItems .= (comboItems = "" ? "" : "|") . m . "||"
        else
            comboItems .= (comboItems = "" ? "" : "|") . m
    }
    if (!InStr(comboItems, "||"))
        comboItems := prefModel . "||" . comboItems

    Gui, GeminiChat:Font, s9 normal c333333, Segoe UI
    Gui, GeminiChat:Add, ComboBox, x695 y545 w145 vGeminiModelChoice, %comboItems%

    Gui, GeminiChat:Font, s14 bold cWhite, Segoe UI
    Gui, GeminiChat:Add, Button, x848 y538 w57 h44 Default vBtnEnvoyerGemini gGeminiEnvoyer, ➤

    ; Placeholder dans la recherche
    DllCall("SendMessage", "Ptr", hGeminiSearch, "UInt", 0x1501, "Ptr", 1, "WStr", "🔍 Rechercher discussion...")

    ; Réinitialisation initiale du mode et du menu slash
    GeminiActiveMode := ""
    GeminiActivePrePrompt := ""
    GeminiCurPromptH := 44
    SlashListVisible := False

    GoSub, GeminiChargerHistorique
    Gui, GeminiChat:Show, Center w920 h600, 🤖 Assistant IA Gemini Pro
    GuiControl, Focus, GeminiPrompt
return

GeminiPromptChange:
    Gui, GeminiChat:Default
    ControlGetText, curP,, ahk_id %hGeminiPrompt%
    GoSub, GeminiAjusterHauteurPrompt

    ; Sauvegarder le brouillon en direct
    if (GeminiActiveConvId > 0 && GeminiActiveConvId <= GeminiConvs.Length()) {
        GeminiConvs[GeminiActiveConvId].draftPrompt := curP
        GeminiConvs[GeminiActiveConvId].draftMode := GeminiActiveMode
        GeminiConvs[GeminiActiveConvId].draftPrePrompt := GeminiActivePrePrompt
    }

    ; Si le mode était actif mais que le tag a été effacé du prompt :
    if (GeminiActiveMode != "") {
        tagPrefix1 := "[⚡ " . GeminiActiveMode . "]"
        tagPrefix2 := "[" . GeminiActiveMode . "]"
        if (!InStr(curP, tagPrefix1) && !InStr(curP, tagPrefix2)) {
            GeminiActiveMode := ""
            GeminiActivePrePrompt := ""
            GuiControl, GeminiChat:Hide, GeminiModeBadge
            GuiControl, GeminiChat:Hide, BtnResetMode
            if (GeminiActiveConvId > 0 && GeminiActiveConvId <= GeminiConvs.Length()) {
                GeminiConvs[GeminiActiveConvId].draftMode := ""
                GeminiConvs[GeminiActiveConvId].draftPrePrompt := ""
            }
        }
    }

    if (SubStr(curP, 1, 1) = "/" && !InStr(curP, " ")) {
        filterText := SubStr(curP, 2)
        GoSub, AfficherSuggestionsSlash
    } else {
        if (SlashListVisible) {
            GuiControl, GeminiChat:Hide, SlashListBox
            SlashListVisible := False
            GuiControl, GeminiChat:+Redraw, GeminiDiscussion
        }
    }
return

GeminiAjusterHauteurPrompt:
    Gui, GeminiChat:Default
    global GeminiCurPromptH
    GuiControlGet, pText,, GeminiPrompt
    nbLignes := StrSplit(pText, "`n").Length()
    
    if (nbLignes <= 2 && StrLen(pText) < 95)
        nouvelleH := 44
    else if (nbLignes <= 3 && StrLen(pText) < 160)
        nouvelleH := 66
    else if (nbLignes <= 4 && StrLen(pText) < 230)
        nouvelleH := 88
    else
        nouvelleH := 125

    if (nouvelleH != GeminiCurPromptH) {
        GeminiCurPromptH := nouvelleH
        promptY := 582 - nouvelleH
        discH   := promptY - 78
        badgeY  := promptY - 26

        GuiControl, Move, GeminiDiscussion, h%discH%
        GuiControl, Move, GeminiPrompt, y%promptY% h%nouvelleH%
        GuiControl, Move, GeminiModeBadge, y%badgeY%
        GuiControl, Move, BtnResetMode, y%badgeY%
        
        listY := promptY - 128
        GuiControl, Move, SlashListBox, y%listY%
    }
return

AfficherSuggestionsSlash:
    SlashCommandsList := []
    listBoxEntries := ""
    
    cmdDefs := [ {name: "corriger", desc: "Corriger grammaire et syntaxe", prompt: "Corrige la grammaire, la syntaxe et l'orthographe du texte suivant, sans en changer le sens :"}
               , {name: "resumer",  desc: "Résumer les points clés", prompt: "Résume-moi de manière claire et structurée les points clés du texte suivant :"} ]
    
    IniRead, secAi, %ConfigFile%, AiCommands
    if (secAi != "" && secAi != "ERROR") {
        Loop, Parse, secAi, `n, `r
        {
            l := Trim(A_LoopField)
            if (l = "" || SubStr(l, 1, 1) = ";")
                continue
            eq := InStr(l, "=")
            if (!eq)
                continue
            n := Trim(SubStr(l, 1, eq - 1))
            nMin := Format("{:L}", n)
            v := Trim(SubStr(l, eq + 1))
            v := StrReplace(v, "\n", "`r`n")
            if (nMin = "corriger") {
                cmdDefs[1].prompt := v
            } else if (nMin = "resumer") {
                cmdDefs[2].prompt := v
            } else {
                cmdDefs.Push({name: nMin, desc: "Mode personnalisé", prompt: v})
            }
        }
    }
    
    for idx, c in cmdDefs {
        if (filterText = "" || InStr(c.name, filterText)) {
            SlashCommandsList.Push(c)
            libelle := "/" . c.name . "   (" . c.desc . ")"
            listBoxEntries .= (listBoxEntries = "" ? "" : "|") . libelle
        }
    }
    
    if (SlashCommandsList.Length() > 0) {
        GuiControl, GeminiChat:, SlashListBox, |%listBoxEntries%
        GuiControl, GeminiChat:Choose, SlashListBox, 1
        GuiControl, GeminiChat:Show, SlashListBox
        SlashListVisible := True
    } else {
        GuiControl, GeminiChat:Hide, SlashListBox
        SlashListVisible := False
        GuiControl, GeminiChat:+Redraw, GeminiDiscussion
    }
return

AppliquerCommandeSlashSelectionnee:
    Gui, GeminiChat:Default
    GuiControlGet, selIdx,, SlashListBox
    if (selIdx = 0 || selIdx = "")
        selIdx := 1
    if (selIdx <= SlashCommandsList.Length()) {
        cmdObj := SlashCommandsList[selIdx]
        ActiverMode(Format("{:U}", cmdObj.name), cmdObj.prompt)
    }
    GuiControl, Hide, SlashListBox
    SlashListVisible := False
    GuiControl, +Redraw, GeminiDiscussion
return

OnSlashListClick:
    if (A_GuiEvent = "DoubleClick" || A_GuiEvent = "Normal") {
        GoSub, AppliquerCommandeSlashSelectionnee
    }
return

ActiverMode(nom, prePrompt) {
    global GeminiActiveMode, GeminiActivePrePrompt, hGeminiPrompt, GeminiActiveConvId, GeminiConvs
    GeminiActiveMode := nom
    GeminiActivePrePrompt := prePrompt
    tagText := "[⚡ " . nom . "] "
    GuiControl, GeminiChat:, GeminiModeBadge, ⚡ Mode actif : %nom%
    GuiControl, GeminiChat:Show, GeminiModeBadge
    GuiControl, GeminiChat:Show, BtnResetMode
    
    ControlGetText, curP,, ahk_id %hGeminiPrompt%
    curP := RegExReplace(curP, "^/[^\s]*\s*", "")
    curP := RegExReplace(curP, "^\[[^\]]+\]\s*", "")
    newPrompt := tagText . curP
    GuiControl, GeminiChat:, GeminiPrompt, %newPrompt%
    GoSub, GeminiAjusterHauteurPrompt
    GuiControl, GeminiChat:Focus, GeminiPrompt
    
    if (GeminiActiveConvId > 0 && GeminiActiveConvId <= GeminiConvs.Length()) {
        GeminiConvs[GeminiActiveConvId].draftPrompt := newPrompt
        GeminiConvs[GeminiActiveConvId].draftMode := nom
        GeminiConvs[GeminiActiveConvId].draftPrePrompt := prePrompt
    }

    tagLen := StrLen(tagText)
    SendMessage, 0x00B1, tagLen, tagLen,, ahk_id %hGeminiPrompt%
}

DesactiverMode:
    Gui, GeminiChat:Default
    ControlGetText, curP,, ahk_id %hGeminiPrompt%
    curP := RegExReplace(curP, "^\[[^\]]+\]\s*", "")
    GeminiActiveMode := ""
    GeminiActivePrePrompt := ""
    GuiControl, GeminiChat:Hide, GeminiModeBadge
    GuiControl, GeminiChat:Hide, BtnResetMode
    GuiControl, GeminiChat:, GeminiPrompt, %curP%
    GoSub, GeminiAjusterHauteurPrompt
    GuiControl, GeminiChat:Focus, GeminiPrompt
    
    if (GeminiActiveConvId > 0 && GeminiActiveConvId <= GeminiConvs.Length()) {
        GeminiConvs[GeminiActiveConvId].draftPrompt := curP
        GeminiConvs[GeminiActiveConvId].draftMode := ""
        GeminiConvs[GeminiActiveConvId].draftPrePrompt := ""
    }

    SendMessage, 0x00B1, 0, 0,, ahk_id %hGeminiPrompt%
return

GeminiSauvegarderBrouillonActif:
    if (hGeminiPrompt && GeminiActiveConvId > 0 && GeminiActiveConvId <= GeminiConvs.Length()) {
        ControlGetText, curP,, ahk_id %hGeminiPrompt%
        conv := GeminiConvs[GeminiActiveConvId]
        conv.draftPrompt := curP
        conv.draftMode := GeminiActiveMode
        conv.draftPrePrompt := GeminiActivePrePrompt
        IniWrite, %GeminiActiveConvId%, %ConfigFile%, Gemini, LastActiveConvId
        GoSub, GeminiSauvegarderFichier
    }
return

GeminiChatGuiClose:
GeminiChatGuiEscape:
GeminiFermerFenetre:
    GeminiLastActiveTick := A_TickCount
    GoSub, GeminiSauvegarderBrouillonActif
    Gui, GeminiChat:Destroy
return

GeminiChatGuiContextMenu:
    if (A_GuiControl = "GeminiChatList") {
        row := LV_GetNext(0, "Focused")
        if (row > 0) {
            try Menu, MenuChatContext, DeleteAll
            Menu, MenuChatContext, Add, 🗑️ Supprimer cette discussion, MenuSupprChatAction
            Menu, MenuChatContext, Show
        }
    }
return

MenuSupprChatAction:
    GoSub, GeminiSupprChat
return

GeminiChargerHistorique:
    Gui, GeminiChat:Default
    GeminiConvs := []

    if FileExist(FichierConvers) {
        FileRead, jsonStr, %FichierConvers%
        if (jsonStr != "") {
            try {
                parsed := JSON.Load(jsonStr)
                if IsObject(parsed)
                    GeminiConvs := parsed
            }
        }
    }

    if (GeminiConvs.Length() = 0) {
        GeminiConvs.Push({id: A_TickCount, title: "Nouvelle discussion", messages: [], draftPrompt: "", draftMode: "", draftPrePrompt: ""})
    }

    for idx, conv in GeminiConvs {
        if (conv.title = "" || conv.title = "Nouvelle discussion" || InStr(conv.title, "Discussion (")) {
            for _, m in conv.messages {
                if (m.role = "user") {
                    nettoye := RegExReplace(m.text, "[\r\n\t]+", " ")
                    nettoye := Trim(nettoye)
                    if (StrLen(nettoye) > 28)
                        conv.title := SubStr(nettoye, 1, 28) . "..."
                    else if (nettoye != "")
                        conv.title := nettoye
                    break
                }
            }
        }
    }

    IniRead, savedConvId, %ConfigFile%, Gemini, LastActiveConvId, 1
    if (savedConvId > 0 && savedConvId <= GeminiConvs.Length())
        GeminiActiveConvId := savedConvId
    else if (GeminiActiveConvId < 1 || GeminiActiveConvId > GeminiConvs.Length())
        GeminiActiveConvId := 1

    GoSub, GeminiFiltrerConversations
return

GeminiFiltrerConversations:
    Gui, GeminiChat:Default
    GuiControlGet, q,, GeminiSearchText
    q := Trim(q)

    GuiControl, -Redraw, GeminiChatList
    LV_Delete()
    GeminiFilteredIndices := []
    selectedRow := 1
    foundActive := False

    qNorm := (q != "") ? SansAccents(q) : ""

    for idx, conv in GeminiConvs {
        match := False
        matchSnippet := ""
        if (q = "") {
            match := True
        } else {
            tNorm := SansAccents(conv.title)
            if InStr(tNorm, qNorm) {
                match := True
            } else {
                for _, msg in conv.messages {
                    mNorm := SansAccents(msg.text)
                    posMatch := InStr(mNorm, qNorm)
                    if (posMatch > 0) {
                        match := True
                        startSnip := Max(1, posMatch - 10)
                        lenSnip := Min(StrLen(msg.text) - startSnip + 1, 30)
                        snip := SubStr(msg.text, startSnip, lenSnip)
                        snip := RegExReplace(snip, "[\r\n\t]+", " ")
                        matchSnippet := Trim(snip)
                        break
                    }
                }
            }
        }

        if (match) {
            GeminiFilteredIndices.Push(idx)
            if (matchSnippet != "")
                LV_Add("", "💬 " . conv.title . " [" . matchSnippet . "...]")
            else
                LV_Add("", "💬 " . conv.title)
            if (idx = GeminiActiveConvId) {
                selectedRow := GeminiFilteredIndices.Length()
                foundActive := True
            }
        }
    }

    LV_ModifyCol(1, 205)
    GuiControl, +Redraw, GeminiChatList

    if (GeminiFilteredIndices.Length() > 0) {
        if (!foundActive) {
            selectedRow := 1
            GeminiActiveConvId := GeminiFilteredIndices[1]
        }
        LV_Modify(selectedRow, "Select Focus")
        GoSub, GeminiAfficherConversation
    } else {
        GuiControl,, GeminiChatTitle, 🤖 Aucun résultat
        GuiControl,, GeminiDiscussion, Aucune discussion ne correspond à votre recherche : "%q%".
    }
return

GeminiSelectChat:
    Gui, GeminiChat:Default
    row := LV_GetNext()
    if (row = 0)
        return
    
    ; Sauvegarder le brouillon de l'ancienne conversation
    if (GeminiActiveConvId > 0 && GeminiActiveConvId <= GeminiConvs.Length()) {
        oldConv := GeminiConvs[GeminiActiveConvId]
        ControlGetText, curP,, ahk_id %hGeminiPrompt%
        oldConv.draftPrompt := curP
        oldConv.draftMode := GeminiActiveMode
        oldConv.draftPrePrompt := GeminiActivePrePrompt
    }

    if (row <= GeminiFilteredIndices.Length())
        GeminiActiveConvId := GeminiFilteredIndices[row]
    else
        GeminiActiveConvId := row
    
    IniWrite, %GeminiActiveConvId%, %ConfigFile%, Gemini, LastActiveConvId
    GoSub, GeminiAfficherConversation
    GuiControl, Focus, GeminiPrompt
return

GeminiAfficherConversation:
    Gui, GeminiChat:Default
    if (GeminiActiveConvId < 1 || GeminiActiveConvId > GeminiConvs.Length())
        return

    conv := GeminiConvs[GeminiActiveConvId]
    cTitle := conv.title
    GuiControl,, GeminiChatTitle, 🤖 %cTitle%
    
    logText := ""
    for idx, msg in conv.messages {
        if (msg.role = "user")
            logText .= "👤 VOUS :`r`n" . msg.text . "`r`n`r`n"
        else
            logText .= "✨ GEMINI :`r`n" . msg.text . "`r`n`r`n────────────────────────────────────────────────────────────`r`n`r`n"
    }
    
    GuiControl,, GeminiDiscussion, %logText%

    ; Restaurer le brouillon du prompt et le mode de cette conversation
    draftP := (conv.draftPrompt != "") ? conv.draftPrompt : ""
    draftM := (conv.draftMode != "") ? conv.draftMode : ""
    draftPre := (conv.draftPrePrompt != "") ? conv.draftPrePrompt : ""

    GeminiActiveMode := draftM
    GeminiActivePrePrompt := draftPre

    if (draftM != "") {
        GuiControl, GeminiChat:, GeminiModeBadge, ⚡ Mode actif : %draftM%
        GuiControl, GeminiChat:Show, GeminiModeBadge
        GuiControl, GeminiChat:Show, BtnResetMode
    } else {
        GuiControl, GeminiChat:Hide, GeminiModeBadge
        GuiControl, GeminiChat:Hide, BtnResetMode
    }

    GuiControl, GeminiChat:, GeminiPrompt, %draftP%
    GoSub, GeminiAjusterHauteurPrompt

    GuiControlGet, sQ,, GeminiSearchText
    sQ := Trim(sQ)
    if (sQ != "" && logText != "") {
        qNorm := SansAccents(sQ)
        logNorm := SansAccents(logText)
        pos := InStr(logNorm, qNorm)
        if (pos > 0) {
            startChar := pos - 1
            endChar := startChar + StrLen(sQ)
            SendMessage, 0x00B1, startChar, endChar,, ahk_id %hGeminiDiscussion%
            SendMessage, 0x00B7, 0, 0,, ahk_id %hGeminiDiscussion%
            return
        }
    }

    SendMessage, 0x0115, 7, 0,, ahk_id %hGeminiDiscussion%
    pLen := StrLen(draftP)
    SendMessage, 0x00B1, pLen, pLen,, ahk_id %hGeminiPrompt%
return

GeminiNouveauChat:
    Gui, GeminiChat:Default
    ; Sauvegarder le brouillon de la conversation active actuelle
    if (GeminiActiveConvId > 0 && GeminiActiveConvId <= GeminiConvs.Length()) {
        oldConv := GeminiConvs[GeminiActiveConvId]
        ControlGetText, curP,, ahk_id %hGeminiPrompt%
        oldConv.draftPrompt := curP
        oldConv.draftMode := GeminiActiveMode
        oldConv.draftPrePrompt := GeminiActivePrePrompt
    }

    if (GeminiConvs.Length() > 0 && GeminiConvs[1].messages.Length() = 0 && GeminiConvs[1].draftPrompt = "") {
        GeminiActiveConvId := 1
    } else {
        nouvelleConv := {id: A_TickCount, title: "Nouvelle discussion", messages: [], draftPrompt: "", draftMode: "", draftPrePrompt: ""}
        GeminiConvs.InsertAt(1, nouvelleConv)
        GeminiActiveConvId := 1
        GoSub, GeminiSauvegarderFichier
    }
    IniWrite, %GeminiActiveConvId%, %ConfigFile%, Gemini, LastActiveConvId
    GuiControl,, GeminiSearchText, 
    GoSub, GeminiFiltrerConversations
    GuiControl, Focus, GeminiPrompt
return

GeminiSupprChat:
    Gui, GeminiChat:Default
    if (GeminiConvs.Length() <= 1) {
        GeminiConvs[1].messages := []
        GeminiConvs[1].title := "Nouvelle discussion"
        GeminiConvs[1].draftPrompt := ""
        GeminiConvs[1].draftMode := ""
        GeminiConvs[1].draftPrePrompt := ""
        GeminiActiveConvId := 1
        GoSub, GeminiSauvegarderFichier
        GoSub, GeminiFiltrerConversations
        return
    }
    GeminiConvs.RemoveAt(GeminiActiveConvId)
    if (GeminiActiveConvId > GeminiConvs.Length())
        GeminiActiveConvId := GeminiConvs.Length()
    IniWrite, %GeminiActiveConvId%, %ConfigFile%, Gemini, LastActiveConvId
    GoSub, GeminiSauvegarderFichier
    GoSub, GeminiFiltrerConversations
return

GeminiEnvoyer:
    Gui, GeminiChat:Default
    Gui, GeminiChat:Submit, NoHide
    rawPrompt := Trim(GeminiPrompt, " `t`r`n")
    if (rawPrompt = "")
        return

    userQuestion := rawPrompt
    ; Si un tag de mode est au début, extraire le texte après le tag
    if (GeminiActiveMode != "") {
        if RegExMatch(userQuestion, "^\[[^\]]+\]\s*(.*)$", mQ) {
            userQuestion := Trim(mQ1, " `t`r`n")
        }
    }
    
    if (userQuestion = "") {
        MsgBox, 64, Texte manquant, Veuillez saisir votre texte ou question après le mode [%GeminiActiveMode%].
        return
    }

    GeminiLastActiveTick := A_TickCount

    IniRead, apiKey, %ConfigFile%, Gemini, ApiKey, %A_Space%
    if (apiKey = "" || apiKey = "VOTRE_CLE_ICI") {
        MsgBox, 48, Clé API manquante, Veuillez configurer votre clé API Google Gemini dans les réglages (Alt+S -> Chemins & IA).
        return
    }

    ; Sélection exacte du modèle choisi par l'utilisateur
    GuiControlGet, chosenModel,, GeminiModelChoice
    chosenModel := Trim(chosenModel)
    if (chosenModel = "")
        chosenModel := "gemini-2.5-flash"
    modelName := chosenModel
    IniWrite, %modelName%, %ConfigFile%, Gemini, Model

    GuiControl, Disable, BtnEnvoyerGemini
    GuiControl,, BtnEnvoyerGemini, ⏳
    if (GeminiActiveConvId > 0 && GeminiActiveConvId <= GeminiConvs.Length()) {
        GeminiConvs[GeminiActiveConvId].draftPrompt := ""
        GeminiConvs[GeminiActiveConvId].draftMode := ""
        GeminiConvs[GeminiActiveConvId].draftPrePrompt := ""
    }
    GoSub, DesactiverMode
    GuiControl,, GeminiPrompt, 
    GoSub, GeminiAjusterHauteurPrompt
    GoSub, GeminiSauvegarderFichier

    conv := GeminiConvs[GeminiActiveConvId]
    isFirstMessage := (conv.messages.Length() = 0)

    conv.messages.Push({role: "user", text: userQuestion})

    if (isFirstMessage) {
        titreProvisoire := SubStr(userQuestion, 1, 24)
        if (StrLen(userQuestion) > 24)
            titreProvisoire .= "..."
        conv.title := titreProvisoire
        GuiControl,, GeminiChatTitle, 🤖 %titreProvisoire%
    }

    GoSub, GeminiAfficherConversation

    contentsArr := []
    for idx, m in conv.messages {
        apiRole := (m.role = "user") ? "user" : "model"
        contentsArr.Push({role: apiRole, parts: [{text: m.text}]})
    }

    IniRead, sysPrompt, %ConfigFile%, Gemini, PrePrompt, Réponds toujours en français. Sois concis et direct.
    if (GeminiActivePrePrompt != "") {
        if (sysPrompt != "")
            sysPrompt .= "`n`n" . GeminiActivePrePrompt
        else
            sysPrompt := GeminiActivePrePrompt
    }

    instructionTitre := ""
    if (isFirstMessage) {
        instructionTitre := "`nIMPORTANT: C'est le premier message de cette conversation. Commence IMPÉRATIVEMENT ta toute première ligne par : [TITRE: Titre court de 3 à 5 mots résumant le sujet], puis saute une ligne avant de répondre. Ne mets aucun autre texte sur la ligne du titre."
    }

    if (sysPrompt != "" || instructionTitre != "")
        reqObj := {system_instruction: {parts: [{text: sysPrompt . instructionTitre}]}, contents: contentsArr}
    else
        reqObj := {contents: contentsArr}

    jsonPayload := JSON.Dump(reqObj)

    adoSend := ComObjCreate("ADODB.Stream")
    adoSend.Type := 2
    adoSend.Charset := "utf-8"
    adoSend.Open()
    adoSend.WriteText(jsonPayload)
    adoSend.Position := 0
    adoSend.Type := 1
    adoSend.Position := 3
    safeBytes := adoSend.Read()
    adoSend.Close()

    url := "https://generativelanguage.googleapis.com/v1beta/models/" . modelName . ":generateContent?key=" . apiKey
    
    replyText := ""
    try {
        whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
        whr.Open("POST", url, false)
        whr.SetRequestHeader("Content-Type", "application/json; charset=utf-8")
        whr.Send(safeBytes)
        
        status := whr.Status
        response := ""
        try {
            ado := ComObjCreate("ADODB.Stream")
            ado.Type := 1
            ado.Open()
            ado.Write(whr.ResponseBody)
            ado.Position := 0
            ado.Type := 2
            ado.Charset := "utf-8"
            response := ado.ReadText()
            ado.Close()
        } catch {
            response := whr.ResponseText
        }
        
        if (status = 200) {
            respObj := JSON.Load(response)
            if (respObj.candidates && respObj.candidates[1].content.parts[1].text) {
                replyText := respObj.candidates[1].content.parts[1].text
            } else {
                replyText := "Réponse inattendue de Gemini :`r`n" . response
            }
        } else {
            replyText := "Erreur API (" . status . ") :`r`n" . response
        }
    } catch e {
        replyText := "Erreur de connexion réseau : " . e.message
    }

    if RegExMatch(replyText, "s)^\s*(?:\*\*)?\[TITRE:\s*(.+?)\](?:\*\*)?\s*(.*)$", mMatch) {
        titreGenere := RegExReplace(mMatch1, "[\*\#\`\""\[\]]", "")
        titreGenere := Trim(mMatch1)
        replyText := Trim(mMatch2)
        if (titreGenere != "")
            conv.title := titreGenere
    }

    conv.messages.Push({role: "model", text: replyText})
    GeminiLastResponse := replyText
    GoSub, GeminiSauvegarderFichier

    GoSub, GeminiFiltrerConversations
    GoSub, GeminiAfficherConversation

    GuiControl, Enable, BtnEnvoyerGemini
    GuiControl,, BtnEnvoyerGemini, ➤
    GuiControl, Focus, GeminiPrompt
return

GeminiSauvegarderFichier:
    if IsObject(GeminiConvs) {
        jsonDump := JSON.Dump(GeminiConvs, "  ")
        FileDelete, %FichierConvers%
        FileAppend, %jsonDump%, %FichierConvers%, UTF-8
    }
return

GeminiCopierDerniereReponse:
    texte := ""
    if (GeminiLastResponse != "")
        texte := GeminiLastResponse
    else if (GeminiActiveConvId > 0 && GeminiActiveConvId <= GeminiConvs.Length()) {
        conv := GeminiConvs[GeminiActiveConvId]
        for idx, m in conv.messages {
            if (m.role = "model")
                texte := m.text
        }
    }
    if (texte != "") {
        Clipboard := texte
        ToolTip, 📋 Réponse copiée dans le presse-papier !, , , 3
        SetTimer, EnleverToolTipCopie, -1500
    }
return

EnleverToolTipCopie:
    ToolTip,,,, 3
return


; ==============================================================================
; 🧰 FONCTIONS UTILITAIRES
; ==============================================================================
Min(a, b) {
    return (a < b) ? a : b
}

Max(a, b) {
    return (a > b) ? a : b
}

SansAccents(str) {
    str := RegExReplace(str, "[àáâãäå]", "a")
    str := RegExReplace(str, "[èéêë]", "e")
    str := RegExReplace(str, "[ìíîï]", "i")
    str := RegExReplace(str, "[òóôõö]", "o")
    str := RegExReplace(str, "[ùúûü]", "u")
    str := RegExReplace(str, "[ýÿ]", "y")
    str := RegExReplace(str, "[ç]", "c")
    str := RegExReplace(str, "[ÀÁÂÃÄÅ]", "A")
    str := RegExReplace(str, "[ÈÉÊË]", "E")
    str := RegExReplace(str, "[ÌÍÎÏ]", "I")
    str := RegExReplace(str, "[ÒÓÔÕÖ]", "O")
    str := RegExReplace(str, "[ÙÚÛÜ]", "U")
    str := RegExReplace(str, "[Ý]", "Y")
    str := RegExReplace(str, "[Ç]", "C")
    return str
}

ObtenirModelesGeminiDisponibles(forceRefresh := False) {
    global ConfigFile
    static cachedModels := ""
    
    if (!forceRefresh && cachedModels != "")
        return cachedModels
    
    if (!forceRefresh) {
        IniRead, iniModels, %ConfigFile%, Gemini, AvailableModels, %A_Space%
        if (iniModels != "" && iniModels != "ERROR") {
            cachedModels := iniModels
            return cachedModels
        }
    }
    
    IniRead, apiKey, %ConfigFile%, Gemini, ApiKey, %A_Space%
    modelsList := []
    flagships := [ "gemini-2.5-flash", "gemini-2.5-pro", "gemini-2.5-flash-lite", "gemini-flash-latest"
                 , "gemini-pro-latest", "gemini-3.7-flash", "gemini-3.5-flash", "gemini-3.1-pro-preview"
                 , "gemini-2.0-flash", "gemini-1.5-flash", "gemini-1.5-pro" ]
    
    if (apiKey != "" && apiKey != "VOTRE_CLE_ICI") {
        url := "https://generativelanguage.googleapis.com/v1beta/models?key=" . apiKey
        try {
            whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
            whr.Open("GET", url, false)
            whr.Send()
            if (whr.Status = 200) {
                respObj := JSON.Load(whr.ResponseText)
                if (IsObject(respObj) && IsObject(respObj.models)) {
                    for _, m in respObj.models {
                        hasGen := False
                        for _, method in m.supportedGenerationMethods {
                            if (method = "generateContent") {
                                hasGen := True
                                break
                            }
                        }
                        if (hasGen) {
                            cleanName := RegExReplace(m.name, "^models/", "")
                            modelsList.Push(cleanName)
                        }
                    }
                }
            }
        }
    }
    
    if (modelsList.Length() = 0) {
        modelsList := flagships
    }
    
    orderedList := []
    addedDict := {}
    for _, f in flagships {
        for _, m in modelsList {
            if (m = f && !addedDict[m]) {
                orderedList.Push(m)
                addedDict[m] := True
                break
            }
        }
    }
    for _, m in modelsList {
        if (!addedDict[m]) {
            orderedList.Push(m)
            addedDict[m] := True
        }
    }
    
    resultStr := ""
    for _, m in orderedList {
        resultStr .= (resultStr = "" ? "" : "|") . m
    }
    
    if (resultStr != "") {
        cachedModels := resultStr
        IniWrite, %resultStr%, %ConfigFile%, Gemini, AvailableModels
    }
    return cachedModels
}


ObtenirControleActif() {
    h := DllCall("GetFocus", "Ptr")
    if (!h) {
        ControlGetFocus, fClass, A
        ControlGet, h, Hwnd,, %fClass%, A
    }
    return h
}

SupprimerMotSuivant(hEdit) {
    global GeminiActiveMode, hGeminiPrompt
    SendMessage, 0x00B0, 0, 0,, ahk_id %hEdit%
    selStart := ErrorLevel & 0xFFFF
    selEnd   := (ErrorLevel >> 16) & 0xFFFF

    if (selStart != selEnd) {
        empty := ""
        SendMessage, 0x00C2, 1, &empty,, ahk_id %hEdit%
        if (hEdit = hGeminiPrompt)
            GoSub, GeminiAjusterHauteurPrompt
        return
    }

    ControlGetText, fullText,, ahk_id %hEdit%

    if (hEdit = hGeminiPrompt && GeminiActiveMode != "") {
        tagLen := 0
        if RegExMatch(fullText, "^\[[^\]]+\]\s*", mTag)
            tagLen := StrLen(mTag)
        if (tagLen > 0 && selStart < tagLen) {
            GoSub, DesactiverMode
            return
        }
    }

    rightText := SubStr(fullText, selStart + 1)
    if RegExMatch(rightText, "^(?:\s+|\S+\s*)", mDel) {
        delLen := StrLen(mDel)
        endChar := selStart + delLen
        SendMessage, 0x00B1, selStart, endChar,, ahk_id %hEdit%
        empty := ""
        SendMessage, 0x00C2, 1, &empty,, ahk_id %hEdit%
        if (hEdit = hGeminiPrompt)
            GoSub, GeminiAjusterHauteurPrompt
    }
}

SupprimerMotPrecedent(hEdit) {
    global GeminiActiveMode, hGeminiPrompt
    SendMessage, 0x00B0, 0, 0,, ahk_id %hEdit%
    selStart := ErrorLevel & 0xFFFF
    selEnd   := (ErrorLevel >> 16) & 0xFFFF

    if (selStart != selEnd) {
        empty := ""
        SendMessage, 0x00C2, 1, &empty,, ahk_id %hEdit%
        if (hEdit = hGeminiPrompt)
            GoSub, GeminiAjusterHauteurPrompt
        return
    }

    ControlGetText, fullText,, ahk_id %hEdit%

    if (hEdit = hGeminiPrompt && GeminiActiveMode != "") {
        tagLen := 0
        if RegExMatch(fullText, "^\[[^\]]+\]\s*", mTag)
            tagLen := StrLen(mTag)
        if (tagLen > 0 && selStart <= tagLen) {
            GoSub, DesactiverMode
            return
        }
    }

    leftText := SubStr(fullText, 1, selStart)
    if RegExMatch(leftText, "(?:\s+|\s*\S+)$", mDel) {
        delLen := StrLen(mDel)
        startChar := selStart - delLen
        SendMessage, 0x00B1, startChar, selStart,, ahk_id %hEdit%
        empty := ""
        SendMessage, 0x00C2, 1, &empty,, ahk_id %hEdit%
        if (hEdit = hGeminiPrompt)
            GoSub, GeminiAjusterHauteurPrompt
    }
}


; ==============================================================================
#If (WinActive("Assistant IA Gemini Pro") && SlashListVisible)
Down::
    GuiControlGet, curSel, GeminiChat:, SlashListBox
    if (curSel = 0 || curSel = "")
        curSel := 1
    else
        curSel += 1
    if (curSel > SlashCommandsList.Length())
        curSel := 1
    GuiControl, GeminiChat:Choose, SlashListBox, %curSel%
return

Up::
    GuiControlGet, curSel, GeminiChat:, SlashListBox
    if (curSel = 0 || curSel = "" || curSel <= 1)
        curSel := SlashCommandsList.Length()
    else
        curSel -= 1
    GuiControl, GeminiChat:Choose, SlashListBox, %curSel%
return

Tab::
Space::
Enter::
NumpadEnter::
    GoSub, AppliquerCommandeSlashSelectionnee
return

Esc::
    GuiControl, GeminiChat:Hide, SlashListBox
    SlashListVisible := False
    GuiControl, GeminiChat:+Redraw, GeminiDiscussion
    GuiControl, GeminiChat:, GeminiPrompt, 
    GoSub, GeminiAjusterHauteurPrompt
    GuiControl, GeminiChat:Focus, GeminiPrompt
return
#If

#IfWinActive, Assistant IA Gemini Pro
~LButton::
    MouseGetPos,,,, controlHwnd, 2
    if (controlHwnd = hGeminiDiscussion) {
        GoSub, GeminiCopierDerniereReponse
    }
return

$Backspace::
    hF := ObtenirControleActif()
    if (hF = hGeminiPrompt && GeminiActiveMode != "") {
        SendMessage, 0x00B0, 0, 0,, ahk_id %hGeminiPrompt%
        selStart := ErrorLevel & 0xFFFF
        ControlGetText, curP,, ahk_id %hGeminiPrompt%
        tagLen := 0
        if RegExMatch(curP, "^\[[^\]]+\]\s*", mTag)
            tagLen := StrLen(mTag)
        if (tagLen > 0 && selStart <= tagLen) {
            GoSub, DesactiverMode
            return
        }
    }
    Send, {Backspace}
return

$Delete::
$NumpadDel::
    hF := ObtenirControleActif()
    if (hF = hGeminiPrompt && GeminiActiveMode != "") {
        SendMessage, 0x00B0, 0, 0,, ahk_id %hGeminiPrompt%
        selStart := ErrorLevel & 0xFFFF
        ControlGetText, curP,, ahk_id %hGeminiPrompt%
        tagLen := 0
        if RegExMatch(curP, "^\[[^\]]+\]\s*", mTag)
            tagLen := StrLen(mTag)
        if (tagLen > 0 && selStart < tagLen) {
            GoSub, DesactiverMode
            return
        }
    }
    Send, {Delete}
return

$^Delete::
$^NumpadDel::
    hF := ObtenirControleActif()
    if (hF = hGeminiPrompt) {
        SupprimerMotSuivant(hGeminiPrompt)
    } else if (hF = hGeminiSearch) {
        SupprimerMotSuivant(hGeminiSearch)
        GoSub, GeminiFiltrerConversations
    } else {
        Send, ^{Delete}
    }
return

$^Backspace::
    hF := ObtenirControleActif()
    if (hF = hGeminiPrompt) {
        SupprimerMotPrecedent(hGeminiPrompt)
    } else if (hF = hGeminiSearch) {
        SupprimerMotPrecedent(hGeminiSearch)
        GoSub, GeminiFiltrerConversations
    } else {
        Send, ^{Backspace}
    }
return

$Enter::
    hF := ObtenirControleActif()
    if (hF = hGeminiPrompt) {
        GoSub, GeminiEnvoyer
    } else {
        Send, {Enter}
    }
return

$+Enter::
    hF := ObtenirControleActif()
    if (hF = hGeminiPrompt) {
        Control, EditPaste, `r`n, , ahk_id %hGeminiPrompt%
    } else {
        Send, +{Enter}
    }
return

Esc::
    global GeminiActiveMode
    if (GeminiActiveMode != "") {
        GoSub, DesactiverMode
    } else {
        GoSub, GeminiFermerFenetre
    }
return
#IfWinActive

#IfWinActive, Historique Presse-Papier
Enter::
    GoSub, CollerDirectPresse
return
Delete::
    GoSub, SupprimerSelPresse
return
Esc::
    Gui, Presse:Destroy
return
#IfWinActive

#IfWinActive, Historique Keylogger
Enter::
    GoSub, CopierSelLog
return
Delete::
    GoSub, SupprimerSelLog
return
Esc::
    Gui, KeyLog:Destroy
return
#IfWinActive


