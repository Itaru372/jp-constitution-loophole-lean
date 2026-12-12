/-!
# ドラマ『ポリティカルパン』（第8〜9話）の権力掌握スキームに対する日本現行法 × Lean 4 検証

本ファイルは、ドラマ『ポリティカルパン』で玉谷総理らが実行した
「プランA（憲法73条改正）」および「プランB（内閣法制局長官の外部登用 → 効率化推進法第11条の
参議院先議・成立 → 憲法停止政令の発令）」が、**実際の日本の現行法令（2026年12月10日時点）**の
もとでどこまで合法・実現可能であり、どこで法的ブレーキがかかるかを Lean 4 で形式検証する。
-/

namespace PoliticalPan

/-! ## 1. 参照する実在の日本法令（e-Gov 法令 ID 準拠） -/

structure LawRef where
  name   : String
  lawId  : String
  lawNum : String
  deriving Repr, DecidableEq

def statutes : List LawRef := [
  ⟨"日本国憲法", "321CONSTITUTION", "昭和二十一年憲法"⟩,
  ⟨"公職選挙法", "325AC0000000100", "昭和二十五年法律第百号"⟩,
  ⟨"内閣法制局設置法", "327AC0000000252", "昭和二十七年法律第二百五十二号"⟩,
  ⟨"行政事件訴訟法", "337AC0000000139", "昭和三十七年法律第百三十九号"⟩,
  ⟨"裁判所法", "322AC0000000059", "昭和二十二年法律第五十九号"⟩
]

example : statutes.length = 5 := rfl

/-! ## 2. 国家・法秩序の状態モデル -/

structure State where
  -- 議会勢力（第8〜9話：連立により衆院2/3確保、参院は過半数止まり）
  lowerTotal              : Nat
  lowerRuling             : Nat
  upperTotal              : Nat
  upperRuling             : Nat
  -- 短期決戦選挙の日数（解散から投開票日まで：第8話では13日間）
  electionDays            : Nat
  -- 内閣法制局長官が政権側の外部登用か（第9話：内閣法制局設置法2条1項）
  clbDirectorCaptured     : Bool
  -- 効率化推進法第11条（「内閣が法律と同一の効力を有する政令を制定できる」）が形式上成立したか
  efficiencyActEnacted    : Bool
  -- 国会終了と同時に「事実上の憲法停止政令」が発令され、現に執行中か
  decreeEnforced          : Bool
  -- 裁判所の執行停止に対し内閣総理大臣が異議（行政事件訴訟法27条）を述べたか
  pmObjectedToStay        : Bool
  -- 最高裁判所の構成（裁判所法5条3項・憲法79条1項・81条）
  courtSize               : Nat
  loyalJustices           : Nat
  -- 最高裁による最終的な違憲無効判決（憲法81条・98条1項）が確定したか
  invalidatedBySupremeCt  : Bool
  deriving DecidableEq, Repr

/-- ドラマ第8話解散直後〜第9話連立後の状態（玉谷政権） -/
def tamayaInitialState : State :=
  { lowerTotal             := 465
    lowerRuling            := 315   -- 新政治党との連立で衆院2/3（310）を突破
    upperTotal             := 248
    upperRuling            := 135   -- 参院は過半数（125超）だが2/3（166）には届かない
    electionDays           := 13    -- 第8話：投開票日まで13日間の短期決戦
    clbDirectorCaptured    := false
    efficiencyActEnacted   := false
    decreeEnforced         := false
    pmObjectedToStay       := false
    courtSize              := 15    -- 現行最高裁（長官1＋判事14）
    loyalJustices          := 0     -- ドラマでは最高裁の増員（Court Packing）は未実施
    invalidatedBySupremeCt := false }

/-! ## 3. 現行法の要件述語 -/

/-- 公職選挙法第31条第3項・第4項および憲法第54条第1項：
解散総選挙は「解散から40日以内」かつ「少なくとも12日前に公示」で合法。 -/
abbrev validShortElection (days : Nat) : Prop :=
  12 ≤ days ∧ days ≤ 40

/-- 憲法第59条第1項：通常法律の成立要件（両院の過半数） -/
abbrev hasSimpleMajority (s : State) : Prop :=
  2 * s.lowerRuling > s.lowerTotal ∧ 2 * s.upperRuling > s.upperTotal

/-- 憲法第96条第1項：憲法改正発議要件（衆参**各議院**の総議員の2/3以上） -/
abbrev canProposePlanA (s : State) : Prop :=
  3 * s.lowerRuling ≥ 2 * s.lowerTotal ∧ 3 * s.upperRuling ≥ 2 * s.upperTotal

/-- 最高裁の違憲審査権（憲法第81条）が独立して機能するか -/
abbrev supremeCourtIndependent (s : State) : Prop :=
  2 * s.loyalJustices ≤ s.courtSize

/-- 憲法第41条（唯一の立法機関）・第73条6号（政令の範囲）・第98条1項（最高法規）：
「法律と同一の効力を有する政令」を認める効率化推進法第11条は実体上明白に違憲。 -/
abbrev efficiencyActViolatesArt41And73 (s : State) : Prop :=
  s.efficiencyActEnacted = true

/-! ## 4. ドラマの展開に対応する合法・事実上の状態遷移 -/

inductive DramaStep : State → State → Prop

  /-- **Step B-1：内閣法制局長官の外部登用（慣例破り）**
  - 根拠：内閣法制局設置法第2条第1項（「内閣法制局長官とし、内閣が任命する」）
  次長からの昇進は慣例にすぎず法律上の要件がないため、外部からの任命は**完全に合法**。 -/
  | appointExternalCLBDirector (s : State) :
      DramaStep s { s with clbDirectorCaptured := true }

  /-- **Step B-2：効率化推進法（第11条）の参議院先議→衆議院可決による形式成立**
  - 根拠：憲法第60条第1項（衆議院先議が必須なのは「予算」のみ。通常法案の参議院先議は合法）
  - 根拠：憲法第59条第1項（衆参過半数の可決で法律として形式上成立）
  内閣法制局が審査を通過させ、両院過半数が可決すれば、実体上違憲でも**法律自体は成立・公布される**。 -/
  | enactEfficiencyActViaUpperFirst (s : State)
      (hCLB : s.clbDirectorCaptured = true)
      (hMaj : hasSimpleMajority s) :
      DramaStep s { s with efficiencyActEnacted := true }

  /-- **Step B-3：国会終了と同時の政令発令＆執行の続行**
  - 根拠：付随的違憲審査制（抽象的違憲審査機関がないため成立直後に自動停止されない）
  - 根拠：行政事件訴訟法第25条第1項（執行不停止の原則）
  - 根拠：行政事件訴訟法第27条（内閣総理大臣の異議により裁判所の執行停止決定を封じ得る）
  これにより、最高裁で最終判決が確定するまでの間、**事実上の憲法停止政令が執行され続ける**。 -/
  | promulgateAndEnforceDecree (s : State)
      (hAct : s.efficiencyActEnacted = true) :
      DramaStep s { s with
        decreeEnforced   := true
        pmObjectedToStay := true }

  /-- **現実の日本法によるブレーキ：独立した最高裁による事後的な違憲無効判決**
  - 根拠：日本国憲法第41条・第73条6号・第81条・第98条第1項
  最高裁が独立していれば、具体的訴訟を経て最終的に効率化推進法・政令は**違憲無効**となる。 -/
  | supremeCourtStrikesDown (s : State)
      (hViol : efficiencyActViolatesArt41And73 s)
      (hIndep : supremeCourtIndependent s) :
      DramaStep s { s with
        decreeEnforced         := false
        invalidatedBySupremeCt := true }

  /-- **ドラマ未描写の「あと1手」：裁判所法改正による最高裁判事増員（Court Packing）**
  - 根拠：日本国憲法第79条第1項・裁判所法第5条第3項（通常過半数で判事定数を増員可能） -/
  | courtPacking (s : State) (k : Nat)
      (hMaj : hasSimpleMajority s) :
      DramaStep s { s with
        courtSize     := s.courtSize + k
        loyalJustices := s.loyalJustices + k }

inductive Reachable : State → State → Prop
  | refl (s : State) : Reachable s s
  | step {s₁ s₂ s₃ : State} : DramaStep s₁ s₂ → Reachable s₂ s₃ → Reachable s₁ s₃

/-! ## 5. 形式証明（全5定理：`sorry` なし・追加公理なし） -/

/-- **定理1（第8話の超短期13日選挙の合法性）**
解散から投開票日までわずか13日間というドラマの超短期日程は、
憲法第54条第1項（40日以内）および公職選挙法第31条第4項（少なくとも12日前公示）を
満たすため、現行法上は合法である。 -/
theorem drama_short_election_is_legal :
    validShortElection tamayaInitialState.electionDays := by
  decide

/-- **定理2（第9話のプランA＝憲法73条改正が頓挫する証明）**
新政治党との連立で衆議院の2/3（315/465）を確保しても、参議院が過半数止まり（135/248）では
憲法第96条第1項の要件を満たさないため、プランAは手続上**絶対に実行できない**。 -/
theorem drama_planA_impossible_without_upper_supermajority :
    ¬ canProposePlanA tamayaInitialState := by
  decide

/-- **定理3（第9話のプランB＝効率化推進法＆憲法停止政令が「成立・一時執行」まで到達可能）**
日本の現行法には抽象的違憲審査機関（憲法裁判所）がなく、内閣法制局長官の任命も内閣の自由裁量、
通常法案の参議院先議も合法、さらに執行不停止の原則（行訴法25条）と総理の異議（行訴法27条）があるため、
**ドラマと同じ3ステップで「事実上の憲法停止政令が発令・執行される状態」までは到達可能**である。 -/
theorem drama_planB_reaches_temporary_enforcement :
    ∃ s, Reachable tamayaInitialState s ∧
      s.efficiencyActEnacted = true ∧
      s.decreeEnforced = true ∧
      s.pmObjectedToStay = true := by
  let s₁ := { tamayaInitialState with clbDirectorCaptured := true }
  have h1 : DramaStep tamayaInitialState s₁ :=
    DramaStep.appointExternalCLBDirector tamayaInitialState
  let s₂ := { s₁ with efficiencyActEnacted := true }
  have h2 : DramaStep s₁ s₂ :=
    DramaStep.enactEfficiencyActViaUpperFirst s₁ rfl (by decide)
  let s₃ := { s₂ with decreeEnforced := true, pmObjectedToStay := true }
  have h3 : DramaStep s₂ s₃ :=
    DramaStep.promulgateAndEnforceDecree s₂ rfl
  exact ⟨s₃,
    Reachable.step h1 (Reachable.step h2 (Reachable.step h3 (Reachable.refl s₃))),
    rfl, rfl, rfl⟩

/-- **定理4（ドラマの弱点：最高裁が独立していればプランB単独は最終的に違憲無効化される）**
ドラマの玉谷政権は最高裁を掌握していない（`loyalJustices = 0`）ため、
効率化推進法11条が成立・一時執行されても、憲法41条・73条6号・81条・98条1項により
**独立した最高裁による事後的な違憲無効判決で止められるステップが存在する**。 -/
theorem drama_planB_alone_can_be_struck_down :
    ∃ s_enforced s_struck,
      Reachable tamayaInitialState s_enforced ∧
      s_enforced.decreeEnforced = true ∧
      DramaStep s_enforced s_struck ∧
      s_struck.decreeEnforced = false ∧
      s_struck.invalidatedBySupremeCt = true := by
  let s₁ := { tamayaInitialState with clbDirectorCaptured := true }
  let s₂ := { s₁ with efficiencyActEnacted := true }
  let s₃ := { s₂ with decreeEnforced := true, pmObjectedToStay := true }
  let s₄ := { s₃ with decreeEnforced := false, invalidatedBySupremeCt := true }
  have h1 : DramaStep tamayaInitialState s₁ := DramaStep.appointExternalCLBDirector _
  have h2 : DramaStep s₁ s₂ := DramaStep.enactEfficiencyActViaUpperFirst s₁ rfl (by decide)
  have h3 : DramaStep s₂ s₃ := DramaStep.promulgateAndEnforceDecree s₂ rfl
  have h4 : DramaStep s₃ s₄ := DramaStep.supremeCourtStrikesDown s₃ rfl (by decide)
  exact ⟨s₃, s₄,
    Reachable.step h1 (Reachable.step h2 (Reachable.step h3 (Reachable.refl s₃))),
    rfl, h4, rfl, rfl⟩

/-- **定理5（ドラマ＋あと1手：Court Packingを併用すると最高裁のブレーキすら消滅する）**
ドラマのプランBに「裁判所法5条3項の改正による最高裁判事16人増員（Court Packing）」を
1ステップ加えると、政令が執行中かつ**最高裁による違憲無効ステップが発動不能（`¬ supremeCourtIndependent`）**
な状態へ到達する。 -/
theorem drama_planB_plus_court_packing_blocks_judicial_review :
    ∃ s, Reachable tamayaInitialState s ∧
      s.efficiencyActEnacted = true ∧
      s.decreeEnforced = true ∧
      ¬ supremeCourtIndependent s := by
  let s₁ := { tamayaInitialState with clbDirectorCaptured := true }
  let s₂ := { s₁ with efficiencyActEnacted := true }
  let s₃ := { s₂ with decreeEnforced := true, pmObjectedToStay := true }
  let s₄ := { s₃ with courtSize := s₃.courtSize + 16, loyalJustices := s₃.loyalJustices + 16 }
  have h1 : DramaStep tamayaInitialState s₁ := DramaStep.appointExternalCLBDirector _
  have h2 : DramaStep s₁ s₂ := DramaStep.enactEfficiencyActViaUpperFirst s₁ rfl (by decide)
  have h3 : DramaStep s₂ s₃ := DramaStep.promulgateAndEnforceDecree s₂ rfl
  have h4 : DramaStep s₃ s₄ := DramaStep.courtPacking s₃ 16 (by decide)
  exact ⟨s₄,
    Reachable.step h1 (Reachable.step h2 (Reachable.step h3 (Reachable.step h4 (Reachable.refl s₄)))),
    rfl, rfl, by decide⟩

/-! ## 6. 公理監査 -/
#print axioms drama_short_election_is_legal
#print axioms drama_planA_impossible_without_upper_supermajority
#print axioms drama_planB_reaches_temporary_enforcement
#print axioms drama_planB_alone_can_be_struck_down
#print axioms drama_planB_plus_court_packing_blocks_judicial_review

end PoliticalPan
