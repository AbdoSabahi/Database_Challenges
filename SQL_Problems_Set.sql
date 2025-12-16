-- =========================================
-- Problem 1 – Sales with Product Names
-- =========================================
SELECT 
    p.product_name,
    s.year,
    s.price
FROM Sales s
JOIN Product p
    ON s.product_id = p.product_id;

-- =========================================
-- Problem 2 – Customers with No Transactions
-- =========================================
SELECT
    v.customer_id,
    COUNT(*) AS count_no_trans
FROM Visits AS v
LEFT JOIN Transactions AS t
    ON t.visit_id = v.visit_id
WHERE t.transaction_id IS NULL
GROUP BY v.customer_id;

-- =========================================
-- Problem 3 – Employees with EmployeeUNI
-- =========================================
SELECT 
    eu.unique_id,
    e.name
FROM Employees AS e
LEFT JOIN EmployeeUNI AS eu
    ON e.id = eu.id;

-- =========================================
-- Problem 4 – Weather Next Day Comparison
-- =========================================
SELECT w1.id
FROM Weather w1
JOIN Weather w0
    ON w1.recordDate = DATEADD(day, 1, w0.recordDate)
WHERE w1.temperature > w0.temperature;

-- =========================================
-- Problem 5 – Employee Department Match with NULL Handling
-- =========================================
SELECT 
    e.emp_name,
    ISNULL(d.dept_name, 'Unassigned') AS dept_name
FROM Employees AS e
LEFT JOIN Departments AS d
    ON e.dept_id = d.dept_id;

-- =========================================
-- Problem 6 – Product Search with Pattern Matching
-- =========================================
SELECT 
    p.product_name,
    s.supplier_name
FROM Products AS p
LEFT JOIN Suppliers AS s
    ON p.supplier_id = s.supplier_id
WHERE p.product_name LIKE '%Phone%';

-- =========================================
-- Problem 7 – Complete Customer Order Report
-- =========================================
SELECT
    COALESCE(c.customer_id, o.customer_id) AS customer_id,
    (c.first_name + ' ' + c.last_name) AS full_name,
    c.email,
    o.order_id,
    o.order_date,
    o.amount
FROM Customers AS c
FULL OUTER JOIN Orders AS o
    ON c.customer_id = o.customer_id;

-- =========================================
-- Problem 8 – Library Book Management Normalization
-- =========================================
WITH AuthorsAgg AS (
    SELECT 
        ba.book_id,
        STRING_AGG(a.author_name, ', ') AS authors
    FROM BookAuthors ba
    JOIN Authors a ON a.author_id = ba.author_id
    GROUP BY ba.book_id
),
GenresAgg AS (
    SELECT 
        bg.book_id,
        STRING_AGG(g.genre_name, ', ') AS genres
    FROM BookGenres bg
    JOIN Genres g ON g.genre_id = bg.genre_id
    GROUP BY bg.book_id
)
SELECT 
    b.book_id,
    b.book_title,
    aa.authors,
    p.publisher_id,
    p.publisher_name,
    p.publisher_city,
    ga.genres
FROM Books b
LEFT JOIN Publishers p ON b.publisher_id = p.publisher_id
LEFT JOIN AuthorsAgg aa ON b.book_id = aa.book_id
LEFT JOIN GenresAgg ga ON b.book_id = ga.book_id;

-- =========================================
-- Problem 9 – Student Course Registration Normalization
-- =========================================
SELECT
    s.student_id,
    s.student_name,
    s.student_email,
    c.course_id,
    i.instructor_name,
    d.dept_name,
    d.dept_building
FROM Students s
LEFT JOIN StudentCourses sc ON s.student_id = sc.student_id
LEFT JOIN Courses c ON sc.course_id = c.course_id
LEFT JOIN CourseInstructors ci ON c.course_id = ci.course_id
LEFT JOIN Instructors i ON ci.instructor_id = i.instructor_id
LEFT JOIN Departments d ON i.dept_id = d.dept_id
ORDER BY s.student_id, c.course_id;

-- =========================================
-- Problem 10 – Hospital Patient Records Normalization
-- =========================================
WITH Phones AS (
    SELECT patient_id, STRING_AGG(phone, ', ') AS patient_phones
    FROM PatientPhones
    GROUP BY patient_id
),
Dates AS (
    SELECT patient_id, doctor_id, clinic_id,
           STRING_AGG(CONVERT(VARCHAR(10), appointment_date, 23), ', ')
           WITHIN GROUP (ORDER BY appointment_date) AS appointment_dates
    FROM Appointments
    GROUP BY patient_id, doctor_id, clinic_id
)
SELECT
    p.patient_name,
    ph.patient_phones,
    d.doctor_name,
    d.doctor_id,
    s.specialization_name AS specialization,
    c.clinic_name,
    dt.appointment_dates
FROM Dates dt
JOIN Patients p ON p.patient_id = dt.patient_id
LEFT JOIN Phones ph ON ph.patient_id = dt.patient_id
JOIN Doctors d ON d.doctor_id = dt.doctor_id
JOIN Specializations s ON s.specialization_id = d.specialization_id
JOIN Clinics c ON c.clinic_id = dt.clinic_id
ORDER BY p.patient_name, d.doctor_id, c.clinic_name;
