select * from transactions;
select count(*) from transactions;
select sum(Withdrawal_Amount) from transactions;
select avg(Withdrawal_Amount) from transactions;
select max(Withdrawal_Amount) from transactions;
select min(Withdrawal_Amount) from transactions;
select Transaction_ID,Withdrawal_Amount from transactions
order by Withdrawal_Amount desc limit 10;
select * from transactions
where Withdrawal_Amount >5000;
select * from transactions 
where ATM_ID = 'ATM001'; 
select * from transactions 
where Date = '2025-01-01';
select * from transactions
where Withdrawal_Amount = 700000;
select * from transactions
where Deposit_Amount < 50000;
select * from transactions
where ATM_ID='ATM005';
select * from calendar
where Weekend ='Yes';
select * from transactions
order by Remaining_Cash limit 5;
select ATM_ID, sum(Withdrawal_Amount) as total from transactions;
group by ATM_ID;
select ATM_ID,sum(Withdrawal_Amount) as total from transactions
group by ATM_ID 
order by total limit 5;
select ATM_ID , avg(Remaining_Cash) as remain from transactions
group by ATM_ID 
having remain < 500000;
select * from transactions t1
join calendar t2
on t1.Date=t2.Date
where Weekend='Yes';
select t2.City , sum(t1.Withdrawal_Amount) as total from transactions t1 
join atm_master t2
on t1.ATM_ID=t2.ATM_ID
group by t2.City;
select City, count(City) from atm_master
group by city ;
select ATM_ID, rank() over(order by Withdrawal_Amount desc) as 'rank'
from transactions;
select Transaction_ID, Withdrawal_Amount,
row_number () over (order by Withdrawal_Amount desc) as 'rownumber' 
from transactions;
select * from (select *, 
row_number() over(order by Withdrawal_Amount desc)
from transactions)t
limit 3 ;

select * from(select * , 
dense_rank () over (order by Withdrawal_Amount desc ) as 'rak'
from transactions)t
where rak <= 3;

select ATM_ID, Withdrawal_Amount, 
rank () over (partition by ATM_ID order by Withdrawal_Amount desc ) as 'rak'
from transactions;

with highest_w as (
select ATM_ID, sum(Withdrawal_Amount) as 'total',
rank() over ( order by sum(Withdrawal_Amount)) as dr from transactions
group by ATM_ID )
select * from highest_w 
where dr <= 5 ;

select * from (select ATM_ID, sum(Withdrawal_Amount) as 'total'
from transactions
group by ATM_ID
)t
order by total
desc
limit 1;

select Transaction_ID,ATM_ID,Withdrawal_Amount,
	case
    when Withdrawal_Amount >= 800000 then 'high'
    when Withdrawal_Amount>=500000 then 'medium'
    else
    'low'
    end as category
from transactions;  

select ATM_ID ,avg(Number_of_Transactions) as total,
	case 
    when avg(Number_of_Transactions) >= 250 then 'high utilize'
    else 
    'low utilize'
    end as utilize

from transactions
group by ATM_ID;

select ATM_ID, Withdrawal_Amount,
	case 
    when Withdrawal_Amount<=300000 then 'need to refill'
	else
    'not need to refill'
    end as refill
from transactions;

select upper(city) from atm_master;

create view total_withgrawal_amount as
select ATM_ID,sum(Withdrawal_Amount)from transactions
group by ATM_ID;

select * from total_withgrawal_amount ;

DELIMITER $$

CREATE PROCEDURE ShowTransactions()
BEGIN
    SELECT * FROM Transactions;
END $$

DELIMITER ;

CALL ShowTransactions();


-- ===========================
-- Advanced Business Queries
-- ===========================

-- Top 10 Cities by Total Withdrawal
SELECT 
    a.City,
    SUM(t.Withdrawal_Amount) AS Total_Withdrawal
FROM transactions t
JOIN atm_master a
ON t.ATM_ID = a.ATM_ID
GROUP BY a.City
ORDER BY Total_Withdrawal DESC
LIMIT 10;

-- Average Cash Utilization by ATM
SELECT
    ATM_ID,
    AVG(Cash_Utilization) AS Avg_Cash_Utilization
FROM transactions
GROUP BY ATM_ID
ORDER BY Avg_Cash_Utilization DESC;

-- Weekend vs Weekday Withdrawal
SELECT
    c.Weekend,
    SUM(t.Withdrawal_Amount) AS Total_Withdrawal
FROM transactions t
JOIN calendar c
ON t.Date = c.Date
GROUP BY c.Weekend;

-- Monthly Withdrawal Trend
SELECT
    MONTH(Date) AS Month,
    SUM(Withdrawal_Amount) AS Total_Withdrawal
FROM transactions
GROUP BY MONTH(Date)
ORDER BY Month;

-- ATM Refill Status
SELECT
    ATM_ID,
    Remaining_Cash,
    CASE
        WHEN Remaining_Cash < 500000 THEN 'Need Refill'
        ELSE 'Sufficient Cash'
    END AS Refill_Status
FROM transactions;

-- Top 10 ATMs Needing Refill
SELECT
    ATM_ID,
    MIN(Remaining_Cash) AS Remaining_Cash
FROM transactions
GROUP BY ATM_ID
ORDER BY Remaining_Cash ASC
LIMIT 10;
