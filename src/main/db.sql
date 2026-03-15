-- Tabla de usuarios
CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Roles simplificados
CREATE TABLE roles (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE user_roles (
    user_id BIGINT NOT NULL,
    role_id BIGINT NOT NULL,
    PRIMARY KEY (user_id, role_id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (role_id) REFERENCES roles(id)
);

-- Tabla de partes del cuerpo con ENUM
CREATE TABLE body_parts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name ENUM(
        'Pecho',
        'Espalda',
        'Hombro',
        'Triceps',
        'Biceps',
        'Antebrazo',
        'Abdomen',
        'Cuadriceps',
        'Isquiotibiales',
        'Gluteos',
        'Abductores',
        'Aductores',
        'Pantorrilla'
    ) NOT NULL UNIQUE,
    icon_path VARCHAR(255)
);

-- Tabla de ejercicios relacionados con partes del cuerpo
CREATE TABLE exercises (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    body_part_id BIGINT NOT NULL,
    FOREIGN KEY (body_part_id) REFERENCES body_parts(id)
);

-- Tabla para registrar los ejercicios realizados por el usuario
CREATE TABLE user_exercises (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    exercise_id BIGINT NOT NULL,
    sets INT,
    repetitions INT,
    weight DECIMAL(6,2),
    date_performed DATE NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (exercise_id) REFERENCES exercises(id)
);

ALTER TABLE exercises 
ADD COLUMN description TEXT,
ADD COLUMN image_url VARCHAR(255),
ADD COLUMN video_url VARCHAR(255);

CREATE TABLE user_exercise_sets (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_exercise_id BIGINT NOT NULL,
    set_number INT NOT NULL, 
    repetitions INT,
    weight DECIMAL(6,2),
    FOREIGN KEY (user_exercise_id) REFERENCES user_exercises(id) ON DELETE CASCADE
);

ALTER TABLE users 
ADD COLUMN date_of_birth DATE,
ADD COLUMN weight DECIMAL(5,2),           -- Weight in kg (e.g., 75.50)
ADD COLUMN height DECIMAL(5,2),           -- Height in cm (e.g., 178.50)
ADD COLUMN muscle_mass DECIMAL(5,2),      -- Muscle mass percentage (e.g., 40.50%)
ADD COLUMN body_fat DECIMAL(5,2),         -- Body fat percentage (e.g., 15.50%)
ADD COLUMN goal ENUM(
    'MASA_MUSCULAR',           -- Aumento masa muscular
    'PERDIDA_DE_PESO',           -- Pérdida de peso
    'MEJORA_DE_FUERZA',  -- Mejora de fuerza
    'MEJORA_DE_RESISTENCIA', -- Mejora de resistencia
    'MANTENIMIENTO',           -- Mantenimiento
    'FITNESS_GENERAL'        -- Fitness general
),
ADD COLUMN training_location ENUM(
    'CASA',     -- Casa
    'GYM',      -- Gimnasio
    'AIRE_LIBRE/PARQUE'   -- Aire libre / parque
);


-- Tabla de asignaciones de rutinas
CREATE TABLE workout_assignments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    assigned_date DATE NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    assigned_by BIGINT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (assigned_by) REFERENCES users(id)
);

-- Tabla de ejercicios asignados
CREATE TABLE assigned_exercises (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    workout_assignment_id BIGINT NOT NULL,
    exercise_id BIGINT NOT NULL,
    scheduled_date DATE,
    day_of_week INT,
    recommended_sets INT,
    recommended_repetitions INT,
    recommended_weight DOUBLE,
    notes TEXT,
    completed BOOLEAN DEFAULT FALSE,
    completed_date TIMESTAMP,
    completed_user_exercise_id BIGINT,
    FOREIGN KEY (workout_assignment_id) REFERENCES workout_assignments(id) ON DELETE CASCADE,
    FOREIGN KEY (exercise_id) REFERENCES exercises(id),
    FOREIGN KEY (completed_user_exercise_id) REFERENCES user_exercises(id)
);

-- Índices para mejorar el rendimiento
CREATE INDEX idx_workout_user ON workout_assignments(user_id);
CREATE INDEX idx_assigned_exercise_workout ON assigned_exercises(workout_assignment_id);
CREATE INDEX idx_assigned_exercise_date ON assigned_exercises(scheduled_date);
CREATE INDEX idx_assigned_exercise_day ON assigned_exercises(day_of_week);


-- Tabla para sesiones de entrenamiento
CREATE TABLE workout_sessions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    workout_assignment_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    total_duration_seconds BIGINT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (workout_assignment_id) REFERENCES workout_assignments(id),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Tabla para sesiones de ejercicios
CREATE TABLE exercise_sessions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    workout_session_id BIGINT NOT NULL,
    assigned_exercise_id BIGINT NOT NULL,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    duration_seconds BIGINT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (workout_session_id) REFERENCES workout_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (assigned_exercise_id) REFERENCES assigned_exercises(id)
);

-- Tabla para sesiones de series
CREATE TABLE set_sessions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    exercise_session_id BIGINT NOT NULL,
    set_number INT NOT NULL,
    actual_repetitions INT,
    actual_weight DOUBLE,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    duration_seconds BIGINT,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (exercise_session_id) REFERENCES exercise_sessions(id) ON DELETE CASCADE
);

-- Índices para mejorar el rendimiento
CREATE INDEX idx_workout_session_workout ON workout_sessions(workout_assignment_id);
CREATE INDEX idx_workout_session_user ON workout_sessions(user_id);
CREATE INDEX idx_exercise_session_workout ON exercise_sessions(workout_session_id);
CREATE INDEX idx_exercise_session_exercise ON exercise_sessions(assigned_exercise_id);
CREATE INDEX idx_set_session_exercise ON set_sessions(exercise_session_id);


CREATE TABLE refresh_tokens (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    token VARCHAR(255) NOT NULL UNIQUE,
    user_id BIGINT NOT NULL,
    expiry_date TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Índice para mejorar el rendimiento
CREATE INDEX idx_refresh_token_user ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_token_expiry ON refresh_tokens(expiry_date);

ALTER TABLE set_sessions 
ADD COLUMN comments TEXT;


ALTER TABLE users 
ADD COLUMN is_new BOOLEAN DEFAULT FALSE NOT NULL;

UPDATE users SET is_new = FALSE WHERE is_new IS NULL;

CREATE INDEX idx_users_is_new ON users(is_new);


ALTER TABLE users 
MODIFY COLUMN training_location VARCHAR(50) NULL;


SELECT DISTINCT training_location, LENGTH(training_location) as length 
FROM users 
WHERE training_location IS NOT NULL;


-- Cambiar video_url de VARCHAR(255) a TEXT para URLs largas de Firebase
ALTER TABLE exercises 
MODIFY COLUMN video_url TEXT;

CREATE TABLE user_monthly_metrics (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    year INT NOT NULL,
    month INT NOT NULL,
    
    -- Métricas corporales
    weight DECIMAL(5,2),
    height DECIMAL(5,2),
    muscle_mass DECIMAL(5,2),
    body_fat DECIMAL(5,2),
    
    -- Métricas adicionales (futuro)
    bmi DECIMAL(4,2),
    body_water_percentage DECIMAL(5,2),
    bone_mass DECIMAL(5,2),
    visceral_fat INT,
    metabolic_age INT,
    
    -- Circunferencias corporales
    chest_circumference DECIMAL(5,2),
    waist_circumference DECIMAL(5,2),
    hip_circumference DECIMAL(5,2),
    arm_circumference DECIMAL(5,2),
    thigh_circumference DECIMAL(5,2),
    
    -- Metadatos
    recorded_by BIGINT, -- ID del admin/trainer que registró
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Constraints
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (recorded_by) REFERENCES users(id),
    UNIQUE KEY unique_user_year_month (user_id, year, month)
);

-- Índices para optimizar consultas
CREATE INDEX idx_user_monthly_year ON user_monthly_metrics(user_id, year);
CREATE INDEX idx_user_monthly_date ON user_monthly_metrics(user_id, year, month);
CREATE INDEX idx_monthly_metrics_date ON user_monthly_metrics(year, month);

ALTER TABLE user_monthly_metrics MODIFY COLUMN notes LONGTEXT;