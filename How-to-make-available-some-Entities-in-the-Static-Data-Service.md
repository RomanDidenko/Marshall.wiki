In the explanation below, the _BusinessProcess_ entity data will be used. For this explanation it is necessary to differentiate between the _entity type_, and the _base type_. The _base type_ refers to the type of the entity class implemented in a _BusinessEntities_ namespace, such as _Lombard.FinanceService.BusinessEntities.BusinessProcess_. The _entity type_ refers to an enum member as defined in the first step below.

1. Register the entity type by adding it to _EntityType_ enum, located in the _Lombard.Common_ project, under _Constants\ReferenceNumber\EntityType_

        public enum EntityType
        {
            ...
            [ShortName("ABP")]
            BusinessProcess,
            ...
        }

1. Add an _ExportEntityType_ attribute to the entity class. The parameter should be the entity type defined above.

        [ExportEntityType(EntityType.BusinessProcess)]
        public class BusinessProcess : EntityBaseClass, IVersionedEntity
        {
        ...
        }

1. Add the entity type to the service known types configuration. This configuration is located at _ServicesKnownTypesConfiguration.config_ in the _Lombard.Service.ServiceHost_ project. The entity type should be added under the _IStaticDataService_ service contract, as shown below.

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