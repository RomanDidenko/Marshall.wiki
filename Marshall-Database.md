Marshall database has few schemas that almost always corresponds to Marshall core servies. For example:

*   _acc_ schema - _Finance Service_
*   _ent_ schema - _Entity Servcice_
*   _crd_ schema - _Credit Service_
*   etc

Functionality related to specific service should be implemented on correspondent database schema (tables, stored procedures, functions etc). It is importnant to stress that Marshall Database does not have triggers (at least part of database that _Innosys_ is resposible for) and developers are not allowed to use them.

Every table in database has set of _standard_ columns:

*   _DBC_UNIQ_NUM_ - not null int identity
*   _DBC_RECVER_ - not null. in new tables this filed is of _timestemp_ type. In some legacy tables is still of _tinyint_ type.
*   _DBC_REFNUM_ - not null, char(29). Almost always this filed should be _Clustered Primary Key_ of the table. Containes _Reference Numbers_ of stored entities.
*   _DBC_KEYWORDS_ - has no strict requirements, usually not null nvarchar(255) field. May contain any entity descriptive information. Should not be used by any functionality because of no stict requirements. For internal historical use only.

Tables also contain _non-standard_ columns that stores business entities information. Every column should start with entity 3 leters that correspond to entity type and following underscore.

Example of Marshall table:

    CREATE TABLE [crd].[PolicyStateLogs](
        [DBC_UNIQ_NUM] [int] IDENTITY(1,1) NOT NULL,
        [DBC_RECVER] [timestamp] NOT NULL,
        [DBC_REFNUM] [char](29) NOT NULL,
        [DBC_KEYWORDS] [nvarchar](255) NULL,
        [PSL_StateRef] [char](29) NOT NULL,
        [PSL_PolicyRef] [char](29) NOT NULL,
        [PSL_PublicComment] [nvarchar](max) NOT NULL,
        [PSL_PrivateNote] [nvarchar](max) NULL,
        [PSL_ChangedDate] [datetime] NOT NULL,
        [PSL_ChangedBy] [char](29) NOT NULL,
        [PSL_EffectiveDate] [datetime] NOT NULL,
     CONSTRAINT [PK_PolicyStateLogs] PRIMARY KEY CLUSTERED 
    (
        [DBC_REFNUM] ASC
    )
    ) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

It is recommented to use Camel Casing to name SQL objects except of _standard columns_ and _non-standard columns_ first 3 entity type identity letters. Leggacy objects do not follow this recommendation.

To have "correct" reference number in _DBC_REFNUM_ columns _Check Constraint_ should be added:

    ALTER TABLE [fac].[Categories]  WITH CHECK ADD  CONSTRAINT [CK\_Categories\_ReferenceNumber] CHECK  (([DBC\_REFNUM] like 'CTG%'))
    ALTER TABLE [fac].[Categories] CHECK CONSTRAINT [CK\_Categories\_ReferenceNumber]

It is usual to have _Check Constraints_ to not allow text fileds to have trailling/leading white speces:

    ALTER TABLE [fac].[Categories]  WITH CHECK ADD  CONSTRAINT [CK\_Categories\_NO\_Spaces] CHECK  (([CTG\_CategoryDescription]=ltrim(rtrim([CTG\_CategoryDescription]))))
    ALTER TABLE [fac].[Categories] CHECK CONSTRAINT [CK\_Categories\_NO\_Spaces]

Stored Procedures and Functions should have comments that indicate that _InnoSys_ is creator of item. Usually it means other vendors are not allowed to introduce changes in this functionality without approval from _InnoSys_:

    -- =============================================
    -- Author:      Innosys
    -- Create date: 31 Jan 2012
    -- =============================================
    ALTER PROCEDURE [bnd].[GCBeneficiaryAndExpiryDateReport]
    AS
    BEGIN
    ...
    END

_InnoSys_ is responsible to keep all existing database functionality consistent independent who is owner of the functionality. In cases when it is not possible (changes in database does not allow to do so), _InnoSys_ has to notify owners broken changes.