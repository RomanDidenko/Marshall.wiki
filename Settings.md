Marshall provides ability to store serialized settings in the `defn.SETTINGS` table.

An example of the contents of a settings entity is shown below:

``` xml
<ExperianSettings>
  <ReportSourceFile>KreditSearch Report</ReportSourceFile>
  <StatusCheckRetryData>
    <A>30</A>
    <B>3</B>
    <C>20</C>
    <D>15</D>
  </StatusCheckRetryData>
  <SubmissionRetryData>
    <A>0.05</A>
    <B>2</B>
    <C>2</C>
    <MaxRetryNumbers>30</MaxRetryNumbers>
  </SubmissionRetryData>
</ExperianSettings>
```

To create new settings, the following steps should be followed:

* First, generate new reference numbers for each new setting. The reference numbers should start with 'SET'. For more information on Reference Numbers, check the [Reference Number page](Reference-Number). 

* implement settings XML data class:
 * Add the class to a relevant `BusinessEntities` project. It is recommended that the class namespace ends with `.Xml` to stress that the class is for XML data serialization, and to differentiate it more easily from the _entity class_, discussed below.
 * The class should be XML serializable.
 * The class should be decorated with the `DataClass` attribute. As a parameter, the specify the type of the corresponding entity class.
 * The class should also be decorated with the `[SerializationType(SerializationTypes.Xml)]` attribute;

* implement setting entity class:
 * add class to a relevant `BusinessEntities` project
 * The class should inherit from `EditableDataClass` and implement changes tracking same way as it is done for [Business Entities] (https://github.com/Roman-Didenko/Marshall/wiki/Editable-Business-Entity);
 * The class should be WCF serializable (be decorated with `DataContract` and `DataMember` attributes);
 * The class has to implement validation with validation attributes same way as it is done for [Business Entities] (https://github.com/Roman-Didenko/Marshall/wiki/Data-Validation);
 * class should be decorated with `SettingData` attribute and contain generated settings ref number, <strike>should be marked as cacheable (almost all settings can be cached, so almost always true should be specified);</strike>
 * decorate settings class properties with `DisplayName` and `Category` attribute that would be used by *Property View* control to group data by Category and Display property friendly name;
 * decorate settings class with `XmlDataClass` attribute and specify correspondent settings class data type;

For example check `DashboardSettings` classes implementation on Surety project

* Next, add a record to the `defn.SETTINGS` table, with the following values:
 * specify the generated reference number in the `DBC_REFNUM` column;
 * specify the name of the settings in the `SET_NAME` column;
 * specify the full .NET class type name of the settings in the `SET_TYPE` column;
 * specify serialized default settings (in XML format) in the `SET_XML` column. In practice, the column can be left null first. Afterwards, the settings can be edited and saved within Marshall and the resulting XML text can then be added to the script.
 * if required, specify a Role a user must have to be able to edit the settings.

An example of an insert script for a new setting is shown below:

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

* register the settings class (**not** the settings data class) in the known types list for static data in the `ServicesKnownTypesConfiguration.config` file, as shown below:

``` XML
<serviceContract type="Lombard.InfrastructureService.Contracts.ServiceContracts.IStaticDataService, Lombard.InfrastructureService.Contracts">
	<knownTypes>
        ...

        <!--Settings-->
		<knownType type="Lombard.ManagementService.BusinessEntities.Setting, Lombard.ManagementService.BusinessEntities"/>
		<knownType type="Lombard.ManagementService.BusinessEntities.Dashboard.DashboardSettings, Lombard.ManagementService.BusinessEntities"/>
        <!-- [Put new known settings types here]  -->
        ...
	</knownTypes>
</serviceContract>
```

* Once the setting has been configured using the steps above, it can be accessed using `BusinessContext`, as shown below. See the [BusinessContext](BusinessContext) page for more information.

 ``` C#
 var setting = BusinessContext.GetService<DashboardSettings>();
 ```
 **Note: When using the `BusinessContext.GetService<T>()` method, ensure that the settings class type, not the settings data class type, is provided as the type parameter.**

* Settings can be edited by users with the appropriate permissions from within Marshall, in the Management plugin, Settings view.

##Trade Credit Differences

When working with settings in the Trade Credit Marshall System, it is important to note that this system does not support data containers and only one 'WCF' settings class with validation should be implemented. In addition, the class should not track its own changes as the resulting serialized XML should not be overcomplicated. Check `LombardContactSettings` class as an example.