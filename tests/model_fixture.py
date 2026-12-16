"""Replace only Gemini's HTTP replies. Artemis must operate the real emulator."""
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import os
import subprocess
import threading

GOAL = "안드로이드 설정 앱을 열어 줘"
calls = []


class Gemini(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        request = json.dumps(body, ensure_ascii=False)
        if GOAL in request and "manage_app" in request and "report_task_status" in request:
            if not calls:
                call = {"name": "manage_app", "args": {"action": "launch", "app_name": "com.android.settings"}}
            else:
                call = {"name": "report_task_status", "args": {"status": "completed", "explanation": "Settings opened."}}
            calls.append(call["name"])
            part = {"functionCall": call}
        else:
            part = {"text": "Settings opened."}
        candidate = {"content": {"role": "model", "parts": [part]}, "finishReason": "STOP"}
        data = json.dumps({"candidates": [candidate]})
        stream = "streamGenerateContent" in self.path
        if stream:
            data = f"data: {data}\n\n"
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream" if stream else "application/json")
        self.end_headers()
        self.wfile.write(data.encode())


with HTTPServer(("127.0.0.1", 0), Gemini) as server:
    threading.Thread(target=server.serve_forever, daemon=True).start()
    os.environ["GOOGLE_GEMINI_BASE_URL"] = f"http://127.0.0.1:{server.server_port}"
    os.environ["GEMINI_API_KEY"] = "ci-fixture"
    subprocess.run(["./phone", "home"], check=True)
    subprocess.run(["./phone", "run", GOAL], timeout=150, check=True)
    assert calls[:2] == ["manage_app", "report_task_status"], calls
    server.shutdown()
