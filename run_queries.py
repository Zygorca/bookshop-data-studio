import sqlite3
from pathlib import Path

HERE = Path(__file__).parent
DB_FILE = HERE / "bookshop.db"


def build_database() -> sqlite3.Connection:
    if DB_FILE.exists():
        DB_FILE.unlink()
    conn = sqlite3.connect(DB_FILE)
    conn.executescript((HERE / "schema.sql").read_text())
    conn.commit()
    return conn


def load_queries():
    queries, title, lines = [], None, []
    for line in (HERE / "queries.sql").read_text().splitlines():
        if line.startswith("-- Q"):
            if title:
                queries.append((title, "\n".join(lines).strip()))
            title, lines = line[3:].strip(), []
        elif title:
            lines.append(line)
    if title:
        queries.append((title, "\n".join(lines).strip()))
    return queries


def print_table(columns, rows):
    print(" | ".join(columns))
    for row in rows:
        print(" | ".join(str(value) for value in row))


if __name__ == "__main__":
    conn = build_database()
    for title, sql in load_queries():
        print(f"\n{title}")
        cursor = conn.execute(sql)
        print_table([d[0] for d in cursor.description], cursor.fetchall())
    conn.close()
