Marshall provides ability to store serialized settings in *defn.SETTINGS* table.
To create new settings next actions should be done:
* generate new Settings reference number (starts with 'SET'); 
* implement settings class:
 * add class to a relevant *BusinessEntities* project
 * class should be WCF serializable (DataContract and DataMember attributes should be specified). 
 * class has to implement validation with validation attributes same way as it is done for *Business Entities*;
 * class should be decorated with *SettingData* attribute and contain generated settings ref number and a flag that shows whether settings can be cached (almost all settings can be cashed, so almost always true should be specified);
 * decorate settings class properties with *DisplayName* and *Category* attribute that would be used by *Property View* control to group data by Category and Display property friendly name;
 * as an example *ApplicationSettings* class can be used;
* add record to *defn.SETTINGS* table:
 * specify settings generated ref number in DBC_REFNUM column
 * specify settings name in SET_NAME column
 * specify full .Net settings class type name in SET_TYPE column
 * specify serialized default settings in SET_XML column
 * 

```sql

INSERT defn.SETTINGS
        (DBC_REFNUM
       , DBC_KEYWORDS
       , SET_NAME
       , SET_TYPE
       , SET_XML
       , SET_ROLE)
VALUES  ('SETw150225213342ROMAN00000000'  -- DBC_REFNUM - char(29)
       , N'Dashboard Settings'  -- DBC_KEYWORDS - nvarchar(255)
       , N'Dashboard Settings'  -- SET_NAME - nvarchar(100)
       , N'Lombard.FacilityService.BusinessEntities.DashboardSettings, Lombard.FacilityService.BusinessEntities'  -- SET_TYPE - nvarchar(255)
       ,'	<DashboardSettings>
			  <UpcomingAuditedFinancialsLeadTimeInMonths>2</UpcomingAuditedFinancialsLeadTimeInMonths>
			  <UpcomingFacilityReviewLeadTimeInMonths>2</UpcomingFacilityReviewLeadTimeInMonths>
			</DashboardSettings>'  -- SET_XML - xml
       , NULL  -- SET_ROLE - char(29)
         )

```
Data can 

Settings are part of static data and can be 