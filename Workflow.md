The Marshall System facilitates the processing of many operational business activities through the use of _workflows_ (also occasionally referred to as _applications_, although the use of this term is deprecated). Examples of such workflows include the processing of new bonds, bond extensions, and facility reviews. Users with the appropriate permissions are able to create new workflows, search for existing workflows and change their state as necessary. 

A workflow object is represented by the following data:

* A descriptive name of the workflow. This typically indicates the workflow type as well as the target of the workflow.
* The type of the workflow. This is a reference to one of the predefined workflow types.
* The current state of the application. This is a reference to one of the predefined workflow states. Optionally, the workflow can also include a reason for being in its current state. 
* The date and time when the workflow was first created.
* The date and time when the workflow was most recently changed.
* The person responsible for the most recent change.
* The actual contents of the workflow. This is arbitrary data, and will vary between different workflow types.

In the Marshall database, workflows are stored in the `app.Applications` table. The actual contents of the workflow is saved as an XML serialized data object, inside the `APP_DATA` column.

To increase performance when searching this table, the XML serialized data can be indexed. This indexing data is saved in several separate tables, namely:

| Table Name | Data Type     |
|------------|---------------|
|`app.APPLICATIONREFERENCES_DATE` | `datetime` |
|`app.APPLICATIONREFERENCES_INTEGER` | `int` |
|`app.APPLICATIONREFERENCES_MONEY` | `money` |
|`app.APPLICATIONREFERENCES_STRING` | `nvarchar(330)` |
|`app.APPLICATIONREFERENCES_REF` | `char(29)` (reference numbers) |

Whenever the state of any workflow changes, this change is logged into the `app.APPLICATIONSTATEHISTORY` table. This table also contains the date of the change and the user responsible.

## Creating a new Workflow

To implement a new workflow, follow these steps:

1. In the appropriate service `BusinessEntities` project implement the workflow data class. The class should be a 'plain' class without any logic, since it will be used as a workflow data container for data serialization and storage. Note that any changes made in the class will require the XML data of existing workflows to be revisited and possibly updated directly in the database. This is necessary to ensure that the existing workflows load correctly. 

2. In the appropriate service `BusinessLogic` project implement a class that will manage this workflow on the service side. The class must implement `IApplicationTypeProvider`. It is recommended that the name for the class start with the workflow type name, and end with `ApplicationTypeProvider`. See the [Application Type Provider] (https://github.com/Roman-Didenko/Marshall/wiki/Application-Type-Provider) page for details.
  
3. Define a new workflow type. This is done by adding a record to `app.APPLICATIONTYPES`.
 * `DBC_REFNUM` should be a reference number with `APT` as the entity short name. See the [reference number](Reference-Number) page for more information on reference numbers.
 * `DBC_KEYWORDS`, `APT_NAME`, `APT_DESCRIPTION` should be provided by business requirements.
 * `APT_DEFAULTDIVISION` should contain the reference number of the default division, and should be provided by business requirements.
 * `APT_APPLICATIONDATATYPE` should contain the full type name of the data class.
 * `APT_BACKENDPROVIDER` should contain the full type name of the application type provider. 
 * `APT_UseSingeltonBackendProvider` should always be `true`.
 * The rest of fields can be sourced from the following script:
 
```sql
INSERT INTO [app].[APPLICATIONTYPES]
			([DBC_REFNUM]
			,[DBC_KEYWORDS]
			,[APT_NAME]
			,[APT_DESCRIPTION]
			,[APT_SCHEMA]
			,[APT_DEFAULTDIVISION]
			,[APT_DISPLAYCONTROL]
			,[APT_APPLICATIONDATATYPE]
			,[APT_REQUIREROLETOCREATE]
			,[APT_ALLOWUICREATE]
			,[APT_GROUPNAME]
			,[APT_BACKENDPROVIDER]
			,[APT_UIPROVIDER]
			,APT_UseSingeltonBackendProvider)
		VALUES
			('APTw150729170000INNOS00000001'
			,'Claims: Approve Demand Settlement'
			,'Claims: Approve Demand Settlement'
			,'Claims: Approve Demand Settlement'
			,NULL
			,'DIV090903180051SERVE429255631'
			,NULL
			,'Lombard.FacilityService.BusinessEntities.SettleDemandData, Lombard.FacilityService.BusinessEntities'
			,NULL
			,0
			,NULL
			,'Lombard.FacilityService.BusinessLogic.SettleDemandServerProvider, Lombard.FacilityService.BusinessLogic'
			,NULL
			,1)
```