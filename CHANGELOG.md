# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-12

### Added
- **日本国憲法・現行法令の「ゲーデルの抜け穴」形式証明**（`JpConstitutionLoophole/JapaneseConstitutionLoophole.lean`、全5定理）
  - `godel_loophole_direct_from_supermajority`: 衆参2/3から2ステップ（憲法96条自己改変→独裁憲法制定）で憲法上の独裁に到達可能であることを証明
  - `bootstrap_dictatorship_from_simple_majority`: 衆参単純過半数（50%+1）・最高裁独立の通常政権から4ステップ（Court Packing → 選挙法改正 → 憲法96条自己改変 → 独裁憲法制定）で独裁に到達可能であることを証明
  - `soft_dictatorship_without_amendment`: 憲法改正なしで単純過半数から2ステップ（Court Packing → 包括的政令委任法）により実質的独裁へ到達可能であることを証明
  - `eternity_clause_prevents_constitutional_dictatorship`: ドイツ基本法79条3項相当の明文「永遠条項」を付与した場合、帰納法により憲法上の独裁が絶対に到達不能になることを対比証明
  - `art56_one_sixth_passage`: 憲法56条1項・2項のもと衆議院（定数465）で78人（約16.8%）の賛成により通常法律が可決され得る算術的証明
- **ドラマ『ポリティカルパン』（第8〜9話）権力掌握スキームの現行法検証**（`JpConstitutionLoophole/PoliticalPanVerification.lean`、全5定理）
  - `drama_short_election_is_legal`: 解散から13日間の超短期総選挙の合法性を証明
  - `drama_planA_impossible_without_upper_supermajority`: 参院が過半数止まりの場合、プランA（憲法73条改正）が憲法96条1項により実行不能であることを証明
  - `drama_planB_reaches_temporary_enforcement`: プランB（内閣法制局長官外部登用 → 効率化推進法11条の参議院先議・成立 → 憲法停止政令の発令＆行政事件訴訟法25条・27条）が成立・一時執行まで到達可能であることを証明
  - `drama_planB_alone_can_be_struck_down`: 最高裁が独立していれば、プランB単独は最終的に違憲無効化されることを証明
  - `drama_planB_plus_court_packing_blocks_judicial_review`: プランBに最高裁判事増員（Court Packing）を1手加えることで最高裁のブレーキが消滅することを証明
- **Lean 4 プロジェクト構成および完全性検証**
  - Lean `v4.36.0`（`lean-toolchain`）・`lakefile.toml`・ルートモジュール `JpConstitutionLoophole.lean`
  - 全10定理について `sorry` なし・依存公理ゼロ（`#print axioms` による公理監査済み）
  - e-Gov 法令 API v2 準拠の実在法令 ID・法令番号レジストリ（2026年12月10日施行版参照）
- **OSS ドキュメント整備**
  - `README.md`（バッジ・非専門家向け結論・4ステップ全体像・定理一覧・検証手順・謝辞）
  - `CONTRIBUTING.md`（コントリビューションガイドライン）
  - `CHANGELOG.md`（本ファイル）
  - `LICENSE`（MIT License）

[0.1.0]: https://github.com/Itaru372/jp-constitution-loophole-lean/releases/tag/v0.1.0
