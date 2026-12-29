CREATE TABLE IF NOT EXISTS {athletes} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  uuid CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  rev BIGINT NOT NULL UNIQUE,
  deleted TINYINT(1) NOT NULL DEFAULT 0,
  name TEXT NOT NULL,
  archived TINYINT(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS {coaches} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  uuid CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  rev BIGINT NOT NULL UNIQUE,
  deleted TINYINT(1) NOT NULL DEFAULT 0,
  name TEXT NOT NULL,
  archived TINYINT(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS {trial_distances} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  uuid CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  rev BIGINT NOT NULL UNIQUE,
  deleted TINYINT(1) NOT NULL DEFAULT 0,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  meters INT NULL,
  archived TINYINT(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- What is JSON is in a text column: the JSON type of MySQL would reorder it.
CREATE TABLE IF NOT EXISTS {workouts} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  uuid CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  rev BIGINT NOT NULL UNIQUE,
  deleted TINYINT(1) NOT NULL DEFAULT 0,
  name TEXT NOT NULL,
  parts MEDIUMTEXT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Times are in milliseconds since the epoch everywhere.
CREATE TABLE IF NOT EXISTS {sessions} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  uuid CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  rev BIGINT NOT NULL UNIQUE,
  deleted TINYINT(1) NOT NULL DEFAULT 0,
  workout MEDIUMTEXT NOT NULL,
  status VARCHAR(20) NOT NULL,
  planned_at BIGINT NULL,
  started_at BIGINT NULL,
  finished_at BIGINT NULL,
  note TEXT NOT NULL,
  weather TEXT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS {session_athletes} (
  session_id BIGINT NOT NULL,
  athlete_id BIGINT NOT NULL,
  PRIMARY KEY (session_id, athlete_id),
  FOREIGN KEY (session_id) REFERENCES {sessions} (id) ON DELETE CASCADE,
  FOREIGN KEY (athlete_id) REFERENCES {athletes} (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS {session_coaches} (
  session_id BIGINT NOT NULL,
  coach_id BIGINT NOT NULL,
  PRIMARY KEY (session_id, coach_id),
  FOREIGN KEY (session_id) REFERENCES {sessions} (id) ON DELETE CASCADE,
  FOREIGN KEY (coach_id) REFERENCES {coaches} (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS {trial_runs} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  uuid CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  session_id BIGINT NOT NULL,
  part_id INT NOT NULL,
  round INT NOT NULL,
  distance_id BIGINT NULL,
  distance MEDIUMTEXT NULL,
  start_mode VARCHAR(20) NOT NULL,
  default_interval_ms INT NULL,
  started_at BIGINT NULL,
  FOREIGN KEY (session_id) REFERENCES {sessions} (id) ON DELETE CASCADE,
  FOREIGN KEY (distance_id) REFERENCES {trial_distances} (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS {trial_entries} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  uuid CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  run_id BIGINT NOT NULL,
  position INT NOT NULL,
  gap_ms INT NULL,
  offset_ms INT NOT NULL,
  finish_ms INT NULL,
  status VARCHAR(20) NOT NULL,
  FOREIGN KEY (run_id) REFERENCES {trial_runs} (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS {trial_entry_athletes} (
  entry_id BIGINT NOT NULL,
  athlete_id BIGINT NOT NULL,
  PRIMARY KEY (entry_id, athlete_id),
  FOREIGN KEY (entry_id) REFERENCES {trial_entries} (id) ON DELETE CASCADE,
  FOREIGN KEY (athlete_id) REFERENCES {athletes} (id)
) ENGINE=InnoDB;

-- An account is a coach or an athlete, whichever it points to.
CREATE TABLE IF NOT EXISTS {users} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  coach_id BIGINT NULL UNIQUE,
  athlete_id BIGINT NULL UNIQUE,
  FOREIGN KEY (coach_id) REFERENCES {coaches} (id),
  FOREIGN KEY (athlete_id) REFERENCES {athletes} (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS {tokens} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  device VARCHAR(100) NOT NULL,
  created_at BIGINT NOT NULL,
  used_at BIGINT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES {users} (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- One open invite for each person. A used one is deleted.
CREATE TABLE IF NOT EXISTS {invites} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  coach_id BIGINT NULL UNIQUE,
  athlete_id BIGINT NULL UNIQUE,
  expires_at BIGINT NOT NULL,
  FOREIGN KEY (coach_id) REFERENCES {coaches} (id),
  FOREIGN KEY (athlete_id) REFERENCES {athletes} (id)
) ENGINE=InnoDB;

-- Failed logins, for a few minutes.
CREATE TABLE IF NOT EXISTS {attempts} (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  ip VARCHAR(45) NOT NULL,
  username VARCHAR(50) NULL,
  at BIGINT NOT NULL,
  KEY (ip),
  KEY (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- One row: the last revision given out, and the version of these tables.
CREATE TABLE IF NOT EXISTS {state} (
  id TINYINT PRIMARY KEY,
  rev BIGINT NOT NULL,
  version INT NOT NULL
) ENGINE=InnoDB;

INSERT IGNORE INTO {state} (id, rev, version) VALUES (1, 0, 0);
