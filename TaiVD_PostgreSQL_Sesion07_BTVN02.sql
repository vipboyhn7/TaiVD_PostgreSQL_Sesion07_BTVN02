create database seesion_07;

create schema btvn02;

set search_path to btvn02;

CREATE TABLE customer
(
    customer_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(100),
    email       VARCHAR(100),
    phone       VARCHAR(15)
);

CREATE TABLE orders
(
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customer (customer_id),
    total_amount DECIMAL(10, 2),
    order_date   DATE
);

INSERT INTO customer (full_name, email, phone)
VALUES ('Nguyễn Văn Tài', 'tai@gmail.com', '0901234567'),
       ('Trần Thị Thảo', 'thao@gmail.com', '0912345678');

INSERT INTO orders (customer_id, total_amount, order_date)
VALUES (1, 500000.00, '2026-05-10'),
       (1, 1500000.00, '2026-05-15'),
       (2, 2500000.00, '2026-06-01');

--1. Tạo một View tên v_order_summary hiển thị:
--a. full_name, total_amount, order_date
--b. (ẩn thông tin email và phone)
create view v_order_summary as
select c.full_name, o.total_amount, o.order_date
from customer c
         join orders o on c.customer_id = o.customer_id;

--2. Viết truy vấn để xem tất cả dữ liệu từ View
select *
from v_order_summary;

--3. Tạo 1 view lấy về thông tin của tất cả các đơn hàng với điều kiện total_amount >= 1 triệu. Sau đó bạn hãy cập nhật lại thông tin 1 bản ghi trong view đó nhé.
create view v_high_value_order as
select *
from orders
where total_amount >= 1000000;

select *
from v_high_value_order;

update v_high_value_order
set total_amount = 1800000
where order_id = 2;

--4. Tạo một View thứ hai v_monthly_sales thống kê tổng doanh thu mỗi tháng
create view v_monthly_sales as
select to_char(order_date, 'yyyy-mm') as month,
       sum(total_amount)              as total_revenue
from orders
group by to_char(order_date, 'yyyy-mm');

select *
from v_monthly_sales;

--5. Thử DROP View và ghi chú sự khác biệt giữa DROP VIEW và DROP MATERIALIZED VIEW trong PostgreSQL
drop view v_monthly_sales;


-- Ghi chú sự khác biệt giữa
/* DROP VIEW và DROP MATERIALIZED VIEW

Để hiểu sự khác biệt khi DROP, chúng ta cần hiểu bản chất của 2 loại View này trong PostgreSQL:
VIEW thông thường (Standard View):* Bản chất: Chỉ là một câu lệnh SQL được lưu lại dưới dạng một bảng "ảo". Nó không hề lưu trữ dữ liệu thật trên ổ cứng.
   Mỗi lần bạn gõ SELECT * FROM View, PostgreSQL sẽ chạy lại từ đầu câu truy vấn gốc.
Khi dùng DROP VIEW tên_view: Hệ thống chỉ đơn giản là xóa bỏ cái "công thức" (định nghĩa) đó đi, hoàn toàn nhẹ nhàng và không ảnh hưởng đến dữ liệu vật lý.

MATERIALIZED VIEW (View "Vật lý hóa"):
Bản chất: Đây là loại View cao cấp. Nó chạy câu lệnh SQL và lưu hẳn kết quả thành dữ liệu vật lý xuống ổ cứng.
    Nhờ vậy, khi truy vấn sẽ cực kỳ nhanh (do không phải tính toán lại), nhưng dữ liệu có thể bị "cũ" nếu bảng gốc thay đổi (cần phải chạy lệnh REFRESH MATERIALIZED VIEW để cập nhật).
Khi dùng DROP MATERIALIZED VIEW tên_view: Hệ thống không chỉ xóa công thức mà còn xóa toàn bộ file dữ liệu vật lý mà View này đã lưu trên ổ cứng, giải phóng lại dung lượng lưu trữ cho Database.

 */