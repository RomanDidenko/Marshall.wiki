This page provides a step-by-step tutorial on adding new static data entities to Marshall. Once set up, this static data can be retrieved using the `BusinessContext` static class. Before following this guide, be sure to read the [introduction to Static Data page](Static-Data).

## Database considerations
The first step of adding a new type of static data is the creation of new tables in the database. Static data tables follow the same naming conventions, rules, constraints and best practices as other tables in the Surety_Marshall database. Please see the [Marshall Database](Marshall-Database) page for more information. 

## Implementation on the client and server

In the explanation below, the `BusinessProcess` entity will be used as an example. This entity has only a single field of data: The name of the business process. The steps to implement it as static data are as follows:

1. Register the new static data type by adding a new member to the `EntityType` enum, located in the `Lombard.Common` project, under `Constants\ReferenceNumber\EntityType`. In addition, the member should have a `ShortName` attribute that corresponds to the three letter abbreviation used when creating the database table.

``` C#
        public enum EntityType
        {
            ...
            [ShortName("ABP")]
            BusinessProcess,
            ...
        }
```
**Important: For the rest of this tutorial, we will refer to this enum member as the _'Entity Type'_ of the new static data.**

2. Create the entity class. The entity class is typically a very simple class that stores the same information as a single record in the database. This entity should contain properties that correspond to the fields of the table created earlier. Each of these properties should be marked with a [DataMember] attribute. 

Entity classes are typically grouped together and placed in `BusinessEntities` projects. Each service has its own `BusinessEntities` project that contains the Business Entities associated with it. In our example, the `BusinessProcess` class is located in `Lombard.FinanceService.BusinessEntities`, as it is most commonly associated with the Finance Service.

It is standard practice for an entity class to inherit from `EntityBaseClass`, and implement the `IVersionedEntity` interface. Also note how the constructors also use inheritance, together with the Entity Type defined earlier.

``` C#

using System.Runtime.Serialization;
using Lombard.Common;

    /// <summary>
    /// The Business Process class. Handles retrieval of BusinessProcess entities from the database.
    /// </summary>
    public class BusinessProcess : EntityBaseClass, IVersionedEntity
    {
        /// <summary>
        /// Initializes a new instance of the BusinessProcess class, with a reference number generated automatically.
        /// </summary>
        public BusinessProcess()
            : base(EntityType.BusinessProcess)
        {
        }

        /// <summary>
        /// Initializes a new instance of the BusinessProcess class with the provided reference number, unique number and record version.
        /// </summary>
        /// <param name="refNumber">The Reference number to use for this instance</param>
        /// <param name="uniqueNumber">Unique number of existing record.</param>
        /// <param name="recordVersion">The record version.</param>
        public BusinessProcess(string refNumber, int uniqueNumber, long recordVersion)
            : base(refNumber, uniqueNumber, recordVersion)
        {
        }

        /// <summary>
        /// Gets or sets the name of this Business Process.
        /// </summary>
        [DataMember]
        public string Name { get; set; }
    }
```

**Important: For the rest of this tutorial, we will refer to this class (and its type) as the _base type_ of the new static data, to differentiate it from the _entity type_ defined in Step 1.**

3. Add an `ExportEntityType` attribute to the entity class. The parameter should be the entity type defined above.

``` C#
    [ExportEntityType(EntityType.BusinessProcess)]
    public class BusinessProcess : EntityBaseClass, IVersionedEntity
    {
        ...
    }
``` 

4. Add the entity type to the service known types configuration. This configuration is located at `ServicesKnownTypesConfiguration.config` in the `Lombard.Service.ServiceHost` project. The entity type should be added under the `IStaticDataService` service contract, as shown below.

``` XML
        <servicesKnownTypes>
	        <declaredServices>
		        ...
        		<serviceContract type="Lombard.InfrastructureService.Contracts.ServiceContracts.IStaticDataService, Lombard.InfrastructureService.Contracts">
        			<knownTypes>
	        			...
		        		<knownType type="Lombard.FinanceService.BusinessEntities.BusinessProcess, Lombard.FinanceService.BusinessEntities"/>
                        ...
	        		</knownTypes>
		        </serviceContract>
        	</declaredServices>
        </servicesKnownTypes>
```

5. Register the base type (not the entity type) in the `StaticDataConfig` static class, located in `Lombard.UserInterface.Common.StaticData`. Add the base type of the new static data entities to the `KnownBaseTypes` property. The entity type will be derived automatically from the base type using the attribute defined in step 2.

``` C#
        public static class StaticDataConfig
        {
            ...
            public static Type[] KnownBaseTypes
            {
                get
                {
                    return new[]
                    {
                        ...
                        typeof(FinanceService.BusinessEntities.BusinessProcess),
                        ...
                    };
                }
            }
        }
``` 

6. Implement a manager to retrieve the static data for each entity required. The manager should be derived from `EntityDictionaryBase\<TEntity>` (if the static data is read-only) or `TrackableEntityDictionaryBase\<TEntity, TDataRecord>` (if the static data can be modified), where `TEntity` is the base type of the entity, and `TDataRecord` is the generated database class type. In our example, `TEntity` is `BusinessProcess`.

``` C#
    public class BusinessProcessManager : EntityDictionaryBase<BusinessProcess>
    {
        ...
    }
```

7. Once implemented, static data can be retrieved using the `BusinessContext` static class on UI and service side. There are several methods available for this, such as `Get\<TEntity>()`, where `TEntity` is the base type of the entity. The static data will automatically be registered to `BusinessContext` through `StaticDataService`. It achieves this by scanning for implementations of the `IStaticDataProvider` interface. Both `EntityDictionaryBase` and `TrackableEntityDictionaryBase` implement this interface, thus making every subclass (such as `BusinessProcessManager` in our example) compatible.

