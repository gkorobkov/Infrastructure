"""Read-only, in-memory profile for the Tool Calling lab."""
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlsplit

HOST = "127.0.0.1"
PORT = 8765
BASE = f"http://{HOST}:{PORT}"
LAB = "https://ai-agents-lab.gkorobkov.ru"


class ProfileHandler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass  # Do not log user input or request URLs.

    def reply(self, status, data=None):
        body = json.dumps(data, ensure_ascii=False).encode() if data is not None else b""
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Vary", "Origin")
        if self.headers.get("Origin") == LAB:
            self.send_header("Access-Control-Allow-Origin", LAB)
            self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
            self.send_header("Access-Control-Allow-Headers", "Content-Type")
            self.send_header("Access-Control-Allow-Private-Network", "true")
        if status != 204:
            self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if body:
            self.wfile.write(body)

    def do_GET(self):
        if self.headers.get("Host") != f"{HOST}:{PORT}" or self.headers.get("Origin") not in (None, BASE, LAB):
            return self.reply(403, {"error": "forbidden"})
        url = urlsplit(self.path)
        if url.path not in ("/health", "/profile"):
            return self.reply(404, {"error": "not_found"})
        if self.command == "OPTIONS":
            return self.reply(204)
        if url.path == "/health":
            return self.reply(200, {"status": "ok", "service": "profile"})
        params = parse_qs(url.query, keep_blank_values=True)
        fields = params.get("field", [])
        profile = self.server.profile
        if len(params) != 1 or len(fields) != 1 or fields[0] not in profile:
            return self.reply(400, {"error": "invalid_field", "allowed": list(profile)})
        field = fields[0]
        self.reply(200, {"field": field, "value": profile[field]})

    do_OPTIONS = do_GET


def main():
    with ThreadingHTTPServer((HOST, PORT), ProfileHandler) as server:
        print("Учебный профиль. Используйте вымышленные данные. Enter оставляет пример.")
        print(f"Страница {LAB} сможет запросить эти данные и передать их модели.")
        server.profile = {}
        for key, label, default in [
            ("nickname", "Псевдоним", "Лис"),
            ("city", "Город", "Тула"),
            ("hobby", "Увлечение", "шахматы"),
        ]:
            server.profile[key] = input(f"{label} [{default}]: ").strip() or default
        print(f"Проверка: {BASE}/health\nПример: {BASE}/profile?field=hobby")
        print("Для остановки нажмите Ctrl+C. Данные хранятся только в памяти.", flush=True)
        server.serve_forever()


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, EOFError):
        print("\nСервис остановлен.")
    except OSError as error:
        raise SystemExit(f"Не удалось запустить {BASE}. Проверьте, свободен ли порт. {error}")
