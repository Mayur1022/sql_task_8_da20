
create table student_data (
id serial primary key,
stud_name varchar,
email varchar,
age int,
mob_no int,
course varchar,
batch_no varchar
);

insert into student_data (id,stud_name,email,age,mob_no,course,batch_no) 
values (1,'raisy','raisy@gmail',18,'4561311','Hotel Managemet','HM15'),
       (2,'rohit','rohit@gmail',22,'7845586','Event Management','EM10'),
	   (3,'sami','sami@gmail',24,'121545','Tourism Management','TM12'),
	   (4,'mike','mike@gmail',20,'6454556','Food Production','FP20'),
	   (5,'lee','lee@gmail',21,'534623','Bakery','B13');


select * from student_data

----------------------------------

--trigger 1

CREATE OR REPLACE FUNCTION fnt_validate_email()
RETURNS TRIGGER AS $$
BEGIN

--- Check for @ and .com
  IF POSITION('@' IN NEW.email) = 0 OR POSITION('.com' IN NEW.email) = 0 THEN
    RAISE EXCEPTION 'Invalid email format';
  END IF;

--- Lowercase email
  NEW.email := LOWER(NEW.email);

--- Prevent duplicate emails
  IF EXISTS (SELECT 1 FROM student_1 WHERE email = NEW.email AND id != NEW.id) THEN
    RAISE EXCEPTION 'Duplicate email detected';
  END IF;

--- Log email errors 
  RAISE NOTICE 'Email validation passed for %', NEW.email;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trig_validate_email
BEFORE INSERT OR UPDATE ON student_data
FOR EACH ROW EXECUTE FUNCTION fn_validate_email();

INSERT INTO student_data (id, email) 
VALUES (6, 'example@domain.com');

select * from student_data
------------------------------------------------------------------------

--Trigger 2

CREATE OR REPLACE FUNCTION fnt_check_age()
RETURNS TRIGGER AS $$
BEGIN
--- Validate age range
  IF NEW.age < 18 OR NEW.age > 35 THEN
    RAISE EXCEPTION 'Age must be between 18 and 35';
  END IF;

--- Alert when age is 18
  IF NEW.age = 18 THEN
    RAISE NOTICE 'Welcome note: Student is newly eligible';
  END IF;

--- Log validation success
  RAISE NOTICE 'Age validation passed: % years', NEW.age;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trig_check_age
BEFORE INSERT OR UPDATE ON student_data
FOR EACH ROW EXECUTE FUNCTION fnt_check_age();

INSERT INTO student_data (id, email, age) 
VALUES (7, 'freshstudent@campus.com', 22);

select * from student_data
-----------------------------------------------------------

--Trigger 3

CREATE OR REPLACE FUNCTION fnt_validate_course()
RETURNS TRIGGER AS $$
BEGIN
--- Correct spelling
  IF LOWER(NEW.course) = 'hotel managemet' THEN
    NEW.course := 'Hotel Management';
  END IF;

--- Check course against allowed list
  IF NEW.course NOT IN ('Hotel Management', 'Event Management', 'Tourism Management', 'Food Production', 'Bakery') THEN
    RAISE EXCEPTION 'Invalid course name';
  END IF;

--- Auto-assign batch if missing
  IF NEW.batch_no IS NULL THEN
    NEW.batch_no := 'DefaultBatch';
  END IF;

--- Notify admin via log
  RAISE NOTICE 'Course enrollment checked for %', NEW.course;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trig_validate_course
BEFORE INSERT OR UPDATE ON student_data
FOR EACH ROW EXECUTE FUNCTION fnt_validate_course();


INSERT INTO student_data (id, email, age, course, batch_no) 
VALUES (8, 'learner@institute.com', 24, 'Hotel Management', 'HM2025');

select * from student_data

-----------------------------------------------------------------------

--Trigger 4

CREATE OR REPLACE FUNCTION fnt_validate_mobile()
RETURNS TRIGGER AS $$
BEGIN
--- Check numeric format
  IF NEW.mob_no::TEXT ~ '[^0-9]' THEN
    RAISE EXCEPTION 'Mobile number must be numeric';
  END IF;

--- Validate length
  IF LENGTH(NEW.mob_no::TEXT) < 7 THEN
    RAISE EXCEPTION 'Mobile number too short';
  END IF;

--- Format to +91
  IF NOT NEW.mob_no::TEXT LIKE '+91%' THEN
    NEW.mob_no := CAST('+91' || NEW.mob_no::TEXT AS INT);
  END IF;

--- Prevent duplication
  IF EXISTS (SELECT 1 FROM student_1 WHERE mob_no = NEW.mob_no AND id != NEW.id) THEN
    RAISE EXCEPTION 'Mobile number already exists';
  END IF;

--- Notify admin (log simulation)
  RAISE NOTICE 'Mobile number validated successfully';

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trig_validate_mobile
BEFORE INSERT OR UPDATE ON student_data
FOR EACH ROW EXECUTE FUNCTION fnt_validate_mobile();


INSERT INTO student_data (id, email, age, course, batch_no, mob_no)
VALUES (9,'student183@college.com',29,'Tourism Management','Tk2025',9171235);


select * from student_data
------------------------------------------------------------------------