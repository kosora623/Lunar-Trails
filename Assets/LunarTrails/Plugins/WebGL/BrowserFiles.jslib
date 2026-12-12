// ブラウザ版（WebGL）の譜面エディタで、PC のファイルを開く・保存する（ダウンロードする）ための橋渡し。
// C# 側は Assets/LunarTrails/Scripts/Runtime/Web/BrowserFiles.cs。
// 開いたファイルは「ファイル名 + 改行 + 中身」の 1 つの文字列で C# の SendMessage に渡す。
// 音声は中身の代わりに blob: の URL を渡す（C# 側で UnityWebRequest で読み込む）。
var LunarTrailsBrowserFiles = {
  $LTFiles: {
    send: function (go, method, value) {
      if (typeof SendMessage === 'function') SendMessage(go, method, value);
      else Module.SendMessage(go, method, value);
    },
    isChart: function (name) { return /\.(json|sus)$/i.test(name); },
    isAudio: function (name) { return /\.(wav|ogg|mp3)$/i.test(name); },
    deliver: function (go, method, file, asText) {
      if (asText) {
        var reader = new FileReader();
        reader.onload = function () { LTFiles.send(go, method, file.name + '\n' + reader.result); };
        reader.readAsText(file);
      } else {
        LTFiles.send(go, method, file.name + '\n' + URL.createObjectURL(file));
      }
    },
  },

  // ファイル選択の画面を出す。asText が 1 なら中身の文字列、0 なら blob: の URL を渡す
  LunarTrails_OpenFile__deps: ['$LTFiles'],
  LunarTrails_OpenFile: function (goPtr, methodPtr, acceptPtr, asText) {
    var go = UTF8ToString(goPtr);
    var method = UTF8ToString(methodPtr);
    var input = document.createElement('input');
    input.type = 'file';
    input.accept = UTF8ToString(acceptPtr);
    input.style.display = 'none';
    input.onchange = function () {
      var file = input.files && input.files[0];
      document.body.removeChild(input);
      if (file) LTFiles.deliver(go, method, file, asText !== 0);
    };
    document.body.appendChild(input);
    input.click();
  },

  // 画面にファイルをドロップして開けるようにする（譜面と音声を拡張子で見分ける）
  LunarTrails_EnableDrop__deps: ['$LTFiles'],
  LunarTrails_EnableDrop: function (goPtr, chartMethodPtr, audioMethodPtr) {
    var go = UTF8ToString(goPtr);
    var chartMethod = UTF8ToString(chartMethodPtr);
    var audioMethod = UTF8ToString(audioMethodPtr);
    var target = document.body;
    target.addEventListener('dragover', function (e) { e.preventDefault(); });
    target.addEventListener('drop', function (e) {
      e.preventDefault();
      var files = e.dataTransfer && e.dataTransfer.files;
      if (!files) return;
      for (var i = 0; i < files.length; i++) {
        var f = files[i];
        if (LTFiles.isChart(f.name)) LTFiles.deliver(go, chartMethod, f, true);
        else if (LTFiles.isAudio(f.name)) LTFiles.deliver(go, audioMethod, f, false);
      }
    });
  },

  // 文字列をファイルとしてダウンロードさせる
  LunarTrails_Download: function (namePtr, textPtr) {
    var blob = new Blob([UTF8ToString(textPtr)], { type: 'application/json' });
    var url = URL.createObjectURL(blob);
    var a = document.createElement('a');
    a.href = url;
    a.download = UTF8ToString(namePtr);
    a.style.display = 'none';
    document.body.appendChild(a);
    a.click();
    setTimeout(function () { document.body.removeChild(a); URL.revokeObjectURL(url); }, 1000);
  },

  // 音声をブラウザで読んで、波形（区間ごとの音の大きさの最大値）を作る
  LunarTrails_ComputePeaks__deps: ['$LTFiles'],
  LunarTrails_ComputePeaks: function (urlPtr, goPtr, methodPtr, peaksPerSecond) {
    var url = UTF8ToString(urlPtr);
    var go = UTF8ToString(goPtr);
    var method = UTF8ToString(methodPtr);
    var Ctx = window.AudioContext || window.webkitAudioContext;
    if (!Ctx) return;
    var ctx = new Ctx();
    fetch(url).then(function (r) { return r.arrayBuffer(); })
      .then(function (buf) { return ctx.decodeAudioData(buf); })
      .then(function (audio) {
        var per = Math.max(1, Math.floor(audio.sampleRate / peaksPerSecond));
        var count = Math.ceil(audio.length / per);
        var peaks = new Float32Array(count);
        for (var c = 0; c < audio.numberOfChannels; c++) {
          var data = audio.getChannelData(c);
          for (var i = 0; i < data.length; i++) {
            var v = Math.abs(data[i]);
            var p = (i / per) | 0;
            if (v > peaks[p]) peaks[p] = v;
          }
        }
        var parts = new Array(count);
        for (var k = 0; k < count; k++) parts[k] = peaks[k].toFixed(3);
        LTFiles.send(go, method, String(audio.sampleRate / per) + '\n' + parts.join(','));
      })
      .catch(function (e) { console.warn('波形を作れませんでした', e); })
      .then(function () { if (ctx.close) ctx.close(); });
  },

  // 未保存の変更があるとき、タブを閉じる前に確認を出す
  LunarTrails_SetUnsavedWarning: function (on) {
    window.onbeforeunload = on ? function (e) { e.preventDefault(); e.returnValue = ''; return ''; } : null;
  },
};

autoAddDeps(LunarTrailsBrowserFiles, '$LTFiles');
mergeInto(LibraryManager.library, LunarTrailsBrowserFiles);
