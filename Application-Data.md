### Database

Workflow state (or data) is stored in the `app.APPLICATIONS` table, in the `APP_DATA` column as an XML serialized string. The state is represented by a plain class specified in the `app.APPLICATIONTYPES` table, in the`APT_APPLICATIONDATATYPE` column.

Any change in this class requires upgrades to the XML data in the database for all existing applications of the same application type. There are multiple migration scripts that can be used as an example for how to perform this upgrade. In general, such a script looks something like this:

```sql

-- Remove any existing temporary function if it exists.
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[app].[UpdateApplicationData]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [app].[UpdateApplicationData]
GO

SET ANSI_NULLS ON
SET QUOTED_IDENTIFIER ON
SET ANSI_PADDING ON
GO

-- To perform this upgrade, we'll create our own function.
CREATE FUNCTION [app].[UpdateApplicationData]
(
	@AppData XML
)
RETURNS XML
AS
BEGIN

-- Remove a specific node in the XML data structure.
SET @AppData.modify('delete /LimitApplicationData/BuyerData/PreviousExperience/OrdersOnHand')	

-- Add a new node in the XML data structure	
SET @AppData.modify('
			insert       <ReferredBy>{sql:variable("@ReferredBy")}</ReferredBy>
	  		after (/LimitApplicationData/DateReferred)[1]')			
	
...

RETURN @AppData

END
GO

-- Run the existing application XML data through the function to upgrade it.
-- Only do this for applications of the correct type.
UPDATE app.APPLICATIONS
SET APP_DATA = [app].[UpdateApplicationData](APP_DATA)
FROM app.APPLICATIONS Aplication
WHERE Aplication.APP_APPLICATION_TYPE = 'APT250808174252BBD-C000000005'
GO

-- Remove the temporary function.
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[app].[UpdateApplicationData]') AND type in (N'FN', N'IF', N'TF', N'FS', N'FT'))
DROP FUNCTION [app].[UpdateApplicationData]
GO

```

For more details on working with the `XML.modify()` function in SQL, see this page: (https://msdn.microsoft.com/en-us/library/ms190675.aspx)

### Code

Workflow data is represented by two classes:

* A plain data class with no logic, suitable for XML serialization, and
* A WCF-ready class, which represents enriched application data. This class has to inherit from `EditableDataClass` class and implement functionality similar to [Editable Business Entity](Editable-Business-Entity).

