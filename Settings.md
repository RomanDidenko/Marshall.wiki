Marshall provides ability to store serialized settings in the `defn.SETTINGS` table.

To create new settings, the following steps should be followed:

* generate new Settings reference number (starts with 'SET'); 

* implement settings data class:
 * add class to a relevant `BusinessEntities` project. Preferred class namespace to end with .Xml to stress the class is for XML data serialization;
 * class should be XML serializable;
 * class should be decorated with `DataClass` attribute and specify type of correspondent setting class;
 * class should be decorated with `[SerializationType(SerializationTypes.Xml)]` attribute;

* implement setting class:
 * add class to a relevant `BusinessEntities` project
 * class should inherit from `EditableDataClass` and implement changes tracking same way as it is done for [Business Entities] (https://github.com/Roman-Didenko/Marshall/wiki/Editable-Business-Entity);
 * class should be WCF serializable (be decorated with `DataContract` and `DataMember` attributes);
 * class has to implement validation with validation attributes same way as it is done for [Business Entities] (https://github.com/Roman-Didenko/Marshall/wiki/Data-Validation);
 * class should be decorated with `SettingData` attribute and contain generated settings ref number, should be marked as cash-able (almost all settings can be cashed, so almost always true should be specified);
 * decorate settings class properties with `DisplayName` and `Category` attribute that would be used by *Property View* control to group data by Category and Display property friendly name;
 * decorate settings class with `XmlDataClass` attribute and specify correspondent settings class data type;

For example check `DashboardSettings` classes implementation on Surety project

**Trade Credit does not support data containers and only one 'WCF' settings class with validation should be implemented. Class should not track own changes as resulted serialization XML should not be over complicated. Check `LombardContactSettings` class as an example.**

* add record to `defn.SETTINGS` table:
 * specify settings generated ref number in DBC_REFNUM column;
 * specify settings name in SET_NAME column;
 * specify full .Net settings class type name in SET_TYPE column;
 * specify serialized default settings in SET_XML column;
 * if required specify a Role a user must have to edit the role.

> In practice, the column can be left null first, then settings can be edited and saved within Marshall and resulted saved XML text can be added to the script

Insert script example:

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

* register settings class (not settings data class) in known types for static data in ServicesKnownTypesConfiguration.config file:

``` XML
<serviceContract type="Lombard.InfrastructureService.Contracts.ServiceContracts.IStaticDataService, Lombard.InfrastructureService.Contracts">
	<knownTypes>
        ...

        <!--Settings-->
		<knownType type="Lombard.ManagementService.BusinessEntities.Setting, Lombard.ManagementService.BusinessEntities"/>
		<knownType type="Lombard.ManagementService.BusinessEntities.Dashboard.DashboardSettings, Lombard.ManagementService.BusinessEntities"/>
        [Put new known settings types here]       
        ...
	</knownTypes>
</serviceContract>
```

* access settings with business context:

``` C#
var setting = BusinessContext.GetService<DashboardSettings>();
```
Be sure settings class type and not settings data class is provided into `BusinessContext.GetService` method.

* Settings can be edited by users with the appropriate permissions from within Marshall, in the Management plugin, Settings view.