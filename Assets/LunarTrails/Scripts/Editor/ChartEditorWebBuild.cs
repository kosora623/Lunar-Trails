using System;
using System.IO;
using LunarTrails.Runtime.ChartEditing;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;

namespace LunarTrails.Editor
{
    /// <summary>
    /// 譜面エディタのブラウザ版（WebGL）を書き出す。手順は docs/chart-editor-web.md。
    /// </summary>
    /// <remarks>
    /// エディタ用のシーンはリポジトリに置かず、書き出すたびにここで作る（Generated フォルダはコミットしない）。
    /// GitHub Actions からは -executeMethod LunarTrails.Editor.ChartEditorWebBuild.BuildFromCommandLine で呼ぶ。
    /// </remarks>
    public static class ChartEditorWebBuild
    {
        private const string ScenePath = "Assets/LunarTrails/Scenes/Generated/ChartEditorWeb.unity";
        private const string DefaultOutput = "Builds/ChartEditorWeb";

        [MenuItem("Lunar Trails/譜面エディタのブラウザ版を書き出す")]
        public static void BuildFromMenu()
        {
            if (!EditorSceneManager.SaveCurrentModifiedScenesIfUserWantsTo()) return;
            string previous = EditorSceneManager.GetActiveScene().path;
            bool ok = Build(DefaultOutput);
            if (!string.IsNullOrEmpty(previous)) EditorSceneManager.OpenScene(previous);
            if (ok) EditorUtility.RevealInFinder(DefaultOutput);
        }

        /// <summary>コマンドライン（CI）用。-customBuildPath か -buildOutput で出力先を変えられる。</summary>
        public static void BuildFromCommandLine()
        {
            string output = ArgumentAfter("-customBuildPath") ?? ArgumentAfter("-buildOutput") ?? DefaultOutput;
            bool ok = Build(output);
            EditorApplication.Exit(ok ? 0 : 1);
        }

        private static bool Build(string outputFolder)
        {
            CreateScene();

            // GitHub Pages は .br / .gz を圧縮済みとして配信しないので、ブラウザ側で展開できるようにしておく
            PlayerSettings.WebGL.compressionFormat = WebGLCompressionFormat.Gzip;
            PlayerSettings.WebGL.decompressionFallback = true;
            PlayerSettings.WebGL.dataCaching = true;
            // ページ上の表示の大きさ（既定の 960×600 では左の欄が窮屈なため）
            PlayerSettings.defaultWebScreenWidth = 1280;
            PlayerSettings.defaultWebScreenHeight = 800;

            var options = new BuildPlayerOptions
            {
                scenes = new[] { ScenePath },
                locationPathName = outputFolder,
                target = BuildTarget.WebGL,
                options = BuildOptions.None,
            };
            var report = BuildPipeline.BuildPlayer(options);
            bool ok = report.summary.result == UnityEditor.Build.Reporting.BuildResult.Succeeded;
            Debug.Log(ok
                ? $"譜面エディタのブラウザ版を書き出しました：{outputFolder}"
                : $"譜面エディタのブラウザ版を書き出せませんでした：{report.summary.result}");
            return ok;
        }

        // 試しプレイの表示（PlayfieldView）が Shader.Find で探すシェーダー。
        // 書き出しでは、どこからも使われていないシェーダーは入らないので、シーンから参照して入れる
        private static readonly string[] ShadersUsedAtRuntime = { "Universal Render Pipeline/Unlit", "Unlit/Color" };

        // カメラと、ChartEditor（試しプレイ用の PrototypePlayer などは自動で付く）だけのシーン
        private static void CreateScene()
        {
            Directory.CreateDirectory(Path.GetDirectoryName(ScenePath));
            var scene = EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects, NewSceneMode.Single);
            var editor = new GameObject("ChartEditor");
            editor.AddComponent<ChartEditor>();
            KeepShaders();
            EditorSceneManager.SaveScene(scene, ScenePath);
        }

        // 見えない GameObject にシェーダーのマテリアルを持たせて、書き出しに含める
        private static void KeepShaders()
        {
            var keeper = new GameObject("ShaderKeeper");
            keeper.SetActive(false);
            foreach (var name in ShadersUsedAtRuntime)
            {
                var shader = Shader.Find(name);
                if (shader == null)
                {
                    Debug.LogWarning($"シェーダー {name} が見つかりません");
                    continue;
                }
                var holder = new GameObject(name);
                holder.transform.SetParent(keeper.transform, false);
                holder.AddComponent<MeshRenderer>().sharedMaterial = new Material(shader) { name = name };
            }
        }

        private static string ArgumentAfter(string name)
        {
            var args = Environment.GetCommandLineArgs();
            for (int i = 0; i < args.Length - 1; i++)
                if (args[i] == name) return args[i + 1];
            return null;
        }
    }
}
