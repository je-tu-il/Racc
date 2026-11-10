; UTF-8 with BOM
#NoEnv

; ==============================================================================
; 🌐 SECTION 1 : RACCOURCIS TEXTE GLOBAUX (Partout sur Windows)
; ==============================================================================

; Monnaies
#IfWinNotActive ahk_exe Obsidian.exe
SC01B::Send, {U+20AC}
+SC01B::Send, $
<^>!SC01B::Send, {U+00A3}
#IfWinNotActive

; Symboles Mathématiques & Flèches
::<-::← 
::->::→ 
::=<::≤ 
::>=::≥ 
::=>::⇒ 
::<=::⇐ 
::NN::ℕ 
::ZZ::ℤ 
::QQ::ℚ 
::RR::ℝ 
::appp::∈ 
::xapp::∉ 
::inclut::⊂ 
::pour toutt::∀ 
::EE::∃ 
::nonn::¬ 
::equi::⇔ 
::unionn::∪ 
::reunionn::∩ 
::/=::≠ 
::lambdaa::λ 
::uu::µ 
::infinii::∞
::Omegaaa::ω
::Omegaa::Ω
::Sigmaa::σ
::Sigmaaa::Σ
::egaleu::≃


; ==============================================================================
; 📝 SECTION 2 : RACCOURCIS OBSIDIAN (Uniquement dans Obsidian)
; ==============================================================================
#IfWinActive ahk_exe Obsidian.exe

:?*:$$$::
    SendRaw, $$  $$
    Send, {Left 3}
return

::/def::>[{!}abstract] Définition{Enter}> 
::/prop::>[{!}theorem] Propriété{Enter}> 
::/ex::>[{!}example] Exemple{Enter}> 
::/att::>[{!}danger] Attention{Enter}> 

::/syst::
    SendRaw, $$\left\{ \begin{array}{l} a \\ b \end{array} \right.$$
    Send, {Down 1}{Backspace}{Left 27}
return

::/frac::
    SendRaw, $$\frac{a}{b}$$
    Send, {Left 6}
return

::/mat::
    SendRaw, $$\begin{pmatrix} a & b \\ c & d \end{pmatrix}$$
    Send, {Left 29}
return

::/rac::
    SendRaw, $\sqrt{x}$
    Send, {Left 2}
return

#IfWinActive

