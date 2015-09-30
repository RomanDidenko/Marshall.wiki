Marshall System provides infrastructure for Workflows implementation.

Workflow object is represented next data.

* **Data**: an object that is stores workflow state
* **Application Type**: a reference to predefined workflow type
* **Name**
* **Last changed by and on**
* **Current state**: a reference to predefined workflow state
* **Current state reason**: reference to predefined workflow state

On database workflows stored in app.Applications table.
Workflow data in database saved as xml serialized data object.

To increase search performance xml serialized data can be indexed.
Indexing data is saved in:
* **app.APPLICATIONREFERENCES_DATE**: stores datetime values
* **app.APPLICATIONREFERENCES_INTEGER**: stores int values
* **app.APPLICATIONREFERENCES_MONEY**: stores money values
* **app.APPLICATIONREFERENCES_STRING**: stores nvarchar(330) strings
* **app.APPLICATIONREFERENCES_REF**: stores RefNumbers (char(29) strings)

Workflow every state change is logged into app.APPLICATIONSTATEHISTORY table.

There are few steps should be done to implement workflow:

1. In a service BusinessEntities project implement workflow data class. Class should be 'plain' class without any logic. Class would be used as workflow data container for data serialization and storage. Any changes in the class requires revisit and potentially update of existing workflow xml data to be able to load existing workflows;

2. Define new workflow type: add record to app.APPLICATIONTYPES.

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