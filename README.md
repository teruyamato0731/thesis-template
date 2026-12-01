# thesis-template

豊橋技術科学大学の工学系卒業論文を想定した、日本語LaTeXの非公式テンプレートです。大学・研究室が指定した公式の書式ではありません。提出要件が別途指定された場合はそちらを優先してください。

現在は基本組版と学術文書向けの記述例を整備しています。独自文書クラスを用いず、LuaLaTeX と jlreq を直接使用します。

## ビルド

LuaLaTeX、jlreq、latexmk、Biber、Latin Modern、Noto Serif/Sans CJK JP、および `preamble.tex` に記載のパッケージが利用可能な環境で、リポジトリのルートから実行します。APTの依存パッケージは [docker-latex-ja の Dockerfile](https://github.com/teruyamato0731/docker-latex-ja/blob/main/Dockerfile) を参照してください。latexmk は必要な Biber の実行と再コンパイルも行います。

```sh
latexmk
```

または [docker-latex-ja](https://github.com/teruyamato0731/docker-latex-ja) の公開イメージを利用できます（Linux amd64）。

```sh
docker run --rm --network none \
  --user "$(id -u):$(id -g)" \
  --volume "$PWD:/work" \
  ghcr.io/teruyamato0731/latex-ja:0.1.0
```

出力先は `build/main.pdf` です。中間ファイルを削除するには `latexmk -c`、PDFも削除するには `latexmk -C` を実行します。

## 編集するファイル

- `metadata.tex`: 題目、氏名、学籍番号、提出年など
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
| 数式・行列・単位 | mathtools, unicode-math, siunitx | `chapters/method.tex` |
| 疑似コード | algorithm, algpseudocode | `chapters/method.tex` |
| PDF図・部分図 | graphicx, subcaption | `chapters/experiments.tex` |
| 表・数値列 | booktabs, tabularx, siunitx | `chapters/experiments.tex` |
| 複数ページの表 | longtable | `backmatter/appendix.tex` |
| 文献引用 | biblatex, Biber | `chapters/introduction.tex`, `references.bib` |
| 相互参照・リンク | hyperref, cleveref, xurl | 各章 |

サンプル画像は TeX Live に含まれる `example-image-a.pdf` と `example-image-b.pdf` を利用しています。実際の論文では自分の研究図（例えば `figures/plot.pdf`）へ差し替えます。図表の数値は架空の例です。

- 数式番号は `\eqref{eq:...}`、章番号は `\ref{ch:...}`、図・表・アルゴリズムの単一参照は `\cref{fig:...}` などを利用します。
- 図・表には内容を説明するキャプションと一意なラベルを付け、本文から参照します。原則として図のキャプションは下、表は上に配置します。
- 単位は `\qty` と `\unit`、数値列の桁揃えは `siunitx` の `S` 列を使用します。
- 文献は `references.bib` に登録して `\cite{key}` で引用します。引用順の番号方式とし、参考文献は目次に含めます。

## 今後の整備

mise bootstrap、VS Code、Dockerビルドの自動化、CI、組版の最終調整は後続の変更で追加します。
