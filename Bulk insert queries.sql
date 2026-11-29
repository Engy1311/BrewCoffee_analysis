Bulk insert dbo.Customers
From 'C:\Coffee sales\brewhouse_data\Customers.csv'
with(
	Firstrow=2,
	Fieldterminator = ',',
	rowterminator = '0x0a'

)
Bulk insert dbo.Products
From 'C:\Coffee sales\brewhouse_data\Products.csv'
with(
	Firstrow=2,
	Fieldterminator = ',',
	rowterminator = '0x0a'

)

Bulk insert dbo.Sales
From 'C:\Coffee sales\brewhouse_data\Sales.csv'
with(
	Firstrow=2,
	Fieldterminator = ',',
	rowterminator = '0x0a'

)
Bulk insert dbo.Stores
From 'C:\Coffee sales\brewhouse_data\Stores.csv'
with(
	Firstrow=2,
	Fieldterminator = ',',
	rowterminator = '0x0a'

)


