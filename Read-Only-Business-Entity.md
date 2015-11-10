A read-only business entity represents information in the Marshall system that cannot be edited by end users, including administrators. Such entity data can only be modified directly in the database and is typically handled by developers when such a change is necessary.

Most of the steps mentioned in the [Adding New Static Data](Tutorial---Adding-new-Static-Data-entities-to-Marshall) page also apply to read-only business entities. Check the above page for a guide on how to implement new ones.

As an example, the `BondType` class is shown below. It implements all of the required parts mentioned in the tutorial page.

``` C#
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
```

### Class generation with T4 template

It is possible to generate a read-only business entity class based on an existing database table. To do this, follow these steps:

1. Open 'DevelopmentTools\T4\T4Templates.sln' solution.
1. Ensure that NuGet packages have been restored correctly.
1. Open `Entity.tt` template
1. Set `sourceTableName` and `sourceTableSchema` parameters for a table that new entity class should be created for
1. Save the template
1. Find **Entities folder** in project folder (not part of the project), find Entity generated file 