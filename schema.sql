-- Social Media Analysis Database Schema
-- MySQL / MariaDB
-- Drop in reverse dependency order

DROP TABLE IF EXISTS AnalysisResult;
DROP TABLE IF EXISTS ProjectPost;
DROP TABLE IF EXISTS ProjectField;
DROP TABLE IF EXISTS Project;
DROP TABLE IF EXISTS Institute;
DROP TABLE IF EXISTS Post;
DROP TABLE IF EXISTS SocialMediaUser;
DROP TABLE IF EXISTS Person;
DROP TABLE IF EXISTS SocialMedia;

-- -------------------------------------------------------
-- Core social-media / user entities
-- -------------------------------------------------------

CREATE TABLE SocialMedia (
    name VARCHAR(100) NOT NULL,
    PRIMARY KEY (name)
);

-- A real-world person who may own multiple accounts
CREATE TABLE Person (
    person_id INT AUTO_INCREMENT NOT NULL,
    full_name VARCHAR(200),          -- optional
    PRIMARY KEY (person_id)
);

CREATE TABLE SocialMediaUser (
    username          VARCHAR(40)  NOT NULL,
    media_name        VARCHAR(100) NOT NULL,
    first_name        VARCHAR(100),
    last_name         VARCHAR(100),
    country_birth     VARCHAR(100),
    country_residence VARCHAR(100),
    age               INT          CHECK (age >= 0),
    gender            VARCHAR(50),
    verified          BOOLEAN,
    person_id         INT,           -- NULL means unknown / not linked
    PRIMARY KEY (username, media_name),
    FOREIGN KEY (media_name) REFERENCES SocialMedia(name),
    FOREIGN KEY (person_id)  REFERENCES Person(person_id)
);

-- -------------------------------------------------------
-- Post
-- A user cannot post more than once to the same media at
-- the exact same minute, but CAN post to different media
-- simultaneously. Enforced by the UNIQUE constraint on
-- (username, media_name, posted_at).
-- -------------------------------------------------------

CREATE TABLE Post (
    post_id        INT AUTO_INCREMENT NOT NULL,
    username       VARCHAR(40)  NOT NULL,
    media_name     VARCHAR(100) NOT NULL,
    posted_at      DATETIME     NOT NULL,   -- minute precision
    content        TEXT         NOT NULL,
    city           VARCHAR(100),
    state          VARCHAR(100),
    country        VARCHAR(100),
    likes          INT DEFAULT 0 CHECK (likes >= 0),
    dislikes       INT DEFAULT 0 CHECK (dislikes >= 0),
    has_multimedia BOOLEAN DEFAULT FALSE,   -- media stored as URL in text
    PRIMARY KEY (post_id),
    UNIQUE (username, media_name, posted_at),
    FOREIGN KEY (username, media_name)
        REFERENCES SocialMediaUser(username, media_name)
);

-- -------------------------------------------------------
-- Research entities
-- -------------------------------------------------------

CREATE TABLE Institute (
    name VARCHAR(200) NOT NULL,
    PRIMARY KEY (name)
);

CREATE TABLE Project (
    project_name   VARCHAR(200) NOT NULL,
    manager_first  VARCHAR(100),
    manager_last   VARCHAR(100),
    institute_name VARCHAR(200) NOT NULL,
    start_date     DATE,
    end_date       DATE,
    PRIMARY KEY (project_name),
    FOREIGN KEY (institute_name) REFERENCES Institute(name),
    CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
);

-- Analysis fields a project tracks (defined per project)
CREATE TABLE ProjectField (
    project_name VARCHAR(200) NOT NULL,
    field_name   VARCHAR(100) NOT NULL,
    PRIMARY KEY (project_name, field_name),
    FOREIGN KEY (project_name) REFERENCES Project(project_name)
);

-- Which posts are assigned to which projects
CREATE TABLE ProjectPost (
    project_name VARCHAR(200) NOT NULL,
    post_id      INT NOT NULL,
    PRIMARY KEY (project_name, post_id),
    FOREIGN KEY (project_name) REFERENCES Project(project_name),
    FOREIGN KEY (post_id)      REFERENCES Post(post_id)
);

-- Partial results supported: a (project, post) pair may have
-- values for some fields and not others.
CREATE TABLE AnalysisResult (
    project_name VARCHAR(200) NOT NULL,
    post_id      INT NOT NULL,
    field_name   VARCHAR(100) NOT NULL,
    value        VARCHAR(500),
    PRIMARY KEY (project_name, post_id, field_name),
    FOREIGN KEY (project_name, post_id)
        REFERENCES ProjectPost(project_name, post_id),
    FOREIGN KEY (project_name, field_name)
        REFERENCES ProjectField(project_name, field_name)
);
