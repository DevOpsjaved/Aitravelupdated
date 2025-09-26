-- Create user and database for Travel App
CREATE USER travel_user WITH PASSWORD 'travel_password';
CREATE DATABASE travel_app OWNER travel_user;
GRANT ALL PRIVILEGES ON DATABASE travel_app TO travel_user;

-- Connect to travel_app database and grant schema privileges
\c travel_app;
GRANT ALL ON SCHEMA public TO travel_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO travel_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO travel_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO travel_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO travel_user;