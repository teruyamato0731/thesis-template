# 執筆環境・ビルドガイド

[READMEに戻る](../README.md)

日常の執筆はネイティブ環境を基本とし、再現性の基準となるビルドには [docker-latex-ja](https://github.com/teruyamato0731/docker-latex-ja) を利用します。Dev Containerも選択できます。すべてリポジトリのルートから操作します。

### ネイティブ環境（Ubuntu）

[mise](https://mise.jdx.dev/) の [bootstrap packages](https://mise.jdx.dev/bootstrap/packages/) に対応したバージョンを使用します。初回は設定内容を確認してから信頼し、必要なAPTパッケージを導入します。

```sh
mise trust
mise bootstrap
mise run build
```

`mise.toml` の `[bootstrap.packages]` は docker-latex-ja v0.5.0 のビルド用パッケージ一覧（Popplerを含む）に、執筆時の整形に使用する `texlive-extra-utils`（latexindent）を追加したものです。システム全体にインストールされ、sudo の認証が必要な場合があります。依存パッケージのバージョンはネイティブ側では固定しません。

mise のグローバル設定などに別のbootstrap設定がある場合、`mise bootstrap` はそれらも適用することがあります。APTパッケージの導入に限定したい場合は、代わりに次を実行します。

```sh
mise bootstrap packages apply --manager apt --update
```

この場合もグローバル設定のAPTパッケージは対象となり得ます。必要に応じて `mise bootstrap packages apply --manager apt --dry-run` で適用内容を確認してください。

既に互換性のあるTeX Live環境があれば mise を使わず `latexmk` を直接実行できます。Ubuntu以外のネイティブ環境は別途依存関係を導入してください。

### Docker環境

Dockerだけでビルドする場合はTeX Liveやmiseの導入は不要です。docker-latex-ja v0.5.0の公開イメージ（Linux amd64・arm64）を利用します。Dockerはマルチプラットフォームイメージから実行環境に合うプラットフォームを自動選択します。Apple SiliconではDocker Desktopを利用でき、通常は `--platform` の指定やAMD64エミュレーションが不要です。旧docker-latex-ja v0.4.0以前のイメージはAMD64専用です。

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
  ghcr.io/teruyamato0731/latex-ja:0.5.0
```

ローカルDockerビルドの既定のイメージタグはスクリプトで管理します。CIでは同じイメージバージョンを既定とするComposite Actionを使用します。必要に応じて環境変数 `LATEX_IMAGE` に別のタグやdigestを指定できます。初回のイメージ取得にはネットワーク接続が必要ですが、コンテナ内のビルドはネットワークを無効化しています。タグ固定はPDFのバイト単位の再現性を保証するものではありません。

### Dev Container環境

Docker、VS Code、[Dev Containers拡張機能](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) をホストに用意します。付属の [devcontainer.json](../.devcontainer/devcontainer.json) は公開済みの `ghcr.io/teruyamato0731/latex-ja:0.5.0-devcontainer`（Linux amd64・arm64）を参照します。Apple SiliconでもDockerがネイティブARM64イメージを選択します。

リポジトリをVS Codeで開き、**Dev Containers: Reopen in Container** を実行します。イメージにはTeX Live、latexmk、latexindent、Gitなどが含まれ、メタデータからLaTeX Workshopの導入とubuntuユーザーの設定が行われます。拡張機能の取得にはネットワーク接続が必要です。コンテナ内でmiseやAPTによるセットアップは不要です。

LaTeX Workshopでビルドするか、コンテナ内のターミナルで次を実行します。

```sh
latexmk
```

`.vscode/settings.json` の設定はネイティブ環境と共通です。必要に応じて推奨拡張機能のEditorConfigも導入できます。イメージ変更後は **Dev Containers: Rebuild Container** を実行してください。拡張機能が自動導入されない場合は [docker-latex-jaのDev Containerガイド](https://github.com/teruyamato0731/docker-latex-ja/blob/v0.5.0/docs/devcontainer.md) を参照してください。

v0.5.0への更新時に、LinuxのネイティブAMD64・ARM64ランナーでDev Container CLIによる起動・ビルドを検証しました。Mac実機でのVS Code GUI（拡張機能の導入、PDFプレビュー、SyncTeXなど）は未検証です。

Dockerによる単発ビルド用スクリプトとmiseのbootstrapはホスト側で利用するものであり、Dev Container内で再度Dockerを起動する必要はありません。

### ビルド操作

| コマンド | 内容 |
| --- | --- |
| `mise run build` | ネイティブでPDF生成 |
| `mise run watch` | 変更を監視して自動ビルド（ビューアは起動しない） |
| `mise run check` | 再ビルドし、latexmk が検出する未解決の参照・引用などを検査 |
| `mise run build-docker` | DockerでPDF生成 |
| `mise run clean` | PDFを残し、中間生成物を削除 |
| `mise run clean-all` | PDFと中間生成物を削除 |

いずれのビルドも `.latexmkrc` を使用し、upLaTeX・dvipdfmx・Biberの実行と必要な再コンパイルをlatexmkが管理します。出力先は `build/main.pdf` です。旧LuaLaTeX版から移行する際やネイティブ・Docker・Dev Containerを切り替える際は、バージョン差による中間ファイルの影響を避けるため、先に `rm -rf build` で生成物を削除してください。

### ビルド時間

upLaTeXはDVIを生成し、dvipdfmxがPDFへ変換します。目次・相互参照・参考文献のためにupLaTeXやBiberが複数回実行されることがあります。旧LuaLaTeX版で必要だったluaotfloadのフォントキャッシュ生成は不要です。Dockerの起動・初回イメージ取得時間はTeXの処理時間と区別してください。

通常の `latexmk` は依存関係を追跡し、変更がなければコンパイルを省略します。通常の編集で `build/` を削除したり、毎回 `mise run check`（強制再ビルド）を実行したりする必要はありません。

処理時間を切り分ける場合は次を実行します。

```sh
time latexmk -time
# 何も変更せずに再実行（変更なしの場合の確認）
time latexmk -time
# 本文を1か所変更して再実行（通常の編集時の確認）
time latexmk -time
```

`-time` はlatexmkの処理時間を表示します。Docker側を測定する場合は `time sh scripts/build-docker.sh latexmk -time` を使用できます。初回のイメージ取得時間も含まれる場合があるため区別してください。環境の切替時にはクリーンビルドを行います。

### PDFの確認

ネイティブ環境またはDev Container内で、次のコマンドを実行できます。Dockerの場合は各コマンドの前に `sh scripts/build-docker.sh` を付けます。

```sh
pdfinfo build/main.pdf
pdffonts build/main.pdf
pdftotext build/main.pdf -
```

フォント一覧の `emb` 列がすべて `yes` であること、原ノ味の使用、日本語の抽出結果を確認してください。PDFの見た目は別途確認します。

### VS Code

リポジトリのルートをVS Codeで開き、推奨拡張機能 LaTeX Workshop を導入します。保存時のビルドと内蔵PDFビューア、SyncTeXを利用できます。ネイティブ・Dev Containerで同じプロジェクト設定を使用します。独自のエンジン指定は行わず、`.latexmkrc` に従うレシピを設定しています。章ファイルからルート文書が検出されない場合は、ファイル先頭に `% !TeX root = ../main.tex` を記述してください（ルートまでの相対パスに合わせます）。

VS Codeの自動ビルドと `mise run watch` は同時に実行せず、どちらか一方を利用します。

### CI

GitHub Actionsでは [docker-latex-jaのComposite Action](https://github.com/teruyamato0731/docker-latex-ja/blob/v0.5.0/docs/action.md) を `teruyamato0731/docker-latex-ja@v0.5.0` に固定して使用します。既定のイメージは `ghcr.io/teruyamato0731/latex-ja:0.5.0` です。クリーンなチェックアウトを `.latexmkrc` に従ってコンパイルし、`latexmk -Werror` で未解決の参照・引用などを検査します。これは全種類のLaTeX警告を禁止するものではありません。`test -s build/main.pdf` でPDFが空でないこと、`pdffonts` で一覧に含まれる全フォントが埋め込まれていることも確認します。フォント名や抽出する本文は利用者ごとに異なるため、CIでは固定しません。成功時はPDFをArtifact（14日間）として取得でき、失敗時は存在するビルドログを取得できます。通常CIはAMD64で実行し、miseやネイティブTeX Liveのセットアップを必要としません。

### リリース時のサンプルPDF添付（メンテナー向け）

[Releases](https://github.com/teruyamato0731/thesis-template/releases) には、リリースタグと同一コミットの成功済みmain CIが生成したサンプルPDFを添付します。通常CIはAMD64で実行し、配布するサンプルPDFはその原本を使用します。ARM64の追加検証用Artifactや別コミットのPDFで代用しません。

タグとCIのコミットSHAが一致し、CI全体が成功していることを確認してから、Artifact `thesis` を有効期限（14日間）内に取得します。リポジトリ内の出力名は `build/main.pdf` のままとし、Release Assetのみ `thesis-template-vMAJOR.MINOR.PATCH.pdf` に変更します。

GitHub CLIを使用する場合は、リポジトリのルートで `tag` と `run_id` を対象のタグ・成功済みmain CIのrun IDに設定します。

```sh
test "$(git rev-parse "$tag^{commit}")" = "$(gh run view "$run_id" --json headSha --jq .headSha)"
test "$(gh run view "$run_id" --json conclusion,headBranch,event --jq '[.conclusion,.headBranch,.event] | join(":")')" = "success:main:push"
work="$(mktemp -d)"
gh run download "$run_id" --name thesis --dir "$work"
cp "$work/main.pdf" "$work/thesis-template-$tag.pdf"
gh release upload "$tag" "$work/thesis-template-$tag.pdf"
gh release download "$tag" --pattern "thesis-template-$tag.pdf" --dir "$work/verified"
cmp "$work/main.pdf" "$work/verified/thesis-template-$tag.pdf"
rm -rf -- "$work"
```

上記はRelease作成後に添付する例です。Release作成画面で改名済みPDFを添付しても構いません。実行はエラー時に停止するシェル（例：`sh -e`）で行い、照合が失敗した場合は原因を確認してください。既存のAssetを上書きしたり、欠落した原本を再ビルドで補ったりしないでください。
