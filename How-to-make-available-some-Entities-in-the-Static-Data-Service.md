In the explanation below, the _BusinessProcess_ entity data will be used. For this explanation it is necessary to differentiate between the _entity type_, and the _base type_. The _base type_ refers to the type of the entity class implemented in a _BusinessEntities_ namespace, such as _Lombard.FinanceService.BusinessEntities.BusinessProcess_. The _entity type_ refers to an enum member as defined in the first step below.

1. Register the entity type by adding it to _EntityType_ enum, located in the _Lombard.Common_ project, under _Constants\ReferenceNumber\EntityType_

``` C#
        public enum EntityType
        {
            ...
            [ShortName("ABP")]
            BusinessProcess,
            ...
        }
```

1. Add an _ExportEntityType_ attribute to the entity class. The parameter should be the entity type defined above.

``` C#
        [ExportEntityType(EntityType.BusinessProcess)]
        public class BusinessProcess : EntityBaseClass, IVersionedEntity
        {
        ...
        }
``` 

1. Add the entity type to the service known types configuration. This configuration is located at _ServicesKnownTypesConfiguration.config_ in the _Lombard.Service.ServiceHost_ project. The entity type should be added under the _IStaticDataService_ service contract, as shown below.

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

1. Register the base type (not the entity type) in the _StaticDataConfig_ static class, located in _Lombard.UserInterface.Common.StaticData_. Add the base type of the new static data entities to the _KnownBaseTypes_ property. The entity type will be derived automatically from the base type using the attribute defined in step 2.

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

1. Implement a manager to retrieve the static data for each entity required. The manager should be derived from _EntityDictionaryBase\<TEntity>_ or _TrackableEntityDictionaryBase\<TEntity, TDataRecord>_, where _TEntity_ is the base type of the entity, and _TDataRecord_ is the generated database class type.

``` C#
            public class BusinessProcessManager : EntityDictionaryBase<BusinessProcess>
            {
                ...
```

1. Once implemented, static data can be retrieved using the _BusinessContext_ static class on UI and service side. There are several methods available for this, such as _Get\<TEntity>()_, where _TEntity_ is the base type of the entity.