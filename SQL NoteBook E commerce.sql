SELECT *  FROM customers
SELECT *  FROM order_items
SELECT *  FROM products


-------------------

-- Explore dataset

SELECT 
    count(*) as Total_Orders, 
	count(distinct(c.customer_id)) as Total_Customers,
	count(distinct(p.product_id)) as Total_Products,
	sum(o.quantity) as Total_Quantity ,
	sum (o.revenue) as TotalRevenue,
	Min(o.order_date) as FirstOrder,
	max(o.order_date) as LastOrder

     FROM order_items o left join customers c on o.customer_id = c.customer_id
	                    left join products p  on o.product_id = p.product_id

-----------------------

--- Group By City



SELECT 
    c.city,
    count(*) as Total_Orders, 
	count(distinct(c.customer_id)) as Total_Customers,
	count(distinct(p.product_id)) as Total_Products,
	sum(o.quantity) as Total_Quantity ,
	sum (o.revenue) as TotalRevenue,
	Min(o.order_date) as FirstOrder,
	max(o.order_date) as LastOrder

     FROM order_items o left join customers c on o.customer_id = c.customer_id
	                    left join products p  on o.product_id = p.product_id

						group by c.city

-----------------------------

-- Window Function , Next Porducts

--CTE

with nextProduct as (

SELECT c.customer_id, c.full_name,o.order_date , c.city ,p.product_name ,

lead(p.product_name) over (partition by c.customer_id order by o.order_date) as Next_item


     FROM order_items o left join customers c on o.customer_id = c.customer_id
	                    left join products p  on o.product_id = p.product_id )

select * from nextProduct where product_name =  Next_item


-----------------
--- Next item by city 


with nextProduct as (

SELECT c.customer_id, c.full_name,o.order_date , c.city ,p.product_name ,

lead(p.product_name) over (partition by c.customer_id order by o.order_date) as Next_item


     FROM order_items o left join customers c on o.customer_id = c.customer_id
	                    left join products p  on o.product_id = p.product_id )

select city, count(*) as CityOrders from nextProduct where product_name =  Next_item
group by city
order by count(*) desc


------------------------------------
--- Next Order - Days

with days as (

SELECT c.customer_id, c.full_name,o.order_date , c.city ,p.product_name ,
lead(o.order_date) over (partition by c.customer_id order by o.order_date) as Next_order ,
datediff(day,o.order_date,
lead(o.order_date) over (partition by c.customer_id order by o.order_date)) as DiffDays 


     FROM order_items o left join customers c on o.customer_id = c.customer_id
	                    left join products p  on o.product_id = p.product_id
						)

--select * from days where DiffDays <5;	
select * from days where DiffDays is null	


----------------------
-- Grouping by  Time

SELECT month(order_date) as Month_ , sum (revenue ) as Revenue ,count(*) as Transaction_  FROM order_items
group by month(order_date)


------------------------------------

-- Customers Never buy

SELECT *  FROM customers c left join order_items o  on c.customer_id = o.customer_id 
where o.customer_id is null


SELECT *  FROM order_items


-------------------------

SELECT DATEADD(day, -26, max(order_date) ) FROM order_items


SELECT *  FROM products p left join order_items o on p.product_id = o.product_id 
                           and  o.order_date >= (SELECT DATEADD(day, -26, max(order_date) ) FROM order_items)


-------------------------------


SELECT *  FROM customers

SELECT *  FROM order_items o left join customers c on o.customer_id = c.customer_id
                           and  o.order_date >= (SELECT DATEADD(month, -3, max(order_date) ) FROM order_items)
where c.email like '%jordanbiz%' 