CREATE TABLE profiles (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), email varchar(320) NOT NULL UNIQUE,
 password_hash varchar(100) NOT NULL, first_name varchar(100) NOT NULL, last_name varchar(100) NOT NULL,
 role varchar(20) NOT NULL CHECK (role IN ('ADMIN','TEACHER','STUDENT')), active boolean NOT NULL DEFAULT true,
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE refresh_tokens (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), profile_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
 token_hash char(64) NOT NULL UNIQUE, expires_at timestamptz NOT NULL, created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(), revoked_at timestamptz
);
CREATE INDEX idx_refresh_tokens_profile ON refresh_tokens(profile_id);

