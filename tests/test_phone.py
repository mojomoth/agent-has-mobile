import os
import runpy
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock, patch

with patch.dict(os.environ, {"MOBILE_SERIAL": "", "MOBILE_PORT": "5580"}):
    phone = runpy.run_path("phone")["main"].__globals__


class PhoneTests(unittest.TestCase):
    def test_refuses_wrong_device(self):
        with patch.dict(phone, adb=lambda *a, **kw: b"device" if a == ("get-state",) else b"other\nOK"):
            self.assertRaisesRegex(RuntimeError, "not agent_phone", phone["ready"])

    def test_external_stop_is_forbidden(self):
        with patch.dict(phone, EXTERNAL="external"), patch("sys.argv", ["phone", "stop"]):
            self.assertRaisesRegex(RuntimeError, "external", phone["main"])

    def test_unicode_label_and_password(self):
        xml = ('<hierarchy><node text="설정" bounds="[10,20][60,80]"/>'
               '<node text="hidden" password="true"/></hierarchy>').encode()
        commands = []
        with patch.dict(phone, adb=lambda *a: xml, shell=lambda *a: commands.append(a)), patch("time.sleep"):
            self.assertEqual(list(phone["ui"]()), [("[10,20][60,80]", "설정")])
            phone["tap"](["설정"])
            self.assertEqual(commands[-1], ("input", "tap", 35, 50))
            with self.assertRaises(ValueError):
                phone["tap"](["hidden"])

    def test_ui_transition(self):
        dumps = iter([b"cat: no such file", b"<hierarchy/>"])
        with patch.dict(phone, shell=lambda *a: "", adb=lambda *a: next(dumps)), patch("time.sleep"):
            self.assertEqual(list(phone["ui"]()), [])

    def test_retry_when_android_dump_process_exits(self):
        shell = Mock(side_effect=[RuntimeError("adb shell exited with code 1"), "dumped", "removed"])
        with patch.dict(phone, shell=shell, adb=lambda *a: b"<hierarchy/>"), patch("time.sleep"):
            self.assertEqual(list(phone["ui"]()), [])
            self.assertEqual(shell.call_count, 3)

    def test_ui_fallback_when_android_kills_dump(self):
        shell = Mock(side_effect=[RuntimeError("exit 137")] * 3 + ["removed"])
        with patch.dict(phone, capture=lambda: b"image", shell=shell), patch("time.sleep"), \
                patch("shutil.which", return_value="tesseract"), patch("subprocess.run") as run:
            run.return_value.stdout = b"header\n4\t1\t1\t1\t1\t0\t1\t2\t20\t30\n5\tNetwork\n5\tsettings"
            self.assertEqual(list(phone["ui"]()), [("[1,2][21,32]", "Network settings")])
            self.assertEqual(run.call_args.kwargs["input"], b"image")

    def test_slow_launch_waits_for_the_requested_window(self):
        replies = iter(["Status: timeout\nActivity: com.example/.Main",
                        "mCurrentFocus=Window{abc u0 other.com.example/.Main}",
                        "mCurrentFocus=Window{abc u0 com.example/.Main}"])
        with patch.dict(phone, shell=lambda *a: next(replies)), patch("time.sleep") as wait:
            phone["launch"]("-n", "com.example/.Main")
            self.assertEqual(wait.call_count, 2)

    def test_label_appears_after_transition(self):
        frames = iter([[], [("[0,0][20,40]", "Search")]])
        taps = []
        with patch.dict(phone, ui=lambda: next(frames), shell=lambda *a: taps.append(a)), patch("time.sleep"):
            phone["tap"](["Search"])
            self.assertEqual(taps, [("input", "tap", 10, 20)])

    def test_ambiguous_tap(self):
        with patch.dict(phone, ui=lambda: [("[0,0][1,1]", "OK"), ("[2,2][3,3]", "OK")]):
            self.assertRaisesRegex(ValueError, "2 matches", phone["tap"], ["OK"])

    def test_blank_transition_is_not_delivered(self):
        frame = Path("docs/network.png").read_bytes()
        captures = iter([b"first frame", frame])
        with tempfile.TemporaryDirectory() as tmp, patch("time.sleep"), patch("subprocess.run") as check:
            output = Path(tmp) / "result.png"
            check.side_effect = [Mock(returncode=2), Mock(returncode=0)]
            with patch.dict(phone, INPUT=Path("phone"), adb=lambda *a: next(captures)):
                phone["screenshot"](output)
            self.assertEqual(output.read_bytes(), frame)
            self.assertEqual(check.call_count, 2)

    def test_bad_capture_keeps_previous_file(self):
        with tempfile.TemporaryDirectory() as tmp, patch.dict(phone, adb=lambda *a: b"truncated"):
            output = Path(tmp) / "screen.png"
            output.write_bytes(b"previous")
            with self.assertRaises(RuntimeError):
                phone["screenshot"](output)
            self.assertEqual(output.read_bytes(), b"previous")

    def test_text_is_one_argument_on_android(self):
        commands = []
        value = "it's $5 & more"
        with patch.dict(phone, ready=lambda: True, adb=lambda *a: commands.append(a) or b""), \
                patch("sys.argv", ["phone", "type", value]):
            phone["main"]()
        self.assertEqual(phone["shlex"].split(commands[0][1]), ["input", "text", value.replace(" ", "%s")])
