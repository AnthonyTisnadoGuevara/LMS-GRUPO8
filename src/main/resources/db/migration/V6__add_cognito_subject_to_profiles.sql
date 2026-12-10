ALTER TABLE profiles ADD COLUMN cognito_sub VARCHAR(100);
CREATE UNIQUE INDEX ux_profiles_cognito_sub ON profiles(cognito_sub) WHERE cognito_sub IS NOT NULL;
