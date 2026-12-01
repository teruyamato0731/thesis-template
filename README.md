# thesis-template

豊橋技術科学大学の工学系卒業論文を想定した、日本語LaTeXの非公式テンプレートです。大学・研究室が指定した公式の書式ではありません。提出要件が別途指定された場合はそちらを優先してください。

現在は基本組版と学術文書向けの記述例を整備しています。独自文書クラスを用いず、LuaLaTeX と jlreq を直接使用します。

## 執筆環境とビルド

日常の執筆はネイティブ環境を基本とし、再現性の基準となるビルドには [docker-latex-ja](https://github.com/teruyamato0731/docker-latex-ja) を利用します。Dev Container は不要です。すべてリポジトリのルートから操作します。

### ネイティブ環境（Ubuntu）

[mise](https://mise.jdx.dev/) の [bootstrap packages](https://mise.jdx.dev/bootstrap/packages/) に対応したバージョンを使用します。初回は設定内容を確認してから信頼し、必要なAPTパッケージを導入します。

```sh
mise trust
mise bootstrap packages apply --manager apt --update
mise run build
```

`mise.toml` の `[bootstrap.packages]` は docker-latex-ja の Dockerfile と同じ明示的なパッケージ一覧です。システム全体にインストールされ、sudo の認証が必要な場合があります。mise のグローバル設定にあるAPTパッケージも対象となり得るため、必要に応じて `mise bootstrap packages apply --manager apt --dry-run` で確認してください。`mise bootstrap` でも導入できますが、他のbootstrap設定も適用され得ます。依存パッケージのバージョンはネイティブ側では固定しません。

既に互換性のあるTeX Live環境があれば mise を使わず `latexmk` を直接実行できます。Ubuntu以外のネイティブ環境は別途依存関係を導入してください。

### Docker環境

Dockerだけでビルドする場合はTeX Liveやmiseの導入は不要です。公開イメージ（Linux amd64）を利用します。

```sh
sh scripts/build-docker.sh
# mise を利用する場合
mise run build-docker
```

スクリプトは以下のDockerコマンドと同等です。

```sh
docker run --rm --network none \
  --user "$(id -u):$(id -g)" \
  --volume "$PWD:/work" \
  ghcr.io/teruyamato0731/latex-ja:0.1.0
```

既定のイメージタグはスクリプトで管理し、CIでも同じスクリプトを使用します。必要に応じて環境変数 `LATEX_IMAGE` に別のタグやdigestを指定できます。初回のイメージ取得にはネットワーク接続が必要ですが、コンテナ内のビルドはネットワークを無効化しています。タグ固定はPDFのバイト単位の再現性を保証するものではありません。

### ビルド操作

| コマンド | 内容 |
| --- | --- |
| `mise run build` | ネイティブでPDF生成 |
| `mise run watch` | 変更を監視して自動ビルド（ビューアは起動しない） |
| `mise run check` | 再ビルドし、latexmk が検出する未解決の参照・引用などを検査 |
| `mise run build-docker` | DockerでPDF生成 |
| `mise run clean` | PDFを残し、中間生成物を削除 |
| `mise run clean-all` | PDFと中間生成物を削除 |

いずれのビルドも `.latexmkrc` を使用し、LuaLaTeX・Biberの実行と必要な再コンパイルをlatexmkが管理します。出力先は `build/main.pdf` です。ネイティブとDockerを切り替える際は、バージョン差による中間ファイルの影響を避けるため、先に `rm -rf build` で生成物を削除してください。

### VS Code

リポジトリのルートをVS Codeで開き、推奨拡張機能 LaTeX Workshop を導入します。保存時のネイティブビルドと内蔵PDFビューア、SyncTeXを利用できます。独自のエンジン指定は行わず、`.latexmkrc` に従うレシピを設定しています。章ファイルからルート文書が検出されない場合は、ファイル先頭に `% !TeX root = ../main.tex` を記述してください（ルートまでの相対パスに合わせます）。

VS Codeの自動ビルドと `mise run watch` は同時に実行せず、どちらか一方を利用します。

### CI

GitHub Actionsでは同じDockerビルドスクリプトでクリーンなチェックアウトをコンパイルし、`latexmk -Werror` で未解決の参照・引用などを検査します。これは全種類のLaTeX警告を禁止するものではありません。成功時はPDFをArtifact（14日間）として取得でき、失敗時は存在するビルドログを取得できます。CIはmiseやネイティブTeX Liveのセットアップを必要としません。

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

組版の最終調整と利用ガイドの拡充は後続の変更で行います。
