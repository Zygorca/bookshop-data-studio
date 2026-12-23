import sqlite3
from pathlib import Path
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json

HERE = Path(__file__).parent
DB_FILE = HERE / "bookshop.db"


def build_database():
    if DB_FILE.exists():
        DB_FILE.unlink()
    conn = sqlite3.connect(DB_FILE)
    conn.executescript((HERE / "schema.sql").read_text())
    conn.commit()
    conn.close()


def load_queries():
    result = []
    title, sql_lines = None, []
    for line in (HERE / "queries.sql").read_text().splitlines():
        if line.startswith("-- Q"):
            if title:
                result.append({"title": title, "sql": "\n".join(sql_lines).strip()})
            title = line[3:].strip()
            sql_lines = []
        elif title:
            sql_lines.append(line)
    if title:
        result.append({"title": title, "sql": "\n".join(sql_lines).strip()})
    return result


QUERIES = load_queries()


def execute(sql):
    conn = sqlite3.connect(DB_FILE)
    conn.row_factory = sqlite3.Row
    cursor = conn.execute(sql)
    columns = [d[0] for d in cursor.description]
    rows = [dict(row) for row in cursor.fetchall()]
    conn.close()
    return {"columns": columns, "rows": rows}


class Handler(BaseHTTPRequestHandler):
    def send_json(self, status, payload):
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/":
            self.path = "/index.html"
        if self.path.startswith("/static/"):
            path = HERE / self.path.lstrip("/")
            if path.exists():
                content = path.read_bytes()
                mime = "text/css" if path.suffix == ".css" else "application/javascript"
                self.send_response(200)
                self.send_header("Content-Type", mime)
                self.send_header("Content-Length", str(len(content)))
                self.end_headers()
                self.wfile.write(content)
                return
        if self.path == "/index.html":
            content = (HERE / "static/index.html").read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", "text/html")
            self.send_header("Content-Length", str(len(content)))
            self.end_headers()
            self.wfile.write(content)
            return
        if self.path == "/api/overview":
            with sqlite3.connect(DB_FILE) as conn:
                revenue = conn.execute(
                    "SELECT SUM(quantity * unit_price) FROM order_items"
                ).fetchone()[0]
                customers = conn.execute("SELECT COUNT(*) FROM customers").fetchone()[0]
                books = conn.execute("SELECT COUNT(*) FROM books").fetchone()[0]
                orders = conn.execute("SELECT COUNT(*) FROM orders").fetchone()[0]
            self.send_json(200, {
                "revenue": round(revenue, 2),
                "customers": customers,
                "books": books,
                "orders": orders,
                "queries": len(QUERIES),
            })
            return
        if self.path == "/api/queries":
            self.send_json(200, [{"id": i + 1, "title": q["title"]} for i, q in enumerate(QUERIES)])
            return
        if self.path.startswith("/api/query/"):
            try:
                index = int(self.path.rsplit("/", 1)[1]) - 1
                if index < 0 or index >= len(QUERIES):
                    raise IndexError
                self.send_json(200, {
                    "title": QUERIES[index]["title"],
                    "sql": QUERIES[index]["sql"],
                    **execute(QUERIES[index]["sql"]),
                })
                return
            except (ValueError, IndexError, sqlite3.Error) as exc:
                self.send_json(400, {"error": str(exc)})
                return
        self.send_json(404, {"error": "Not found"})

    def do_POST(self):
        if self.path != "/api/run":
            self.send_json(404, {"error": "Not found"})
            return
        length = int(self.headers.get("Content-Length", 0))
        payload = json.loads(self.rfile.read(length) or b"{}")
        sql = payload.get("sql", "").strip()
        if not sql or len(sql) > 10000:
            self.send_json(400, {"error": "SQL is required (max 10,000 characters)"})
            return
        keyword = sql.lstrip().upper()
        if not (keyword.startswith("SELECT") or keyword.startswith("WITH") or keyword.startswith("PRAGMA")):
            self.send_json(400, {"error": "Only read-only SQL is allowed"})
            return
        try:
            self.send_json(200, execute(sql))
        except sqlite3.Error as exc:
            self.send_json(400, {"error": str(exc)})

    def log_message(self, format, *args):
        pass


if __name__ == "__main__":
    build_database()
    server = ThreadingHTTPServer(("0.0.0.0", 8080), Handler)
    print("Bookshop dashboard running on http://localhost:8080")
    server.serve_forever()
