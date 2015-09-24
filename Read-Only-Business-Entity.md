Read Only Business Entity represents information in system that cannot be edited by end users. Entity data can be modified in database only.

Next steps should be done:

* Add new *EntityType* enum value with correct *ShortNameAttribute* specified
* Add new entity class in correspondent service BusinessEntities project.
* inherit *EntityBaseClass* class
* implement *Versioning*. See guidelines how *Versioning* should be implemented
* minimum implement parameter-less constructor and constructor with 3 parameters: string refNumber, int uniqueNumber, long recordVersion. Be sure correct parameters are pass to base class.
* decorate class with [DataContract] 
* decorate class with [ExportEntityType(EntityType.*xxx*)] attribute
* implement properties and mark them with [DataMember] attribute
* implement any child collections as readonly properties and initialize them in constructor   

In next example BondType class implements all mentioned point: 

        [DataContract(Namespace = "http://www.lombardins.com/schemas/datacontracts/2008/08/01")]
        [ExportEntityType(EntityType.BondType)]
        public class BondType : EntityBaseClass, IVersionedEntity
        {
            [DataMember]
            private readonly HashSet<string> divisions;

            public BondType(string refNumber, int uniqueNumber, long recordVersion, IEnumerable<string> divisions)
                : base(EntityType.BondType, refNumber, uniqueNumber, recordVersion)
            {
                this.divisions = new HashSet<string>(divisions);
            }

            private BondType()
                : base(EntityType.BondType)
            {
            }

            [DataMember]
            public string Name { get; set; }

            public HashSet<string> Divisions
            {
                get
                {
                    return this.divisions;
                }
            }
        }

