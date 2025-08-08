-- Create extensions if needed
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create initial schema
CREATE SCHEMA IF NOT EXISTS public;

-- Grant permissions
GRANT ALL ON SCHEMA public TO local;
GRANT ALL ON ALL TABLES IN SCHEMA public TO local;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO local;
