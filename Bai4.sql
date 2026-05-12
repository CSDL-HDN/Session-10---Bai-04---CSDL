CREATE DATABASE SS10_BAI4_DB;
USE SS10_BAI4_DB;

CREATE TABLE Pharmacy_Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Drug_Name VARCHAR(255),
    Batch_Number VARCHAR(50),
    Expiry_Date DATE,
    Quantity INT
);

INSERT INTO Pharmacy_Inventory (Drug_Name, Batch_Number, Expiry_Date, Quantity)
VALUES 
('Paracetamol', 'BN123', '2027-12-31', 1000),
('Antibiotic A', 'BN456', '2026-05-20', 500),
('Vitamin C', 'BN789', '2025-10-15', 2000);

CREATE INDEX single_index_drug on Pharmacy_inventory (Drug_name);
CREATE INDEX single_index_expiry_date on Pharmacy_inventory (Expiry_Date);

explain analyze Select * from Pharmacy_Inventory where Drug_name ='Paracetamol';
-- -> Index lookup on Pharmacy_Inventory using single_index_drug (Drug_Name='Paracetamol')  (cost=0.35 rows=1) (actual time=0.0258..0.0274 rows=1 loops=1)
explain analyze Select * from pharmacy_inventory where expiry_date = '2026-05-20';
-- -> Filter: (pharmacy_inventory.Expiry_Date = DATE'2026-05-20')  (cost=0.55 rows=1) (actual time=0.0262..0.029 rows=1 loops=1)
-- -> Index lookup on pharmacy_inventory using single_index_expiry_date (Expiry_Date=DATE'2026-05-20')  (cost=0.35 rows=1) (actual time=0.029..0.0308 rows=1 loops=1)
      
drop index single_index_drug on pharmacy_inventory;
drop index single_index_expiry_date on pharmacy_inventory;
CREATE INDEX composite_index on pharmacy_inventory (drug_name, expiry_date);

explain analyze Select * from Pharmacy_Inventory where Drug_name ='Paracetamol';
-- -> Index lookup on Pharmacy_Inventory using composite_index (Drug_Name='Paracetamol')  (cost=0.35 rows=1) (actual time=0.024..0.0262 rows=1 loops=1)
explain analyze Select * from pharmacy_inventory where expiry_date = '2026-05-20';
-- -> Filter: (pharmacy_inventory.Expiry_Date = DATE'2026-05-20')  (cost=0.55 rows=1) (actual time=0.0258..0.0288 rows=1 loops=1)
    -- -> Table scan on pharmacy_inventory  (cost=0.55 rows=3) (actual time=0.0232..0.027 rows=3 loops=1)
 
 -- Khi chạy index độc lập thì tìm cả hai đều nhanh, nhưng khi composite thì khi tìm *(a,b)* b thì nó lại lâu hơn vì nó phải quét lại toàn bộ bảng, nhưng tìm a thì vẫn nhanh 
 
 -- Index độc lập giúp tìm kiếm linh hoạt trên từng cột riêng lẻ, trong khi Composite Index chỉ thực sự phát huy hiệu quả khi truy vấn chứa cột đầu tiên của Index (Quy tắc Left-most Prefix) hoặc kết hợp cả hai cột; việc lạm dụng Index sẽ làm tăng dung lượng lưu trữ và chậm thao tác ghi dữ liệu (INSERT/UPDATE).

EXPLAIN ANALYZE 
SELECT * FROM Pharmacy_Inventory WHERE Drug_Name LIKE '%cetamol%';
-- -> Filter: (pharmacy_inventory.Drug_Name like '%cetamol%')  (cost=0.55 rows=1) (actual time=0.0367..0.043 rows=1 loops=1)
  --   -> Table scan on Pharmacy_Inventory  (cost=0.55 rows=3) (actual time=0.0336..0.0388 rows=3 loops=1)
  
  -- Dùng cách trên sẽ làm nó quét lại toàn bộ bảng, Index bị vô hiệu hóa khi dùng LIKE với dấu % ở đầu vì phá vỡ nguyên tắc tìm kiếm tiền tố của cấu trúc B-Tree. Để tối ưu, nên chuyển sang sử dụng Full-text Index cho các cột văn bản hoặc đảm bảo từ khóa tìm kiếm bắt đầu bằng ký tự xác định để tận dụng Index sẵn có.
  -- Giải pháp đầu tiên: sử dụng keyword%
  -- Giải pháp thứ hai: sử dụng full-text search 
  -- Tạo Full-text index cho cột Drug_Name
CREATE FULLTEXT INDEX idx_fts_drug_name ON Pharmacy_Inventory(Drug_Name);

SELECT * FROM Pharmacy_Inventory 
WHERE MATCH(Drug_Name) AGAINST('Paracetamol' IN NATURAL LANGUAGE MODE);
 