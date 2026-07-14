-- KPI 01. Total Bookings
select count(Booking_ID) as Total_booking
from uber_dataset;


-- KPI 02. Total Completed Trips
select count(Booking_ID) as Total_Completed_Trips
from uber_dataset
where Booking_Status = "Completed";


--  KPI 03. Total Cancelled Trips
select count(Booking_ID) as Total_Cancelled_Trips
from uber_dataset
where Booking_Status  in ("Cancelled by Customer" , "Cancelled by Driver");


-- KPI 04. Total Revenue
select sum(Booking_Value) as Total_Revenue
from uber_dataset
WHERE Booking_Status = 'Completed';


-- KPI 05. Average Booking Value
select round(avg(Booking_Value), 2) as Average_Booking_Value
from uber_dataset
WHERE Booking_Status = 'Completed';


-- KPI 06. Average Ride Distance
select round(avg(Ride_Distance), 2) as Average_Ride_Distance
from uber_dataset
WHERE Booking_Status = 'Completed';


-- KPI 07. Customer Rating
select round(avg(Customer_Ratings), 2) as Customer_Ratings
from uber_dataset
WHERE Booking_Status = 'Completed';

-- KPI 08. Driver Rating
select round(avg(Driver_Ratings), 2) as Driver_Ratings
from uber_dataset
WHERE Booking_Status = 'Completed';



-- KPI 09. Overall Cancellation Rate
SELECT
ROUND(
SUM(
	CASE
		WHEN Booking_Status IN ('Cancelled by Customer','Cancelled by Driver')
		THEN 1
		ELSE 0
		END
)
*100.0/
COUNT(*),2
) AS Cancellation_Rate
FROM uber_dataset;