# jp-constitution-loophole-lean

日本国憲法および現行関連法令（2026年12月10日施行版・e-Gov法令API v2 参照）の文言に基づく形式体系において、「合法的な手続の連鎖で独裁状態へ到達し得る構造的抜け穴（ゲーデルの抜け穴／Gödel's Loophole 等）」およびドラマ『ポリティカルパン』（第8〜9話）で描かれた権力掌握スキームの法的可否を **Lean 4** で機械検証したリポジトリです。

※ すべての定理は **`sorry` なし・追加公理ゼロ（`does not depend on any axioms`）** で Lean 4.36.0 カーネルにより検証されています。
※ ドラマの文字起こし本文などの著作物テキストは一切含んでいません。

## 収録モジュールと証明済み定理

### 1. `JpConstitutionLoophole/JapaneseConstitutionLoophole.lean`
現行の日本国憲法・国民投票法・裁判所法・公職選挙法・国会法に基づく状態遷移モデル（5定理）：

| 定理名 | 内容 | 主な根拠条文 |
| :--- | :--- | :--- |
| `godel_loophole_direct_from_supermajority` | 衆参2/3から2ステップ（96条自己改変→独裁憲法制定）で憲法上の独裁に到達 | 憲法96条1項・国民投票法98条2項・126条1項（最低投票率なし） |
| `bootstrap_dictatorship_from_simple_majority` | 衆参単純過半数（233/465, 125/248）・最高裁忠誠派0人の通常政権から4ステップで独裁に到達 | 憲法79条1項・裁判所法5条3項・41条1項・憲法43条・47条・81条・96条 |
| `soft_dictatorship_without_amendment` | 憲法を一文字も改正せず、単純過半数から2ステップで実質的独裁に到達 | 裁判所法5条3項・憲法73条6号・79条1項・81条 |
| `eternity_clause_prevents_constitutional_dictatorship` | ドイツ基本法79条3項相当の「永遠条項」を明文で入れた場合、憲法上の独裁には絶対に到達不能 | 帰納法による不変条件保存の対比証明 |
| `art56_one_sixth_passage` | 衆議院（定数465）で78人（約16.8%）の賛成で通常法律が可決され得る算術証明 | 憲法56条1項・2項 |

### 2. `JpConstitutionLoophole/PoliticalPanVerification.lean`
ドラマ『ポリティカルパン』（第8〜9話）の権力掌握スキーム（超短期解散・プランA頓挫・内閣法制局長官外部登用・効率化推進法11条の参議院先議・政令発令と執行不停止）の現行日本法における検証（5定理）：

| 定理名 | 内容 | 主な根拠条文 |
| :--- | :--- | :--- |
| `drama_short_election_is_legal` | 解散から13日間の超短期総選挙は現行法上合法 | 憲法54条1項・公職選挙法31条3項・4項 |
| `drama_planA_impossible_without_upper_supermajority` | 衆院2/3でも参院が過半数止まりならプランA（憲法73条改正）は実行不能 | 憲法96条1項 |
| `drama_planB_reaches_temporary_enforcement` | プランB（内閣法制局長官外部登用→効率化推進法11条→憲法停止政令）は成立・一時執行まで到達可能 | 内閣法制局設置法2条1項・憲法59条・60条・行政事件訴訟法25条・27条 |
| `drama_planB_alone_can_be_struck_down` | 最高裁が独立していれば、プランB単独は最終的に違憲無効化される | 憲法41条・73条6号・81条・98条1項 |
| `drama_planB_plus_court_packing_blocks_judicial_review` | プランBに最高裁判事増員（Court Packing）を1手足すと最高裁のブレーキも消滅 | 裁判所法5条3項・憲法79条1項 |

## 検証方法（ローカル実行）

Lean 4（v4.36.0）がインストールされた環境で以下を実行します：

```bash
lake build
```

または個別に型検査と公理監査（`#print axioms`）を実行できます：

```bash
lean JpConstitutionLoophole/JapaneseConstitutionLoophole.lean
lean JpConstitutionLoophole/PoliticalPanVerification.lean
```

## 注意事項・謝辞

- 本リポジトリの証明は「条文の明文にない制約は置かない」文言主義・形式モデル上の結果であり、日本の憲法学の通説である「改正限界説」とは立場を異にします（改正限界説／永遠条項を採用した場合の到達不能性は `eternity_clause_prevents_constitutional_dictatorship` として対比証明しています）。
- 法令メタデータ管理（e-Gov 法令 ID・法令番号の紐づけ）の設計パターンは既存の日本法令 Lean 4 OSS である [conao3/lean-ritsuryo](https://github.com/conao3/lean-ritsuryo)（Apache-2.0 License）を参考にしています。
