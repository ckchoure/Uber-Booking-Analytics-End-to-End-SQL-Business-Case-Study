-- Q9. Generate a report showing the average ride distance for each vehicle type based only on successfully completed trips.
select Vehicle_Type,
	round(avg(Ride_Distance),2) as Average_Distance
from uber_dataset
where Booking_Status = 'Completed'
group by Vehicle_Type
order by Average_Distance desc;


-- Q10. Generate a report showing the total revenue, total trip distance, and revenue per kilometer for each vehicle type based only on successfully completed trips.
select Vehicle_Type,
	sum(Booking_Value) as Total_revenue,
    round(sum(Ride_Distance), 2) as Total_distance,
    round(sum(Booking_Value) / 
		NULLif(sum(Ride_Distance),0), 
        2) as Revenue_per_KM
from uber_dataset
where Booking_Status = 'Completed'
group by Vehicle_Type 
order by Revenue_per_KM desc;


-- Q11. Generate a report showing the total number of cancelled trips and the cancellation rate for each vehicle type.
select Vehicle_Type,
	count(*) as Total_trips,
    sum(
	case
		when Booking_Status in ('Cancelled by Customer', 'Cancelled by Driver')
        then 1
        else 0
        end
    ) as Cancelled_trips,
    round(
    sum(
    case
		when Booking_Status in ('Cancelled by Customer', 'Cancelled by Driver')
        then 1
        else 0
        end
    ) * 100.0 /
    NULLif(count(*), 0) , 2
    ) as Cancelled_Rate
from uber_dataset
group by Vehicle_Type
order by Cancelled_Rate desc;


-- Q12. Prepare a report that categorizes customers into the following groups based on the total number of trips they have completed:
-- 1 Trip
-- 2–5 Trips
-- 6–10 Trips
-- More than 10 Trips
with Customer as (
	select Customer_ID, Count(*) as Total_rides
    from uber_dataset
    where Booking_Status = "completed"
    group by Customer_ID
    ),
    
customer_segment as (select Customer_ID,
	case
		when Total_Rides = 1 then "1 Trip"
        when Total_Rides between 2 and 5 then "2-5 Trips"
        when Total_Rides between 6 and 10 then 	"6-10 Trips"
        else "More than 10 Trips"
        end
        as customer_segment
from Customer)

select customer_Segment, count(*) as Total_customers
from customer_segment
group by customer_segment;


-- Q13. Prepare a report listing the Top 10 customers who have generated the highest total revenue for Uber.
-- For each customer, include:
-- Customer ID
-- Total Completed Trips
-- Total Revenue
-- Average Booking Value
select Customer_ID,
	count(*) as Total_Completed_trips,
    sum(Booking_Value) as Total_Revenue,
    round(
		avg(Booking_Value), 2) 
        as Average_Booking_Value
        
from uber_dataset
where Booking_Status = "Completed"
group by Customer_ID
order by Total_Revenue desc
limit 10;


-- Q14. Prepare a report showing the performance of each payment method.
-- For every payment method, display:
-- Payment Method
-- Total Completed Trips
-- Total Revenue
-- Average Booking Value
-- Percentage Contribution to Total Completed Trips
select Payment_Method,
	count(*) as Total_Completed_trips,
    sum(Booking_Value) as Total_Revenue,
    round(
		avg(Booking_Value), 2)
		as Average_Booking_Value,
    round(
		(count(*) * 100.0 /
			(select count(*) 
			from uber_dataset
			where Booking_Status = "Completed")
            ), 2
	) as Trip_Percentage
from uber_dataset
where Booking_Status = "Completed"
group by Payment_Method
order by Total_Revenue desc;


-- Q15. Prepare a report showing the distribution of customers based on the number of completed trips they have taken.
-- For each unique completed trip count, display:
-- Number of Completed Trips
-- Number of Customers
with trips as (select Customer_ID, count(Customer_ID) as Number_of_Completed_Trips
from uber_dataset
where Booking_Status = "Completed"
group by Customer_ID)

select Number_of_Completed_Trips , count(*) as Number_of_Customers
from Trips
group by Number_of_Completed_Trips
order by Number_of_Completed_Trips asc;


-- Q16. Prepare a report listing the Top 10 pickup locations with the highest cancellation rate.
-- For each pickup location, display:
-- Pickup Location
-- Total Trips
-- Cancelled Trips
-- Cancellation Rate (%)
select Pickup_Location,
	count(*) as Total_trips,
    sum(case 
			when Booking_Status in ("Cancelled by Customer", "Cancelled by Driver")
			then 1
			else 0
        end) as Cancelled_Trips,
	round(
		sum(case 
			when Booking_Status in ("Cancelled by Customer", "Cancelled by Driver")
            then 1
            else 0
			end) * 100.0 /
        count(*), 2) as Cancellation_Rate
from uber_dataset
group by Pickup_Location
order by Cancellation_Rate desc, Total_trips desc
limit 10;