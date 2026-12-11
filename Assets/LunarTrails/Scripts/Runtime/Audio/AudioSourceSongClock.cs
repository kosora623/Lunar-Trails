using UnityEngine;

namespace LunarTrails.Runtime.Audio
{
    /// <summary>
    /// Unity 標準の AudioSource で曲を鳴らす時計。
    /// </summary>
    /// <remarks>
    /// Time.time（フレームの時刻）ではなく、音声側の時計 AudioSettings.dspTime を基準にする。
    /// フレームの時刻で数えると、曲と少しずつずれていくため。
    ///
    /// 既知の課題：dspTime は音声バッファ単位でしか進まないので、フレームによっては同じ値が続く。
    /// ノーツの表示がカクつくようなら、フレームの経過時間で補間する処理をここに足す。
    /// </remarks>
    [RequireComponent(typeof(AudioSource))]
    public sealed class AudioSourceSongClock : MonoBehaviour, ISongClock
    {
        [SerializeField] private AudioSource _source;

        private double _startDspTime;
        private bool _scheduled;

        public double SongTime => _scheduled ? AudioSettings.dspTime - _startDspTime : 0.0;

        public bool IsPlaying => _scheduled;

        private void Reset()
        {
            _source = GetComponent<AudioSource>();
            _source.playOnAwake = false;
        }

        private void Awake()
        {
            if (_source == null) _source = GetComponent<AudioSource>();
        }

        /// <summary>
        /// delaySeconds 秒後に、曲の startAt 秒の位置から鳴らし始める。
        /// startAt を使うのは、エディタで途中から試しプレイするとき。
        /// </summary>
        public void Play(double delaySeconds, double startAt = 0)
        {
            if (startAt < 0) startAt = 0;
            double playDspTime = AudioSettings.dspTime + delaySeconds;
            // 曲の頭（0 秒）が鳴るはずだった時刻を基準にする。途中から鳴らすなら、その分だけ前になる
            _startDspTime = playDspTime - startAt;
            var clip = _source.clip;
            if (clip != null && startAt < clip.length)
            {
                _source.time = (float)startAt;
                _source.PlayScheduled(playDspTime);
            }
            else
            {
                _source.Stop(); // 音声がないか曲の長さを過ぎているときは、時計だけ進める
            }
            _scheduled = true;
        }

        /// <summary>
        /// 曲の再生位置（秒）を、AudioSettings.dspTime の時刻に直す。
        /// 叩く音を AudioSource.PlayScheduled で正確な時刻に鳴らすときに使う。
        /// </summary>
        public double SongTimeToDspTime(double songTime) => _startDspTime + songTime;

        public void Stop()
        {
            _source.Stop();
            _scheduled = false;
        }
    }
}
