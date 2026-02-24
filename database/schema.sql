-- 1. Create database
DROP DATABASE IF EXISTS polylearn_db;
CREATE DATABASE polylearn_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE polylearn_db;

SELECT * FROM users;
CREATE TABLE IF NOT EXISTS users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    role ENUM('student', 'teacher', 'admin') DEFAULT 'student',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL,
    is_active BOOLEAN DEFAULT TRUE
);
USE polylearn_db;

-- Tingnan kung may users
SELECT * FROM users;

-- O hanapin ang specific email
SELECT user_id, username, email, role, is_active FROM users WHERE email = 'rembenares3@gmail.com';
INSERT INTO users (username, email, password_hash, full_name, role, is_active) 
VALUES 
('rembenares', 'rembenares3@gmail.com', '$2a$10$N9qo8uLOickgx2ZMRZoMye3HvJ3p2pZUZWTW2V7qH6KZQ8eR7nB1O', 'Rem Benares', 'student', 1);

CREATE TABLE teachers (
    teacher_id INT PRIMARY KEY,
    user_id INT UNIQUE NOT NULL,
    department VARCHAR(100),
    qualification TEXT,
    years_experience INT DEFAULT 0,
    bio TEXT,
    rating DECIMAL(3,2) DEFAULT 0.00,
    total_students INT DEFAULT 0,
    total_lessons INT DEFAULT 0,
    specialization TEXT,
    available_hours TEXT,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_rating (rating)
);

SELECT * FROM lessons;
CREATE TABLE IF NOT EXISTS lessons (
    lesson_id INT AUTO_INCREMENT PRIMARY KEY,
    lesson_name ENUM('mathease', 'polylearn', 'factolearn') NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    UNIQUE KEY unique_lesson_active (lesson_name, is_active)
);

INSERT INTO lessons (lesson_name, is_active) VALUES
('polylearn', TRUE);


CREATE TABLE IF NOT EXISTS course_modules (
    module_id INT AUTO_INCREMENT PRIMARY KEY,
    lesson_id INT NOT NULL,
    module_name VARCHAR(100) NOT NULL,
    module_order INT NOT NULL,
    description TEXT,
    estimated_duration_minutes INT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (lesson_id) REFERENCES lessons(lesson_id) ON DELETE CASCADE,
    UNIQUE KEY unique_module_order (lesson_id, module_order)
);
SELECT * FROM course_modules;

INSERT INTO course_modules (lesson_id, module_name, module_order, description, estimated_duration_minutes) VALUES
((SELECT lesson_id FROM lessons WHERE lesson_name = 'polylearn'), 
 'Dividing Polynomials Using Long and Synthetic Division', 1, 
 'Dividing Polynomials Using Long and Synthetic Division introduces efficient methods for dividing polynomials to 
 find quotients and remainders, helping simplify expressions and solve algebraic problems.', 60);

CREATE TABLE IF NOT EXISTS module_topics (
    topic_id INT AUTO_INCREMENT PRIMARY KEY,
    module_id INT NOT NULL,
    topic_title VARCHAR(200) NOT NULL,
    topic_order INT NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (module_id) REFERENCES course_modules(module_id) ON DELETE CASCADE,
    UNIQUE KEY unique_topic_order (module_id, topic_order)
);

INSERT INTO module_topics (module_id, topic_title, topic_order, description) VALUES
(1, 'Dividing Polynomials Using Long and Synthetic Division?', 1, 'Dividing Polynomials Using Long and Synthetic Division');





DROP TABLE IF EXISTS topic_content_items;
CREATE TABLE topic_content_items (
    content_id INT AUTO_INCREMENT PRIMARY KEY,
    topic_id INT NOT NULL,
    content_type ENUM('video', 'audio', 'pdf', 'interactive', 'text', 'quiz', 'practice') NOT NULL,
    content_title VARCHAR(200),
    content_description TEXT,
    content_url VARCHAR(500),
    content_order INT NOT NULL,
    content_duration_minutes INT,
    
    -- Video-specific columns
    video_filename VARCHAR(255),
    video_path VARCHAR(500),
    video_size BIGINT,
    video_duration_seconds INT,
    thumbnail_url VARCHAR(500),
    video_metadata JSON,
    
    -- Audio-specific columns
    audio_filename VARCHAR(255),
    audio_path VARCHAR(500),
    audio_duration_seconds INT,
    
    -- Status columns
    is_required BOOLEAN DEFAULT TRUE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (topic_id) REFERENCES module_topics(topic_id) ON DELETE CASCADE,
    UNIQUE KEY unique_content_order (topic_id, content_order)
);

-- Insert the lesson content (CORRECT INSERT STATEMENT)
INSERT INTO topic_content_items (
    topic_id, 
    content_type, 
    content_title,
    content_description,
    content_order,
    content_duration_minutes,
    content_url,
    video_filename,
    video_path,
    video_size,
    video_duration_seconds,
    video_metadata,
    is_required,
    is_active
) VALUES (
    1,  -- topic_id
    'video',  -- content_type
    'Dividing Polynomials Using Long and Synthetic Division',
    'This lesson covers polynomial division methods including long division and synthetic division, essential for simplifying complex polynomial expressions.',
    1,  -- content_order
    12,  -- content_duration_minutes
    'http://localhost:5000/videos/quarter1-polynomial-equations.mp4',
    'quarter1-polynomial-equations.mp4',
    '/videos/quarter1-polynomial-equations.mp4',
    16170813,  -- video_size in bytes
    720,  -- video_duration_seconds (12 minutes)
    '{"resolution": "1080p", "format": "mp4", "codec": "h264", "bitrate": "5000kbps"}',
    TRUE,
    TRUE
);

ALTER TABLE topic_content_items 
ADD COLUMN content_description TEXT AFTER content_title;

UPDATE topic_content_items 
SET content_description = 'This lesson covers polynomial division methods including long division and synthetic division, essential for simplifying complex polynomial expressions.'
WHERE content_id = 1;




SELECT * FROM topic_content_items;
SELECT * FROM user_content_progress;
DROP TABLE IF EXISTS user_content_progress;
CREATE TABLE IF NOT EXISTS user_content_progress (
    progress_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content_id INT NOT NULL,
    completion_status ENUM('not_started', 'in_progress', 'completed') DEFAULT 'not_started',
    time_spent_seconds INT DEFAULT 0,
    last_accessed TIMESTAMP NULL,
    completed_at TIMESTAMP NULL,
    score DECIMAL(5,2),
    notes TEXT,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (content_id) REFERENCES topic_content_items(content_id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_content (user_id, content_id)
);

DROP TABLE IF EXISTS video_uploads;
CREATE TABLE IF NOT EXISTS video_uploads (
    upload_id INT AUTO_INCREMENT PRIMARY KEY,
    content_id INT NOT NULL,
    original_filename VARCHAR(255),
    stored_filename VARCHAR(255),
    file_path VARCHAR(500),
    file_size BIGINT,
    duration_seconds INT,
    resolution VARCHAR(20),
    uploaded_by INT NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (content_id) REFERENCES topic_content_items(content_id) ON DELETE CASCADE,
    FOREIGN KEY (uploaded_by) REFERENCES users(user_id) ON DELETE CASCADE
);

SELECT * FROM video_uploads;
INSERT INTO video_uploads (
    content_id,
    original_filename,
    stored_filename,
    file_path,
    file_size,
    duration_seconds,
    resolution,
    uploaded_by,
    is_active
) VALUES (
    1, 
    'quarter1-polynomial-equations.mp4',
    'quarter1-polynomial-equations.mp4',
    '/videos/quarter1-polynomial-equations.mp4',
    16170813, 
    720,       -- 12 minutes
    '1280x720',
    1,         -- uploaded by user_id 2 (teacher/admin)
    TRUE
);



ALTER TABLE topic_content_items 
ADD COLUMN content_description TEXT AFTER content_title;

UPDATE topic_content_items 
SET content_description = 'This lesson covers polynomial division methods including long division and synthetic division, essential for simplifying complex polynomial expressions.'
WHERE content_id = 1;


-- Create the missing user_progress table (for backward compatibility)
CREATE TABLE IF NOT EXISTS user_progress (
    progress_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    lessons_completed INT DEFAULT 0,
    exercises_completed INT DEFAULT 0,
    quiz_score DECIMAL(5,2) DEFAULT 0,
    average_time INT DEFAULT 0,
    streak_days INT DEFAULT 0,
    achievements INT DEFAULT 0,
    accuracy_rate DECIMAL(5,2) DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_progress (user_id)
);

ALTER TABLE lessons ADD COLUMN lesson_order INT DEFAULT 0;

UPDATE lessons SET lesson_order = 1 WHERE lesson_name = 'polylearn';

UPDATE topic_content_items 
SET content_description = '# Dividing Polynomials Using Long and Synthetic Division

## Introduction
Polynomial division is a fundamental concept in algebra that allows us to simplify complex polynomial expressions and solve equations.

## Learning Objectives
By the end of this lesson, you should be able to:
1. Divide polynomials using long division method
2. Apply synthetic division for linear divisors
3. Identify when to use each method
4. Solve polynomial equations using division

## Key Concepts

### Long Division Method
Long division of polynomials follows a process similar to numerical long division:
1. Arrange both dividend and divisor in descending order
2. Divide the first term of dividend by first term of divisor
3. Multiply the result by the divisor
4. Subtract from the dividend
5. Repeat until remainder has lower degree than divisor

**Example**: Divide (2x³ + 3x² - 5x + 2) by (x + 2)

### Synthetic Division
Synthetic division is a shortcut method when dividing by a linear factor (x - c):
1. Write the coefficients of the dividend
2. Bring down the leading coefficient
3. Multiply and add through the process
4. The last number is the remainder

**Example**: Divide (x³ - 6x² + 11x - 6) by (x - 2)

## Step-by-Step Examples

### Example 1: Long Division
Divide 4x³ - 8x² + 6x - 2 by 2x - 1

**Step 1**: Set up division
**Step 2**: Divide 4x³ by 2x = 2x²
**Step 3**: Multiply 2x²(2x - 1) = 4x³ - 2x²
**Step 4**: Subtract to get -6x² + 6x
**Step 5**: Continue the process...

### Example 2: Synthetic Division
Divide x⁴ - 16 by x - 2

**Step 1**: Coefficients: 1, 0, 0, 0, -16
**Step 2**: c = 2
**Step 3**: Apply synthetic division...

## Practice Problems

1. **Basic Level**: (3x² + 5x - 2) ÷ (x + 2)
2. **Intermediate**: (x³ - 3x² + 4x - 2) ÷ (x - 1)
3. **Advanced**: (2x⁴ - 3x³ + x² - 5) ÷ (x² + 1)

## Common Mistakes to Avoid
- Forgetting to include zero coefficients for missing terms
- Making sign errors during subtraction
- Not writing remainder in proper form
- Confusing when to use long vs synthetic division

## Real-World Applications
Polynomial division is used in:
- Engineering calculations
- Computer graphics algorithms
- Economics models
- Physics equations

## Summary
- Long division works for any divisor
- Synthetic division only works for linear divisors (x - c)
- Both methods give quotient and remainder
- Remainder Theorem: If dividing f(x) by (x - c), remainder is f(c)

## Next Steps
1. Complete the practice exercises
2. Try the interactive quiz
3. Review the video examples
4. Ask questions in the discussion forum'
WHERE content_id = 1;

