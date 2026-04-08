-- 1. Checking duplicate values
-- checking duplicate in raw table first, before moving it to the staging table
with dup_check as(
	select *,
		row_number() over(partition by record_id ,customer_id,account_id, first_name,last_name,email,phone,country,state_region,city,product_line,signup_channel,account_status,transaction_type,
		merchant_category,transaction_amount,fee_amount,currency,exchange_rate,transaction_date,transaction_status,payment_rail,available_balance,credit_score,risk_tier,risk_score,kyc_status,
		chargeback_flag,device_type,app_version,notes) as row_num
	from fintech)
select * from dup_check
where row_num >1

-- create staging table to safely clean and transform data without modifying the original raw dataset
CREATE TABLE fintech_staging (
  `record_id` varchar(50) DEFAULT NULL,
  `customer_id` varchar(50) DEFAULT NULL,
  `account_id` varchar(50) DEFAULT NULL,
  `first_name` varchar(50) DEFAULT NULL,
  `last_name` varchar(50) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `country` varchar(50) DEFAULT NULL,
  `state_region` varchar(50) DEFAULT NULL,
  `city` varchar(50) DEFAULT NULL,
  `product_line` varchar(50) DEFAULT NULL,
  `signup_channel` varchar(50) DEFAULT NULL,
  `account_status` varchar(50) DEFAULT NULL,
  `transaction_type` varchar(50) DEFAULT NULL,
  `merchant_category` varchar(50) DEFAULT NULL,
  `transaction_amount` varchar(50) DEFAULT NULL,
  `fee_amount` varchar(50) DEFAULT NULL,
  `currency` varchar(50) DEFAULT NULL,
  `exchange_rate` varchar(50) DEFAULT NULL,
  `transaction_date` varchar(50) DEFAULT NULL,
  `transaction_status` varchar(50) DEFAULT NULL,
  `payment_rail` varchar(50) DEFAULT NULL,
  `available_balance` varchar(50) DEFAULT NULL,
  `credit_score` varchar(50) DEFAULT NULL,
  `risk_tier` varchar(50) DEFAULT NULL,
  `risk_score` varchar(50) DEFAULT NULL,
  `kyc_status` varchar(50) DEFAULT NULL,
  `chargeback_flag` varchar(50) DEFAULT NULL,
  `device_type` varchar(50) DEFAULT NULL,
  `app_version` varchar(50) DEFAULT NULL,
  `notes` varchar(50) DEFAULT null,
   `row_num` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- insert value from raw table and added row_num for flagging the duplicate values
insert into fintech_staging select *, row_number() over(partition by record_id ,customer_id,account_id, first_name,last_name,email,phone,country,state_region,city,product_line,signup_channel,account_status,transaction_type,
		merchant_category,transaction_amount,fee_amount,currency,exchange_rate,transaction_date,transaction_status,payment_rail,available_balance,credit_score,risk_tier,risk_score,kyc_status,
		chargeback_flag,device_type,app_version,notes) as row_num
from fintech 

-- removing duplicates
delete from fintech_staging
where row_num > 1

-- Check remaining duplicates
with duplicate_ids as (
	select record_id, count(*)
	from fintech_staging
	group by 1
	having count(*) > 1
)
select *
from fintech_staging
where record_id in (select record_id from duplicate_ids)
order by record_id asc;


-- 2. Standardize missing and inconsistent values, to ensure consistent handling of missing data
-- create a function for formatting the new_name values into Proper format
DELIMITER $$
CREATE FUNCTION PROPER(inputStr VARCHAR(255)) 
RETURNS VARCHAR(255) DETERMINISTIC NO SQL READS SQL DATA
BEGIN
    DECLARE result VARCHAR(255) DEFAULT '';
    DECLARE word VARCHAR(255);
    SET inputStr = LOWER(TRIM(inputStr));
    WHILE LENGTH(inputStr) > 0 DO
        SET word = SUBSTRING_INDEX(inputStr, ' ', 1);
        SET result = CONCAT(result, ' ', CONCAT(UPPER(LEFT(word, 1)), SUBSTRING(word, 2)));
        SET inputStr = SUBSTRING(inputStr, LENGTH(word) + 2);
    END WHILE;
    RETURN TRIM(result);
END$$
DELIMITER ;

update fintech_staging
set record_id = case 
	when record_id in('',null,'-',' ') then null
	when record_id like '%unknown%' or record_id like 'nan' or record_id like '%null%' or record_id like '%/%' then null
	else upper(trim(record_id))
end

update fintech_staging
set customer_id = null
where length(customer_id) < 7 or customer_id like '%unknown'

update fintech_staging
set customer_id = upper(customer_id)

update fintech_staging
set account_id = null
	where length(account_id) < 7 or account_id like '%unknown'

update fintech_staging
set account_id = upper(account_id)

alter table fintech_staging 
add column new_email varchar(100)

update fintech_staging
set new_email = case 
	when length(email) < 10 then null 
	when length(email) >= 10 and email not like '%@%' then lower(REPLACE(email, ' at ', '@'))
	else lower(email)
end

alter table fintech_staging 
add column new_first_name varchar(100)

update fintech_staging
set new_first_name = case 
	when length(first_name) < 2 or first_name like '%unknown%' or first_name like 'nan' or first_name like '%/%' or first_name like '%null%'then null
	else trim(first_name)
	end
	
alter table fintech_staging 
add column new_last_name varchar(100)

update fintech_staging
set new_last_name = case 
	when length(last_name) < 2 or last_name like '%unknown%' or last_name like 'nan' or last_name like '%/%' then null
	else trim(last_name)
	end 
	
update fintech_staging 
set phone = case
	when length(phone)<7 or phone like '%unknown%' then null
	else REGEXP_REPLACE(phone, '[^0-9]', '')
end

update fintech_staging
set country = case 
	when length(trim(country))>2 then null
	when country in('', ' ','-')  then null
	else upper(trim(country))
end	
	
update fintech_staging
set state_region = case 
	when length(trim(state_region))>2 then null
	when state_region in('', ' ','-')  then null
	else upper(trim(state_region))
end

update fintech_staging
set city = case 
	when length(trim(city))<5 then null
	else proper(trim(city))
end

update fintech_staging
set product_line = case 
	when length(trim(product_line))<2 then null
	when product_line in('', ' ','-','nan','null') then null
	when product_line like '%n/a%' then null
	when product_line like '%bnpl%' then 'BNPL'
	when product_line like '%smb%banking%' then 'SMB Banking'
	else proper(trim(product_line))
end

update fintech_staging
set signup_channel = case 
	when signup_channel in('', ' ','-','nan','null') then null
	when signup_channel like '%n/a%' then null
	when signup_channel like '%unknown%' then 'Unknown'
	else trim(signup_channel)
end 	

	
-- 3. Filling the blank value in first_name and last_name from email	
update fintech_staging
set new_first_name = case
	when length(first_name) < 2 and length(new_email) > 5 then trim(SUBSTRING_INDEX(new_email,'.',1))
	when new_first_name is null and new_email is not null then trim(SUBSTRING_INDEX(new_email,'.',1))
	else trim(new_first_name)
end

update fintech_staging
set new_first_name = trim(substring(new_email,1,7))
where new_first_name like'%@%'

update fintech_staging
set new_last_name = case
	when length(new_last_name) < 2 and length(new_email) > 5 then trim(REGEXP_REPLACE(
        SUBSTRING_INDEX(SUBSTRING_INDEX(new_email, '@', 1), '.', -1), 
        '[0-9]', 
        ''))
       when new_last_name like '%unknown%' then trim(REGEXP_REPLACE(
        SUBSTRING_INDEX(SUBSTRING_INDEX(new_email, '@', 1), '.', -1), 
        '[0-9]', 
        ''))
        when new_last_name is null and new_email is not null then trim(REGEXP_REPLACE(
        SUBSTRING_INDEX(SUBSTRING_INDEX(new_email, '@', 1), '.', -1), 
        '[0-9]', 
        ''))
	else new_last_name
end 

update fintech_staging
set new_first_name = case 
	when new_first_name is not null then proper(new_first_name)
	else new_first_name
	end,
new_last_name = case 
	when new_last_name is not null then PROPER(new_last_name)
	else new_last_name
	end

update fintech_staging
set account_status = case 
	when account_status in('', ' ','-','nan','null')  then null
	when account_status like '%n/a%' then null
	when account_status like '%unknown%' then 'Unknown'
	when account_status like '%active%' then 'Active'
	else trim(account_status)
end

update fintech_staging
set transaction_type = case 
	when transaction_type in('', ' ','-','nan','null')  then null
	when transaction_type like '%n/a%' then null
	when transaction_type like '%p2p_send%' then 'P2P Send'
	when transaction_type like '%_%' then proper(trim(replace(transaction_type,'_',' ')))
	else proper(trim(transaction_type))
end

update fintech_staging
set merchant_category = case 
	when merchant_category in('', ' ','-','nan','null')  then null
	when merchant_category like '%n/a%' then null
	when merchant_category like '%e-commerce%' then 'E-Commerce'
	when merchant_category like '%p2p transfer%' then 'P2P Transfer'
	when merchant_category like '%atm%' then 'ATM'
	when merchant_category like '%_%' then proper(trim(replace(merchant_category,'_',' ')))
	else proper(trim(merchant_category))
end 

alter table fintech_staging 
add column new_fee_amount decimal (15,3)

update fintech_staging
set new_fee_amount = case
	when fee_amount in('', ' ','--','nan','null','?') then null
	when fee_amount like '%unknown%' or  fee_amount like '%error%' then null
	when fee_amount like '%one hundred%' then 100	
	else NULLIF(TRIM(REGEXP_REPLACE(fee_amount, '[^0-9.]', '')), '')
end

update fintech_staging 
set new_transaction_amount = case
	when transaction_amount in('', ' ','--','nan','null','?') then null
	when transaction_amount like '%unknown%' or  transaction_amount like '%error%' then null
	when transaction_amount like '%one hundred%' then 100	
	else NULLIF(TRIM(REGEXP_REPLACE(transaction_amount, '[^0-9.]', '')), '')
end

update fintech_staging
set currency = case
	when currency in('', ' ','-','nan','null') then null
	when currency like '%n/a%' or currency like '%unknown%' then null
	else trim(currency)
end

alter table fintech_staging
add column new_exchange_rate decimal (20,5)

update fintech_staging
set new_exchange_rate = case
	when exchange_rate in('', ' ','--','nan','null','?') then null
	when exchange_rate like '%unknown%' or  exchange_rate like '%error%' then null
	when exchange_rate like '%one hundred%' then 100	
	else NULLIF(TRIM(REGEXP_REPLACE(exchange_rate, '[^0-9.]', '')), '')
end

update fintech_staging
set transaction_status = case 
	when transaction_status in('', ' ','-','nan','null')  then null
	when transaction_status like '%unknown%' or transaction_status like '%n/a%' then null
	else proper(trim(transaction_status))
end

update fintech_staging
set payment_rail = case 
	when payment_rail in('', ' ','-','nan','null') then null
	when payment_rail is null then null
	when payment_rail like '%unknown%' or payment_rail like '%n/a%' then null
	when length(trim(payment_rail))<=5 then upper(trim(payment_rail))
	else proper(trim(payment_rail))
end

alter table fintech_staging
add column new_available_balance decimal (20,5)

update fintech_staging
set new_available_balance = case
	when available_balance in('', ' ','--','nan','null','?','-') then null
	when available_balance like '%unknown%' or  available_balance like '%error%' then null
	when available_balance like '%one hundred%' then 100
	WHEN available_balance LIKE '(%)' THEN 
        CONCAT('-', REGEXP_REPLACE(available_balance, '[^0-9.]', ''))
	else NULLIF(TRIM(REGEXP_REPLACE(available_balance, '[^0-9.-]', '')), '')
end

update fintech_staging
set credit_score = case
	when credit_score in('', ' ','--','nan','null','?','-') then null
	when credit_score like '%unknown%' or  credit_score like '%error%' then null
	when credit_score like '%one hundred%' then 100
	WHEN credit_score LIKE '(%)' THEN 
        CONCAT('-', REGEXP_REPLACE(credit_score, '[^0-9.]', ''))
	else NULLIF(TRIM(REGEXP_REPLACE(credit_score, '[^0-9.-]', '')), '')
end

update fintech_staging
set risk_tier = case
	when risk_tier in('', ' ','--','nan','null','?','-','n/a') then null
	when risk_tier like '%unknown%' then 'Unknown'
	when risk_tier like '%med%' then 'Medium'
	else proper(trim(risk_tier))
end

alter table fintech_staging 
add column new_risk_score decimal(20,5)

update fintech_staging
set new_risk_score = case
	when risk_score in('', ' ','--','nan','null','?','-') then null
	when risk_score like '%unknown%' or  risk_score like '%error%' then null
	when risk_score like '%one hundred%' then 100
	else NULLIF(TRIM(REGEXP_REPLACE(risk_score, '[^0-9.-]', '')), '')
end

update fintech_staging
set kyc_status = case
	when kyc_status in('', ' ','--','nan','null','?','-','n/a') then null
	when kyc_status like '%unknown%' then 'Unknown'
	else proper(trim(kyc_status))
end

update fintech_staging
set chargeback_flag = case
	when chargeback_flag in('', ' ','--','nan','null','?','-','n/a') then null
	when chargeback_flag in('0','F','no','n') then 'FALSE'	
	when chargeback_flag in('1','y','yes','t') then 'TRUE'	
	else upper(trim(chargeback_flag))
end

update fintech_staging
set device_type = case
	when device_type in('', ' ','--','nan','null','?','-','n/a') then null
	when device_type like '%unknown%' then 'Unknown'
	else trim(device_type)
end

update fintech_staging
set app_version = case
	when app_version in('', ' ','--','nan','null','?','-','n/a') then null
	when app_version like '%unknown%' then 'Unknown'
	else trim(app_version)
end 

update fintech_staging
set notes = case
	when notes in('', ' ','--','nan','null','?','-','n/a') then null
	when notes like '%unknown%' then null
	else trim(notes)
end

-- 3. Fix invalid date formats, to enable accurate time-based analysis
update fintech_staging
set transaction_date = CASE 	
		when LENGTH(transaction_date)<5 then null
        -- 2. Format: '2020/02/20' (YYYY/MM/DD)
        WHEN trim(transaction_date) LIKE '____/%/%' 
            THEN STR_TO_DATE(trim(transaction_date), '%Y/%m/%d')
        -- 3. Format: '01/15/2020' (MM/DD/YYYY)
        WHEN trim(transaction_date) LIKE '__/%/%' 
            THEN STR_TO_DATE(trim(transaction_date), '%m/%d/%Y')            
        -- 4. Format: 'April 5 2018' (Month Name Day Year)
        WHEN trim(transaction_date) LIKE '% %' 
            THEN STR_TO_DATE(trim(transaction_date), '%M %e %Y')         
        ELSE trim(transaction_date) 
    END


-- 4. Delete the raw column and renaming the cleaned column
alter table fintech_staging
drop column first_name,
drop column last_name,
drop column transaction_amount,
drop column exchange_rate,
drop column available_balance,
drop column risk_score,
drop column email,
drop column fee_amount,
drop column row_num 

-- row_num is the column for flagging the duplicate value, removing it after deleting the duplicates

alter table fintech_staging
rename column new_first_name to first_name,
rename column new_last_name to last_name,
rename column new_transaction_amount to transaction_amount,
rename column new_exchange_rate to exchange_rate,
rename column new_available_balance to available_balance,
rename column new_risk_score to risk_score,
rename column new_email to email,
rename column new_fee_amount to fee_amount


-- 5. Flag anomaly values

-- after analyzing the column, find out some suspicious row that have almost the same data across the column
-- flag those row into suspicious column
alter table fintech_staging 
add column suspicious int

update fintech_staging
set suspicious = 0

UPDATE fintech_staging
SET suspicious = 1
WHERE record_id IN (
    SELECT record_id
    FROM (
        SELECT record_id
        FROM fintech_staging
        GROUP BY record_id
        HAVING COUNT(*) > 1
    ) AS dup
);


-- 6. Validation, to ensure data quality after cleaning
select count(*) from fintech_staging where record_id is null;
select count(*) from fintech_staging where account_id is null;
select count(*) from fintech_staging where customer_id is null;
select * from fintech_staging where suspicious = 1;
select * from fintech_staging where transaction_amount is null and original_value is not null;








