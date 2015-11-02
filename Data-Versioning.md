To be able to load dataset only in case of changes, data records provide data record version. In database every table has DBC_RECVER column of timestamp type. Every time data in a database table row is changed (does not meter how or by whom) record version is increased by sql server. Record version increases not per table but per database through all its tables. Maximum (or latest) value of record version and number of records in a table form information sufficient to detect changes in a table (and correspondent dataset).

_EntitySetInfo_ class structure:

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

In case of complex entity class that can depend on data from few database tables, class can override _EntitySetInfo GetVersionInfo()_ method to provide version info that should contain _Version_ that is the maximum version of entities in the graph of objects, _RecordsNumber_ should be total number of entities in the graph of objects. For example _RemoteUser_ class has next implementation:

```C#
            public override EntitySetInfo GetVersionInfo()
            {
                return base.GetVersionInfo() 
                    + this.PolicyRemoteUserAccessItems.GetVersionInfo() 
                    + this.FacilityRemoteUserAccessItems.GetVersionInfo();
            }
```

In case if entity data is dependent on other entities that are not presented in entity class, correct record version should be passed into entity constructor and should include information about related entities.
For example some profile entity has Name property that should be initialized with Business Entity Name. Profile entity does not store whole Business Entity information. On profile entity initialization correspondent Business Entity Name is load from database and assigned to profile. To be sure cashed profile entity has up to date name, its record version should take into account Business Entity name as well: 
profile version = MAX( profile version from database, Business Entity version).

If entity implements record versioning it should implement _IVersionedData_.
All dictionary data that is cashed on server and  client sides should implement versioning.