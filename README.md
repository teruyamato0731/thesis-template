# thesis-template

豊橋技術科学大学の工学系卒業論文を想定した、日本語LaTeXの非公式テンプレートです。大学・研究室の公式書式ではありません。提出要件が別途指定された場合はそちらを優先してください。

独自文書クラスを用いず、upLaTeX・dvipdfmx と jlreq を直接使用します。和文フォントには原ノ味を採用し、欧文・数式にはLatin Modernを使用します。本文・数式・図表・参考文献の記述例と、ネイティブ・Docker・Dev Containerによる執筆・ビルド環境を用意しています。

[Releases（サンプルPDF）](https://github.com/teruyamato0731/thesis-template/releases) から、各リリースのCIで生成したサンプルPDFを取得できます。

## 利用開始

GitHubの **Use this template** から論文用リポジトリを作成し、`metadata.tex` と各章を編集します。研究内容や個人情報を含む卒論は、公開方針を確認するまでは非公開で管理してください。

サンプルの文章・図表・文献は自分の論文の内容に置き換えてください。

## クイックスタート

執筆・ビルド環境は次のいずれかを選択できます。すべて同じ `.latexmkrc` を使用し、PDFの出力先は `build/main.pdf` です。

### ネイティブ環境（Ubuntu）

日常の執筆にはネイティブ環境を推奨します。[mise](https://mise.jdx.dev/) のbootstrap packagesに対応したバージョンを使用し、設定内容を確認した上で実行します。

```sh
mise trust
mise bootstrap
mise run build
```

互換性のあるTeX Live環境が既にあれば `latexmk` を直接実行できます。VS Codeでは推奨拡張機能のLaTeX Workshopを導入してください。

### Docker

TeX Liveやmiseをホストに導入せずにPDFを生成できます。

```sh
sh scripts/build-docker.sh
```

[docker-latex-ja](https://github.com/teruyamato0731/docker-latex-ja) の `0.5.0`（Linux amd64・arm64）を利用します。Dockerが実行環境に合うプラットフォームを自動選択するため、Apple Silicon（Docker Desktop）でもAMD64エミュレーションは不要です。GitHub Actionsでは同じバージョンの [Composite Action](https://github.com/teruyamato0731/docker-latex-ja/blob/v0.5.0/docs/action.md) を使用します。

### VS Code Dev Containers

Docker、VS Code、[Dev Containers拡張機能](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) をホストに用意します。

リポジトリをVS Codeで開き、**Dev Containers: Reopen in Container** を実行します。付属の `.devcontainer/devcontainer.json` が `latex-ja:0.5.0-devcontainer` を利用し、LaTeX Workshopの導入もイメージのメタデータで設定されます。

LaTeX Workshopでビルド・PDFプレビューを行うか、コンテナ内で `latexmk` を実行してください。コンテナ内でmiseのbootstrapを実行する必要はありません。Apple SiliconでもネイティブARM64イメージを利用できますが、Mac実機でのVS Code GUI操作は未検証です。

## 編集するファイル

- `metadata.tex`: 題目、氏名、学籍番号、提出年度など
- `main.tex`: 文書クラス、版面、章の順序
- `preamble.tex`: フォント、ページスタイル、パッケージ設定
- `references.bib`: 参考文献データ
- `frontmatter/`: 表紙、日本語概要、英語Abstract
- `chapters/`: 本文
- `backmatter/`: 謝辞、付録

## ドキュメント

- [執筆環境・ビルドガイド](docs/environment.md): ネイティブ、Docker、Dev Container、VS Code、CI、ビルド時間
- [論文執筆ガイド](docs/writing.md): 章構成、組版、数式・図表・文献の例、提出前の注意事項

## ライセンス

テンプレート自体は [MIT License](LICENSE) です。このライセンスは利用者の卒論本文・研究成果の公開やライセンスを決めるものではありません。
