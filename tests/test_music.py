"""Check local music handling without a model download or an internet connection."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
import wave

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "music_bed.py"


class MusicTests(unittest.TestCase):
    def test_rejects_remote_paths_and_missing_tracks_before_reading_the_cut(self):
        with tempfile.TemporaryDirectory() as work:
            for track in ("https://example.invalid/file.mp3", "//server/share/song.wav",
                          r"\\server\share\song.wav", "missing.wav", work):
                with self.subTest(track=track):
                    result = subprocess.run([sys.executable, str(SCRIPT), track, work],
                                            cwd=work, capture_output=True, text=True)
                    self.assertEqual(result.returncode, 2)
                    self.assertIn("local music file", result.stderr)
                    self.assertFalse((Path(work) / "music.wav").exists())

    @unittest.skipUnless(shutil.which("ffmpeg") and shutil.which("ffprobe"), "requires FFmpeg")
    def test_local_music_matches_the_cut_duration(self):
        with tempfile.TemporaryDirectory(prefix="shorts mix é ") as work:
            track = Path(work) / "theme song.wav"
            for path, hz, seconds in [(Path(work) / "cut.mov", 385, 1.5), (track, 900, 6)]:
                subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i",
                                f"sine=frequency={hz}:sample_rate=48000:duration={seconds}",
                                "-ac", "2", "-c:a", "pcm_s16le", str(path)], check=True)
            subprocess.run([sys.executable, str(SCRIPT), str(track), work, "--start", "1"], check=True)
            with wave.open(str(Path(work) / "music.wav")) as output:
                self.assertEqual(output.getnchannels(), 2)
                self.assertEqual(output.getframerate(), 48000)
                self.assertEqual(output.getnframes(), 72000)


if __name__ == "__main__":
    unittest.main()
