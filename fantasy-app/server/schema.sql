-- Fantasy Baseball Platform: full database schema
--
-- Rebuilt from the April 2026 dump (users, leagues, teams, players) plus the
-- columns and tables the backend controllers use today.
-- Run once on an empty database, e.g. in the Supabase SQL editor.

-- Accounts. Passwords are bcrypt hashes (authController.js).
CREATE TABLE users (
    id          SERIAL PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    email       VARCHAR(100) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Leagues. team_add = open to new teams; draft = draft in progress.
CREATE TABLE leagues (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(200) NOT NULL,
    owner_id        INTEGER REFERENCES users(id),
    team_add        BOOLEAN NOT NULL DEFAULT TRUE,
    draft           BOOLEAN NOT NULL DEFAULT FALSE,
    draft_complete  BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Leagues are joined by name, case-insensitively (joinLeague).
CREATE UNIQUE INDEX leagues_name_lower_key ON leagues (LOWER(name));

-- One team per user per league, up to 16 per league.
CREATE TABLE teams (
    id                   SERIAL PRIMARY KEY,
    name                 VARCHAR(200) NOT NULL,
    user_id              INTEGER REFERENCES users(id),
    league_id            INTEGER REFERENCES leagues(id) ON DELETE CASCADE,
    draft_order          INTEGER,
    total_season_points  DOUBLE PRECISION NOT NULL DEFAULT 0,
    UNIQUE (user_id, league_id)
);

-- MLB players. id is the ESPN athlete id, supplied by the app (not generated).
CREATE TABLE players (
    id                INTEGER PRIMARY KEY,
    name              VARCHAR(200) NOT NULL,
    "position"        VARCHAR(100),
    team              VARCHAR(200),
    projected_points  DOUBLE PRECISION
);

-- Rosters. points = the player's points in today's games.
CREATE TABLE team_players (
    id         SERIAL PRIMARY KEY,
    team_id    INTEGER NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
    player_id  INTEGER NOT NULL REFERENCES players(id),
    league_id  INTEGER REFERENCES leagues(id) ON DELETE CASCADE,
    slot       VARCHAR(50),
    points     DOUBLE PRECISION NOT NULL DEFAULT 0,
    UNIQUE (team_id, player_id)
);

CREATE INDEX team_players_league_idx ON team_players (league_id);

-- Daily points history. Standings sum these, leaving out Bench and Any slots.
CREATE TABLE daily_scores (
    id         SERIAL PRIMARY KEY,
    team_id    INTEGER NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
    player_id  INTEGER NOT NULL REFERENCES players(id),
    points     DOUBLE PRECISION NOT NULL DEFAULT 0,
    slot       VARCHAR(50),
    day        DATE NOT NULL DEFAULT CURRENT_DATE,
    UNIQUE (team_id, player_id, day)
);

-- Trade offers between two teams in a league.
CREATE TABLE trades (
    id            SERIAL PRIMARY KEY,
    league_id     INTEGER REFERENCES leagues(id) ON DELETE CASCADE,
    from_team_id  INTEGER NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
    to_team_id    INTEGER NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
    status        VARCHAR(20) NOT NULL DEFAULT 'pending'
                  CHECK (status IN ('pending', 'accepted', 'rejected')),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Players in each trade. team_id = the team giving the player up.
CREATE TABLE trade_players (
    id         SERIAL PRIMARY KEY,
    trade_id   INTEGER NOT NULL REFERENCES trades(id) ON DELETE CASCADE,
    team_id    INTEGER NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
    player_id  INTEGER NOT NULL REFERENCES players(id)
);
