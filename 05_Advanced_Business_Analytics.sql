-- Q17. Prepare a report showing the performance of each vehicle type based on customer ratings.
-- For each vehicle type, display:
-- Vehicle Type
-- Total Completed Trips
-- Average Customer Rating
-- Highest Customer Rating
-- Lowest Customer Rating
Select Vehicle_Type,
	count(*) as Total_Completed_Trips,
    round(avg(Customer_Ratings), 2) as Average_Customer_Rating,
    max(Customer_Ratings) as Highest_Customer_Rating,
    min(Customer_Ratings) as Lowest_Customer_Rating
from uber_dataset
where Booking_Status = "Completed" and Customer_Ratings is not NULL
group by Vehicle_Type
order by Average_Customer_Rating desc, Total_Completed_Trips desc;


-- Q18. Prepare a report showing the booking performance of each vehicle type.
-- For each vehicle type, display:
-- Vehicle Type
-- Total Completed Trips
-- Average Booking Value
-- Overall Average Booking Value (same value for every row)
-- Difference from Overall Average Booking Value
SELECT Vehicle_Type,
       COUNT(*) AS Total_Completed_Trips,
       ROUND(AVG(Booking_Value), 2) AS Average_Booking_Value,
       (
           SELECT ROUND(AVG(Booking_Value), 2)
           FROM uber_dataset
           WHERE Booking_Status = 'Completed'
       ) AS Overall_Average_Booking_Value,
       ROUND(AVG(Booking_Value), 2) -
       (
           SELECT ROUND(AVG(Booking_Value), 2)
           FROM uber_dataset
           WHERE Booking_Status = 'Completed'
       ) AS Difference_From_Overall_Average
FROM uber_dataset
WHERE Booking_Status = 'Completed'
GROUP BY Vehicle_Type
ORDER BY Difference_From_Overall_Average DESC;


-- Q19. Prepare a report showing only those vehicle types whose total revenue is greater than the average total revenue generated across all vehicle types.
-- For each qualifying vehicle type, display:
-- Vehicle Type
-- Total Completed Trips
-- Total Revenue
-- Average Booking Value
with Vehicle_Revenue as 
( select Vehicle_Type,
		count(*) as Total_Completed_Trips,
        sum(Booking_Value) as Total_Revenue,
        round(avg(Booking_Value), 2) as Average_Booking_Value
	from uber_dataset
    where Booking_Status = "Completed"
    group by Vehicle_Type
)

select *
from Vehicle_Revenue
where Total_Revenue > 
( select avg(Total_Revenue)
from Vehicle_Revenue
)
order by Total_Revenue desc;


-- Q20. Prepare a report listing all customers whose total revenue is greater than the average customer revenue across the platform.
-- For each qualifying customer, display:
-- Customer ID
-- Total Completed Trips
-- Total Revenue
-- Average Booking Value
with customer_revenue as
(select Customer_ID,
	count(*) as Total_Completed_Trips,
    sum(Booking_Value) as Total_Revenue,
    round(avg(Booking_Value), 2) as Average_Booking_Value
from uber_dataset
where Booking_Status = "Completed"
group by Customer_ID)

select * 
from customer_revenue
where Total_Revenue > 
( select avg(Total_Revenue)
from customer_revenue
)
order by Total_Revenue desc , Total_Completed_Trips desc;


-- Q21. Prepare a report showing the Top 10 Pickup Locations based on the number of successfully completed trips.
-- Display:
-- Pickup Location
-- Total Completed Trips
-- Total Revenue
-- Average Booking Value

select Pickup_Location,
	count(*) as Total_Completed_Trips,
    sum(Booking_Value) as Total_Revenue,
    round(avg(Booking_Value), 2) as Average_Booking_Value
from uber_dataset
where Booking_Status = "Completed"
group by Pickup_Location
order by Total_Completed_Trips desc
limit 10;


-- Q22. Identify the Top 10 Pickup → Drop Location pairs with the highest number of successfully completed trips.
-- Display:
-- Pickup Location
-- Drop Location
-- Completed Trips
-- Total Revenue

select Pickup_Location,
	Drop_Location,
    count(*) as Total_Completed_trips,
    sum(Booking_Value) as Total_Revenue
from uber_dataset
where Booking_Status = "Completed"
group by Pickup_Location, Drop_Location
order by Total_Completed_Trips desc, Total_Revenue desc
limit 10;


-- Q23. Generate a report showing the number of bookings for each hour of the day.
-- Display:
-- Hour
-- Total Trips
-- Completed Trips
-- Cancelled Trips

select HOUR(STR_TO_DATE(Time, '%h:%i:%s %p')) AS Booking_Hour,
	count(Booking_ID) as Total_Trips,
	sum(case
		when Booking_Status = "Completed" then 1
        else 0
        end) as Total_Completed_Trips,
	
    sum(case
		when Booking_Status in ("Cancelled by Customer", "Cancelled by Driver") then 1
        else 0
        end) as Total_Cancelled_Trips
from uber_dataset
group by  HOUR(STR_TO_DATE(Time, '%h:%i:%s %p')) 
order by Booking_Hour asc;


-- Q24. Prepare a report comparing:
-- Weekday Bookings
-- Weekend Bookings
-- Revenue
-- Completion Rate
select 
	case
		when dayname(Date) in ("Saturday", "Sunday")
        then "Weekend"
        else "Weekday"
	end as Day_Type,
        
	count(*) as Total_Booking,
    sum(case
			when Booking_Status = "Completed"
			then 1
			else 0
		end) as Completed_Booking,
        
	sum(case
			when Booking_Status in ("Cancelled by Customer", "Cancelled by Driver")
			then 1
			else 0
			end) as Cancelled_Booking,
	
    SUM(CASE
			WHEN Booking_Status = 'Completed'
			THEN Booking_Value
			ELSE 0
		END) AS Total_Revenue,
	ROUND(
		SUM(
			CASE
				WHEN Booking_Status='Completed'
				THEN 1
				ELSE 0
			END)
			*100.0/
			COUNT(*), 2
		) AS Completion_Rate
from uber_dataset
group by  Day_Type