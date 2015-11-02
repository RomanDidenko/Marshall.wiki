Marshall database has few schemas that almost always corresponds to separate Marshall core services. For example:

*   _acc_ schema - _Finance Service_
*   _ent_ schema - _Entity Servcice_
*   _crd_ schema - _Credit Service_
*   etc

Functionality related to specific service should be implemented in correspondent database schema (tables, stored procedures, functions etc). It is important to stress that Marshall Database does not have triggers and developers are not allowed to use them.

Every table in database has a set of _standard_ columns:

*   _DBC_UNIQ_NUM_ - not null int identity
*   _DBC_RECVER_ - not null _timestemp_ column.
*   _DBC_REFNUM_ - not null, char(29). Almost always this filed should be _Clustered Primary Key_ of the table. Column stores _Reference Numbers_ of stored entities. To generate new reference number _dbo.ReferenceNumber_ function should be used: _SELECT dbo.ReferenceNumber('CGT', 'w')_ where 'CGT' is entity type 3 letter indicator, 'w' is indicator of system that generates reference number (see [Reference Number] (https://github.com/Roman-Didenko/Marshall/wiki/Reference-Number) for details);
*   _DBC_KEYWORDS_ - has no strict requirements, usually not null nvarchar(255) field. Column may contain any entity descriptive information. Should not be used by any functionality as column data is not defined by strict requirements. For internal historical use only.

Additionally tables contain _non-standard_ columns that store business entities information. Every column should start with 3 letters that correspond to entity type and following underscore.

Example of Marshall table:

```sql
CREATE TABLE ent.PayeeProfiles(
	DBC_UNIQ_NUM int IDENTITY(1,1) NOT NULL,
	DBC_RECVER TIMESTAMP NOT NULL,
	DBC_REFNUM char(29) NOT NULL,
	DBC_KEYWORDS nvarchar(255) NOT NULL,
	[PAY_EntityRef] [CHAR](29) NOT NULL,
	[PAY_BankName] [NVARCHAR](255) NOT NULL,
	[PAY_BranchName] [NVARCHAR](255) NOT NULL,
	[PAY_BranchCode] [NVARCHAR](15) NOT NULL,
	[PAY_BankAccountNumber] [NVARCHAR](64) NOT NULL,
	CONSTRAINT [PK_PayeeProfiles] PRIMARY KEY CLUSTERED ([DBC_REFNUM] ASC),
	CONSTRAINT [UNX_PayeeProfiles_Entity] UNIQUE NONCLUSTERED (PAY_EntityRef),
	CONSTRAINT [CK_PayeeProfiles_RefNumber] CHECK (DBC_REFNUM LIKE 'PAY%' AND DATALENGTH(RTRIM(DBC_REFNUM)) = DATALENGTH(DBC_REFNUM)),
	CONSTRAINT [CK_PayeeProfiles_BankName] CHECK ((RTRIM(LTRIM(PAY_BankName)) = PAY_BankName AND DATALENGTH(PAY_BankName)>(0))),
	CONSTRAINT [CK_PayeeProfiles_BranchName] CHECK ((RTRIM(LTRIM([PAY_BranchName])) = [PAY_BranchName] AND DATALENGTH([PAY_BranchName])>(0))),
	CONSTRAINT [CK_PayeeProfiles_BranchCode] CHECK ((RTRIM(LTRIM([PAY_BranchCode])) = [PAY_BranchCode] AND DATALENGTH([PAY_BranchCode])>(0))),
	CONSTRAINT [CK_PayeeProfiles_BankAccountNumber] CHECK ((RTRIM(LTRIM([PAY_BankAccountNumber])) = [PAY_BankAccountNumber] AND DATALENGTH([PAY_BankAccountNumber])>(0)))
)
```

* **It is mandatory to specify explicit names for created SQL objects like CONSTRAINTS to be able to drop them on every SQL Server by the name. The following is prohibited:**

```sql

CREATE TABLE [ivd].[IntegerationTypes](
...
	[INT_ReportName] [nvarchar](50) NOT NULL DEFAULT ('Unspecified'),
...

```

* It is not recommended to use default values for columns: column values should explicitly be specified on insert. This way we can be sure after new column is added to a table any unattended 'insert' script will fail and show us a problem without data corruption. Only in exceptional cases when it is not possible to avoid default values it is allowed to script default value constraint.

* **It is required to use Camel Casing to name SQL objects** except of _standard columns_ and first 3 letters of entity type identity. If any spec specifies name in wrong casing it should be updated to use Camel Casing. It is not allowed to shorten name like PolicyRef -> PolRef etc. Some Legacy objects do not follow mentioned requirements and should not be used as example.

* To enforce "correct" reference number in _DBC_REFNUM_ columns _Check Constraint_ should be added:

```sql
CONSTRAINT [CK_PayeeProfiles_RefNumber] CHECK (DBC_REFNUM LIKE 'PAY%' AND DATALENGTH(RTRIM(DBC_REFNUM)) = DATALENGTH(DBC_REFNUM))
```

* _DBC_REFNUM_ column should have clustered index:

```sql
CONSTRAINT [PK_PayeeProfiles] PRIMARY KEY CLUSTERED ([DBC_REFNUM] ASC)
```

* It is required to add _Check Constraint_ to not allow a text column to have trailing/leading white spaces:

```sql
ALTER TABLE [fac].[Categories]  WITH CHECK ADD  CONSTRAINT [CK_Categories_NO_Spaces] CHECK  ((DATALENGTH(RTRIM(LTRIM([CTG_CategoryDescription])))=DATALENGTH([CTG_CategoryDescription]))))
ALTER TABLE [fac].[Categories] CHECK CONSTRAINT [CK_Categories_NO_Spaces]
```

* To is required to add unique index to the columns that should not have duplicated names.

```sql

CONSTRAINT [UNX_PayeeProfiles_Entity] UNIQUE NONCLUSTERED (PAY_EntityRef),

```

* Stored Procedures and Functions should have comments that indicate that _InnoSys_ is creator of an item. Usually it means other vendors are not allowed to introduce changes to this functionality without approval from _InnoSys_:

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

_InnoSys_ is responsible to keep all existing database functionality consistent independent who is owner of the functionality. In cases when it is not possible (changes in database does not allow to do so), _InnoSys_ has to notify owners about broken changes.