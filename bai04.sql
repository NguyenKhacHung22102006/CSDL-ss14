DROP DATABASE IF EXISTS university_management;
CREATE DATABASE university_management;
USE university_management;

CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    student_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL UNIQUE,
    available_seats INT NOT NULL CHECK (available_seats >= 0)
);

CREATE TABLE enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enroll_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO students (student_name) VALUES
('Nguyen Van An'),
('Tran Thi Binh'),
('Le Minh Chau');

INSERT INTO courses (course_name, available_seats) VALUES
('Database Systems', 2),
('Operating Systems', 1),
('Computer Networks', 0);

DELIMITER $$

CREATE PROCEDURE register_course (
    IN p_student_name VARCHAR(50),
    IN p_course_name VARCHAR(100)
)
BEGIN
    DECLARE v_student_id INT;
    DECLARE v_course_id INT;
    DECLARE v_available_seats INT;

    START TRANSACTION;

    SELECT student_id
    INTO v_student_id
    FROM students
    WHERE student_name = p_student_name;

    SELECT course_id, available_seats
    INTO v_course_id, v_available_seats
    FROM courses
    WHERE course_name = p_course_name
    FOR UPDATE;

    IF v_available_seats > 0 THEN
        INSERT INTO enrollments (student_id, course_id)
        VALUES (v_student_id, v_course_id);

        UPDATE courses
        SET available_seats = available_seats - 1
        WHERE course_id = v_course_id;

        COMMIT;
    ELSE
        ROLLBACK;
    END IF;
END$$

DELIMITER ;

CALL register_course('Nguyen Van An', 'Database Systems');

SELECT * FROM students;
SELECT * FROM courses;
SELECT * FROM enrollments;
