-- Uber Dataset Data Cleaning


-- Disable Safe Update Mode temporarily
SET SQL_SAFE_UPDATES = 0;


-- Convert Date column from MM/DD/YYYY to YYYY-MM-DD format
update uber_dataset
set `Date` = date_format(
	str_to_date(`Date`, '%m/%d/%Y'),
    '%Y-%m-%d');
    

-- Check for NULL or blank values in Cancelled_Rides_by_Driver 
select count(*)
from uber_dataset
where Cancelled_Rides_by_Driver is NULL 
	or trim(Cancelled_Rides_by_Driver) = '';


-- Replace blank values with 0 in Cancelled_Rides_by_Driver
update uber_dataset
set Cancelled_Rides_by_Driver = 0
where Cancelled_Rides_by_Driver = '';


-- Replace blank values with 0 in Incomplete_Rides
update uber_dataset
set Incomplete_Rides = 0
where Incomplete_Rides = '';


-- Replace blank values with 0 in Booking_Value
update uber_dataset
set Booking_Value = 0
where Booking_Value = '';


-- Replace Ride_Distance with 0 for cancelled rides
update uber_dataset
set Ride_Distance = 0
WHERE Booking_Status IN (
    'Cancelled by Customer',
    'Cancelled by Driver',
    'No Driver Found'
);


-- Replace blank values with NULL in Driver_Ratings
update uber_dataset
set Driver_Ratings = NULL 
where Driver_Ratings = '';


-- Replace blank values with NULL in Customer_Rating
update uber_dataset
set Customer_Ratings = NULL 
where Customer_Ratings = '';


-- Replace blank values with NULL in Payment_Method
update uber_dataset
set Payment_Method = NULL 
where Payment_Method = '';


-- Enable Safe Update Mode
SET SQL_SAFE_UPDATES = 1;


-- Check NULL values in each column
select sum(Date is NULL),
	sum(Time is NULL),
    sum(Booking_ID is NULL),
    sum(Booking_Status is NULL),
    sum(Customer_Id is NULL),
    sum(Vehicle_Type is NULL),
    sum(Pickup_Location is NULL),
    sum(Drop_Location is NULL),
    sum(Cancelled_Rides_by_Customer is NULL),
    sum(Reason_for_cancelling_by_Customer is NULL),
    sum(Cancelled_Rides_by_Driver is NULL),
    sum(Driver_Cancellation_Reason is NULL),
    sum(Incomplete_Rides is NULL),
    sum(Incomplete_Rides_Reason is NULL),
    sum(Booking_Value is NULL),
    sum(Ride_Distance is NULL),
    sum(Driver_Ratings is NULL),
    sum(Customer_Ratings is NULL),
    sum(Payment_Method is NULL)
from uber_dataset;

-- Observation:
-- Driver_Ratings, Customer_Ratings and Payment_Method contain NULL values.


-- Analyze NULL values based on Booking Status
select  Booking_Status, 
	sum(Driver_Ratings is NULL) as 'NULL Driver Rating',
    sum(Customer_Ratings is NULL) as 'NULL Customer Rating',
    sum(Payment_Method is NULL) as 'NULL Payment Method'
from uber_dataset
where Driver_Ratings is NULL
group by Booking_Status;


-- Check unique values in Booking_Status
select distinct Booking_Status
from uber_dataset;


-- Check unique values in Vehicle_Type
select distinct Vehicle_Type
from uber_dataset;


-- Standardize Vehicle_Type values
-- Merge "eBike" into "Bike"

update uber_dataset
set Vehicle_Type = "Bike"
where Vehicle_type = "eBike";


-- Check for negative Booking_Value
select * 
from uber_dataset
where Booking_Value < 0;


-- Check minimum and maximum booking dates
select max(Date), min(Date)
from uber_dataset;


-- Check minimum and maximum booking time
select max(Time), min(Time)
from uber_dataset;


-- Check Customer Rating range
select max(Customer_Ratings), min(Customer_Ratings)
from uber_dataset;


-- Count rides with zero distance
select count(*)
from uber_dataset
where Ride_Distance =0;


-- Analyze zero-distance rides by Booking Status
select Booking_Status, count(Ride_Distance)
from uber_dataset
where Ride_Distance = 0
group by Booking_Status;


-- Verify final table structure after data cleaning
describe uber_dataset;