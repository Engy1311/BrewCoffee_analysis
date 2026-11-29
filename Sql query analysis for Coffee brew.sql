-- counting rows
Select 'Sales' as 'Table name', Count(*) as rows from Sales 
Union all 
Select 'Stores' , Count(*) as rows from Stores 
Union all
Select 'Customers' , Count(*) as rows from Customers
Union all 
Select 'Products', Count(*) as rows from Products 

-- preview each table
Select top(10) * 
from Sales

Select top(10) * 
from Stores

Select top(10) * 
from Customers

Select top(10) * 
from Products

--date range 
Select MIN(OrderDate) as MinDate
,MAX(OrderDate) as MaxDate
from Sales

-- distinct values
Select distinct PaymentMethod
from Sales

-- counting nulls
Select 
SUM(case when CustomerID is null then 1 else 0 end) as Null_customers,
SUM(case when PaymentMethod is null then 1 else 0 end) as Null_PM
from Sales

-- find duplicates
with find_duplicates as (
	Select OrderID, OrderDate,Quantity,
	PaymentMethod,Discount,
	ROW_NUMBER() OVER(Partition by Orderid  order by Orderid ) as RN
	from Sales
)
Select *
from find_duplicates
where RN >1 --20 rows

-- anther way
Select OrderID , Count(*) as duplicate
from Sales
group by OrderID
having Count(*) >1 --20 row 

-- invalid quantity
Select OrderID , Quantity
from Sales
where Quantity <=0

-- clean sales
Create view Sales_Clean as
with clean_sales as (
	Select OrderID, OrderDate,Quantity,CustomerID, StoreID, ProductID,
	Coalesce(Nullif(Trim(PaymentMethod),''),'unknown') as Payment_Method,Discount,
	ROW_NUMBER() OVER(Partition by Orderid  order by Orderid ) as RN
	from Sales
	
)

Select OrderID, OrderDate,Quantity,
CustomerID, StoreID, ProductID,
 Payment_Method,Discount
from clean_sales
where RN =1 
and  Quantity > 0


select * from Sales_Clean
select distinct Payment_Method from Sales_Clean
select MIN(Quantity) from Sales_Clean

drop view Sales_Clean

-- business questions 
-- total revenue 
Select
SUM(S.Quantity * P.Price *(1-S.Discount)) as revenue
from Sales_Clean S
inner join Products P
on S.ProductID = P.ProductID

-- revene by store
Select St.StoreName,
SUM(S.Quantity * P.Price *(1-S.Discount)) as revenue,
Count(OrderID) as count_orders
from Products P
inner join Sales_Clean S
on S.ProductID = P.ProductID
inner join Stores St
on St.StoreID = S.StoreID
group by St.StoreName
order by revenue desc --downtown

--revenue by product
select top (5) P.ProductName,
SUM(S.Quantity * P.Price *(1-S.Discount)) as revenue
from Products P
inner join Sales_Clean S
on S.ProductID = P.ProductID
group by P.ProductName
Order by revenue desc --latte

-- revenue by month
select MONTH(S.OrderDate) as Month_N,
SUM(S.Quantity * P.Price *(1-S.Discount)) as revenue
from Sales_Clean S
inner join Products P
on  S.ProductID = P.ProductID
group by MONTH(S.OrderDate)
Order by MONTH(S.OrderDate) --july/Jan

-- profit by category
select P.Category,
SUM((P.Price - P.UnitCost )*S.Quantity) as Profit
from Sales_Clean S
inner join Products P
on  S.ProductID = P.ProductID
group by P.Category
Order by Profit desc --Coffee

--compare loyalty member
Select Coalesce(C.LoyaltyMember,'Guest') as Customer_type,
COUNT(S.OrderID) as Count_orders,
SUM(S.Quantity * P.Price *(1-S.Discount)) as revenue,
SUM(S.Quantity * P.Price *(1-S.Discount)) / COUNT(S.OrderID)  as AOV
from Customers C
left join  Sales_Clean S
on C.CustomerID = S.CustomerID
inner join Products P
on  S.ProductID = P.ProductID
Group by Coalesce(C.LoyaltyMember,'Guest')

--rank products by revenue
with Revenue as (
	Select P.ProductName,P.Category,
	SUM(S.Quantity * P.Price *(1-S.Discount)) as revenue
	from Sales_Clean S
    inner join Products P
    on  S.ProductID = P.ProductID
	group by P.ProductName, P.Category
)
Select Category, ProductName, revenue,
RANK() OVER(partition by Category order by revenue) as ranked
from Revenue






