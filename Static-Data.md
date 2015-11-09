##What is Static Data?
Marshall System uses many types of data that is rarely modified, but often used. Such data is referred to as _Static Data_.

When deciding whether to treat data as static data, consider the following:

* Is the data only rarely modified (or not at all)? Frequently modified data, or data that can be modified by any user, should not be treated as static data. Nonetheless, static data does not have to be strictly _read only_.
* Is the amount of data small, with little chance of increasing significantly over time?

If both of the above are true, then the data should be treated as static data. In cases of doubt, it is up to the discretion of the developer to decide whether to treat such data as static or not.

Static data is loaded automatically whenever a user starts Marshall. Normally, this is sufficient. In cases where a refresh is necessary, a user (or developer) can request a fresh copy of static data at any time by clicking the Reload Static Data button located at the top left corner of the Marshall window.

![](ReloadStaticData.png)

To prevent having to load all static data every time Marshall starts, a local cache of this data is stored on every user's machine. When loading or reloading static data, the cached data is compared to the latest static data available on the server, and only static data that has changed is returned to the user.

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

Since the following change frequently, they should **not** be used as static data:
* Exchange Rates
* Contacts
* Business Entities
* Bonds

Finally, the following can be considered questionable usage of static data:
* Beneficiaries - Initially there were many beneficiary profiles created and there was no indication of how this data would grow in future. Before long, hundreds of beneficiaries were added. However, this growth didn't last, and at present, the collection is quite stable but also quite large. _Any_ changes made to _any_ beneficiary related data (which includes related legal entities as well) will lead to data reloading.

##Using Static Data
Static Data can be accessed easily on both the service and client side by using the methods provided by the [BusinessContext] (https://github.com/Roman-Didenko/Marshall/wiki/Business-Context) static class, in the `Lombard.Common` project.

To implement new static data, which includes loading entities from the database, caching them on both the client and service side, and making the data available via the [*BusinessContext*] (https://github.com/Roman-Didenko/Marshall/wiki/Business-Context), follow the steps described in [the Adding New Static Data Tutorial page] (https://github.com/Roman-Didenko/Marshall/wiki/Tutorial---Adding-new-Static-Data-entities-to-Marshall).