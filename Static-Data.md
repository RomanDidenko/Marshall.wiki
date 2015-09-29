Marshall System uses cashes of rarely modified data on service and client sides. Such cashes named Static Data.
A data can be treated as static if limited number of support users can modify data, data modifications happens from time to time and do not result in significant data increase in a time.

Examples of static data:

* Currency - currency data is very static. During last 6 years only one new currency has been added
* Bond Type
* Address Type
* City
* Country
* Reinsurance Schedule, Treaty, Treaty Line - new data captured mostly once in a year. Amount of records grows but no fast
* Users
* Beneficiaries - bad example of static data. At the beginning there were few Beneficiary profiles and no indication of data grow in future. In short period of time few hundreds of beneficiaries have been added. At the moment collection is enough stable but quite big. Any changes to any beneficiary related data (related legal entities as well) lead to data reloading.
* WordingTemplates
* etc

Examples of non static data:
* Exchange Rates - changes quite often, no sense to cache the data
* Contacts
* Business Entities
* Bonds
* etc

Static Data can be accessed on service and client side with [Business Context] (https://github.com/Roman-Didenko/Marshall/wiki/Business-Context)

To implement entities loading from database, caching them on client and service side, to make dictionary data available via the [*BusinessContext*] (https://github.com/Roman-Didenko/Marshall/wiki/Business-Context) a developer should follow guidelines described [here] (https://github.com/Roman-Didenko/Marshall/wiki/How-to-make-available-some-Entities-in-the-Static-Data-Service).