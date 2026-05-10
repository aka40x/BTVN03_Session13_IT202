USE rikkeiclinicdb;

CREATE TABLE Price_Changes_Log(
	Log_Id INT PRIMARY KEY AUTO_INCREMENT,
	medicine_id INT,
    Old_Price DECIMAL(18, 2) NOT NULL,
    New_Price DECIMAL(18, 2) NOT NULL,
    Status VARCHAR(100),
    Difference_Amount DECIMAL(18, 2) NOT NULL
);

DELIMITER //
	CREATE TRIGGER Check_Before_Update_Money
	BEFORE UPDATE 
	ON medicines
	FOR EACH ROW
BEGIN 
	IF NEW.price = 0 OR NEW.price < 0 THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
	END IF;
END //
DELIMITER ;

DELIMITER //
	CREATE TRIGGER Insert_After_Update_Money
	AFTER UPDATE 
	ON medicines
	FOR EACH ROW
BEGIN
	DECLARE p_Status VARCHAR(255);
    DECLARE p_Difference_Amount DECIMAL(18, 2) DEFAULT 0.00;
    
    SET p_Difference_Amount = NEW.price - OLD.price;
    
    IF p_Difference_Amount > 0 THEN
		SET p_Status = 'TĂNG GIÁ';
	ELSE 
		SET p_Status = 'GIẢM GIÁ';
	END IF;
    
	INSERT INTO price_changes_log (medicine_id, Old_Price, New_Price, `Status`, Difference_Amount)
	VALUES
		(OLD.medicine_id, OLD.price, NEW.price, p_Status, p_Difference_Amount);
	
END //
DELIMITER ;

UPDATE medicines
SET price = 20000.00
WHERE medicine_id = 1;


UPDATE medicines
SET price = 2000.00
WHERE medicine_id = 2;
	
    
UPDATE medicines
SET price = -6000.00
WHERE medicine_id = 1;
	