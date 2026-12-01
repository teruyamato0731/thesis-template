# thesis-template

豊橋技術科学大学の工学系卒業論文を想定した、日本語LaTeXの非公式テンプレートです。大学・研究室が指定した公式の書式ではありません。提出要件が別途指定された場合はそちらを優先してください。

現在は基本組版の開発段階です。独自文書クラスを用いず、LuaLaTeX と jlreq を直接使用します。

## ビルド

LuaLaTeX、jlreq、latexmk、Latin Modern、Noto Serif/Sans CJK JP が利用可能な環境で、リポジトリのルートから実行します。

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
- `preamble.tex`: フォント、ページスタイル
- `frontmatter/`: 表紙、日本語概要、英語Abstract
- `chapters/`: 本文
- `backmatter/`: 謝辞、付録

A4・片面・一段組、欧文12pt・和文11pt、40字詰め、22ptの行送りを暫定の基準としています。章構成と表紙の情報は研究内容・提出要件に合わせて変更してください。

## 今後の整備

数式・図表・参考文献の記述例、mise bootstrap、VS Code、Dockerビルドの自動化、CI、組版の最終調整は後続の変更で追加します。
