# 譜面エディタのブラウザ版

試作の譜面エディタ（`ChartEditor`）を、Unity の WebGL でブラウザ用に書き出したものです。Unity を入れていない人も、Windows・Linux・Mac のブラウザ（Chrome / Edge / Firefox）で譜面を作って試しプレイできます。

中身はゲームと同じコードなので、試しプレイの判定は本番と同じです。ただしブラウザは音が少し遅れて出ることがあるので、細かいタイミングの確認は Unity 上か単体アプリで行ってください。

## 使い方

1. 公開ページ（下の「公開のしかた」で作るページ）を開く
2. 「音声を開く」で曲（.wav / .ogg / .mp3）を、「譜面を開く」で譜面（.json / .sus）を開く。ファイルを画面にドロップしても開けます
3. 編集の操作は Unity 上のエディタと同じです（画面左に説明があります）
4. **P で今の位置（判定ラインの位置）から試しプレイ**、Shift+P で最初から。Esc で編集に戻り、R でやり直し
5. 「保存してダウンロード」（Ctrl+S）で JSON がダウンロードされます。それを `Assets/LunarTrails/Charts/` に入れるか、プログラマに渡してください

注意：

- 保存はダウンロードだけです。ブラウザの中には残りません。未保存のままタブを閉じようとすると確認が出ます
- 曲 ID などの入力欄では日本語入力（IME）が使えません。半角英数字で入れてください
- Safari は .ogg を再生できないので、.mp3 か .wav を使ってください
- 試しプレイ中はマウスカーソルがページに固定されます。Esc で外れます

## 公開のしかた（最初の 1 回だけ）

`main` に変更が入るたびに、GitHub Actions（`.github/workflows/chart-editor-web.yml`）が書き出して GitHub Pages に公開します。そのために、リポジトリの持ち主が次の 2 つを設定します。

### 1. Unity のライセンスを Secrets に入れる

1. Unity Hub に、CI で使う Unity アカウントでログインする
2. Unity Hub の「設定 > ライセンス」で「追加」を押し、無料の Personal ライセンスを取る
3. できたライセンスファイルを開く
   - Windows：`C:\ProgramData\Unity\Unity_lic.ulf`
   - Linux：`~/.local/share/unity3d/Unity/Unity_lic.ulf`
   - 隠しフォルダなので、見えないときは隠しファイルを表示する設定にする
4. GitHub のリポジトリの **Settings > Secrets and variables > Actions** で、次の 3 つを追加する
   - `UNITY_LICENSE`：`Unity_lic.ulf` の中身をすべて
   - `UNITY_EMAIL`：Unity アカウントのメールアドレス
   - `UNITY_PASSWORD`：Unity アカウントのパスワード

Secrets がない間は、ワークフローは書き出しを飛ばして終わります（失敗にはなりません）。

### 2. GitHub Pages を有効にする

リポジトリの **Settings > Pages** で、Source を **GitHub Actions** にします。

### 3. 書き出す

**Actions** タブの「譜面エディタ（ブラウザ版）」を開き、「Run workflow」で手動でも動かせます。終わると、ページの URL（`https://kosora623.github.io/Lunar-Trails/` の形）が表示されます。初回は 20〜30 分ほどかかります（2 回目からはキャッシュで速くなります）。

## 自分の PC で書き出す

1. 日本語フォントを用意する：リポジトリのフォルダで `bash tools/fetch-japanese-font.sh`（Windows は Git Bash で）。フォントは約 5.7 MB と大きいので、リポジトリには入れていません。これがないとブラウザ版では日本語が表示されません
2. Unity のメニューの **Lunar Trails > 譜面エディタのブラウザ版を書き出す** で、`Builds/ChartEditorWeb/` に書き出す。Unity Hub で **Web Build Support** モジュールを入れておいてください

書き出したフォルダは、`index.html` を直接開いても動きません。確かめるときは、そのフォルダで `python3 -m http.server` を動かして `http://localhost:8000/` を開きます。

## 仕組み

| 場所 | 中身 |
| --- | --- |
| `Assets/LunarTrails/Scripts/Editor/ChartEditorWebBuild.cs` | エディタだけのシーンを作って WebGL で書き出す（シーンは毎回作るのでコミットしない） |
| `Assets/LunarTrails/Plugins/WebGL/BrowserFiles.jslib` | ブラウザでファイルを開く・ドロップ・ダウンロードする JavaScript |
| `Assets/LunarTrails/Scripts/Runtime/Web/BrowserFiles.cs` | 上の JavaScript を C# から呼ぶ入り口。ブラウザ版以外では何もしない |
| `tools/fetch-japanese-font.sh` | 仮 UI 用の日本語フォント（Noto Sans JP、SIL Open Font License）を `Assets/LunarTrails/Resources/Fonts/` に置く。ブラウザには日本語のフォントがないため。フォントがなくてもエディタは動くが、日本語が出ない |
| `.github/workflows/chart-editor-web.yml` | 書き出しと GitHub Pages への公開 |
