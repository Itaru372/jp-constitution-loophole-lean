# Contributing to jp-constitution-loophole-lean

`jp-constitution-loophole-lean` への貢献に関心をお寄せいただきありがとうございます。Issue の起票や Pull Request の作成にあたっては、以下のガイドラインを遵守してください。

## 必須ガイドライン

### 1. 実在の条文番号と e-Gov 法令 ID を明記する
- 状態遷移モデルや定理で根拠とする日本の法令・条文は、必ず**実在の条文番号**および [e-Gov 法令検索](https://laws.e-gov.go.jp/)（e-Gov 法令 API v2）の**法令 ID・法令番号**を明記してください。
- 新たな法令を参照する場合は、各モジュール先頭の参照法令レジストリ（`referencedLaws` / `statutes`）に登録し、該当ステップの doc-comment に具体的な条・項・号を記載してください。

### 2. `sorry` および追加公理（`axiom`）の禁止
- すべての定理は Lean 4 の標準カーネル上で完結する厳密な証明とし、**`sorry` の使用およびカスタム `axiom` の追加を禁止**します。
- 新規・変更した定理には必ずファイル末尾に `#print axioms <theorem_name>` を追加し、すべての定理が `does not depend on any axioms`（依存公理ゼロ）であることを確認してください。

### 3. ドラマ等の著作物テキストを含めない
- ドラマの台詞・脚本・文字起こし本文、書籍や記事の転載など、**第三者の著作物テキストは一切含めない**でください。
- フィクション作品や報道事例の法的可否を検証する場合も、抽象化された状態遷移モデル・手続構造・実在条文への参照のみを記述してください。

### 4. ローカル検証（`lake build`）を実行する
Pull Request を作成する前に、`lean-toolchain` で指定された Lean 4（`v4.36.0`）環境で以下を実行し、エラーや意図しない警告がないことを確認してください。

```bash
lake build
lean JpConstitutionLoophole/JapaneseConstitutionLoophole.lean
lean JpConstitutionLoophole/PoliticalPanVerification.lean
```

`lean` 実行時の出力で、すべての `#print axioms` が `does not depend on any axioms` と表示されることを確認してください。

## 貢献の手順

1. リポジトリをフォークし、`main` ブランチから作業用ブランチを作成します。
2. 変更を加え、上記のガイドライン（条文・e-Gov ID 明記、`sorry`・公理ゼロ、著作物非含有、`lake build` 通過）を確認します。
3. 変更内容と検証結果を簡潔にまとめた Pull Request を作成してください。
