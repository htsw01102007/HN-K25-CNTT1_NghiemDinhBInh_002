CREATE DATABASE IF NOT EXISTS db_gym;
USE db_gym;

CREATE TABLE Members (
	member_id VARCHAR(5) NOT NULL PRIMARY KEY,
	full_name VARCHAR(100) NOT NULL,
	email VARCHAR(100) NOT NULL,
	phone VARCHAR(15) NOT NULL,
	membership_type VARCHAR(50) NOT NULL,
	join_date DATE NOT NULL
);

CREATE TABLE Trainers (
	trainer_id VARCHAR(5) NOT NULL PRIMARY KEY,
	full_name VARCHAR(100) NOT NULL,
	specialty VARCHAR(100) NOT NULL,
	experience INT NOT NULL,
	salary DECIMAL(12,2) NOT NULL
);

CREATE TABLE Classes (
	class_id VARCHAR(5) NOT NULL PRIMARY KEY,
	class_name VARCHAR(100) NOT NULL,
	trainer_id VARCHAR(5),
    FOREIGN KEY (trainer_id) REFERENCES Trainers(trainer_id),
	schedule_time DATETIME NOT NULL,
	max_capacity INT NOT NULL,
	fee DECIMAL(10,2) NOT NULL
); 

CREATE TABLE Enrollments(
	enrollment_id INT NOT NULL PRIMARY KEY,
	class_id VARCHAR(5),
    FOREIGN KEY (class_id) REFERENCES Classes(class_id),
	member_id VARCHAR(5),
	FOREIGN KEY (member_id) REFERENCES Members(member_id), 
	status VARCHAR(20) NOT NULL,
	enroll_date DATE NOT NULL,
    CONSTRAINT unique_class_mem UNIQUE (class_id, member_id)
);

INSERT INTO Members VALUES
	('M01', 'Nguyễn Văn An', 'an.nguyen@gmail.com', 0912345678, 'Premium', '2025-01-15'),
	('M02', 'Trần Thị Bình', 'binh.tran@gmail.com', 0987654321, 'VIP', '2025-02-20'),
	('M03', 'Lê Hoàng Cường', 'cuong.le@gmail.com', 0978123456, 'Basic', '2025-03-10'),
	('M04', 'Phạm Minh Dũng', 'dung.pham@gmail.com', 0909876543, 'Premium', '2025-04-05');
    
INSERT INTO Trainers VALUES 
	('T01', 'Coach Alex', 'Strength Training', 8, 25000000),
	('T02', 'Huấn luyện viên Lan', 'Yoga & Pilates', 6, 18000000),
	('T03', 'Coach Minh', 'Functional Fitness', 10, 30000000);
    
INSERT INTO Classes VALUES
	('C01', 'Morning Strength', 'T01', '2025-11-10 06:30:00', 20, 150000),
	('C02', 'Yoga Flow', 'T02', '2025-11-10 17:30:00', 15, 120000),
	('C03', 'HIIT Burn', 'T03', '2025-11-11 18:00:00', 18, 180000),
	('C04', 'Power Lifting', 'T01', '2025-11-12 07:00:00', 12, 200000);

INSERT INTO Enrollments VALUES
	(1, 'C01', 'M01', 'Confirmed', '2025-11-01'),
    (2, 'C02', 'M02', 'Confirmed', '2025-11-02'),
	(3, 'C01', 'M03', 'Canceled', '2025-11-03'),
    (4, 'C04', 'M01', 'Confirmed', '2025-11-05'),
    (5, 'C03', 'M04', 'Pending', '2025-11-06');
    
-- ------------------------------------------------------------------ --

-- Lớp C03 (HIIT Burn) có nhu cầu cao → tăng học phí (fee) thêm 20%.
UPDATE Classes
SET fee = fee * 1.2
WHERE class_id = 'C03';

-- Cập nhật membership_type của thành viên M02 thành 'VIP Elite'.
UPDATE Members
SET membership_type = 'VIP Elite'
WHERE member_id = 'M02';

-- Xóa tất cả các đơn đăng ký có trạng thái 'Canceled'.
DELETE FROM Enrollments
WHERE status = 'Canceled';

-- Thêm ràng buộc cho cột fee trong bảng Classes: học phí phải >= 0.
ALTER TABLE Classes 
ADD CHECK(fee >= 0);

-- Thiết lập giá trị mặc định cho cột status trong bảng Enrollments là 'Pending'.
ALTER TABLE Enrollments
MODIFY COLUMN status VARCHAR(20) DEFAULT 'Pending';

-- Thêm cột gender (VARCHAR(10)) vào bảng Members sau khi tạo bảng (giá trị có thể là 'Male', 'Female', 'Other').
ALTER TABLE Members
ADD COLUMN gender VARCHAR(10);

-- ------------------------------------------------------------------ --

-- Liệt kê tất cả các lớp học có chuyên môn liên quan đến "Strength" hoặc "Fitness".
SELECT * FROM Classes
WHERE class_name LIKE '%Strength%' OR class_name LIKE '%Fitness%';

-- Lấy thông tin full_name, email của những thành viên có tên chứa ký tự 'n' .
SELECT full_name, email FROM Members
WHERE full_name like '%n%';

-- Hiển thị danh sách các lớp học gồm class_id, class_name, schedule_time, sắp xếp theo schedule_time tăng dần.
SELECT class_id, class_name, schedule_time FROM Classes
ORDER BY schedule_time;

-- Lấy ra 3 lớp học có học phí (fee) thấp nhất.
SELECT * FROM Classes
ORDER BY fee
LIMIT 3;

-- Hiển thị class_name, specialty từ bảng Classes và Trainers, bỏ qua lớp đầu tiên và lấy 2 lớp tiếp theo.
SELECT c.class_name, t.specialty 
FROM Classes AS c
JOIN Trainers AS t ON c.trainer_id = t.trainer_id
LIMIT 2 OFFSET 1;

-- Giảm 15% học phí cho tất cả các lớp học diễn ra vào buổi sáng (trước 12:00).
UPDATE Classes
SET fee = fee * 0.85
WHERE HOUR(schedule_time) < 12;

-- Chuyển đổi toàn bộ full_name của thành viên trong bảng Members thành chữ in hoa.
UPDATE Members
SET full_name = UPPER(full_name);

-- Xóa tất cả các lớp học có học phí bằng 0 (nếu có) và đảm bảo xử lý ràng buộc khóa ngoại với bảng Enrollments.
DELETE FROM Classes
WHERE fee = 0;

-- ------------------------------------------------------------------ --

-- Hiển thị enrollment_id, full_name (thành viên), class_name, full_name →  thay bằng trainer_full_name của các đơn đăng ký có trạng thái 'Confirmed'.
SELECT e.enrollment_id, m.full_name, c.class_name, t.full_name AS trainer_full_name
FROM Enrollments AS e
JOIN Members AS m ON e.member_id = m.member_id
JOIN Classes AS c ON e.class_id = c.class_id
JOIN Trainers AS t ON c.trainer_id = t.trainer_id
WHERE e.status = 'Confirmed';

-- Liệt kê tất cả các lớp học (class_name) và thời gian (schedule_time) tương ứng. Hiển thị cả những lớp chưa có thành viên nào đăng ký.
SELECT class_name, schedule_time FROM Classes;

-- Tính tổng số đơn đăng ký theo từng trạng thái (status).
SELECT COUNT(status) AS total, status FROM enrollments
GROUP BY status;

-- Thống kê số lượng lớp học mà mỗi thành viên đã đăng ký. Chỉ hiển thị những thành viên đăng ký từ 2 lớp trở lên.
SELECT m.full_name, COUNT(e.member_id) AS total_class
FROM Enrollments AS e
JOIN Members AS m ON e.member_id = m.member_id
GROUP BY m.full_name
HAVING COUNT(e.member_id) >= 2;

-- Lấy thông tin các lớp học có học phí thấp hơn học phí trung bình của tất cả các lớp.
SELECT * FROM Classes
WHERE fee <= (
	SELECT AVG(fee) FROM Classes
);

-- Hiển thị full_name và membership_type của những thành viên đã đăng ký tham gia lớp "Morning Strength".
SELECT m.full_name, m.membership_type
FROM Enrollments AS e
JOIN Members AS m ON e.member_id = m.member_id
JOIN Classes AS c ON e.class_id = c.class_id
WHERE c.class_name = 'Morning Strength';

-- Liệt kê danh sách các lớp học diễn ra trong tháng 11 năm 2025.
SELECT * FROM Classes
WHERE MONTH(schedule_time) = 11 AND YEAR(schedule_time) = 2025;
