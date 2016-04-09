## Database schema

The Marshall database is divided into several schemas that almost always correspond to separate Marshall core services. The following schemas are currently used:

| Schema | Description
|--------|--------------
| acc    | Finance Service
| bnd    | Bond Service
| cal    | Calendar Service
| claim  | Claims Service
| crd    | Credit Service
| data   | Miscellaneous Data
| defn   | Definitions
| ent    | Entity Service
| fac    | Facility Service
| frx    | Forex Service
| ivd    | Information Vendor data
| log    | Marshall Logging
| man    | Mandate Service
| mon    | Monitoring / Watchlist
| msg    | Messaging Service
| pro    | Products Service
| quote  | Quotation Service
| rsk    | Risk Service
| rul    | Rules
| sng    | Sequence Number Generator
| usr    | User Service
| web    | Web Services

Any database functionality related to a specific service (such as tables, stored procedures or functions) should be implemented in the correspondent database schema. It is important to stress that the Marshall Database does not have support for triggers and developers are not allowed to use them.

## Naming convention

```
Primary keys:          PK_<TableName>                             PK_PayeeProfiles
Foreign keys:          FK_<TableName>_<ReferencedTableName>       FK_User_Culture
Unique constraints:    UNQ_<TableName>_<column1>[..._<columnN>]   UNX_PayeeProfiles_Entity
Indexes:               IDX_<TableName>_<column1>[..._<columnN>]   IDX_Users_FirstNames_Surname
Default constraints:   DF_<TableName>_<ColumnName>                
Check constraints:     CK_<TableName>_<ColumnName>                CK_PayeeProfiles_RefNumber
```

## Database objects

Every table in database has the following set of standard columns:

*   `DBC_UNIQ_NUM - int identity(1,1) not null`
*   `DBC_RECVER - timestamp not null`. Also known as the record version.
*   `DBC_REFNUM - not null, char(29)`. This column stores _Reference Numbers_ of stored entities, and should almost always be the _Clustered Primary Key_ of the table. See [Reference Number] (Reference-Number) for details on how to generate and manipulate reference numbers.
*   `DBC_KEYWORDS - not null nvarchar(255)` (usually). This column has no strict requirements, but is nonetheless required and must be _not null_, even when not actually used. The column may contain any descriptive information about an entity useful to developers, but should **never** be used directly by any Marshall functionality. See the `acc.BusinessProcessTransactionFeatureTemplates` table for an example of how this column could be made useful. Otherwise, an empty string is sufficient.

In addition to these columns, tables should also contain whatever other columns are needed to adequately store all information for business entities. Each of these columns should start with 3 letters that correspond to the entity type (known as the 'entity short name'), followed by an underscore. The short name is decided by the developer when the table is first created, and each entity type should have a unique short name.

Example of Marshall table:

```sql
CREATE TABLE ent.PayeeProfiles(
    -- Standard columns
    DBC_UNIQ_NUM int IDENTITY(1,1) NOT NULL,
    DBC_RECVER TIMESTAMP NOT NULL,
    DBC_REFNUM char(29) NOT NULL,
    DBC_KEYWORDS nvarchar(255) NOT NULL,

    -- Non-standard columns specific to this table
	[PAY_EntityRef] [CHAR](29) NOT NULL,
	[PAY_BankName] [NVARCHAR](255) NOT NULL,
	[PAY_BranchName] [NVARCHAR](255) NOT NULL,
	[PAY_BranchCode] [NVARCHAR](15) NOT NULL,
	[PAY_BankAccountNumber] [NVARCHAR](64) NOT NULL,

    -- Constraints
    -- Create the primary key of this table. This should almost always be DBC_REFNUM.
    CONSTRAINT [PK_PayeeProfiles] PRIMARY KEY CLUSTERED ([DBC_REFNUM] ASC),
    -- Make sure PAY_EntityRef is unique.
    CONSTRAINT [UNX_PayeeProfiles_Entity] UNIQUE NONCLUSTERED (PAY_EntityRef),
    -- Make sure the reference number starts with the correct prefix. 
    CONSTRAINT [CK_PayeeProfiles_RefNumber] CHECK (DBC_REFNUM LIKE 'PAY%' AND DATALENGTH(RTRIM(DBC_REFNUM)) = DATALENGTH(DBC_REFNUM)),
    -- Make sure these columns aren't empty strings, and don't contain whitespace at the beginning or end.
    CONSTRAINT [CK_PayeeProfiles_BankName] CHECK ((RTRIM(LTRIM(PAY_BankName)) = PAY_BankName AND DATALENGTH(PAY_BankName)>(0))),
    CONSTRAINT [CK_PayeeProfiles_BranchName] CHECK ((RTRIM(LTRIM([PAY_BranchName])) = [PAY_BranchName] AND DATALENGTH([PAY_BranchName])>(0))),
    CONSTRAINT [CK_PayeeProfiles_BranchCode] CHECK ((RTRIM(LTRIM([PAY_BranchCode])) = [PAY_BranchCode] AND DATALENGTH([PAY_BranchCode])>(0))),
    CONSTRAINT [CK_PayeeProfiles_BankAccountNumber] CHECK ((RTRIM(LTRIM([PAY_BankAccountNumber])) = [PAY_BankAccountNumber] AND DATALENGTH([PAY_BankAccountNumber])>(0)))
)
```

* **It is mandatory to specify explicit names for any created SQL objects, such as CONSTRAINTS.** The following is prohibited, since it would create a default constraint with a random name. Constraints with random names, such as the default constraint shown below, are much more difficult to change or remove, and must therefore be avoided.
 
 ```sql
 
 CREATE TABLE [ivd].[IntegerationTypes](
 ...
 	[INT_ReportName] [nvarchar](50) NOT NULL DEFAULT ('Unspecified'),
 ... 
 
 ```

* It is not recommended to use default values for columns. Instead, column values should be explicitly specified on insert. This way we can be sure that whenever a new column is added to a table, any older 'insert' script will fail and clearly show the issue, instead of silently corrupting data. Default value constraints are only used in exceptional cases where it is not possible to avoid default values. 

* It is required to use Camel Casing to name SQL objects except for standard columns (which predate this convention) and the entity short name. If any specification specifies a name using the wrong casing, it should be updated to use Camel Casing. 

* Entity and column names should not be abbreviated or shortened, such as PolicyRef -> PolRef etc. Some legacy objects do not follow this rule, and should not be used as examples.

* To reduce the likelihood of invalid reference numbers being saved to the database, the following _Check Constraint_ should be added to the `DBC_REFNUM` column of every table:

```sql
CONSTRAINT [CK_PayeeProfiles_RefNumber] CHECK (DBC_REFNUM LIKE 'PAY%' AND DATALENGTH(RTRIM(DBC_REFNUM)) = DATALENGTH(DBC_REFNUM))
```

* `DBC_REFNUM` column should usually be the primary key of the table and have a clustered index:

```sql
CONSTRAINT [PK_PayeeProfiles] PRIMARY KEY CLUSTERED ([DBC_REFNUM] ASC)
```

* It is required to add a _Check Constraint_ to prevent a text column from having trailing/leading whitespace:

```sql
ALTER TABLE [fac].[Categories]  WITH CHECK ADD  CONSTRAINT [CK_Categories_NO_Spaces] CHECK  ((DATALENGTH(RTRIM(LTRIM([CTG_CategoryDescription])))=DATALENGTH([CTG_CategoryDescription]))))
ALTER TABLE [fac].[Categories] CHECK CONSTRAINT [CK_Categories_NO_Spaces]
```

* It is required to add a unique index to the columns that should not have duplicated values.

```sql

CONSTRAINT [UNX_PayeeProfiles_Entity] UNIQUE NONCLUSTERED (PAY_EntityRef),

```

* Stored Procedures and Functions should have comments that indicate that _Innosys_ is the creator of the item. Usually this implies that other vendors are not allowed to introduce changes to this functionality without approval from _Innosys_:

```sql
-- =============================================
-- Author:      Innosys
-- Create date: 31 Jan 2012
-- =============================================
ALTER PROCEDURE [bnd].[GCBeneficiaryAndExpiryDateReport]
AS
BEGIN
...
END
```

 * _Innosys_ is responsible to keep all existing database functionality consistent, regardless of who owns the functionality. In cases where this is not possible (in other words, where breaking changes are required), _Innosys_ has to notify owners about such changes.