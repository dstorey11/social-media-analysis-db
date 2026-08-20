# Social Media Analysis Database

**[Live demo](https://dstorey11.github.io/social-media-analysis-db/)** — interactive, runs in your browser with the project's schema and sample data.

A relational database and Flask web application for storing text-based social media posts and managing research projects that analyze them. Built as a graduate database systems project (SMU CS 7330), developed with AI assistance (Anthropic's Claude) and reviewed/validated by me.

## What it does

- Stores posts from any social media platform, with user demographics and cross-platform identity linking (one real person, multiple accounts)
- Lets research projects define their own analysis fields (e.g., `sentiment`, `political_leaning`, `misinformation_flag`)
- Records per-post analysis results, including **partial results** where only some fields have values
- Enforces integrity rules in the schema, including a uniqueness constraint preventing a user from posting to the same platform twice in the same minute

## Architecture

- **MySQL/MariaDB** relational schema, 9 tables, `schema.sql`
- **Flask** application (`app.py`) with parameterized queries throughout (no string-built SQL values)
- **Bootstrap** templates for data entry and querying

### Query modes

1. **Query Posts** — filter by platform, time window, username, or poster name; shows which projects each post belongs to
2. **Experiment Results** — per-project results with field coverage statistics (what percent of assigned posts have a value for each field)
3. **Combined Query** — posts matching criteria plus every analysis result attached to them across all projects

## Setup

1. Create the database and load the schema:
   ```sql
   CREATE DATABASE social_media_analysis;
   USE social_media_analysis;
   SOURCE schema.sql;
   SOURCE seed.sql;  -- optional sample data
   ```
2. Set environment variables: `DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`
3. Install and run:
   ```bash
   pip install -r requirements.txt
   python app.py
   ```
4. Open http://127.0.0.1:5000 in a browser on the machine running the app (local address; works only where the app is running)

## Schema highlights

| Table | Purpose |
|---|---|
| `SocialMedia` | Platforms |
| `Person` / `SocialMediaUser` | Real people linked to one or more platform accounts |
| `Post` | Text posts; multimedia represented as URLs; duplicate-prevention constraint |
| `Institute` / `Project` / `ProjectField` | Research orgs, projects, and per-project analysis fields |
| `ProjectPost` / `AnalysisResult` | Post assignments and (possibly partial) results |
