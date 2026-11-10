; UTF-8 with BOM
#NoEnv
#SingleInstance Force
#Persistent
FileEncoding, UTF-8
SetWorkingDir %A_ScriptDir%
CoordMode, Mouse, Client
CoordMode, ToolTip, Screen

; =================================================================================
; CONFIGURATION & VARIABLES GLOBALES
; =================================================================================
Global ConfigFile          := A_ScriptDir . "\config.ini"
Global FichierAllAhk       := A_ScriptDir . "\All.ahk"
Global FichierTexteAhk     := A_ScriptDir . "\raccourcis_texte.ahk"
Global ToucheSelectionnee  := ""
Global CategorieFiltreActif := "Tous"
Global IsBrowsing          := False
Global hAideSearch         := 0
Global ClavierGrid         := {}

; Initialisation du gestionnaire de fermeture automatique au clic extérieur (perte de focus)
OnMessage(0x0006, "Aide_WM_ACTIVATE")

; Initialisation de la fenêtre principale moderne
Gui, +Resize +MinSize840x560
Gui, Font, s10, Segoe UI
Gui, Color, F4F6F9, FFFFFF

; --- ONGLETS PRINCIPAUX ---
Gui, Add, Tab3, x10 y8 w820 h495 vMesOnglets, ⌨️ Clavier Visuel|📋 Liste & Recherche|📝 Raccourcis Texte|🌐 Web Quotidien|⚙️ Chemins & IA|🎯 Hotkeys

; =================================================================================
; ONGLET 1 : CLAVIER VISUEL INTERACTIF (AZERTY)
; =================================================================================
Gui, Tab, 1

; Sélecteur de modificateur (Alt vs AltGr)
Gui, Font, s10 bold c2C3E50, Segoe UI
Gui, Add, Radio, x35 y42 w210 h26 vModAlt gUpdateKB Checked, 🔵 Touche ALT (Gauche)
Gui, Add, Radio, x255 y42 w220 h26 vModAltGr gUpdateKB, 🟢 Touche ALT GR (Droite)

; --- TOUCHES DU CLAVIER AZERTY (Hauteur généreuse 72x58 px pour éviter tout rognage) ---
Gui, Font, s8 bold, Segoe UI

; Ligne 1 (A Z E R T Y U I O P)
Gui, Add, Button, x35 y74 w72 h58 vBtnA gBtnClicked, A
Gui, Add, Button, x+4 y74 w72 h58 vBtnZ gBtnClicked, Z
Gui, Add, Button, x+4 y74 w72 h58 vBtnE gBtnClicked, E
Gui, Add, Button, x+4 y74 w72 h58 vBtnR gBtnClicked, R
Gui, Add, Button, x+4 y74 w72 h58 vBtnT gBtnClicked, T
Gui, Add, Button, x+4 y74 w72 h58 vBtnY gBtnClicked, Y
Gui, Add, Button, x+4 y74 w72 h58 vBtnU gBtnClicked, U
Gui, Add, Button, x+4 y74 w72 h58 vBtnI gBtnClicked, I
Gui, Add, Button, x+4 y74 w72 h58 vBtnO gBtnClicked, O
Gui, Add, Button, x+4 y74 w72 h58 vBtnP gBtnClicked, P

; Ligne 2 (Q S D F G H J K L M)
Gui, Add, Button, x55 y136 w72 h58 vBtnQ gBtnClicked, Q
Gui, Add, Button, x+4 y136 w72 h58 vBtnS gBtnClicked, S
Gui, Add, Button, x+4 y136 w72 h58 vBtnD gBtnClicked, D
Gui, Add, Button, x+4 y136 w72 h58 vBtnF gBtnClicked, F
Gui, Add, Button, x+4 y136 w72 h58 vBtnG gBtnClicked, G
Gui, Add, Button, x+4 y136 w72 h58 vBtnH gBtnClicked, H
Gui, Add, Button, x+4 y136 w72 h58 vBtnJ gBtnClicked, J
Gui, Add, Button, x+4 y136 w72 h58 vBtnK gBtnClicked, K
Gui, Add, Button, x+4 y136 w72 h58 vBtnL gBtnClicked, L
Gui, Add, Button, x+4 y136 w72 h58 vBtnM gBtnClicked, M

; Ligne 3 (W X C V B N)
Gui, Add, Button, x90 y198 w72 h58 vBtnW gBtnClicked, W
Gui, Add, Button, x+4 y198 w72 h58 vBtnX gBtnClicked, X
Gui, Add, Button, x+4 y198 w72 h58 vBtnC gBtnClicked, C
Gui, Add, Button, x+4 y198 w72 h58 vBtnV gBtnClicked, V
Gui, Add, Button, x+4 y198 w72 h58 vBtnB gBtnClicked, B
Gui, Add, Button, x+4 y198 w72 h58 vBtnN gBtnClicked, N

; Panneau Mode Modification (Une seule ligne aérée)
Gui, Font, s10 bold cD35400, Segoe UI
Gui, Add, CheckBox, x35 y270 w260 h26 vChkModeModifier gToggleModeModifier, ✏️ Mode Déplacement / Échange
Gui, Font, s9 normal c555555, Segoe UI
Gui, Add, Text, x305 y272 w495 h24 vTxtModeInfo, (Cochez pour déplacer ou échanger deux raccourcis par clic ou flèches)


; =================================================================================
; ONGLET 2 : LISTE ET RECHERCHE RAPIDE
; =================================================================================
Gui, Tab, 2

Gui, Font, s10 bold c2C3E50, Segoe UI
Gui, Add, Text, x25 y40 w160 h22, 🔍 Recherche rapide :
Gui, Font, s10 normal c333333, Segoe UI
Gui, Add, Edit, x190 y37 w445 h28 vSearchTerm hwndhAideSearch gFilterList
Gui, Font, s9 normal, Segoe UI
Gui, Add, Button, x645 y37 w160 h28 gEffacerRecherche, ✕ Effacer recherche

; Boutons de filtres par catégorie
Gui, Font, s9 bold c4A69BD, Segoe UI
Gui, Add, Button, x25 y72 w95 h26 gFiltreCatTous, 🌐 Tous
Gui, Add, Button, x125 y72 w115 h26 gFiltreCatMusique, 🎵 Musique
Gui, Add, Button, x245 y72 w115 h26 gFiltreCatSysteme, 💻 Système
Gui, Add, Button, x365 y72 w135 h26 gFiltreCatExplorateur, 📁 Explorateur
Gui, Add, Button, x505 y72 w115 h26 gFiltreCatSecurite, 🛡️ Sécurité
Gui, Add, Button, x625 y72 w180 h26 gFiltreCatObsidian, 📝 Obsidian & Symboles

Gui, Font, s9 normal, Segoe UI
Gui, Add, ListView, x25 y105 w780 h380 vRaccourcisList Grid +AltSubmit, Raccourci|Catégorie|Description de l'action

Global RaccourcisData := []
InitRaccourcisData() {
    AddRacc("Alt + A", "Musique", "Playlist Globale aléatoire (Artiste, Film, Game)", "🎵")
    AddRacc("Alt + Z", "Musique", "Podcasts à vitesse accélérée (x1.7)", "🎵")
    AddRacc("Alt + E", "Musique", "Livres Audio à vitesse accélérée (x1.5)", "🎵")
    AddRacc("Alt + R", "Musique", "Playlist Focus & Relax", "🎵")
    AddRacc("Alt + T", "Musique", "Tout Arrêter (stoppe VLC en arrière-plan et ferme le contrôleur)", "🎵")
    AddRacc("AltGr + A", "Musique", "Playlist Discover", "🎵")
    AddRacc("Alt + N", "IA & Veille", "Assistant IA Gemini (chat multi-tours, copier/insérer réponse)", "🤖")
    AddRacc("Alt + C", "IA & Veille", "Bloquer l'extinction automatique du PC et de l'écran (Keep-Awake)", "👁️")
    AddRacc("Alt + X", "IA & Veille", "Éteindre l'écran et réveiller sur changement dans la zone ciblée", "👁️")
    AddRacc("Alt + B", "Affichage", "Pluie de caractères animée style Matrix (fermeture au clic)", "🖥️")
    AddRacc("AltGr + B", "Affichage", "Écran Noir sur le moniteur principal (fermeture au clic)", "🖥️")
    AddRacc("Ctrl + AltGr + B", "Affichage", "Écran Noir sur le moniteur secondaire (si branché)", "🖥️")
    AddRacc("Ctrl + Alt + B", "Affichage", "Lampe Torche : écran blanc pur et luminosité à 100%", "🖥️")
    AddRacc("Alt + P", "Système", "Programmer l'arrêt complet du PC dans 2 minutes", "💻")
    AddRacc("Alt + I", "Système", "Annuler l'arrêt programmé du PC", "💻")
    AddRacc("AltGr + O", "Système", "Programmer l'arrêt complet du PC dans 2 heures", "💻")
    AddRacc("Ctrl + Maj + P", "Système", "Ajouter le dossier sélectionné à la variable d'environnement PATH", "💻")
    AddRacc("AltGr + P", "Système", "Ouvrir le script All.ahk dans l'éditeur de texte", "💻")
    AddRacc("Alt + L", "Explorateur", "Copier le chemin d'accès absolu exact du fichier ou dossier sélectionné", "📁")
    AddRacc("AltGr + N", "Explorateur", "Créer un nouveau dossier dans l'explorateur", "📁")
    AddRacc("Alt + K", "Explorateur", "Rafraîchir la fenêtre de l'explorateur active (F5)", "📁")
    AddRacc("Alt + F", "Explorateur", "WinRAR : Ouvrir l'élément actuel dans WinRAR", "📁")
    AddRacc("Alt + G", "Explorateur", "WinRAR : Extraire l'élément sélectionné", "📁")
    AddRacc("Alt + H", "Explorateur", "WinRAR : Compresser automatiquement le dossier actuel en .zip en arrière-plan", "📁")
    AddRacc("AltGr + J", "Explorateur", "Créer un raccourci .lnk direct du fichier sélectionné", "📁")
    AddRacc("AltGr + S", "Sécurité", "Historique moderne du Presse-Papier avec aperçu et recherche", "📋")
    AddRacc("AltGr + Q", "Sécurité", "Historique des frappes du Keylogger avec filtre par fenêtre", "⌨️")
    AddRacc("AltGr + Y", "Sécurité", "Activer ou désactiver la surveillance et les logs (badge en haut à droite)", "🛡️")
    AddRacc("AltGr + K", "Sécurité", "Freeze Total du clavier (bloque toutes les touches jusqu'au déblocage)", "🛡️")
    AddRacc("AltGr + F", "Sécurité", "Bloquer ou réactiver la combinaison Alt+F4", "🛡️")
    AddRacc("AltGr + W", "Outils", "Auto-Clicker boosté (~160 CPS) (marche/arrêt)", "🖱️")
    AddRacc("AltGr + C", "Outils", "Afficher les coordonnées X et Y de la souris en direct", "🖱️")
    AddRacc("Ctrl + Alt + D", "Outils", "Maintenir enfoncé ou relâcher le clic gauche de souris", "🖱️")
    AddRacc("Alt + Y", "Outils", "Maintenir la touche Flèche Bas enfoncée en boucle", "🖱️")
    AddRacc("AltGr + G", "Web", "Lancement automatique quotidien (Navigateur + Favoris + Notes)", "🌐")
    AddRacc("F1 à F8", "Minecraft", "Saisie instantanée des emails Minecraft configurés", "🎮")
    AddRacc("] / Maj+] / AltGr+]", "Obsidian", "Symboles monétaires : € / $ / £", "📝")
    AddRacc("<- / -> / =< / >=", "Obsidian", "Flèches et comparateurs : ← / → / ≤ / ≥ / ⇒ / ⇐", "📝")
    AddRacc("NN / ZZ / QQ / RR", "Obsidian", "Ensembles mathématiques : ℕ / ℤ / ℚ / ℝ", "📝")
    AddRacc("appp / xapp", "Obsidian", "Symboles d'appartenance : ∈ / ∉ / ⊂ / ∀ / ∃", "📝")
    AddRacc("/def /prop /ex /att", "Obsidian", "Encadrés LaTeX Obsidian Définition, Propriété, Exemple, Attention", "📝")
    AddRacc("/syst /frac /mat /rac", "Obsidian", "Formules LaTeX Système d'équations, Fraction, Matrice, Racine", "📝")
    AddRacc("$$$", "Obsidian", "Bloc d'équation centré LaTeX $$  $$", "📝")
}

AddRacc(hk, cat, desc, icon) {
    Global RaccourcisData
    RaccourcisData.Push({hk: hk, cat: cat, desc: desc, icon: icon})
}

InitRaccourcisData()

GoSub, FillList
DllCall("SendMessage", "Ptr", hAideSearch, "UInt", 0x1501, "Ptr", 1, "WStr", "🔍 Filtrer par mot-clé (ex: musique, veille, winrar, obsidian)...")


; =================================================================================
; ONGLET 3 : RACCOURCIS TEXTE (EXPANDER & SNIPPETS)
; =================================================================================
Gui, Tab, 3

Gui, Font, s11 bold c2C3E50, Segoe UI
Gui, Add, Text, x25 y38 w450 h22, 📝 Raccourcis Texte Personnalisés (Hotstrings) :
Gui, Font, s9 normal, Segoe UI

Gui, Add, ListView, x25 y65 w450 h380 vListeSnippets gOnSelectSnippet Grid +AltSubmit, Déclencheur|Contexte|Remplacement

; Panneau droit d'ajout / modification de snippet
Gui, Font, s10 bold c2C3E50, Segoe UI
Gui, Add, Text, x495 y65 w310 h20, Ajouter / Modifier un raccourci texte :

Gui, Font, s9 normal c333333, Segoe UI
Gui, Add, Text, x495 y95 w310 h18, Déclencheur (ex: ::adr:: ou ::/preuve::) :
Gui, Add, Edit, x495 y115 w310 h26 vSnipTrigger, 

Gui, Add, Text, x495 y150 w310 h18, Contexte d'activation :
Gui, Add, DropDownList, x495 y170 w310 vSnipContext, 🌐 Partout sur Windows||📝 Dans Obsidian uniquement

Gui, Add, Text, x495 y205 w310 h18, Texte à insérer automatiquement :
Gui, Add, Edit, x495 y225 w310 h135 vSnipText Multi, 

Gui, Font, s9 bold, Segoe UI
Gui, Add, Button, x495 y370 w150 h36 gSaveSnippet, ➕ Enregistrer
Gui, Font, s9 normal, Segoe UI
Gui, Add, Button, x655 y370 w150 h36 gDeleteSnippet, ❌ Supprimer
Gui, Add, Button, x495 y412 w310 h32 gOpenSnippetsFile, 📄 Ouvrir raccourcis_texte.ahk

GoSub, ChargerSnippetsDepuisFichier


; =================================================================================
; ONGLET 4 : WEB QUOTIDIEN (AltGr + G)
; =================================================================================
Gui, Tab, 4

Gui, Font, s11 bold c2C3E50, Segoe UI
Gui, Add, Text, x25 y38 w550 h22, 🌐 Sites et Fichiers lancés automatiquement par AltGr + G :
Gui, Font, s9 normal c555555, Segoe UI
Gui, Add, Text, x25 y62 w780 h20, 💡 Indiquez une URL ou un chemin de fichier par ligne. Ils seront tous ouverts lors de l'appui sur AltGr + G.

Gui, Font, s9 normal c222222, Consolas
Gui, Add, Edit, x25 y88 w780 h345 vDailyWebList Multi, 

Gui, Font, s10 bold, Segoe UI
Gui, Add, Button, x25 y442 w320 h38 gSaveDailyWeb, 💾 Enregistrer la liste quotidienne

GoSub, ChargerDailyWeb


; =================================================================================
; ONGLET 5 : CONFIGURATION DES CHEMINS & ASSISTANT IA
; =================================================================================
Gui, Tab, 5

IniRead, cfgVlc, %ConfigFile%, Paths, VlcExe, %A_Space%
IniRead, cfgVlcCtrl, %ConfigFile%, Paths, VlcCtrlExe, %A_Space%
IniRead, cfgWinRar, %ConfigFile%, Paths, WinRarExe, %A_Space%
IniRead, cfgBrave, %ConfigFile%, Paths, BraveExe, %A_Space%
IniRead, cfgNotepad, %ConfigFile%, Paths, NotepadExe, notepad.exe
IniRead, cfgNotes, %ConfigFile%, Paths, FichierNotes, %A_Space%

IniRead, cfgBatch, %ConfigFile%, AutoClicker, Batch, 3
comboAutoClick := ""
batchChoices := [ {"name": "Modéré (~55 CPS)", "val": 1}
                , {"name": "Rapide (~110 CPS)", "val": 2}
                , {"name": "Boosté (~160 CPS - Recommandé)", "val": 3}
                , {"name": "Ultra (~270 CPS)", "val": 5}
                , {"name": "Extrême (~400 CPS)", "val": 8} ]

for _, b in batchChoices {
    isSelected := (b.val = cfgBatch)
    comboAutoClick .= (comboAutoClick = "" ? "" : "|") . b.name . (isSelected ? "||" : "")
}
if (!InStr(comboAutoClick, "||"))
    comboAutoClick := "Boosté (~160 CPS - Recommandé)||" . comboAutoClick

IniRead, cfgGeminiKey, %ConfigFile%, Gemini, ApiKey, %A_Space%
IniRead, cfgGeminiModel, %ConfigFile%, Gemini, Model, gemini-2.5-flash
IniRead, cfgGeminiPrompt, %ConfigFile%, Gemini, PrePrompt, Réponds toujours en français. Sois concis et direct.

; Colonne gauche : Applications
Gui, Font, s11 bold c2C3E50, Segoe UI
Gui, Add, Text, x25 y38 w360 h22, 📂 Applications et Fichiers :
Gui, Font, s9 normal c333333, Segoe UI

Gui, Add, Text, x25 y68 w80 h20, VLC Media :
Gui, Add, Edit, x110 y66 w195 h24 vCfgVlcPath ReadOnly, %cfgVlc%
Gui, Add, Button, x310 y65 w75 h26 gBrowseVlc, Parcourir

Gui, Add, Text, x25 y98 w80 h20, VLC Contrôle :
Gui, Add, Edit, x110 y96 w195 h24 vCfgVlcCtrlPath ReadOnly, %cfgVlcCtrl%
Gui, Add, Button, x310 y95 w75 h26 gBrowseVlcCtrl, Parcourir

Gui, Add, Text, x25 y128 w80 h20, WinRAR :
Gui, Add, Edit, x110 y126 w195 h24 vCfgWinRarPath ReadOnly, %cfgWinRar%
Gui, Add, Button, x310 y125 w75 h26 gBrowseWinRar, Parcourir

Gui, Add, Text, x25 y158 w80 h20, Navigateur :
Gui, Add, Edit, x110 y156 w195 h24 vCfgBravePath ReadOnly, %cfgBrave%
Gui, Add, Button, x310 y155 w75 h26 gBrowseBrave, Parcourir

Gui, Add, Text, x25 y188 w80 h20, Bloc-notes :
Gui, Add, Edit, x110 y186 w195 h24 vCfgNotepadPath ReadOnly, %cfgNotepad%
Gui, Add, Button, x310 y185 w75 h26 gBrowseNotepad, Parcourir

Gui, Add, Text, x25 y218 w80 h20, Fichier Notes :
Gui, Add, Edit, x110 y216 w195 h24 vCfgNotesPath ReadOnly, %cfgNotes%
Gui, Add, Button, x310 y215 w75 h26 gBrowseNotes, Parcourir

Gui, Font, s9 bold c2C3E50, Segoe UI
Gui, Add, Text, x25 y248 w110 h20, 🖱️ AutoClicker :
Gui, Font, s9 normal c333333, Segoe UI
Gui, Add, DropDownList, x140 y245 w245 vCfgAutoClickSpeed, %comboAutoClick%

Gui, Add, Button, x25 y276 w175 h26 gOpenConfigFile, 📄 Ouvrir config.ini
Gui, Add, Button, x210 y276 w175 h26 gOpenScriptDir, 📁 Dossier scripts

; Colonne droite : IA Gemini
Gui, Font, s11 bold c2C3E50, Segoe UI
Gui, Add, Text, x425 y38 w380 h22, 🤖 Configuration IA Google Gemini :
Gui, Font, s9 normal c333333, Segoe UI

Gui, Add, Text, x425 y68 w75 h20, Clé API :
Gui, Add, Edit, x505 y66 w205 h24 vCfgGeminiKey Password, %cfgGeminiKey%
Gui, Add, Button, x715 y65 w85 h26 gTestGeminiKey, 🧪 Tester

    allAideModels := ObtenirModelesGeminiDisponibles()
    comboAide := ""
    for _, m in StrSplit(allAideModels, "|") {
        if (m = cfgGeminiModel)
            comboAide .= (comboAide = "" ? "" : "|") . m . "||"
        else
            comboAide .= (comboAide = "" ? "" : "|") . m
    }
    if (!InStr(comboAide, "||"))
        comboAide := cfgGeminiModel . "||" . comboAide

    Gui, Add, Text, x425 y98 w60 h20, Modèle :
    Gui, Add, DropDownList, x495 y96 w225 vCfgGeminiModel, %comboAide%
    Gui, Add, Button, x725 y95 w75 h26 gActualiserModelesAide, 🔄 Actu

Gui, Add, Text, x425 y128 w380 h20, Consignes système (Pré-prompt) :
Gui, Add, Edit, x425 y150 w375 h90 vCfgGeminiPrompt Multi, %cfgGeminiPrompt%

Gui, Font, s10 bold, Segoe UI
Gui, Add, Button, x425 y250 w375 h34 Default gSaveAllConfigTab, 💾 Enregistrer réglages chemins & IA

; --- Section inférieure : Gestion des Commandes / pour l'IA (ex: /corriger, /resumer) ---
Gui, Font, s11 bold c2C3E50, Segoe UI
Gui, Add, Text, x25 y298 w775 h22, ⚡ Commandes Slash / pour l'IA (ex: /corriger, /resumer) :
Gui, Font, s9 normal, Segoe UI
Gui, Add, ListView, x25 y324 w380 h165 vListeAiCommands gOnSelectAiCmd Grid +AltSubmit, Commande|Pré-prompt associé

Gui, Font, s9 bold c555555, Segoe UI
Gui, Add, Text, x425 y324 w375 h18, Commande (sans le /) :
Gui, Font, s9 normal, Segoe UI
Gui, Add, Edit, x425 y344 w375 h24 vAiCmdNom, 

Gui, Font, s9 bold c555555, Segoe UI
Gui, Add, Text, x425 y374 w375 h18, Pré-prompt associé (injecté automatiquement) :
Gui, Font, s9 normal, Segoe UI
Gui, Add, Edit, x425 y394 w375 h54 vAiCmdPrompt Multi, 

Gui, Font, s9 bold, Segoe UI
Gui, Add, Button, x425 y456 w180 h32 gSaveAiCommand, 💾 Ajouter / Modifier
Gui, Font, s9 normal, Segoe UI
Gui, Add, Button, x620 y456 w180 h32 gDeleteAiCommand, 🗑️ Supprimer


; =================================================================================
; ONGLET 6 : LISTE AVANCÉE & PERSONNALISATION DES RACCOURCIS
; =================================================================================
Gui, Tab, 6

Gui, Font, s11 bold c2C3E50, Segoe UI
Gui, Add, Text, x25 y38 w420 h22, Raccourcis configurés dynamiquement :
Gui, Font, s9 normal, Segoe UI

Gui, Add, ListView, x25 y65 w430 h405 vHkList gOnSelectHk Grid +AltSubmit, Identifiant|Touche|Action Associée

; Panneau droit d'édition
Gui, Font, s10 bold c2C3E50, Segoe UI
Gui, Add, Text, x475 y65 w320 h20, Personnaliser l'action :
Gui, Font, s9 bold c555555, Segoe UI
Gui, Add, Edit, x475 y90 w320 h26 vCurHkName ReadOnly, (Sélectionnez une action)

Gui, Font, s9 normal c333333, Segoe UI
Gui, Add, Text, x475 y126 w320 h18, Touche actuelle :
Gui, Add, Edit, x475 y146 w320 h26 vCurHkVal ReadOnly, 

Gui, Add, Text, x475 y182 w320 h18, Nouveau raccourci (! = Alt, <^>! = AltGr, ^ = Ctrl) :
Gui, Add, Edit, x475 y202 w320 h26 vNewHkVal, 

Gui, Font, s9 bold, Segoe UI
Gui, Add, Button, x475 y245 w320 h36 gSaveModifiedHk, 💾 Enregistrer la touche
Gui, Font, s9 normal, Segoe UI
Gui, Add, Button, x475 y290 w320 h34 gResetDefaultHk, ↩️ Rétablir les valeurs par défaut

GoSub, ChargerListeHotkeys
GoSub, ChargerAiCommands

; Pied de page universel (Bouton recharger retiré, sauvegarde automatique)
Gui, Tab
Gui, Font, s9 italic c7F8C8D, Segoe UI
Gui, Add, Text, x25 y515 w550 h24, 💡 Toutes les modifications sont automatiquement enregistrées et appliquées en temps réel.
Gui, Font, s9 normal, Segoe UI
Gui, Add, Button, x675 y510 w145 h34 gGuiClose, ✕ Fermer (Échap)

GoSub, UpdateKB
Gui, Show, Center w840 h555, Aide & Clavier Visuel des Raccourcis
return


; =================================================================================
; GESTIONNAIRE DE FERMETURE AUTOMATIQUE AU CLIC EXTÉRIEUR
; =================================================================================
Aide_WM_ACTIVATE(wParam, lParam, msg, hwnd) {
    global IsBrowsing
    static WA_INACTIVE := 0
    static HasBeenActive := False

    if (wParam != WA_INACTIVE) {
        HasBeenActive := True
        return
    }

    if (!HasBeenActive || IsBrowsing)
        return

    WinGetTitle, newTitle, ahk_id %lParam%
    WinGetClass, newClass, ahk_id %lParam%
    if (newClass != "#32770" && !InStr(newTitle, "Aide") && lParam != 0) {
        ExitApp
    }
}


; =================================================================================
; SOUS-ROUTINES DU CLAVIER VISUEL & ÉCHANGE
; =================================================================================

ToggleModeModifier:
    Gui, Submit, NoHide
    if (ChkModeModifier) {
        GuiControl,, TxtModeInfo, ✏️ Cliquez sur une touche puis sur la touche cible pour échanger leurs actions !
    } else {
        ToucheSelectionnee := ""
        GuiControl,, TxtModeInfo, (Cochez pour déplacer ou échanger deux raccourcis par clic ou flèches)
    }
    GoSub, UpdateKB
return

UpdateKB:
    Gui, Submit, NoHide
    allKeys := "A,Z,E,R,T,Y,U,I,O,P,Q,S,D,F,G,H,J,K,L,M,W,X,C,V,B,N"
    isAlt := (ModAlt == 1)
    modPrefix := isAlt ? "!" : "<^>!"
    
    ; Réinitialiser les boutons
    Loop, Parse, allKeys, `,
    {
        k := A_LoopField
        if (ChkModeModifier && ToucheSelectionnee = k)
            GuiControl,, Btn%k%, ⭐ %k% ⭐
        else
            GuiControl,, Btn%k%, %k%
    }
        
    IniRead, sectionHk, %ConfigFile%, Hotkeys
    Loop, Parse, sectionHk, `n, `r
    {
        ligne := Trim(A_LoopField)
        if (ligne = "" || SubStr(ligne, 1, 1) = ";")
            continue
        StringSplit, p, ligne, =
        actId := Trim(p1)
        hkVal := Trim(p2)
        
        if (isAlt && InStr(hkVal, "<^>!"))
            continue
        if (!isAlt && !InStr(hkVal, "<^>!"))
            continue
            
        lettre := SubStr(hkVal, 0)
        lettre := Format("{:U}", lettre)
        if InStr("," . allKeys . ",", "," . lettre . ",") {
            lbl := ObtenirLabelCourtAction(actId)
            if (ChkModeModifier && ToucheSelectionnee = lettre)
                GuiControl,, Btn%lettre%, ⭐ %lettre% ⭐`n%lbl%
            else
                GuiControl,, Btn%lettre%, %lettre%`n%lbl%
        }
    }
    
    if (isAlt) {
        if (!ObtenirActionDeTouche("F", modPrefix))
            GuiControl,, BtnF, F`nWinRAR Ouv.
        if (!ObtenirActionDeTouche("G", modPrefix))
            GuiControl,, BtnG, G`nWinRAR Ext.
        if (!ObtenirActionDeTouche("H", modPrefix))
            GuiControl,, BtnH, H`nWinRAR Zip
    } else {
        if (!ObtenirActionDeTouche("Z", modPrefix))
            GuiControl,, BtnZ, Z`nPodcast
        if (!ObtenirActionDeTouche("E", modPrefix))
            GuiControl,, BtnE, E`nLivre
        if (!ObtenirActionDeTouche("R", modPrefix))
            GuiControl,, BtnR, R`nFocus
        if (!ObtenirActionDeTouche("T", modPrefix))
            GuiControl,, BtnT, T`nStop VLC
    }
return

BtnClicked:
    Gui, Submit, NoHide
    clickedKey := SubStr(A_GuiControl, 4)
    
    isAlt := (ModAlt == 1)
    modPrefix := isAlt ? "!" : "<^>!"
    modNom := isAlt ? "Alt + " : "AltGr + "
    
    actId := ObtenirActionDeTouche(clickedKey, modPrefix)
    nomAct := (actId != "") ? ObtenirNomLisibleAction(actId) : "Touche libre"
    if (actId = "") {
        if (isAlt && clickedKey = "F")
            nomAct := "WinRAR : Ouvrir l'élément actuel"
        else if (isAlt && clickedKey = "G")
            nomAct := "WinRAR : Extraire l'élément sélectionné"
        else if (isAlt && clickedKey = "H")
            nomAct := "WinRAR : Compresser dossier actuel en .zip"
    }

    ; Mode normal : déclenchement du raccourci
    if (!ChkModeModifier) {
        keyLower := Format("{:L}", clickedKey)
        if (isAlt) {
            SendInput, !%keyLower%
        } else {
            SendInput, {LCtrl down}{RAlt down}%keyLower%{RAlt up}{LCtrl up}
        }
        return
    }

    ; Mode Modification actif : premier clic = sélection, deuxième clic = échange immédiat !
    if (ToucheSelectionnee = "") {
        ToucheSelectionnee := clickedKey
        GuiControl,, TxtModeInfo, 🎯 [%modNom%%clickedKey% - %nomAct%] sélectionné ! Cliquez sur la 2ème touche pour échanger.
        GoSub, UpdateKB
        return
    }

    if (ToucheSelectionnee = clickedKey) {
        ; Annulation si on clique sur la même touche
        ToucheSelectionnee := ""
        GuiControl,, TxtModeInfo, Sélection annulée. Cliquez sur une touche pour commencer.
        GoSub, UpdateKB
        return
    }

    ; Deux touches différentes : échange direct !
    key1 := ToucheSelectionnee
    key2 := clickedKey
    ToucheSelectionnee := ""
    DeplacerOuEchangerTouches(key1, key2)
return

DeplacerOuEchangerTouches(keySrc, keyDest) {
    global ConfigFile, FichierAllAhk, ModAlt
    
    isAlt := (ModAlt == 1)
    modPrefix := isAlt ? "!" : "<^>!"
    modNom := isAlt ? "Alt + " : "AltGr + "
    
    actSrc := ObtenirActionDeTouche(keySrc, modPrefix)
    actDest := ObtenirActionDeTouche(keyDest, modPrefix)
    
    if (actSrc = "" && actDest = "") {
        TrayTip, Info, Les deux touches sont actuellement libres., 2
        GoSub, UpdateKB
        return
    }
    
    newKeyDest := modPrefix . Format("{:L}", keyDest)
    newKeySrc := modPrefix . Format("{:L}", keySrc)
    
    if (actSrc != "" && actDest = "") {
        IniWrite, %newKeyDest%, %ConfigFile%, Hotkeys, %actSrc%
        nomA := ObtenirNomLisibleAction(actSrc)
        GuiControl,, TxtModeInfo, ✅ Raccourci déplacé : %nomA% est maintenant sur %modNom%%keyDest% !
        TrayTip, Déplacé ✅, %nomA% ➔ %modNom%%keyDest%, 2
    }
    else if (actSrc = "" && actDest != "") {
        IniWrite, %newKeySrc%, %ConfigFile%, Hotkeys, %actDest%
        nomD := ObtenirNomLisibleAction(actDest)
        GuiControl,, TxtModeInfo, ✅ Raccourci déplacé : %nomD% est maintenant sur %modNom%%keySrc% !
        TrayTip, Déplacé ✅, %nomD% ➔ %modNom%%keySrc%, 2
    }
    else if (actSrc != "" && actDest != "") {
        IniWrite, %newKeyDest%, %ConfigFile%, Hotkeys, %actSrc%
        IniWrite, %newKeySrc%, %ConfigFile%, Hotkeys, %actDest%
        nomA := ObtenirNomLisibleAction(actSrc)
        nomD := ObtenirNomLisibleAction(actDest)
        GuiControl,, TxtModeInfo, 🔄 Échange effectué : [%keySrc%] %nomA% ⇄ [%keyDest%] %nomD% !
        TrayTip, Échangés 🔄, %nomA% (%keyDest%) ⇄ %nomD% (%keySrc%), 2
    }
    
    ; Mise à jour visuelle physique immédiate du clavier
    GoSub, UpdateKB
    GoSub, ChargerListeHotkeys
    ; Rechargement automatique et silencieux de All.ahk
    Run, "%FichierAllAhk%"
}

ObtenirActionDeTouche(touche, modPrefix) {
    global ConfigFile
    toucheUpper := Format("{:U}", touche)
    IniRead, sectionHk, %ConfigFile%, Hotkeys
    Loop, Parse, sectionHk, `n, `r
    {
        ligne := Trim(A_LoopField)
        if (ligne = "" || SubStr(ligne, 1, 1) = ";")
            continue
        StringSplit, p, ligne, =
        actId := Trim(p1)
        hkVal := Trim(p2)
        
        if (modPrefix = "!" && InStr(hkVal, "<^>!"))
            continue
        if (modPrefix = "<^>!" && !InStr(hkVal, "<^>!"))
            continue
            
        lettre := SubStr(hkVal, 0)
        if (Format("{:U}", lettre) = toucheUpper)
            return actId
    }
    return ""
}


; =================================================================================
; ⌨️ NAVIGATION AZERTY PAR LES FLÈCHES DU CLAVIER
; =================================================================================
; Matrice 2D :
; Ligne 1 : A Z E R T Y U I O P
; Ligne 2 : Q S D F G H J K L M
; Ligne 3 : W X C V B N

NavigerClavier(direction) {
    ControlGetFocus, fControl, A
    if (!InStr(fControl, "Button"))
        return False
        
    ; Vérifier quelle touche est actuellement ciblée
    curKey := ""
    allKeys := "A,Z,E,R,T,Y,U,I,O,P,Q,S,D,F,G,H,J,K,L,M,W,X,C,V,B,N"
    Loop, Parse, allKeys, `,
    {
        k := A_LoopField
        GuiControlGet, hBtn, Hwnd, Btn%k%
        ControlGet, hFocus, Hwnd,, %fControl%, A
        if (hBtn = hFocus) {
            curKey := k
            break
        }
    }
    
    if (curKey = "")
        return False

    nextKey := curKey

    if (direction = "Down") {
        mapDown := {A: "Q", Z: "S", E: "D", R: "F", T: "G", Y: "H", U: "J", I: "K", O: "L", P: "M", Q: "W", S: "X", D: "C", F: "V", G: "B", H: "N", J: "N", K: "N", L: "N", M: "N", W: "A", X: "Z", C: "E", V: "R", B: "T", N: "Y"}
        if (mapDown.HasKey(curKey))
            nextKey := mapDown[curKey]
    }
    else if (direction = "Up") {
        mapUp := {W: "Q", X: "S", C: "D", V: "F", B: "G", N: "H", Q: "A", S: "Z", D: "E", F: "R", G: "T", H: "Y", J: "U", K: "I", L: "O", M: "P", A: "W", Z: "X", E: "C", R: "V", T: "B", Y: "N", U: "N", I: "N", O: "N", P: "N"}
        if (mapUp.HasKey(curKey))
            nextKey := mapUp[curKey]
    }
    else if (direction = "Right") {
        ; Déplacement horizontal droit
        r1 := "A,Z,E,R,T,Y,U,I,O,P"
        r2 := "Q,S,D,F,G,H,J,K,L,M"
        r3 := "W,X,C,V,B,N"
        if InStr("," . r1 . ",", "," . curKey . ",")
            nextKey := ObtenirSuivant(r1, curKey, 1)
        else if InStr("," . r2 . ",", "," . curKey . ",")
            nextKey := ObtenirSuivant(r2, curKey, 1)
        else if InStr("," . r3 . ",", "," . curKey . ",")
            nextKey := ObtenirSuivant(r3, curKey, 1)
    }
    else if (direction = "Left") {
        ; Déplacement horizontal gauche
        r1 := "A,Z,E,R,T,Y,U,I,O,P"
        r2 := "Q,S,D,F,G,H,J,K,L,M"
        r3 := "W,X,C,V,B,N"
        if InStr("," . r1 . ",", "," . curKey . ",")
            nextKey := ObtenirSuivant(r1, curKey, -1)
        else if InStr("," . r2 . ",", "," . curKey . ",")
            nextKey := ObtenirSuivant(r2, curKey, -1)
        else if InStr("," . r3 . ",", "," . curKey . ",")
            nextKey := ObtenirSuivant(r3, curKey, -1)
    }

    if (nextKey != "" && nextKey != curKey) {
        GuiControl, Focus, Btn%nextKey%
        return True
    }
    return False
}

ObtenirSuivant(chaine, elt, decallage) {
    arr := StrSplit(chaine, ",")
    idx := 1
    Loop, % arr.Length() {
        if (arr[A_Index] = elt) {
            idx := A_Index
            break
        }
    }
    newIdx := idx + decallage
    if (newIdx > arr.Length())
        newIdx := 1
    if (newIdx < 1)
        newIdx := arr.Length()
    return arr[newIdx]
}

#IfWinActive, Aide & Clavier Visuel des Raccourcis
Down::
    if (!NavigerClavier("Down"))
        Send, {Down}
return

Up::
    if (!NavigerClavier("Up"))
        Send, {Up}
return

Right::
    if (!NavigerClavier("Right"))
        Send, {Right}
return

Left::
    if (!NavigerClavier("Left"))
        Send, {Left}
return

Space::
    ControlGetFocus, fCtl, A
    if InStr(fCtl, "Button") {
        ControlSend,, {Space}, ahk_id %hFocus%
    } else {
        Send, {Space}
    }
return
#IfWinActive


; =================================================================================
; SOUS-ROUTINES RECHERCHE & FILTRE PAR CATÉGORIE
; =================================================================================

FilterList:
    Gui, Submit, NoHide
    GuiControl, -Redraw, RaccourcisList
    LV_Delete()
    q := Trim(SearchTerm)
    
    for idx, item in RaccourcisData {
        ; Filtrage par catégorie
        if (CategorieFiltreActif != "Tous" && !InStr(item.cat, CategorieFiltreActif))
            continue
            
        ; Filtrage par recherche textuelle
        if (q != "") {
            if (!InStr(item.hk, q) && !InStr(item.desc, q) && !InStr(item.cat, q))
                continue
        }
        
        LV_Add("", item.hk, item.icon . " " . item.cat, item.desc)
    }
    
    LV_ModifyCol(1, 140)
    LV_ModifyCol(2, 140)
    LV_ModifyCol(3, 470)
    GuiControl, +Redraw, RaccourcisList
return

FillList:
    GoSub, FilterList
return

EffacerRecherche:
    GuiControl,, SearchTerm, 
    CategorieFiltreActif := "Tous"
    GoSub, FilterList
    GuiControl, Focus, SearchTerm
return

FiltreCatTous:
    CategorieFiltreActif := "Tous"
    GoSub, FilterList
return

FiltreCatMusique:
    CategorieFiltreActif := "Musique"
    GoSub, FilterList
return

FiltreCatSysteme:
    CategorieFiltreActif := "Système"
    GoSub, FilterList
return

FiltreCatExplorateur:
    CategorieFiltreActif := "Explorateur"
    GoSub, FilterList
return

FiltreCatSecurite:
    CategorieFiltreActif := "Sécurité"
    GoSub, FilterList
return

FiltreCatObsidian:
    CategorieFiltreActif := "Obsidian"
    GoSub, FilterList
return


; =================================================================================
; GESTION DES RACCOURCIS TEXTE (SNIPPETS & EXPANDER)
; =================================================================================

ChargerSnippetsDepuisFichier:
    Gui, Default
    GuiControl, -Redraw, ListeSnippets
    LV_Delete()
    
    if !FileExist(FichierTexteAhk) {
        GuiControl, +Redraw, ListeSnippets
        return
    }
    
    FileRead, contenuTexte, %FichierTexteAhk%
    contexteCourant := "🌐 Global"
    
    Loop, Parse, contenuTexte, `n, `r
    {
        ligne := Trim(A_LoopField)
        if InStr(ligne, "#IfWinActive ahk_exe Obsidian.exe") {
            contexteCourant := "📝 Obsidian"
            continue
        }
        if InStr(ligne, "#IfWinActive") {
            contexteCourant := "🌐 Global"
            continue
        }
        if (SubStr(ligne, 1, 2) = "::") {
            ; Format hotstring simple : ::declencheur::remplacement
            pEnd := InStr(ligne, "::", false, 3)
            if (pEnd) {
                decl := SubStr(ligne, 1, pEnd + 1)
                repl := SubStr(ligne, pEnd + 2)
                LV_Add("", decl, contexteCourant, repl)
            }
        }
    }
    
    LV_ModifyCol(1, 110)
    LV_ModifyCol(2, 90)
    LV_ModifyCol(3, 230)
    GuiControl, +Redraw, ListeSnippets
return

OnSelectSnippet:
    Gui, Submit, NoHide
    row := LV_GetNext()
    if (row = 0)
        return
    LV_GetText(sTrig, row, 1)
    LV_GetText(sCtx, row, 2)
    LV_GetText(sRepl, row, 3)
    
    GuiControl,, SnipTrigger, %sTrig%
    GuiControl,, SnipText, %sRepl%
    if InStr(sCtx, "Obsidian")
        GuiControl, ChooseString, SnipContext, Obsidian
    else
        GuiControl, ChooseString, SnipContext, Partout
return

SaveSnippet:
    Gui, Submit, NoHide
    trig := Trim(SnipTrigger)
    repl := SnipText
    if (trig = "" || repl = "") {
        MsgBox, 48, Info, Veuillez spécifier à la fois un déclencheur (ex: ::adr::) et un texte de remplacement.
        return
    }
    
    ; S'assurer du format ::declencheur::
    if (SubStr(trig, 1, 2) != "::")
        trig := "::" . trig
    if (SubStr(trig, 0, 1) != ":")
        trig := trig . "::"
        
    isObsidian := InStr(SnipContext, "Obsidian")
    
    ; Ajouter au fichier raccourcis_texte.ahk
    nouvelleLigne := trig . repl
    FileRead, curContenu, %FichierTexteAhk%
    
    ; Si multi-lignes, format propre avec SendRaw ou bloc
    if InStr(repl, "`n") {
        blocCode := trig . "`n    SendRaw, " . StrReplace(repl, "`n", "`r`n") . "`nreturn`n"
    } else {
        blocCode := nouvelleLigne . "`n"
    }
    
    if (isObsidian) {
        ; Insérer avant la fin du bloc Obsidian
        if InStr(curContenu, "#IfWinActive ahk_exe Obsidian.exe") {
            curContenu := StrReplace(curContenu, "#IfWinActive ahk_exe Obsidian.exe", "#IfWinActive ahk_exe Obsidian.exe`n" . blocCode)
        } else {
            curContenu .= "`n#IfWinActive ahk_exe Obsidian.exe`n" . blocCode . "#IfWinActive`n"
        }
    } else {
        ; Insérer dans la section globale
        curContenu := blocCode . curContenu
    }
    
    FileDelete, %FichierTexteAhk%
    FileAppend, %curContenu%, %FichierTexteAhk%, UTF-8
    
    GoSub, ChargerSnippetsDepuisFichier
    GuiControl,, SnipTrigger, 
    GuiControl,, SnipText, 
    ; Rechargement automatique de All.ahk
    Run, "%FichierAllAhk%"
    TrayTip, Raccourci Texte Ajouté ✅, %trig% est désormais actif !, 2
return

DeleteSnippet:
    Gui, Submit, NoHide
    row := LV_GetNext()
    if (row = 0) {
        MsgBox, 48, Info, Sélectionnez d'abord une ligne dans la liste pour la supprimer.
        return
    }
    LV_GetText(sTrig, row, 1)
    
    FileRead, curContenu, %FichierTexteAhk%
    nouveauContenu := ""
    Loop, Parse, curContenu, `n, `r
    {
        if (InStr(A_LoopField, sTrig))
            continue
        nouveauContenu .= A_LoopField . "`n"
    }
    FileDelete, %FichierTexteAhk%
    FileAppend, %nouveauContenu%, %FichierTexteAhk%, UTF-8
    
    GoSub, ChargerSnippetsDepuisFichier
    Run, "%FichierAllAhk%"
    TrayTip, Supprimé 🗑️, Le raccourci texte %sTrig% a été retiré., 2
return

OpenSnippetsFile:
    Run, "%FichierTexteAhk%"
return


; =================================================================================
; GESTION DU WEB QUOTIDIEN (AltGr + G)
; =================================================================================

ChargerDailyWeb:
    IniRead, sectionDW, %ConfigFile%, DailyWeb
    texteDW := ""
    if (sectionDW != "" && sectionDW != "ERROR") {
        Loop, Parse, sectionDW, `n, `r
        {
            ligne := Trim(A_LoopField)
            if (ligne = "" || SubStr(ligne, 1, 1) = ";")
                continue
            eqPos := InStr(ligne, "=")
            if (eqPos)
                valeur := Trim(SubStr(ligne, eqPos + 1))
            else
                valeur := ligne
            texteDW .= (texteDW != "" ? "`r`n" : "") . valeur
        }
    }
    GuiControl,, DailyWebList, %texteDW%
return

SaveDailyWeb:
    Gui, Submit, NoHide
    lignesDW := DailyWebList
    IniDelete, %ConfigFile%, DailyWeb
    
    cpt := 1
    Loop, Parse, lignesDW, `n, `r
    {
        site := Trim(A_LoopField)
        if (site != "") {
            IniWrite, %site%, %ConfigFile%, DailyWeb, Site%cpt%
            cpt++
        }
    }
    
    ; Rechargement automatique de All.ahk
    Run, "%FichierAllAhk%"
    TrayTip, Web Quotidien Enregistré 🌐, La liste des sites de AltGr+G a été mise à jour., 2
return


; =================================================================================
; CONFIGURATION CHEMINS & IA GEMINI
; =================================================================================

BrowseVlc:
    IsBrowsing := True
    FileSelectFile, newPath, 3,, Sélectionner VLC Media Player, Exécutable (*.exe)
    IsBrowsing := False
    if (newPath != "") {
        GuiControl,, CfgVlcPath, %newPath%
        IniWrite, %newPath%, %ConfigFile%, Paths, VlcExe
        Run, "%FichierAllAhk%"
    }
return

BrowseVlcCtrl:
    IsBrowsing := True
    FileSelectFile, newPath, 3,, Sélectionner le Contrôleur VLC (VLC_Ctrl.exe), Exécutable (*.exe)
    IsBrowsing := False
    if (newPath != "") {
        GuiControl,, CfgVlcCtrlPath, %newPath%
        IniWrite, %newPath%, %ConfigFile%, Paths, VlcCtrlExe
        Run, "%FichierAllAhk%"
    }
return

BrowseWinRar:
    IsBrowsing := True
    FileSelectFile, newPath, 3,, Sélectionner WinRAR, Exécutable (*.exe)
    IsBrowsing := False
    if (newPath != "") {
        GuiControl,, CfgWinRarPath, %newPath%
        IniWrite, %newPath%, %ConfigFile%, Paths, WinRarExe
        Run, "%FichierAllAhk%"
    }
return

BrowseBrave:
    IsBrowsing := True
    FileSelectFile, newPath, 3,, Sélectionner le Navigateur Web, Raccourci ou Exécutable (*.lnk; *.exe)
    IsBrowsing := False
    if (newPath != "") {
        GuiControl,, CfgBravePath, %newPath%
        IniWrite, %newPath%, %ConfigFile%, Paths, BraveExe
        Run, "%FichierAllAhk%"
    }
return

BrowseNotepad:
    IsBrowsing := True
    FileSelectFile, newPath, 3,, Sélectionner l'Éditeur de texte, Exécutable (*.exe)
    IsBrowsing := False
    if (newPath != "") {
        GuiControl,, CfgNotepadPath, %newPath%
        IniWrite, %newPath%, %ConfigFile%, Paths, NotepadExe
        Run, "%FichierAllAhk%"
    }
return

BrowseNotes:
    IsBrowsing := True
    FileSelectFile, newPath, 3,, Sélectionner le fichier de notes, Fichier texte (*.txt)
    IsBrowsing := False
    if (newPath != "") {
        GuiControl,, CfgNotesPath, %newPath%
        IniWrite, %newPath%, %ConfigFile%, Paths, FichierNotes
        Run, "%FichierAllAhk%"
    }
return

OpenConfigFile:
    Run, "%ConfigFile%"
return

OpenScriptDir:
    Run, "%A_ScriptDir%"
return

TestGeminiKey:
    Gui, Submit, NoHide
    if (CfgGeminiKey = "") {
        MsgBox, 48, Clé manquante, Veuillez d'abord renseigner une clé API.
        return
    }
    urlTest := "https://generativelanguage.googleapis.com/v1beta/models/" . CfgGeminiModel . ":generateContent?key=" . CfgGeminiKey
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
            MsgBox, 64, Succès ✅, Connexion réussie ! Votre clé API et le modèle sont valides et opérationnels.
        } else {
            MsgBox, 48, Erreur API (%status%), La requête a retourné une erreur :`n%errResp%
        }
    } catch err {
        errMsg := err.message
        MsgBox, 16, Erreur Réseau, Impossible de contacter l'API Google Gemini :`n%errMsg%
    }
return

ActualiserModelesAide:
    allAideModels := ObtenirModelesGeminiDisponibles(True)
    IniRead, curModel, %ConfigFile%, Gemini, Model, gemini-2.5-flash
    comboAide := ""
    for _, m in StrSplit(allAideModels, "|") {
        if (m = curModel)
            comboAide .= (comboAide = "" ? "" : "|") . m . "||"
        else
            comboAide .= (comboAide = "" ? "" : "|") . m
    }
    GuiControl,, CfgGeminiModel, |%comboAide%
    nbM := StrSplit(allAideModels, "|").Length()
    TrayTip, Modèles Actualisés 🤖, %nbM% modèles disponibles récupérés depuis l'API !, 2
return

SaveAllConfigTab:
    Gui, Submit, NoHide
    if (CfgGeminiKey != "")
        IniWrite, %CfgGeminiKey%, %ConfigFile%, Gemini, ApiKey
    if (CfgGeminiModel != "")
        IniWrite, %CfgGeminiModel%, %ConfigFile%, Gemini, Model
    if (CfgGeminiPrompt != "")
        IniWrite, %CfgGeminiPrompt%, %ConfigFile%, Gemini, PrePrompt

    if (InStr(CfgAutoClickSpeed, "55"))
        IniWrite, 1, %ConfigFile%, AutoClicker, Batch
    else if (InStr(CfgAutoClickSpeed, "110"))
        IniWrite, 2, %ConfigFile%, AutoClicker, Batch
    else if (InStr(CfgAutoClickSpeed, "160"))
        IniWrite, 3, %ConfigFile%, AutoClicker, Batch
    else if (InStr(CfgAutoClickSpeed, "270"))
        IniWrite, 5, %ConfigFile%, AutoClicker, Batch
    else if (InStr(CfgAutoClickSpeed, "400"))
        IniWrite, 8, %ConfigFile%, AutoClicker, Batch
    IniWrite, 10, %ConfigFile%, AutoClicker, Interval

    ; Rechargement automatique de All.ahk
    Run, "%FichierAllAhk%"
    TrayTip, Réglages enregistrés ✅, Configuration et All.ahk mis à jour automatiquement., 2
return

ChargerAiCommands:
    Gui, Default
    GuiControl, -Redraw, ListeAiCommands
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
    GuiControl, +Redraw, ListeAiCommands
return

OnSelectAiCmd:
    if (A_GuiEvent = "Normal" || A_GuiEvent = "K") {
        row := LV_GetNext()
        if (row = 0)
            return
        LV_GetText(cNom, row, 1)
        cNom := RegExReplace(cNom, "^/+", "")
        IniRead, rawVal, %ConfigFile%, AiCommands, %cNom%, %A_Space%
        rawVal := StrReplace(rawVal, "\n", "`r`n")
        GuiControl,, AiCmdNom, %cNom%
        GuiControl,, AiCmdPrompt, %rawVal%
    }
return

SaveAiCommand:
    Gui, Submit, NoHide
    nomClean := RegExReplace(Trim(AiCmdNom), "^\s*/+", "")
    nomClean := Trim(RegExReplace(nomClean, "[\s=]", ""))
    if (nomClean = "") {
        MsgBox, 48, Erreur, Veuillez indiquer un nom de commande valide (ex: corriger, resumer, traduire).
        return
    }
    promptClean := Trim(AiCmdPrompt)
    if (promptClean = "") {
        MsgBox, 48, Erreur, Le pré-prompt ne peut pas être vide.
        return
    }
    promptToSave := StrReplace(promptClean, "`r`n", "\n")
    promptToSave := StrReplace(promptToSave, "`n", "\n")
    IniWrite, %promptToSave%, %ConfigFile%, AiCommands, %nomClean%
    GoSub, ChargerAiCommands
    GuiControl,, AiCmdNom, 
    GuiControl,, AiCmdPrompt, 
    Run, "%FichierAllAhk%"
    TrayTip, Commande Enregistrée ⚡, Commande /%nomClean% prête à l'emploi !, 2
return

DeleteAiCommand:
    Gui, Submit, NoHide
    nomClean := RegExReplace(Trim(AiCmdNom), "^\s*/+", "")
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
    GoSub, ChargerAiCommands
    GuiControl,, AiCmdNom, 
    GuiControl,, AiCmdPrompt, 
    Run, "%FichierAllAhk%"
    TrayTip, Supprimé 🗑️, Commande /%nomClean% supprimée., 2
return


; =================================================================================
; SOUS-ROUTINES GESTIONNAIRE AVANCÉ DE TOUCHES
; =================================================================================

ChargerListeHotkeys:
    Gui, Default
    GuiControl, -Redraw, HkList
    LV_Delete()

    IniRead, hks, %ConfigFile%, Hotkeys
    Loop, Parse, hks, `n, `r
    {
        ligne := Trim(A_LoopField)
        if (ligne = "" || SubStr(ligne, 1, 1) = ";")
            continue
        StringSplit, part, ligne, =
        nomId := Trim(part1)
        valHk := Trim(part2)
        nomLisible := ObtenirNomLisibleAction(nomId)
        LV_Add("", nomId, valHk, nomLisible)
    }

    LV_ModifyCol(1, 120)
    LV_ModifyCol(2, 90)
    LV_ModifyCol(3, 200)
    GuiControl, +Redraw, HkList
return

OnSelectHk:
    Gui, Submit, NoHide
    row := LV_GetNext()
    if (row = 0)
        return
    LV_GetText(selId, row, 1)
    LV_GetText(selVal, row, 2)
    LV_GetText(selNom, row, 3)

    GuiControl,, CurHkName, %selNom%
    GuiControl,, CurHkVal, %selVal%
    GuiControl,, NewHkVal, %selVal%
return

SaveModifiedHk:
    Gui, Submit, NoHide
    row := LV_GetNext()
    if (row = 0) {
        MsgBox, 48, Info, Veuillez sélectionner une action dans la liste de gauche.
        return
    }
    LV_GetText(selId, row, 1)
    newKey := Trim(NewHkVal)
    if (newKey = "") {
        MsgBox, 48, Erreur, Le raccourci ne peut pas être vide.
        return
    }

    IniWrite, %newKey%, %ConfigFile%, Hotkeys, %selId%
    LV_Modify(row, "Col2", newKey)
    GuiControl,, CurHkVal, %newKey%
    GoSub, UpdateKB
    ; Rechargement automatique de All.ahk
    Run, "%FichierAllAhk%"
    TrayTip, Raccourci modifié ✅, %selId% assigné à : %newKey%, 2
return

ResetDefaultHk:
    MsgBox, 36, Rétablir les défauts, Voulez-vous réinitialiser tous les raccourcis à leurs valeurs par défaut ?
    IfMsgBox, Yes
    {
        IniWrite, !n, %ConfigFile%, Hotkeys, AiChat
        IniWrite, !c, %ConfigFile%, Hotkeys, KeepAwake
        IniWrite, !x, %ConfigFile%, Hotkeys, WatchZone
        IniWrite, !a, %ConfigFile%, Hotkeys, MusicAll
        IniWrite, !z, %ConfigFile%, Hotkeys, MusicPodcast
        IniWrite, !e, %ConfigFile%, Hotkeys, MusicLivre
        IniWrite, !r, %ConfigFile%, Hotkeys, MusicFocus
        IniWrite, !t, %ConfigFile%, Hotkeys, MusicStop
        IniWrite, <^>!a, %ConfigFile%, Hotkeys, MusicDiscover
        IniWrite, <^>!s, %ConfigFile%, Hotkeys, ClipboardHistory
        IniWrite, <^>!q, %ConfigFile%, Hotkeys, KeylogHistory
        IniWrite, <^>!y, %ConfigFile%, Hotkeys, SecurityLogs
        IniWrite, <^>!k, %ConfigFile%, Hotkeys, FreezeKeyboard
        IniWrite, <^>!f, %ConfigFile%, Hotkeys, BlockAltF4
        IniWrite, <^>!b, %ConfigFile%, Hotkeys, ScreenBlack
        IniWrite, ^<^>!b, %ConfigFile%, Hotkeys, ScreenBlack2
        IniWrite, ^!b, %ConfigFile%, Hotkeys, ScreenWhite
        IniWrite, !b, %ConfigFile%, Hotkeys, ScreenMatrix
        IniWrite, !s, %ConfigFile%, Hotkeys, Help
        IniWrite, !l, %ConfigFile%, Hotkeys, ExplorerPath
        IniWrite, <^>!n, %ConfigFile%, Hotkeys, ExplorerNewFolder
        IniWrite, !k, %ConfigFile%, Hotkeys, ExplorerRefresh
        IniWrite, <^>!g, %ConfigFile%, Hotkeys, DailyWeb
        IniWrite, <^>!w, %ConfigFile%, Hotkeys, AutoClick
        IniWrite, <^>!c, %ConfigFile%, Hotkeys, MousePos
        IniWrite, <^>!p, %ConfigFile%, Hotkeys, EditScript
        IniWrite, <^>!j, %ConfigFile%, Hotkeys, CreateShortcut
        IniWrite, ^!d, %ConfigFile%, Hotkeys, ToggleMouseHold
        IniWrite, !p, %ConfigFile%, Hotkeys, Shutdown2m
        IniWrite, !i, %ConfigFile%, Hotkeys, CancelShutdown
        IniWrite, <^>!o, %ConfigFile%, Hotkeys, Shutdown2h
        IniWrite, !y, %ConfigFile%, Hotkeys, ToggleArrowDown

        GoSub, UpdateKB
        GoSub, ChargerListeHotkeys
        ; Rechargement automatique de All.ahk
        Run, "%FichierAllAhk%"
        TrayTip, Raccourcis Réinitialisés ↩️, Valeurs par défaut restaurées., 2
    }
return

GuiClose:
GuiEscape:
    ExitApp
return


; =================================================================================
; DICTIONNAIRE DES ACTIONS ET NOMS LISIBLES
; =================================================================================

ObtenirLabelCourtAction(id) {
    if (id = "AiChat") return "IA`nGemini"
    if (id = "KeepAwake") return "Veille`nBloquer"
    if (id = "WatchZone") return "Zone`nVeille"
    if (id = "MusicAll") return "Musique`nGlobale"
    if (id = "MusicPodcast") return "Podcast"
    if (id = "MusicLivre") return "Livre"
    if (id = "MusicFocus") return "Focus"
    if (id = "MusicStop") return "Stop VLC"
    if (id = "MusicDiscover") return "Discover"
    if (id = "ClipboardHistory") return "Presse`nPapier"
    if (id = "KeylogHistory") return "Keylog"
    if (id = "SecurityLogs") return "Logs`nOn/Off"
    if (id = "FreezeKeyboard") return "Freeze"
    if (id = "BlockAltF4") return "Block`nAlt+F4"
    if (id = "ScreenBlack") return "Écran`nNoir 1"
    if (id = "ScreenBlack2") return "Écran`nNoir 2"
    if (id = "ScreenWhite") return "Lampe`nTorche"
    if (id = "ScreenMatrix") return "Matrix"
    if (id = "Help") return "Aide"
    if (id = "ExplorerPath") return "Chemin"
    if (id = "ExplorerNewFolder") return "Nouv.`nDossier"
    if (id = "ExplorerRefresh") return "F5"
    if (id = "DailyWeb") return "Web`nQuotidien"
    if (id = "AutoClick") return "Auto`nClick"
    if (id = "MousePos") return "Pos.`nSouris"
    if (id = "EditScript") return "Éditer`nScript"
    if (id = "CreateShortcut") return "Créer`n.lnk"
    if (id = "ToggleMouseHold") return "Clic`nMaintien"
    if (id = "Shutdown2m") return "Arrêt`n2 min"
    if (id = "CancelShutdown") return "Annul.`nArrêt"
    if (id = "Shutdown2h") return "Arrêt`n2h"
    if (id = "ToggleArrowDown") return "Auto`nFlèche"
    return id
}

ObtenirNomLisibleAction(id) {
    if (id = "AiChat") return "Assistant IA Gemini"
    if (id = "KeepAwake") return "Bloquer la mise en veille écran"
    if (id = "WatchZone") return "Surveillance de zone écran"
    if (id = "MusicAll") return "Musique : Playlist globale"
    if (id = "MusicPodcast") return "Musique : Podcasts"
    if (id = "MusicLivre") return "Musique : Livres audio"
    if (id = "MusicFocus") return "Musique : Focus & Relax"
    if (id = "MusicStop") return "Musique : Tout arrêter"
    if (id = "MusicDiscover") return "Musique : Playlist Discover"
    if (id = "ClipboardHistory") return "Historique Presse-Papier"
    if (id = "KeylogHistory") return "Historique Keylogger"
    if (id = "SecurityLogs") return "Activer/Désactiver Logs"
    if (id = "FreezeKeyboard") return "Freeze Total du clavier"
    if (id = "BlockAltF4") return "Bloquer/Débloquer Alt+F4"
    if (id = "ScreenBlack") return "Écran Noir (Écran 1)"
    if (id = "ScreenBlack2") return "Écran Noir (Écran 2)"
    if (id = "ScreenWhite") return "Lampe Torche (Blanc 100%)"
    if (id = "ScreenMatrix") return "Écran animé Matrix"
    if (id = "Help") return "Ouvrir cette fenêtre d'Aide"
    if (id = "ExplorerPath") return "Copier le chemin exact"
    if (id = "ExplorerNewFolder") return "Créer nouveau dossier"
    if (id = "ExplorerRefresh") return "Rafraîchir explorateur (F5)"
    if (id = "DailyWeb") return "Lancement Web Quotidien"
    if (id = "AutoClick") return "Auto-Clicker boosté (~160 CPS)"
    if (id = "MousePos") return "Afficher position souris"
    if (id = "EditScript") return "Éditer All.ahk"
    if (id = "CreateShortcut") return "Créer un raccourci .lnk"
    if (id = "ToggleMouseHold") return "Maintenir clic gauche"
    if (id = "Shutdown2m") return "Arrêt PC dans 2 min"
    if (id = "CancelShutdown") return "Annuler arrêt PC"
    if (id = "Shutdown2h") return "Arrêt PC dans 2 heures"
    if (id = "ToggleArrowDown") return "Maintenir flèche bas"
    return id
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

