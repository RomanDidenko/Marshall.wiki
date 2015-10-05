### Database

Workflow state (or data) is stored in app.Applications table, APP_DATA column as xml serialized string.

The state is represented by a plain class specified in app.APPLICATIONTYPES table, APT_APPLICATIONDATATYPE column.

Any change in class requires requires xml data upgrades in database for all existing application of the same application type. There are few migration scripts that can be used as an example to upgrade xml data. In general script look like:

```sql

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[app].[UpdateApplicationData]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [app].[UpdateApplicationData]
GO

SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET ANSI_PADDING ON
GO

CREATE FUNCTION [app].[UpdateApplicationData]
(
	@AppData XML
)
RETURNS XML
AS
BEGIN

SET @AppData.modify('delete /LimitApplicationData/BuyerData/PreviousExperience/OrdersOnHand')		
SET @AppData.modify('
			insert       <ReferredBy>{sql:variable("@ReferredBy")}</ReferredBy>
	  		after (/LimitApplicationData/DateReferred)[1]')			
	
...

RETURN @AppData

END
GO

UPDATE app.APPLICATIONS
SET APP_DATA = [app].[UpdateApplicationData](APP_DATA)
FROM app.APPLICATIONS Aplication
WHERE Aplication.APP_APPLICATION_TYPE = 'APT250808174252BBD-C000000005'
GO

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[app].[UpdateApplicationData]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [app].[UpdateApplicationData]
GO

```

### Code

Workflow data is represented by two classes:

* plain data class with no logic friendly for xml serialization
* WCF ready class represents enriched application data. Class has to inherit from *EditableDataClass* class and implement functionality similar to [Editable Business Entity] (https://github.com/Roman-Didenko/Marshall/wiki/Editable-Business-Entity).

