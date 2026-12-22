# Lunar Trails

マウス＋6 キー（S D F / J K L）で遊ぶ音楽ゲーム。Unity で作っています。対応 OS は Windows と Linux（macOS は後回し）。

## はじめての人へ

自分の PC で開発を始める手順は **[docs/SETUP.md](docs/SETUP.md)** にまとめています。

かんたんに書くと次の 4 つです。

1. Git と Git LFS を入れる
2. Unity Hub を入れ、Unity **6000.0.62f1** を入れる（バージョンは必ずそろえる）
3. このリポジトリをクローンする（`git lfs install` を先に）
4. Unity Hub の「Add」でクローンしたフォルダを開く

## 資料

| ファイル | 中身 |
| --- | --- |
| [docs/SETUP.md](docs/SETUP.md) | 開発環境の作り方（Windows / Linux） |
| [docs/game-flow.md](docs/game-flow.md) | 画面の流れ（タイトル→選曲→プレイ→リザルト）とシーンの組み立て方 |
| [docs/ipad-controller.md](docs/ipad-controller.md) | iPad を原寸のコントローラーにして遊ぶ方法 |
| [docs/chart-format.md](docs/chart-format.md) | 譜面ファイルの形式（JSON）と Ched（.sus）からの取り込み |
| [docs/chart-editor-web.md](docs/chart-editor-web.md) | 譜面エディタのブラウザ版の使い方と公開のしかた |

## フォルダの中身

| 場所 | 中身 |
| --- | --- |
| `Assets/LunarTrails/Scripts/Core` | ゲームの中身（判定・譜面・スコアなど）。Unity に依存しない部分 |
| `Assets/LunarTrails/Scripts/Runtime` | Unity 上で動かす部分（入力・音・画面） |
| `Assets/LunarTrails/Scripts/Editor` | Unity エディタ用（.sus の取り込みなど） |
| `Assets/LunarTrails/Tests/EditMode` | テスト |
| `Assets/LunarTrails/Charts` | サンプル譜面 |
