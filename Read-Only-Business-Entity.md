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

### Class generation with T4 template

It is possible to generate read-only Business Entity class based on database table schema.

1. Open '**DevelopmentTools\T4\T4Templates.sln**' solution.
1. Build the project (be sure **Nuget packages** are restored) 
2. Open **Entity.tt** template
3. Set **sourceTableName** and **sourceTableSchema** for a table that new entity class should be created for
4. Save template
5. Find **Entities folder** in project folder (not part of the project), find Entity generated fil 