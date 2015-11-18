The Marshall System often needs access to a large amount of data. However, it would be highly inefficient to retrieve this data from the database every time it is requested. Instead, the Marshall System utilizes caching of data, and only retrieves data from the database when necessary, such as when the requested data has changed. This is especially valuable for [Static Data](Static-Data), which is frequently needed, but rarely changed. 

In order to determine whether some data has changed (which includes adding, removing or changing individual records in the data), Marshall uses _record versioning_. In the Marshall database, every table is equipped with a `DBC_RECVER` column, of type `timestamp`. Every time **any** data in **any** table in the database is changed, the record version is increased by SQL server, regardless of who requested the change, what was changed, or how the change occurred. Therefore, in order to determine whether any changes have occurred in a specific table (or dataset), the system only needs to compare the following: 

 * the highest (or latest) value in the `DBC_RECVER` column in the table, and 
 * the number of records in the table.

 The above information is combined into the `EntitySetInfo` class structure, as can be seen below:

```C#
public struct EntitySetInfo
{
    public EntitySetInfo(long? version, int recordsNumber)
        : this()
    {
        this.Version = version;
        this.RecordsNumber = recordsNumber;
    }

    public long? Version { get; set; }

    public int RecordsNumber { get; set; }
    ...
}
```

When data is requested from the server, this `EntitySetInfo` is passed as an argument. The server then checks whether the `EntitySetInfo` of the real data matches the `EntitySetInfo` provided. If they match, then no changes have occurred, and the server simply returns null instead.

All dictionary data that is cached on server and client sides, such as static data, should implement versioning. In order to implement versioning, the entity should implement the `IVersionedEntity` interface. This interface contains the `EntitySetInfo GetVersionInfo()` method, which is used to retrieve version info for this specific entity. 

For simple entities, the `IVersionedEntity` interface can be implemented simply by inheriting from the `EntityBaseClass` class. If the entity requires more complex versioning, such as cases where an entity's version can depend on data from multiple child records, the class can override the `GetVersionInfo()` method. This method should return an `EntitySetInfo` object containing the following:

 * A `Version` that is the highest version in the entire graph of objects, and 
 * A` RecordsNumber` that is the total number of entities in the entire graph of objects. 
 
As an example, consider the `RemoteUser` class and its implementation, as shown below:

```C#
public override EntitySetInfo GetVersionInfo()
{
    return base.GetVersionInfo() 
        + this.PolicyRemoteUserAccessItems.GetVersionInfo() 
        + this.FacilityRemoteUserAccessItems.GetVersionInfo();
}
```

In the even more complex case where an entity's version is dependent on other entities that are not present in the entity class, the correct record version should be passed into the entity's constructor and should include information about related entities.

For example, some profile entities have a `Name` property that should be initialized with the Business Entity Name. However, the profile entity does not store full Business Entity information. Therefore, when initializing the profile entity, the correspondent Business Entity Name is also loaded from database and assigned to the profile. To ensure the cached profile entity's name is up to date, its record version should take into account the Business Entity's record version as well.

> Profile version = MAX( profile version from database, Business Entity version).

