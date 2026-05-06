USE supply_chain_data;

SELECT * FROM supply_chain_t LIMIT 5;

-- Obj 1:  Minimize Delivery Delays
 
 -- 1) check total records
SELECT COUNT(*) AS Total_Records FROM supply_chain_t;    
-- IT WILL SHOW THE TOTAL RECORDS(ROWS) IN THE DATASET


-- 2) calculate avg delivery time
SELECT ROUND(AVG(Total_Delivery_Time), 2) AS Avg_Delivery_Time FROM supply_chain_t;
-- IT SHOWS OVERALL AVERAGE DELIVERY TIME IS () DAYS 

  -- 3) which location has high delivery time
  SELECT Location, ROUND (AVG (Total_Delivery_Time), 2 ) AS Avg_Delivery_Time FROM supply_chain_t GROUP BY Location ORDER BY Avg_Delivery_Time DESC;
-- it shows the which location has the highest average delivery time
-- here Dallas has the highest average delivery time. means it needs the more time for delivery.

-- 4) identify delayed warehouses ssume delivery > 8 days = Delayed
select Warehouse_ID, Location, Total_Delivery_Time from supply_chain_t 
where Total_Delivery_Time > 8 order by Total_Delivery_Time DESC; 


select count(*) as total_delayed_shipments from supply_chain_t where Total_Delivery_Time > 8;
-- here 448 shipments are delayed beyond acceptable days . as here i used 8 days . 

-- 5) delivery time distribution by location
 select location, CASE 
                      when Total_Delivery_Time > 8 then 'Delayed'
                      when Total_Delivery_Time BETWEEN 5 and 8 then 'modrate'
                      else 'on time'
                      end as Delivery_Status, 
                      count(*) as count_Shipments
				from supply_chain_t
                group by Location, Delivery_Status
                order by Location;
  -- it shows which city has more delays               

-- 6) does delay affect customer rating?
select 
      case 
          when Total_Delivery_Time > 8 then 'Delayed' 
          when Total_Delivery_Time BETWEEN 5 and 8 then 'modrate'
                      else 'on time'
                      end as Delivery_Status,
                      round (avg(Customer_Rating), 2 ) as Avg_Rating
					from supply_chain_t
                    group by Delivery_status;

-- 7) does high cost gurantee faster delivery?
select Location, round(avg(Total_Delivery_Time), 2 ) as avg_delivery,
				 round(avg(Operational_Cost), 2) as avg_cost 
                 from supply_chain_t
                 group by Location
                 order by avg_Delivery DESC;
                 
                 
                 
                 
                 
 -- OBJECTIVE 2: Enhance Inventory Management: Balance stock levels based on demand trends across different warehouses.
 
 -- 1) check total stock vs forecast 
 select sum(Current_Stock) as total_stock,
	    sum(Demand_Forecast) as total_forecast,
        sum(Current_Stock) - sum(Demand_Forecast) as Stock_Gap
 from supply_chain_t;
 
 -- positive gap= overstock
 -- negative gap= shortage
         
-- 2) delivery time by location

select Location, 
               sum(Current_Stock) as total_stock,
	    sum(Demand_Forecast) as total_forecast,
        sum(Current_Stock) - sum(Demand_Forecast) as Stock_Gap
 from supply_chain_t group by Location order by Stock_Gap DESC;

-- 3) stock gap by product category

select Product_Category,
				 sum(Current_Stock) as total_stock,
	    sum(Demand_Forecast) as total_forecast,
        sum(Current_Stock) - sum(Demand_Forecast) as Stock_Gap
 from supply_chain_t group by Product_Category order by Stock_Gap;
 
 -- 4) identify critical shortages 
 
 select 
        Warehouse_ID,
        Location,
        Product_Category,
        Current_Stock,
        Demand_Forecast, 
        (Current_Stock - Demand_Forecast) as Stock_Gap
        from supply_chain_t where Current_Stock < Demand_Forecast  order by Stock_Gap;


-- 5) identify overstock situations 

 select Warehouse_ID,
        Location,
        Product_Category,
        Current_Stock,
        Demand_Forecast, 
        (Current_Stock - Demand_Forecast) as Stock_Gap
        from supply_chain_t
        where Current_Stock > Demand_Forecast  order by Stock_Gap DESC;
        

-- 6) inventory sfficency by location

select Location, round(avg (Current_Stock / Demand_Forecast), 2) as Inventory_Ratio
	from supply_chain_t group by Location order by Inventory_Ratio;
    
    -- =1 : Balanced inventory
    -- <1 : shortage
    -- >1 : overstock
    
    
-- Obj 3:  Improve Demand Forecasting: Leverage historical data to predict future demand and adjust inventory accordingly.

-- 1) compare forecast vs actual sales
select sum(Demand_Forecast) as total_forecast,
       sum(Monthly_Sales) as total_actual_sales from supply_chain_t;
-- if sales > forecast = demand underestimated 
-- if sales < forecast = demand overestimated 
-- here is underestimated 


-- 2) actual forecast error 
-- forecast error how wrong predictions were.

-- forecast error= monthly sales - demand forecast 

select Warehouse_ID,
        Location,
        Product_Category,
        Current_Stock,
        Demand_Forecast, 
        (Monthly_Sales - Demand_Forecast) as forecast_error
        from supply_chain_t
       order by forecast_error DESC;

-- positive = demand higher than predicted
-- negative = demand lower than predicted 


-- 3) forecast accuracy by location 

select Location,
       sum(Monthly_Sales) as total_sales,
       sum(Demand_Forecast) as total_forecast,
       sum(Monthly_Sales - Demand_Forecast) as forecast_error 
       from supply_chain_t 
	   group by Location
       order by forecast_error DESC;

-- it identify  which location forecast poorly.  it shows which location have the largest forecasting errors.

-- 4) forecast accuracy by product category 

select Product_Category,
       sum(Monthly_Sales) as total_sales,
       sum(Demand_Forecast) as total_forecast,
       sum(Monthly_Sales - Demand_Forecast) as forecast_error 
       from supply_chain_t 
	   group by Product_Category
       order by forecast_error DESC;

-- it shows which product categories have inacuurate forecasting.

-- 5) identify severe under- forecasting 
 -- it find where actual sales are much higher than forecast. 
  
select Warehouse_ID,
        Location,
        Product_Category,
        Current_Stock,
        Demand_Forecast, 
        (Monthly_Sales - Demand_Forecast) as forecast_error
	from supply_chain_t
	where Monthly_Sales > Demand_Forecast 
    order by forecast_error DESC;
    
-- these are places where demand was underestimated . 

-- 6) identify over-forecasting
-- it find  locations where forecast was too high.

select Warehouse_ID,
        Location,
        Product_Category,
        Current_Stock,
        Demand_Forecast, 
        (Monthly_Sales - Demand_Forecast) as forecast_error
	from supply_chain_t
	where Monthly_Sales < Demand_Forecast 
    order by forecast_error DESC;
    
-- this indicate excess inventory risk. 

-- 7) forecast accuracy percentage 

select Location,
       round( ( 1 - ABS(sum(Monthly_Sales - Demand_Forecast )) / sum(Demand_Forecast)) * 100, 2 ) as forecast_accuracy_percentage 
       from supply_chain_t
       group by Location 
       order by forecast_accuracy_percentage DESC;
       
-- it shows poor forecasting.


-- Obj 4: Maximize Profit Margins: Analyze product and location-based profitability to optimize revenue generation.

-- 1) total sales by product category

select Location, 
	   sum(Monthly_Sales) as total_sales,
       sum(Operational_Cost + Transportation_Cost + Storage_Cost) as total_cost,
       sum(Monthly_Sales - (Operational_Cost + Transportation_Cost + Storage_Cost)) as Profit
   from supply_chain_t
   group by Location
   order by Profit DESC; 
   
 -- it shows location with highest profit 
 -- and location causing loss 
 
-- 2) profit by product category 

select Product_Category,
        sum(Monthly_Sales) as total_sales,
       sum(Operational_Cost + Transportation_Cost + Storage_Cost) as total_cost,
       sum(Monthly_Sales - (Operational_Cost + Transportation_Cost + Storage_Cost)) as Profit
   from supply_chain_t
   group by Product_Category
   order by Profit DESC;

-- it shows which product category generates the most profit.

-- 3) profit margin by location 
 -- profit margin = profit / total sales (revenue)
 
 select Location,
        round(
        (sum(Monthly_Sales - (Operational_Cost + Transportation_Cost + Storage_Cost)) / sum(Monthly_Sales)) * 100, 2) as profit_magin_percentage
         from supply_chain_t 
         group by Location
         order by profit_magin_percentage DESC;
 
 -- it shows most efficient locations 
 
 -- 4) profit margin by product category 
 
  select Product_Category,
        round(
        (sum(Monthly_Sales - (Operational_Cost + Transportation_Cost + Storage_Cost)) / sum(Monthly_Sales)) * 100, 2) as profit_magin_percentage
         from supply_chain_t 
         group by Product_Category
         order by profit_magin_percentage DESC;
 
 -- it shows most profitable product categories 
 
 -- 5) product category profit by location 
 
 select Location,
        Product_Category,
	   sum(Monthly_Sales) as total_sales,
       sum(Operational_Cost + Transportation_Cost + Storage_Cost) as total_cost,
       sum(Monthly_Sales - (Operational_Cost + Transportation_Cost + Storage_Cost)) as Profit
   from supply_chain_t
   group by Location, Product_Category
   order by Profit DESC; 
 
 -- it shows best product in each location 
  -- and product in each location 
  
  -- 6) locations with highest operational cost 
  
  select Location,
		sum(Operational_Cost) as total_operational_cost
        from supply_chain_t
        group by Location 
        order by total_operational_cost DESC;
 
-- it helps indentify high cost warehouses. 

-- 7) impact of returns on profit 

select Product_Category, 
       avg(Return_Rate) as avg_return_rate,
       sum(Monthly_Sales) as total_sales
       from supply_chain_t
       group by Product_Category
       order by avg_return_rate DESC;


-- Obj 4: Maximize Profit Margins: Analyze product and location-based profitability to optimize revenue generation.

-- 1) add new column (new employee)
ALTER TABLE supply_chain_t
ADD COLUMN New_Employees INT;

SET SQL_SAFE_UPDATES=0;

-- add data in that column
UPDATE supply_chain_t
SET New_Employees =  
CASE 
    when Warehouse_Capacity < 2000 then 5
    when Warehouse_Capacity BETWEEN 2000 AND 4000 then 10
    else 15
end;

-- Verify Data
SELECT Warehouse_ID, Employee_Count, New_Employees
FROM supply_chain_t
LIMIT 10;


-- 2) Recalculate Revenue
SELECT 
    Warehouse_ID,
    Product_Category,
    (Monthly_Sales * Cost_per_unit) AS Revenue
FROM supply_chain_t;

-- 3) Adjust Cost Based on Employees
SELECT 
    Warehouse_ID,
    Product_Category,
    
    (Monthly_Sales * Cost_per_unit) AS Revenue,
    
    (Operational_Cost + Storage_Cost + Transportation_Cost) / New_Employees AS Adjusted_Cost
    
FROM supply_chain_t;


-- 4) Recalculate Profit
SELECT 
    Warehouse_ID,
    Product_Category,
    
    (Monthly_Sales * Cost_per_unit) AS Revenue,
    
    (Operational_Cost + Storage_Cost + Transportation_Cost) / New_Employees AS Adjusted_Cost,
    
    (Monthly_Sales * Cost_per_unit) -
    ((Operational_Cost + Storage_Cost + Transportation_Cost) / New_Employees) AS Profit
    
FROM supply_chain_t;


-- 5) Profit by Location
SELECT 
    Location,
    
    AVG((Monthly_Sales * Cost_per_unit) -
    ((Operational_Cost + Storage_Cost + Transportation_Cost) / New_Employees)) AS Avg_Profit
    
FROM supply_chain_t
GROUP BY Location
ORDER BY Avg_Profit DESC;


       
       
 
