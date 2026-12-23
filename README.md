# Bookshop Data Studio

**Project:** https://github.com/Zygorca/bookshop-data-studio

**Dashboard:** https://zygorca.github.io/bookshop-data-studio/

A complete SQLite project and interactive web dashboard for an imaginary bookshop.

## Run

```bash
python3 app.py
```

Open `http://localhost:8080`.

The app rebuilds `bookshop.db` from `schema.sql` when it starts. It also includes the original command-line runner:

```bash
python3 run_queries.py
```

## Features

- Interactive overview with revenue, orders, customers, and catalogue metrics
- Revenue-by-category chart
- Ten saved SQL business questions
- Read-only SQL editor for custom queries
- SQLite schema and sample data
- No third-party Python dependencies
