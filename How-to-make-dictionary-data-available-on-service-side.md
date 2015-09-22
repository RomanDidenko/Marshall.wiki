Implement a manager to retrieve the static data for each entity required. The manager should be derived from _EntityDictionaryBase\<TEntity>_ or _TrackableEntityDictionaryBase\<TEntity, TDataRecord>_, where _TEntity_ is the base type of the entity, and _TDataRecord_ is the generated database class type.

            public class BusinessProcessManager : EntityDictionaryBase<BusinessProcess>
            {
                ...
