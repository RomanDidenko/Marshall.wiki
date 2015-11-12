For persistent storage Marshall uses SQL Server v2012 Standard Edition. To access data stored in this database, Marshall uses a heavily optimized form of LINQ To SQL.

When writing code to interact with the database through LINQ to SQL, there are some requirements to keep in mind:

* Firstly, the number of executed SQL queries should be known upfront before execution, and should not depend on the results of prior queries. For example, suppose we have to find legal entities by some criteria and return these entities, as well as their associated postal addresses. In this case, a developer would analyze the situation and determine that there should be only two queries: 

 1. Retrieve the appropriate legal entities, and 
 1. Retrieve the postal addresses for **all** found entities. 

 In this case it would be prohibited to load postal addresses one at a time, since the number of address queries would depend on the number of found legal entities. This could potentially result in hundreds of such queries being sent to the database, and would significantly affect performance.

* The query should return only information that is actually needed. For example, suppose a user needs to calculate facility exposure. This calculation requires the corresponding bond amounts and currencies, but not the entire bond records. Therefore, the query sent to the database should not retrieve full bond records.

## Marshall Database Context

The Marshall database context used by LINQ to SQL is generated from the database itself. Any changes required to the database context (such as adding or removing entities) should happen in the database first. After these changes are made, the database context can be regenerated, by using the `RecreateMarshallDB.bat` batch file, located in the "LICMarshall\Database\Marshall\" folder. This batch file uses SQLMetal to recreate the database context, and assumes that the database to be used is `Surety_Marshall` on your local machine.

If data saving requires multiple operations, a Marshall database context should be started with a transaction, as shown below:

``` C#
public TrackingList<ExchangeRate> SaveExchangeRates(TrackingList<ExchangeRate> ratesToSave)
{
	using (var database = new MarshallDatabase(System.Data.IsolationLevel.ReadCommitted))
	{
	...
	
```