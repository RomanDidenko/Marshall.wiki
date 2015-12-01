There are several common requirements to editable business entities:

*   The class should implement the `IPropertyChanged` interface. When implemented, this interface provides a standard mechanism to provide notifications about changes to data. **--CHECK**
*   The class should implement the `IEditableObject` interface to provide correct editing behavior on UI grid controls. If an entity does not implement this interface, cancellation of changes made to an entity will not work correctly. For example, this will affect cancellation resulting from validation errors, or the user pressing the Esc button to cancel changes.
*   To implement the `BeginEdit()` method of the `IEditableObject` interface, it is necessary to save the current state of the entity, in order to be able to revert changes to the initial state (namely, the state of the entity just before the  `BeginEdit()` method was called). For this purpose, it is useful to implement the `ICloneable<T>` interface that should provide a cloned instance of the entity that can be kept as the current state.
*   The class should implement the `ITrackableObject` interface to provide information about data changes regarding its own (_Native_) properties as well as properties of any child entities that implement the interface. Potentially, this can result in an entire tree of entities being tracked. For example, the `Policy` class has a collection of _Insurance Periods_. A `SavePolicy()` method saves policy changes as well as any changes on `InsurancePeriods`. Therefore, when any `InsurancePeriod` has changes, The `IsChanged` property of the parent `Policy` entity should also return true until the `Accept()` method is called on either the `Policy` entity, or the modified `InsurancePeriod`. 
 *  While the `IsChanged` property should consider any changes made to child entities, the `HasNativeChanges` property only considers whether the entity has any `Native` changes. Changes in child entities are excluded.
*   The class should implement the `IDXDataErrorInfo` interface, which is commonly used by Devexpress controls to display class validation information. Some base classes implement `IValidatable`, which is obsolete and will eventually be removed from the system.
*   To have information about the version of an entity instance, the class has to implement the `IVersionedEntity` interface that provides a single property containing the *Record Version*. In the database, the entity must have a `DBC_RECVER` column with a `timestamp` type, which will automatically track data changes on the database level. It is highly advisable to implement this interface for every data class, in order to have the ability to detect data conflicts when saving.
*   To be able to reject changes to the entity's values, the class must implement the `IRejectChanges` interface. This interface provides the `RejectChanges()` method.

The `EditableEntityBaseClass` class implements the requirements mentioned above. Lets take a closer look at how to implement class properties with change tracking.

## Change Tracking

``` C#
public class CreditPolicyExt : EditableRefrenceEntityBaseClass, IEditableObject, ICloneable<CreditPolicyExt>
{
	[DataMember]
	private string policyAdminRef;

	public string PolicyAdminRef
	{
		get
		{
			return this.policyAdminRef;
		}

		set
		{
			value = value.GetNullIfEmpty();

			if (this.policyAdminRef != value)
			{
				this.UpdateOrigianlValues(this.policyAdminRef, value);

				this.policyAdminRef = value;

				this.OnPropertyChanged();
			}
		}
	}
}
``` 

It is important to note that the `PolicyAdminRef` property in the above example does not have a `DataMember` attribute to prevent issues caused by fake changes that arise from serialization. The attribute is specified on the  property's backing field `(policyAdminRef)` instead.

The `UpdateOrigianlValues()` method **(note the incorrect spelling)** is responsible for tracking property value changes. When a property's value is changed, it is marked as changed until the property value is reverted to its original value, or until the `AcceptChanges()` method is called. This method is an essential part of tracking functionality and must be called for the class to function correctly. It should be called whenever a value of an entity's property changes, except for properties that are not saved to the database.

The Class also provides an `IsChanged` flag and will raise a notification when a property is changed. To determine if object has changes, the virtual `GetIsChanged()` method is called. If the class has complex editable data (such as `TrackingList` properties), and these changes are not tracked with the `UpdateOrigianlValues()` method, then the class has to override the `GetIsChanged()` method. This is demonstrated in the example below:

``` C#
protected override bool GetIsChanged()
{
	return base.GetIsChanged()
		|| this.PolicyContacts.IsChanged
		|| this.PolicyParticipants.IsChanged
		|| this.InsurancePeriods.IsChanged
		|| this.StateLogs.IsChanged
		|| this.QueuedStates.IsChanged;
}
```

Since the entity keeps track of its original state, it is possible to determine if any subsequent changes _cancel out_. In other words, if such changes lead to the original, unmodified state of the entity. This functionality  ensures that only entities that have actually been modified are saved to the database.

To properly mark an entity as 'not modified', which is necessary when an entity is first instantiated or saved to the database, the `AcceptChanges()` method should be overridden to take into account all complex (non-native) property data. This is demonstrated in the example below:

``` C#
public override void AcceptChanges()
{
	this.PolicyContacts.AcceptChanges();
	this.PolicyParticipants.AcceptChanges();
	this.InsurancePeriods.AcceptChanges();
	this.StateLogs.AcceptChanges();
	this.QueuedStates.AcceptChanges();

	if (this.NewScheduleWorkflow != null)
	{
		this.NewScheduleWorkflow.Data.AcceptChanges();
	}

	base.AcceptChanges();
}
```

In the above example, the `PolicyContacts`, `PolicyParticipants`, `InsurancePeriods` and similar properties are not native (or 'simple') properties and any changes made to them would not be accepted until their respective `AcceptChanges()` methods are called.

The last line in the example above has a call to the base method that will accept any native changes. At this point, it is important to have specified a valid `UniqueNumber` for the entity, in order for it to be classified as 'not new' (the `IsNew` property should return false). It is therefore necessary to update the `UniqueNumber` property of new entities after data is saved.

`EnditableEntityBaseClass` also provides a `RejectComplexChanges()` method, which is called when any changes made to an entity need to be reverted. If a class has complex (as apposed to 'native') properties, such as `TrackingList` collections or other entities with potential changes, the class has to override this method to ensure that changes to these complex properties are revert properly, as shown in the example below. 

``` C#
protected override void RejectComplexChanges()
{
	this.CategoryDivisions.RejectChanges();
}
```

Finally, the `EditableEntityBaseClass` class also implements a `bool IsRejectingChanges` property to track when an entity is in the process of rejecting its changes. 

## IEditableObject interface

The implementation of the `IEditableObject` interface is quite simple and straightforward. This interface provides three methods: `BeginEdit()`, `EndEdit()` and `CancelEdit()`. A sample implementation of this interface is shown below:

``` C#
private CreditPolicyExt objectBeforeEdit;

public void BeginEdit()
{
	// Create a clone of the object to keep a copy of all values before editing.
	if (this.objectBeforeEdit == null)
	{
		this.objectBeforeEdit = this.Clone();
	}
}

public void CancelEdit()
{
	// Restore old values from the cloned object.
	if (this.objectBeforeEdit == null)
	{
		return;
	}

	var clone = (CreditPolicyExt)this.objectBeforeEdit;

	this.PolicyholderReference = clone.PolicyholderReference;
	this.PolicyAdminReference = clone.PolicyAdminReference;
	this.PolicyReviewDate = clone.policyReviewDate;
	this.DivisionReference = clone.DivisionReference;
	this.IndustryReference = clone.IndustryReference;

	this.stateLogs.UpdateFromList(clone.stateLogs);
	this.queuedStates.UpdateFromList(clone.queuedStates);
	this.insurancePeriods.UpdateFromList(clone.insurancePeriods);
	this.policyContacts.UpdateFromList(clone.policyContacts);
	this.policyParticipants.UpdateFromList(clone.policyParticipants);

	this.UpdateIsChanged();

	this.objectBeforeEdit = null;
}

public void EndEdit()
{
	// Old values are no longer needed; remove the cloned object.
	this.objectBeforeEdit = null;
}
```

This pattern should be followed exactly to prevent 'strange' behavior when entities are edited on the UI using a `DataGrid`. The interface is designed to handle short-term editing of objects. After row or cell editing is completed and the user focuses on another row, the `EndEdit()` method will be called, and the object should clear any information about changes. This behavior different from long-term change tracking, which the class also implements. **-- STUB**

## Serialization

The `EditableEntityEntityBaseClass` class defines a `virtual void OnDataDeserialized()` method that is called after an entity is deserialized. The method calls the `UpdateIsChanged()` method to refresh the `IsChanged` property based on tracked changes, since the `IsChanged` property is excluded from data serialization. This method can be overridden to provide for any initialization that must occur after the object is deserialized. Note that overrides to this method must always call the base class method. 

``` C#
protected override void OnDataDeserialized()
{
	if (this.NewScheduleWorkflow != null)
	{
		this.NewScheduleWorkflow.Data.Policy = this;
	}

	this.StateLogs.ListChanged += this.Lists_ListChanged;
	this.QueuedStates.ListChanged += this.QueuedStates_ListChanged;

	this.InsurancePeriods.ForEach(p =>
	{
		p.Policy = this;
		p.Schedules.ListChanged += this.Schedules_ListChanged;
	});

	this.PolicyContacts.ForEach(c => c.Policy = this);

	this.InsurancePeriods.ListChanged += this.InsurancePeriods_ListChanged;

	this.PolicyContacts.ListChanged += this.PolicyContacts_ListChanged;

	this.PolicyParticipants.ListChanged += this.PolicyParticipants_ListChanged;

	this.PolicyEntities = new BindingList<PolicyRelatedEntityInfo>();

	this.RefreshData(false);

	base.OnDataDeserialized();

	this.PolicyHolder = !string.IsNullOrEmpty(this.policyholderReference)
		? this.PolicyParticipants.First(p => p.RefNumber == this.policyholderReference)
		: null;
}
```

The recommended approach to implementing intialization of collections inside entities will be discussed later. **--STUB**

##ICloneable Interface

The `ICloneable` interface is used to clone entities, including any collections and other complex data they may contain. This interface is a key component of the ability to reject changes made to an entity. The interface has only one method: `Clone()`.

Example of `IClonable<T>` interface implementation:

``` C#
public PolicySchedule Clone()
{
	var schedule = new PolicySchedule(
		this.RefNumber,
		this.UniqueNumber)
	{
		PolicyTypeReference = this.PolicyTypeReference,
		PolicyReferenceNumber = this.PolicyReferenceNumber,
		Number = this.Number,
		Broker = this.Broker,
	   ...
	};

	schedule.Conditions = this.Conditions.Clone();
	schedule.ClaimDocumentTypes = this.ClaimDocumentTypes.Clone();
	schedule.Contacts.UpdateFromList(this.Contacts.Clone());
	schedule.Addendums.UpdateFromList(this.Addendums.Clone());

	this.CloneOrigianlValues(schedule);

	schedule.UpdateIsChanged();

	return schedule;
}
```

It is important to call the `CloneOrigianlValues()` method, which copies all tracked changes from the current entity to the cloned one. After this, in order to update the cloned entity's `IsCloned` property, the `UpdateIsChanged()` method is called as well. In the above example, the `Broker` property is not cloned, because it is not part of the `Schedule` data that can be changed. On the other hand, the `Schedule` entity has several  collections that user **can** modify (`Conditions`, `ClaimDocumentTypes`, `Contacts` and `Addendums`), and these collections should be cloned too. The mechanism behind collection cloning will be described later. **-- STUB**


If the class implements the `IClonable<T>` interface, it is important to clone the correct data. For example, the `Schedule` class has a `Broker` property. We know in advance that we do not save `Broker` data together with the `Schedule` - we only store the link to the `Broker` in the form of a reference number. However, on the UI we have to display complete information about a `Schedule` as well as its `Broker`. Although broker information is displayed on the `Schedule` screen, it is not possible to edit `Broker` data there. Therefore, the only change that can happen for a `Broker` from this screen is a change of the displayed `Schedule` entity's assigned `Broker` instance to another broker, by changing the `Schedule` entity's broker reference number. Therefore, it is sufficient to track only the broker entity assigned to the displayed `Schedule`, but not any changes inside the `Broker`. To be able to reject such changes, the original `Broker` instance of the `Schedule` is stored within the base class. When changes are rejected, the `Broker` property is reverted to the original one, as is shown in the example below: 

``` C#
public Broker Broker
{
	get
	{
		return this.broker;
	}

	set
	{
		if (this.broker != value)
		{
			this.UpdateOrigianlValues(this.broker, value, ReferenceNumberEqualityComparer<Broker>.Default);

			this.broker = value;

			this.UpdateIsChanged();

			this.OnPropertyChanged();

			if (this.broker == null)
			{
				this.BrokerRate = null;
				this.ThirdPartyBroker = null;
			}
		}
	}
}
```

### Class generation with T4 template

It is possible to generate an editable business entity class based on an existing database table. To do this, follow these steps:

1. Open the 'DevelopmentTools\T4\T4Templates.sln' solution.
1. Ensure that NuGet packages have been restored correctly.
1. Build the project.
1. Open the `EditableEntity.tt` template.
1. Set the `sourceTableName` and `sourceTableSchema` parameters for a table that the new entity class should be created for.
1. Save the template
1. Locate the  **Entities** folder in the project folder (it is not part of the project), The generated entity class will be located there.
1. Edit the class as appropriate. Remove or add properties, implement validation and necessary business logic.