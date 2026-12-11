# 開発環境の作り方

チームの誰の PC でも、同じ状態で Lunar Trails を開いて動かせるようにするための手順です。
Windows と Linux の両方で使えます（macOS は今は対象外）。

「要確認」と書いたところは、まだ決まっていない、または確かめていないところです。

---

## 1. そろえるもの

| ツール | バージョン | 必須か | メモ |
| --- | --- | --- | --- |
| Unity Editor | **6000.0.62f1**（Unity 6.0 LTS） | 必須 | `ProjectSettings/ProjectVersion.txt` に書かれているもの。違うバージョンで開かない |
| Unity Hub | 最新 | 必須 | Unity のインストールとプロジェクトの管理に使う |
| Git | 最新 | 必須 | |
| Git LFS | 最新 | 必須 | 画像・音声・フォントなどは LFS で管理している（`.gitattributes` 参照） |
| コードエディタ | 好きなもの | 任意 | Visual Studio / Rider / VS Code など。Rider と Visual Studio の連携パッケージは入っている |
| Ched | — | 譜面を作る人だけ | 譜面の作り方は [chart-format.md](chart-format.md) |

> **Unity のバージョンは必ず 6000.0.62f1 にしてください。** 別のバージョンで開くと、プロジェクトのファイルが書き換わって他の人と差分が出ます。
> バージョンを上げるときは、チームで相談してから全員一緒に上げます。

### Unity アカウント

Unity Hub を使うには Unity ID（無料）が必要です。ライセンスは **Unity Personal**（無料）で使えます。
（Personal が使える条件は Unity の規約で決まっています。気になる人は Unity の公式ページで確認してください）

---

## 2. インストール

### Windows

1. **Git**：<https://git-scm.com/download/win> からインストール。Git LFS も一緒に入ります。
   - 途中の「改行コード」の設定はデフォルトのままで大丈夫です（このリポジトリは `.gitattributes` で LF にそろえています）。
2. **Unity Hub**：<https://unity.com/download> からインストールし、Unity ID でサインイン。
3. **Unity 6000.0.62f1**：Unity Hub の「Installs」→「Install Editor」で探す。
   一覧に出ない場合は [Unity のダウンロードアーカイブ](https://unity.com/releases/editor/archive) で 6000.0.62f1 を探し、「Unity Hub で開く」を押す。
   - 追加するモジュール：**Windows Build Support (IL2CPP)**（任意）、**Linux Build Support (Mono)**（Linux 版を書き出す人だけ）
   - Visual Studio を使う人は「Microsoft Visual Studio Community」にもチェック

### Linux

Unity が公式に対応しているのは Ubuntu などの一部のディストリビューションです（対応状況は Unity の [システム要件](https://docs.unity3d.com/6000.0/Documentation/Manual/system-requirements.html) を見てください）。

1. **Git と Git LFS**（Ubuntu の例）

   ```sh
   sudo apt install git git-lfs
   ```

2. **Unity Hub**：公式の手順 <https://docs.unity.com/hub/install-hub-linux> にそってインストール（apt のリポジトリを追加して入れる方法）。
   入れたら Unity ID でサインイン。
3. **Unity 6000.0.62f1**：Windows と同じく Unity Hub から（一覧に出なければアーカイブから）。
   - 追加するモジュール：**Windows Build Support (Mono)**（Windows 版を書き出す人だけ）
   - コードエディタは Rider か VS Code がおすすめ（Linux 版の Visual Studio はないため）

---

## 3. リポジトリをクローンする

**クローンの前に、一度だけ** Git LFS を有効にします。これを忘れると画像などが中身のない小さなファイルになります。

```sh
git lfs install
```

それからクローンします。

```sh
git clone https://github.com/kosora623/Lunar-Trails.git
cd Lunar-Trails
```

- リポジトリは非公開なので、kosora に GitHub のアカウント名を伝えて招待してもらってください。
- クローンしたあと、画像などがちゃんと取れているかは `git lfs ls-files` で確認できます。もし LFS を有効にし忘れていたら、`git lfs install` のあと `git lfs pull` を実行します。
- フォルダの場所はどこでも構いませんが、パスに日本語や空白が入らない場所がおすすめです（例：`C:\dev\Lunar-Trails`、`~/dev/Lunar-Trails`）。

---

## 4. Unity で開く

1. Unity Hub の「Projects」→「Add」→「Add project from disk」で、クローンしたフォルダ（`Assets` があるフォルダ）を選ぶ。
2. エディタのバージョンが **6000.0.62f1** になっていることを確認して開く。
3. 初回は `Library/` フォルダを作るので数分〜十数分かかります。`Library/` は各自の PC で作られるもので、Git には入れません。
4. 「Input System を有効にしますか」などのダイアログが出たら、要確認（出たときに kosora に聞いてください。プロジェクトは新旧両方の入力を有効にした設定になっています）。

### 開けたら確かめること

- **Console にエラーが出ていない**こと。
- **テストが通る**こと：「Window」→「General」→「Test Runner」→「EditMode」タブ →「Run All」。
- **プレイしてみる**：ゲームの画面はまだシーンとして保存していないので、[game-flow.md](game-flow.md) の「シーンの組み立て」にそって新しいシーンに `GameDirector` を置くと遊べます。
  サンプル譜面は `Assets/LunarTrails/Charts/` にあります。
  （遊べるシーンをリポジトリに入れておくかは要確認）

---

## 5. ふだんの作業のしかた

### ブランチと PR

- `main` に直接 push せず、作業ごとにブランチを切って PR を出します（例：`feature/song-select`）。
- PR は kosora がマージします（要確認：レビューの担当）。

### Unity のファイルで気をつけること

- **`.meta` ファイルは必ず一緒にコミットする。** Unity はファイルどうしのつながりを `.meta` の中の ID で覚えています。`.meta` がないと、ほかの人の PC で別の ID が作られて、シーンやプレハブからの参照が外れます。
- **フォルダの移動・名前変更は Unity の Project ウィンドウでする。** エクスプローラーやファイルマネージャーで動かすと `.meta` と離れてしまいます。
- **同じシーン・プレハブを 2 人で同時にいじらない。** マージが難しいので、触る前にチームに一声かけてください。
- `Library/` `Temp/` `Logs/` `UserSettings/` などは `.gitignore` で除外しています。コミットしないでください。

### シーン・プレハブのマージ（任意）

`.gitattributes` では、シーンやプレハブのマージに Unity の **Smart Merge（UnityYAMLMerge）** を使う設定にしています。
使う人は、クローンしたフォルダで一度だけ次を実行します（パスは自分の Unity の場所に合わせる）。

Windows（Git Bash）：

```sh
git config merge.unityyamlmerge.name "Unity SmartMerge"
git config merge.unityyamlmerge.driver '"C:/Program Files/Unity/Hub/Editor/6000.0.62f1/Editor/Data/Tools/UnityYAMLMerge.exe" merge -p %O %B %A %A'
git config merge.unityyamlmerge.recursive binary
```

Linux：

```sh
git config merge.unityyamlmerge.name "Unity SmartMerge"
git config merge.unityyamlmerge.driver '"$HOME/Unity/Hub/Editor/6000.0.62f1/Editor/Data/Tools/UnityYAMLMerge" merge -p %O %B %A %A'
git config merge.unityyamlmerge.recursive binary
```

設定しなくてもふつうの Git のマージになるだけで、作業はできます。

### 改行コード

`.gitattributes` でリポジトリ内は LF にそろえています。Windows でも特に設定はいりません。

### 画像・音声を追加するとき

`.png` `.wav` `.ogg` `.ttf` などは自動で Git LFS に入ります（`.gitattributes` に書いてある拡張子）。
新しい種類のファイル（例：`.aseprite`）を使い始めるときは、`.gitattributes` に追加してから入れてください。

---

## 6. 譜面（Ched / .sus）

- 譜面は Ched で作った `.sus` を `Assets/LunarTrails/Charts/` などに置くと、Unity が自動で譜面として取り込みます。
- 読めないところがあれば Unity の Console にエラーが出ます。
- Ched のノーツが Lunar Trails のどのノーツになるかは [chart-format.md](chart-format.md) を見てください。
- Ched は Windows 用のアプリです。Linux で使う方法（Wine など）は要確認。プロジェクトに入っている試作の譜面エディタ（`ChartEditor`）は Unity 上で動くので Linux でも使えます。使い方は `Assets/LunarTrails/Scripts/Runtime/ChartEditing/ChartEditor.cs` の先頭のコメントにあります。
- 譜面エディタはブラウザ版もあります。Unity を入れていない人はこちらを使えます（[chart-editor-web.md](chart-editor-web.md)）。

---

## 7. 音声ミドルウェア（CRI ADX LE）について

音声は今は Unity 標準の機能で鳴らしています。将来 **CRI ADX LE** に切り替える予定ですが、まだ入っていません。

導入が決まったら、この項に次を書き足します（いまは要確認）。

- ADX LE の SDK の入手先とバージョン
- SDK をリポジトリに入れるか、各自で入れるか（ライセンス上、再配布できるかも含めて）
- Linux で使えるか
- 音声データ（`.acb` `.awb` `.acf`）の置き場所（LFS の設定は済み）

---

## 8. 困ったとき

| 症状 | 対処 |
| --- | --- |
| 画像がピンク色・中身のないファイルになっている | Git LFS が有効になっていない。`git lfs install` → `git lfs pull` |
| 開くと「バージョンが違う」と言われる | Unity Hub で 6000.0.62f1 を入れ、そのバージョンで開く。アップグレードはしない |
| スクリプトの参照が外れている（Missing Script） | `.meta` がコミットされていない可能性。誰の PC で作ったファイルかを確認して、その人に `.meta` をコミットしてもらう |
| コンパイルエラーが出る | 最新の `main` を取り込んでいるか確認。それでも出たらチームに報告 |
| 動作がおかしい・Library が壊れた気がする | Unity を閉じて `Library/` フォルダを消してから開き直す（再作成に時間がかかる） |
