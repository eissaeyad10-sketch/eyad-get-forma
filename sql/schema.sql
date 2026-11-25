-- FitPlan AI database schema (PostgreSQL)
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'user' CHECK (role IN ('user','admin')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS user_profiles (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  goal VARCHAR(30) NOT NULL CHECK (goal IN ('strength','endurance','flexibility','general')),
  experience_level SMALLINT NOT NULL CHECK (experience_level BETWEEN 1 AND 3),
  equipment TEXT[] NOT NULL DEFAULT ARRAY['bodyweight'],
  preferred_activities TEXT[] NOT NULL DEFAULT '{}',
  training_days SMALLINT[] NOT NULL DEFAULT '{}',
  session_minutes SMALLINT NOT NULL DEFAULT 30 CHECK (session_minutes IN (20,30,45,60)),
  inspiration_id VARCHAR(40),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS exercises (
  id VARCHAR(40) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  description TEXT NOT NULL,
  muscle_groups TEXT[] NOT NULL DEFAULT '{}',
  equipment VARCHAR(30) NOT NULL,
  movement_category VARCHAR(30) NOT NULL,
  difficulty SMALLINT NOT NULL CHECK (difficulty BETWEEN 1 AND 3),
  easier_alternative_id VARCHAR(40) REFERENCES exercises(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS athletes (
  id VARCHAR(40) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  sport VARCHAR(80) NOT NULL,
  inspiration_category VARCHAR(30) NOT NULL,
  description TEXT NOT NULL,
  image_url TEXT,
  image_credit TEXT
);

CREATE TABLE IF NOT EXISTS workout_plans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  goal VARCHAR(30) NOT NULL,
  experience_level SMALLINT NOT NULL CHECK (experience_level BETWEEN 1 AND 3),
  summary TEXT NOT NULL,
  plan_data JSONB NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_workout_plans_user_created ON workout_plans(user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS workout_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  workout_plan_id UUID REFERENCES workout_plans(id) ON DELETE SET NULL,
  workout_date DATE NOT NULL,
  completed BOOLEAN NOT NULL DEFAULT FALSE,
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, workout_plan_id, workout_date)
);
CREATE INDEX IF NOT EXISTS idx_progress_user_date ON workout_progress(user_id, workout_date DESC);

-- Exercise catalogue from the current FitPlan AI prototype
INSERT INTO exercises (id,name,description,muscle_groups,equipment,movement_category,difficulty,easier_alternative_id) VALUES
('chairsq','Chair Squat','Sit to a chair and stand up with control.',ARRAY['Quads','Glutes'],'bodyweight','squat',1,NULL),
('bwsq','Bodyweight Squat','Sit your hips back, then drive up through the heels.',ARRAY['Quads','Glutes'],'bodyweight','squat',1,'chairsq'),
('gobsq','Goblet Squat','Hold a dumbbell at the chest and squat with control.',ARRAY['Quads','Glutes','Core'],'dumbbells','squat',2,'bwsq'),
('wallpu','Wall Push-up','Push away from a wall with a straight body.',ARRAY['Chest','Triceps'],'bodyweight','push',1,NULL),
('pu','Push-up','Lower your chest with control and press back up.',ARRAY['Chest','Shoulders','Triceps'],'bodyweight','push',2,'wallpu'),
('sup','Superman Hold','Lie face down and gently lift arms and legs.',ARRAY['Back','Glutes'],'bodyweight','pull',1,NULL),
('bandrow','Band Row','Pull a resistance band toward your ribs.',ARRAY['Back','Biceps'],'bands','pull',2,'sup'),
('bridge','Glute Bridge','Lift your hips from the floor with control.',ARRAY['Glutes','Hamstrings'],'bodyweight','hinge',1,NULL),
('deadbug','Dead Bug','Lower opposite arm and leg while keeping your back steady.',ARRAY['Core'],'bodyweight','core',1,NULL),
('plank','Plank','Hold a comfortable straight-body position.',ARRAY['Core','Shoulders'],'bodyweight','core',2,'deadbug'),
('walk','Brisk Walk','A steady walk at a comfortable pace.',ARRAY['Legs','Heart'],'bodyweight','cardio',1,NULL),
('jog','Jog Intervals','Alternate easy jogging with walking when appropriate.',ARRAY['Legs','Heart'],'bodyweight','cardio',2,'walk'),
('catcow','Cat-Cow','Move slowly between gentle arching and rounding.',ARRAY['Spine','Core'],'bodyweight','mobility',1,NULL),
('hipfl','Hip Flexor Stretch','Gently stretch the front of the hip without forcing range.',ARRAY['Hips','Quads'],'bodyweight','mobility',1,NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO athletes (id,name,sport,inspiration_category,description) VALUES
('salah','Mohamed Salah','Football','endurance','Known for pace, stamina and consistent performance.'),
('ronaldo','Cristiano Ronaldo','Football','strength','Known for disciplined training and long-term athletic performance.'),
('messi','Lionel Messi','Football','general','Known for balance, agility and quick changes of direction.'),
('lebron','LeBron James','Basketball','strength','Known for strength, conditioning and career longevity.'),
('serena','Serena Williams','Tennis','strength','Known for explosive power and competitive resilience.'),
('biles','Simone Biles','Gymnastics','flexibility','Known for strength, flexibility and body control.'),
('kip','Eliud Kipchoge','Marathon running','endurance','Known for disciplined and consistent endurance training.')
ON CONFLICT (id) DO NOTHING;
