# arc-runner

自前の ARC ランナー（p720 の CI 用 VM の scale set）が使うランナーのイメージ `ghcr.io/matsubo/arc-runner`。

標準の `ghcr.io/actions/actions-runner:latest` に、GitHub-hosted には入っているのに標準のイメージには無いものを足している。

| パッケージ | 無いと |
|---|---|
| `gh` | `gh: command not found`（自動マージ・ラベル付け・issue の手順） |
| `build-essential` | native extension の gem（json・racc など）が入らない |
| `libatomic1` | `actions/setup-node` の node が exit 127 で止まる |

Node.js 26 (including npm and npx) and Bun 1.4.2 are preinstalled but not on
`PATH`. Jobs can opt in by adding `/opt/node/bin` and `/opt/bun/bin` to
`GITHUB_PATH` after checking their project versions. Other jobs keep their
existing tool selection.

## 作り直し

`.github/workflows/build.yml` が毎日 03:17 JST に、標準のイメージの最新から作り直して push する。main への push と手動の実行でも作る。
タグは `latest` と `<ランナーの版>-<YYYYMMDD>`（例 `2.338.2-20261127`）。

ARC のランナーは自分では更新しない。GitHub は、新しいランナーの版が出てから 30 日たっても古い版のランナーにはジョブを回さない。
このワークフローが失敗し続けると、このイメージを使うランナーの CI が 1 か月以内に全部止まる。

public のリポジトリなので、GitHub は 60 日コミットなどの動きが無いと schedule を止める。
このリポジトリはほとんど変わらないので、ワークフローの `keepalive` ジョブが毎回ワークフローを enable し直し、60 日を数え直させている。
このジョブが失敗し続けると、2 か月後に毎日のビルドが黙って止まる。

## 切り戻し

使う側（ARC の値）の `image:` を `ghcr.io/actions/actions-runner:latest` に戻す。前の日のイメージに戻すなら日付のタグを指定する。
