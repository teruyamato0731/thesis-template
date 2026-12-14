# 論文執筆ガイド

[READMEに戻る](../README.md)

## 編集するファイル

- `metadata.tex`: 題目、氏名、学籍番号、提出年度など（題目・氏名はPDFメタデータにも反映）
- `main.tex`: 文書クラス、版面、章の順序
- `preamble.tex`: フォント、ページスタイル、パッケージ設定
- `references.bib`: 参考文献データ
- `frontmatter/`: 表紙、日本語概要、英語Abstract
- `chapters/`: 本文
- `backmatter/`: 謝辞、付録

A4・片面・一段組、欧文12pt・和文11pt、40字詰め、22ptの行送りを暫定の基準としています。章構成と表紙の情報は研究内容・提出要件に合わせて変更してください。

## 学術文書の記述例

| 用途 | パッケージ | 記述例 |
| --- | --- | --- |
| 数式・行列・単位 | mathtools, bm, siunitx | `chapters/method.tex` |
| 疑似コード | algorithm, algpseudocode | `chapters/method.tex` |
| PDF図・部分図 | graphicx, subcaption | `chapters/experiments.tex` |
| 表・数値列 | booktabs, tabularx, siunitx | `chapters/experiments.tex` |
| 複数ページの表 | longtable | `backmatter/appendix.tex` |
| 文献引用 | biblatex, Biber | `chapters/introduction.tex`, `references.bib` |
| 相互参照・リンク | hyperref, pxjahyper, cleveref, xurl | 各章 |

サンプル画像は TeX Live に含まれる `example-image-a.pdf` と `example-image-b.pdf` を利用しています。実際の論文では自分の研究図（例えば `figures/plot.pdf`）へ差し替えます。図表の数値は架空の例です。

- 直立太字の欧文ベクトルは `\mathbf{x}` などを使用します。ギリシャ文字や斜体の数式記号を太字にする場合は `\bm{\alpha}`、`\bm{x}` などを使用します（旧LuaLaTeX版の `\symbf` は使用しません）。
- 数式番号は `\eqref{eq:...}`、章番号は `\ref{ch:...}`、図・表・アルゴリズムの単一参照は `\cref{fig:...}` などを利用します。
- 図・表には内容を説明するキャプションと一意なラベルを付け、本文から参照します。原則として図のキャプションは下、表は上に配置します。
- 単位は `\qty` と `\unit`、数値列の桁揃えは `siunitx` の `S` 列を使用します。
- 文献は `references.bib` に登録して `\cite{key}` で引用します。引用順の番号方式とし、参考文献は目次に含めます。

## 執筆時の注意

本文は「，」「．」とである調を基本とし、用語・数式記号は論文全体で統一します。図は可能であればベクターPDFを利用し、解像度や読みやすさを確認します。引用・参照ラベルは一意にし、図表の配置はLaTeXの浮動体処理を基本とします。図だけが次ページに移動する場合は、文章や図の寸法、配置指定を個別に調整します。

長い題目は表紙の幅内で折り返されます。最終提出前には実際の題目、所属、年度、本文、図表を使ってPDF全体を確認してください。表紙の「年度」は `metadata.tex` に数値として指定します。

### 既知の組版警告

- `caption` は jlreq を既知の文書クラスとして認識しない場合があります。サンプルの図表と部分図の表示を確認し、キャプションのラベル後の空白は明示的に指定しています。
- `latexmk -Werror` は未解決の参照・引用等を検査しますが、一般のパッケージ警告や版面のはみ出しすべてを検査するものではありません。提出前に `build/main.log` とPDFを確認してください。
