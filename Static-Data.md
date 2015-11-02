##What is Static Data?
Marshall System uses caches of rarely modified data on service and client sides. Such caches are referred to as Static Data.
Data can be treated as static if limited number of support users can modify data, data modifications happens from time to time and do not result in significant data increase in a time.
![](ReloadStaticData.png)

##Good and bad examples

The following are good examples of static data:
* Currency - currency data is very static. During the last 6 years only one new currency has been added.
* Bond Type
* Address Type
* City
* Country
* Reinsurance Schedule, Treaty, Treaty Line - new data captured mostly once in a year. Amount of records will grow, but not quickly.
* Users
* WordingTemplates
* etc

Since the following change frequently, they should **not** be used as static data:
* Exchange Rates
* Contacts
* Business Entities
* Bonds
* etc

Finally, the following can be considered questionable usage of static data:
* Beneficiaries - Initially there were many beneficiary profiles created and there was no indication of how this data would grow in future. Before long, hundreds of beneficiaries were added. However, this growth didn't last, and at present, the collection is quite stable but also quite large. _Any_ changes made to _any_ beneficiary related data (which includes related legal entities as well) will lead to data reloading.

##Using Static Data
Static Data can be accessed on service and client side with [BusinessContext] (https://github.com/Roman-Didenko/Marshall/wiki/Business-Context)

To implement entities loading from database, caching them on client and service side, to make dictionary data available via the [*BusinessContext*] (https://github.com/Roman-Didenko/Marshall/wiki/Business-Context) a developer should follow the steps described [here] (https://github.com/Roman-Didenko/Marshall/wiki/How-to-make-available-some-Entities-in-the-Static-Data-Service).