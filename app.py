"""
Social Media Analysis Database — Flask web application.

Data entry and querying for a relational system that stores text-based
social media posts, research projects, and per-post analysis results.
"""

import os
from datetime import datetime

import mysql.connector
from flask import Flask, render_template, request, redirect, url_for, flash

app = Flask(__name__)
app.secret_key = os.environ.get("FLASK_SECRET_KEY", "dev-key-change-me")

DB_CONFIG = {
    "host": os.environ.get("DB_HOST", "localhost"),
    "user": os.environ.get("DB_USER", "root"),
    "password": os.environ.get("DB_PASSWORD", ""),
    "database": os.environ.get("DB_NAME", "social_media_analysis"),
}


def get_db():
    return mysql.connector.connect(**DB_CONFIG)


def run_query(sql, params=(), fetch=True):
    conn = get_db()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(sql, params)
        if fetch:
            rows = cur.fetchall()
        else:
            conn.commit()
            rows = None
        cur.close()
        return rows
    finally:
        conn.close()


# ---------------------------------------------------------------
# Home
# ---------------------------------------------------------------

@app.route("/")
def index():
    return render_template("index.html")


# ---------------------------------------------------------------
# Data entry: social media platforms
# ---------------------------------------------------------------

@app.route("/media", methods=["GET", "POST"])
def media():
    if request.method == "POST":
        name = request.form["name"].strip()
        if name:
            try:
                run_query("INSERT INTO SocialMedia (name) VALUES (%s)",
                          (name,), fetch=False)
                flash(f"Added platform '{name}'.", "success")
            except mysql.connector.Error as e:
                flash(f"Error: {e.msg}", "danger")
        return redirect(url_for("media"))
    platforms = run_query("SELECT name FROM SocialMedia ORDER BY name")
    return render_template("media.html", platforms=platforms)


# ---------------------------------------------------------------
# Data entry: users
# ---------------------------------------------------------------

@app.route("/users", methods=["GET", "POST"])
def users():
    if request.method == "POST":
        f = request.form
        person_id = f.get("person_id") or None
        try:
            run_query(
                """INSERT INTO SocialMediaUser
                   (username, media_name, first_name, last_name,
                    country_birth, country_residence, age, gender,
                    verified, person_id)
                   VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                (f["username"].strip(), f["media_name"],
                 f.get("first_name") or None, f.get("last_name") or None,
                 f.get("country_birth") or None,
                 f.get("country_residence") or None,
                 f.get("age") or None, f.get("gender") or None,
                 bool(f.get("verified")), person_id),
                fetch=False)
            flash("User added.", "success")
        except mysql.connector.Error as e:
            flash(f"Error: {e.msg}", "danger")
        return redirect(url_for("users"))
    platforms = run_query("SELECT name FROM SocialMedia ORDER BY name")
    user_rows = run_query(
        """SELECT u.*, p.full_name
           FROM SocialMediaUser u
           LEFT JOIN Person p ON u.person_id = p.person_id
           ORDER BY u.media_name, u.username""")
    return render_template("users.html", platforms=platforms, users=user_rows)


# ---------------------------------------------------------------
# Data entry: posts
# ---------------------------------------------------------------

@app.route("/posts", methods=["GET", "POST"])
def posts():
    if request.method == "POST":
        f = request.form
        try:
            posted_at = datetime.strptime(f["posted_at"], "%Y-%m-%dT%H:%M")
            run_query(
                """INSERT INTO Post
                   (username, media_name, posted_at, content, city, state,
                    country, likes, dislikes, has_multimedia)
                   VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                (f["username"], f["media_name"], posted_at, f["content"],
                 f.get("city") or None, f.get("state") or None,
                 f.get("country") or None, f.get("likes") or 0,
                 f.get("dislikes") or 0, bool(f.get("has_multimedia"))),
                fetch=False)
            flash("Post added.", "success")
        except ValueError:
            flash("Invalid datetime format.", "danger")
        except mysql.connector.Error as e:
            flash(f"Error: {e.msg}", "danger")
        return redirect(url_for("posts"))
    user_rows = run_query(
        "SELECT username, media_name FROM SocialMediaUser "
        "ORDER BY media_name, username")
    recent = run_query(
        "SELECT * FROM Post ORDER BY posted_at DESC LIMIT 25")
    return render_template("posts.html", users=user_rows, posts=recent)


# ---------------------------------------------------------------
# Data entry: institutes and projects
# ---------------------------------------------------------------

@app.route("/institutes", methods=["GET", "POST"])
def institutes():
    if request.method == "POST":
        name = request.form["name"].strip()
        if name:
            try:
                run_query("INSERT INTO Institute (name) VALUES (%s)",
                          (name,), fetch=False)
                flash(f"Added institute '{name}'.", "success")
            except mysql.connector.Error as e:
                flash(f"Error: {e.msg}", "danger")
        return redirect(url_for("institutes"))
    rows = run_query("SELECT name FROM Institute ORDER BY name")
    return render_template("institutes.html", institutes=rows)


@app.route("/projects", methods=["GET", "POST"])
def projects():
    if request.method == "POST":
        f = request.form
        try:
            run_query(
                """INSERT INTO Project
                   (project_name, manager_first, manager_last,
                    institute_name, start_date, end_date)
                   VALUES (%s,%s,%s,%s,%s,%s)""",
                (f["project_name"].strip(), f.get("manager_first") or None,
                 f.get("manager_last") or None, f["institute_name"],
                 f.get("start_date") or None, f.get("end_date") or None),
                fetch=False)
            # Fields are entered comma-separated
            for field in [s.strip() for s in
                          f.get("fields", "").split(",") if s.strip()]:
                run_query(
                    "INSERT INTO ProjectField (project_name, field_name) "
                    "VALUES (%s,%s)",
                    (f["project_name"].strip(), field), fetch=False)
            flash("Project added.", "success")
        except mysql.connector.Error as e:
            flash(f"Error: {e.msg}", "danger")
        return redirect(url_for("projects"))
    insts = run_query("SELECT name FROM Institute ORDER BY name")
    projs = run_query(
        """SELECT p.*, GROUP_CONCAT(pf.field_name
                  ORDER BY pf.field_name SEPARATOR ', ') AS fields
           FROM Project p
           LEFT JOIN ProjectField pf ON p.project_name = pf.project_name
           GROUP BY p.project_name
           ORDER BY p.project_name""")
    return render_template("projects.html", institutes=insts, projects=projs)


# ---------------------------------------------------------------
# Data entry: assign posts to projects, record results
# ---------------------------------------------------------------

@app.route("/assign", methods=["GET", "POST"])
def assign():
    if request.method == "POST":
        f = request.form
        try:
            run_query(
                "INSERT INTO ProjectPost (project_name, post_id) "
                "VALUES (%s,%s)",
                (f["project_name"], f["post_id"]), fetch=False)
            flash("Post assigned to project.", "success")
        except mysql.connector.Error as e:
            flash(f"Error: {e.msg}", "danger")
        return redirect(url_for("assign"))
    projs = run_query("SELECT project_name FROM Project ORDER BY project_name")
    post_rows = run_query(
        "SELECT post_id, username, media_name, "
        "LEFT(content, 60) AS preview FROM Post ORDER BY post_id")
    assigned = run_query(
        """SELECT pp.project_name, pp.post_id,
                  LEFT(p.content, 60) AS preview
           FROM ProjectPost pp JOIN Post p ON pp.post_id = p.post_id
           ORDER BY pp.project_name, pp.post_id""")
    return render_template("assign.html", projects=projs,
                           posts=post_rows, assigned=assigned)


@app.route("/results", methods=["GET", "POST"])
def results():
    if request.method == "POST":
        f = request.form
        try:
            run_query(
                """INSERT INTO AnalysisResult
                   (project_name, post_id, field_name, value)
                   VALUES (%s,%s,%s,%s)
                   ON DUPLICATE KEY UPDATE value = VALUES(value)""",
                (f["project_name"], f["post_id"], f["field_name"],
                 f.get("value") or None), fetch=False)
            flash("Result saved.", "success")
        except mysql.connector.Error as e:
            flash(f"Error: {e.msg}", "danger")
        return redirect(url_for("results"))
    pairs = run_query(
        "SELECT project_name, post_id FROM ProjectPost "
        "ORDER BY project_name, post_id")
    fields = run_query(
        "SELECT project_name, field_name FROM ProjectField "
        "ORDER BY project_name, field_name")
    return render_template("results.html", pairs=pairs, fields=fields)


# ---------------------------------------------------------------
# Query 1: filter posts by criteria
# ---------------------------------------------------------------

@app.route("/query/posts", methods=["GET", "POST"])
def query_posts():
    rows = None
    if request.method == "POST":
        f = request.form
        clauses, params = [], []
        if f.get("media_name"):
            clauses.append("p.media_name = %s")
            params.append(f["media_name"])
        if f.get("start"):
            clauses.append("p.posted_at >= %s")
            params.append(f["start"])
        if f.get("end"):
            clauses.append("p.posted_at <= %s")
            params.append(f["end"])
        if f.get("username"):
            clauses.append("p.username = %s")
            params.append(f["username"])
        if f.get("first_name"):
            clauses.append("u.first_name = %s")
            params.append(f["first_name"])
        if f.get("last_name"):
            clauses.append("u.last_name = %s")
            params.append(f["last_name"])
        where = ("WHERE " + " AND ".join(clauses)) if clauses else ""
        rows = run_query(
            f"""SELECT p.*,
                       GROUP_CONCAT(DISTINCT pp.project_name
                                    SEPARATOR ', ') AS projects
                FROM Post p
                JOIN SocialMediaUser u
                  ON p.username = u.username
                 AND p.media_name = u.media_name
                LEFT JOIN ProjectPost pp ON p.post_id = pp.post_id
                {where}
                GROUP BY p.post_id
                ORDER BY p.posted_at DESC""", tuple(params))
    platforms = run_query("SELECT name FROM SocialMedia ORDER BY name")
    return render_template("query_posts.html", platforms=platforms, rows=rows)


# ---------------------------------------------------------------
# Query 2: experiment results with field coverage
# ---------------------------------------------------------------

@app.route("/query/experiment", methods=["GET", "POST"])
def query_experiment():
    rows, coverage, chosen = None, None, None
    if request.method == "POST":
        chosen = request.form["project_name"]
        rows = run_query(
            """SELECT pp.post_id, LEFT(p.content, 80) AS preview,
                      ar.field_name, ar.value
               FROM ProjectPost pp
               JOIN Post p ON pp.post_id = p.post_id
               LEFT JOIN AnalysisResult ar
                 ON ar.project_name = pp.project_name
                AND ar.post_id = pp.post_id
               WHERE pp.project_name = %s
               ORDER BY pp.post_id, ar.field_name""", (chosen,))
        coverage = run_query(
            """SELECT pf.field_name,
                      COUNT(ar.value) AS posts_with_value,
                      (SELECT COUNT(*) FROM ProjectPost
                       WHERE project_name = %s) AS total_posts,
                      ROUND(100 * COUNT(ar.value) /
                            NULLIF((SELECT COUNT(*) FROM ProjectPost
                                    WHERE project_name = %s), 0), 1)
                          AS pct_coverage
               FROM ProjectField pf
               LEFT JOIN AnalysisResult ar
                 ON ar.project_name = pf.project_name
                AND ar.field_name = pf.field_name
               WHERE pf.project_name = %s
               GROUP BY pf.field_name
               ORDER BY pf.field_name""", (chosen, chosen, chosen))
    projs = run_query("SELECT project_name FROM Project ORDER BY project_name")
    return render_template("query_experiment.html", projects=projs,
                           rows=rows, coverage=coverage, chosen=chosen)


# ---------------------------------------------------------------
# Query 3: combined query — posts matching criteria plus all
# analysis results attached to them (graduate requirement)
# ---------------------------------------------------------------

@app.route("/query/combined", methods=["GET", "POST"])
def query_combined():
    rows = None
    if request.method == "POST":
        f = request.form
        clauses, params = [], []
        if f.get("media_name"):
            clauses.append("p.media_name = %s")
            params.append(f["media_name"])
        if f.get("start"):
            clauses.append("p.posted_at >= %s")
            params.append(f["start"])
        if f.get("end"):
            clauses.append("p.posted_at <= %s")
            params.append(f["end"])
        if f.get("username"):
            clauses.append("p.username = %s")
            params.append(f["username"])
        where = ("WHERE " + " AND ".join(clauses)) if clauses else ""
        rows = run_query(
            f"""SELECT p.post_id, p.username, p.media_name, p.posted_at,
                       LEFT(p.content, 80) AS preview,
                       ar.project_name, ar.field_name, ar.value
                FROM Post p
                LEFT JOIN AnalysisResult ar ON p.post_id = ar.post_id
                {where}
                ORDER BY p.post_id, ar.project_name, ar.field_name""",
            tuple(params))
    platforms = run_query("SELECT name FROM SocialMedia ORDER BY name")
    return render_template("query_combined.html",
                           platforms=platforms, rows=rows)


if __name__ == "__main__":
    app.run(debug=True)
