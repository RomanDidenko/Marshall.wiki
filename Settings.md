Marshall provides the ability for administrators to configure and customize a variety of system settings. These settings can be seen and changed in the Settings View, found in the Management Plugin. These settings are set at a system level; not per user.

The settings are stored in the `defn.SETTINGS` table. Typically, a single _settings entity_  will contain multiple related individual settings. The individual settings, along with their values, are serialized to XML and stored as a single record in the database, with one record per settings entity. An example of the XML contents of a settings entity is shown below:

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

To create new a entity to store settings, the following steps should be followed:

* First, generate a new reference number for the settings entity. The reference number should start with 'SET'. For more information on Reference Numbers, check the [Reference Number page](Reference-Number). 

* Next, implement the settings entity class, using the following guidelines:
 * Add the class to a relevant `BusinessEntities` project.
 * The class should inherit from `EditableDataClass` and implement tracking of changes in the same way as [Business Entities](Editable-Business-Entity);
 * The class should be WCF serializable. To facilitate this, the class should be decorated with a `DataContract` attribute, and its properties need `DataMember` attributes.
 * The class has to implement validation through the use of validation attributes in the same way as Business Entities. See the [Data Validation page](https://github.com/Roman-Didenko/Marshall/wiki/Data-Validation) for more information.
 * The class should be decorated with the `SettingData` attribute. This attribute must have the reference number generated earlier for this settings entity as its argument. 
 * The class should also be decorated with the `XmlDataClass` attribute. This attribute should have the type of the corresponding XML data class for this setting, which is discussed below. 
 * Decorate each property of the class with `DisplayName` and `Category` attributes. These are used by the *Property View* control to group settings by Category, and to display a friendly name for each setting on the UI.

* Next, implement the XML data class that corresponds to the entity class implemented above:
 * Add the class to a relevant `BusinessEntities` project. It is recommended that the class namespace ends with `.Xml` to stress that the class is for XML data serialization, and to differentiate it more easily from the _entity class_, discussed above.
 * The class should be decorated with the `[SerializationType(SerializationTypes.Xml)]` attribute.
 * The class should be decorated with the `DataClass` attribute. As a parameter, the specify the type of the corresponding entity class.
 * The class should be simple. It should **not** contain any logic, validation, or other attributes.

For an example check the `DashboardSettings` classes in Surety Marshall. The entity class is located in `Lombard.ManagementService.BusinessEntities.Dashboard`, and the XML data class is located in `Lombard.ManagementService.BusinessEntities.Dashboard.Xml`.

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

* Register the settings entity class (not the settings XML data class) in the known types list for static data in the `ServicesKnownTypesConfiguration.config` file, as shown below:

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
 **Note: When using the `BusinessContext.GetService<T>()` method, ensure that the settings entity class type, not the settings XML data class type, is provided as the type parameter.**

* Settings can be edited by users with the appropriate permissions from within Marshall, in the Management plugin, Settings view.

##Trade Credit Differences

When working with settings in the Trade Credit Marshall System, it is important to note that this system does not support data containers and only one 'WCF' settings class with validation should be implemented. In addition, the class should not track its own changes as the resulting serialized XML should not be over-complicated. Check `LombardContactSettings` class as an example.