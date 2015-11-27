## Introduction 

In the Marshall System, it is often necessary to save an entire collection of entities at once. In such a collection, some entities may have been added, others removed, and still others could have had their properties changed. Instead of performing each insert, update and delete of these entities as individual operations, all of these changes should be combined and presented to the appropriate service as a single request. At the same time, it is often not necessary to save every entity in the collection. In other words, if an entity was not added, deleted or changed in any way, then it should be ignored when changes are saved.

In order to provide this functionality, two collections are available in the Marshall System, in the `Lombard.Common` project. These are `TrackingList<T>` and `SimpleTrackingList<T>`. `TrackingList<T`> is a collection that automatically tracks the following:

*   Added items
*   Removed items
*   Modified items

It is important to note that `TrackingList<T>` can only be used to contain entities that implement the `ITrackableObject` interface. It is this interface that provides the necessary functionality to be able to keep track of changes inside each entity, and even revert them if desired.

The second available collection, `SimpleTrackingList<T>`, is similar to `TrackingList<T>` except that it does cannot track changes made inside each entity, and therefore does not need entities to implement the `ITrackableObject` interface. This collection only provides tracking for added or removed items, and therefore should not be used for mutable objects. Simple types, like `decimal`, `int`, `string`, structures or any objects that not expected to be changed in any significant way, are good candidates for a `SimpleTrackingList<T>`.

## Working with Tracking Lists

Both classes implement:

*   Several interfaces, including `IBindingList`, `INotifyPropertyChanged` and `ICancelAddNew`. These are useful in scenarios where the collections are bound to grids. Note that several of the interfaces are inherited from the `BindingListInternal` class.
*   The `ITrackableObject` interface. This interface provides information on whether a collection has any changes, through the `IsChangedProperty`. It also provides the `AcceptChanges()` method, which is discussed below. Note that the `HasNativeChanges` property is not used in tracking collections, since the collections have no mutable properties of their own. 
*   `GetAddedItems()`, `GetDeletedItems()` - These methods return a collection of added or deleted items, useful for when changes need to be saved.
*   `Merge(this ICollection<T> collection, IEnumerable<T> items)` - This method adds items from the given collection into the current one. Items already in the current collection are skipped. It also adds all changes (added and deleted items, as well as modified items for mutable `TrackingList`s).
*   `IsChanged` - This property indicates whether any additions or removals have occurred to the tracking collection. For the (mutable) `TrackingList`, this will also indicate whether any changes have occurred to items inside the collection. 
*   `Add(T item)`, `Remove(T item)` - These methods add or remove an item from the collection. This causes the collection to become modified (this is indicated by the `IsChanged` property). These methods should be used as a result of user activity. **Note that adding an item and then removing the same item later will cancel out - this will result in an unmodified collection.**
*   `Attach(T item)`,  `Detach(T item)` - These methods add or remove an item from the collection **without marking the item as added or deleted.**  These methods should only be used for _internal_ modification of data, such as merging two already saved collections into one. 
    
    It is also important to note the effects of attaching or detaching items are that already marked as added or deleted. For example, if a tracking collection has one added or changed item that is subsequently detached, the collection would be considered as _unmodified_.
*   `AttachRange(IEnumerable<T> item)`, `DetachRange(IEnumerable<T> item)` - These methods attach or detach an entire collection of items, using the same rules as `Attach(T item)` and `Detach(T item)`.
*   `ReplaceItem(T item, T newItem)` - This method replaces the provided existing item, with the provided new item. The existing item will be classified as _removed_, and the new item will be classified as _added_. 
*   `UpdateFromList(TrackingList<T> list)` - This method replaces its items with items from the provided collection, including all change information (added and removed items). All previously existing change information is cleared.  
*   `UpdateFromList(IList<T> list)` - This method replaces its items with items from the provided collection. Since an `IList` does not contain any change information, all existing change information is cleared.
*   `AcceptChanges()` - This method accepts all the changes in the tracking collection, by simply clearing all change information (added and removed items).  For the (mutable) `TrackingList`, this method also calls the `AcceptChanges()` method for every item in the collection. After the method is executed, the collection will have its `IsChanged` property equal to false.
*   `RejectChanges()` - This method rejects changes in a collection. This is done by removing all items in the `AddedItems` collection, and restoring all items in the `DeletedItems` collection.  In the case of a mutable `TrackingList`, this method also reverts all changes made inside every item, by calling the `RejectChanges()` method on each item. To facilitate this, the items in the collection must implement the `IRejectChanges` interface or this method will throw an exception.
*   `Clone()` - This method clones the collection into a new collection, including all tracked changes. Each item in the collection must implement the `IClonable<T>` interface, or this method will throw an exception.

In addition to the above, `TrackingList<T>` also provides the following methods. These are mostly related to tracking changes within its contained items.

 * `GetChangedItems()` - This method returns all items that have been changed in some way, as well as any items added to the `TrackingList`. The items in the collection must implement the `ITrackableObject` for this method to function correctly.
 * `GetChanges()` - This method returns only the items that have been changed in some way. Added items are not returned. The items in the collection must implement the `ITrackableObject` for this method to function correctly.
 * `MarkAsNew(Action<T> itemAction)` - This method will mark every item currently in the collection as new and will also clear the list of deleted items. The method accepts a function to be executed against every new item in the collection. 
 * Alternatively, the `CollectionExtender` class implements a `MarkAsNew()` extension method that marks all items in a `TrackingList` of `EntityBaseClass` items as new items. This method does not accept any arguments, but requires that the items inherit from `EntityBaseClass`. The following example shows how to use either method to mark all items as new:

``` C#
    // Mark all items as new by calling MarkAsNew() on each one.
    items.MarkAsNew(i => i.MarkAsNew());
    
    // OR: If items inherit from EntityBaseClass
    items.MarkAsNew();
```

 * In `SimpleTrackingList<T>`, the same functionality is provided by the `MarkAllItemsAsNew()` method. 

## [Data saving with Tracking collections](http://innojhb01.bbdnet.bbd.co.za/MarshallGuidelines/#TOC)

The `MarshallDatabase` class implements the `SaveTrackingList()` method to save entities contained in tracking collections. `SimpleTrackingList` collections are usually saved using the `SaveSimpleDependencies()` method.

The `SaveTrackingList` method takes the following parameters:

 * The database table where the entities should be saved. 
 * The `TrackingList` of entities to be saved. 
 * Whether or not deleted items should be handled as a separate database commit. This is useful if these deletions have to occur before the inserts and updates.
 * An `Action` or lambda expression that will be used to update the values of each database record to the values contained in the entity. The `Action` should have the entity and database record as parameters.

As an example, _trade credit policy state logs_ saving can be used:

``` C#
private void SavePolicyStateLogs(CreditPolicyExt policy, MarshallDatabase database, Collection<BusinessError> errors)
{
	if (policy.StateLogs.GetDeletedItems().Length > 0)
	{
		throw new InvalidOperationException("Policy States cannot be deleted.");
	}

	if (policy.StateLogs.IsChanged)
	{
		database.SaveTrackingList2(
			database.Crd_PolicyStateLogs,
			policy.StateLogs,
			false,
			(item, databaseItem) =>
			{
				databaseItem.DBC_KEYWORDS = (policy.PolicyName + " " + item.StateReference).Truncate(255, null);
				databaseItem.DBC_REFNUM = item.RefNumber;
				databaseItem.PSL_ChangedBy = item.ChangedBy;
				databaseItem.PSL_ChangedDate = item.ChangedDate;
				databaseItem.PSL_PolicyRef = policy.RefNumber;
				databaseItem.PSL_PrivateNote = item.PrivateNote;
				databaseItem.PSL_PublicComment = item.PublicComment;
				databaseItem.PSL_StateRef = item.StateReference;
				databaseItem.PSL_EffectiveDate = item.EffectiveDate;
			});

		var latestState = policy.StateLogs.OrderByDescending(s => s.ChangedDate).ThenByDescending(s => s.UniqueNumber).First();
		var dbPolicy = database.Crd_POLICIES.First(p => p.DBC_REFNUM == policy.RefNumber);

		dbPolicy.CRL_State = latestState.RefNumber;
	}
}
```

The methods work very well to save data that has no dependent objects. Unfortunately, they are not very suitable in more complex scenarios. However, the tracking collections still provide enough information keep the saving process simple and clear. As an example we can use the saving of _trade credit policy insurance periods_.

The `Policy` entity has the following data structure:

*   Each Policy has a collection of Insurance Periods;
*   Each Insurance Period has a collection of Schedules. Schedules cannot be deleted;
*   Each Schedule has a collection of Addendums, as well as some other collections.

``` C#
private bool SaveCreditPolicyInsurancePeriods(CreditPolicyExt policy, MarshallDatabase database, Collection<BusinessError> errors)
{
	// get Deleted Schedules and Schedules from Deleted Periods
	var schedulesToDelete = policy.InsurancePeriods
		.SelectMany(p => p.Schedules.GetDeletedItems())
		.Union(policy.InsurancePeriods.GetDeletedItems().SelectMany(p => p.Schedules))
		.Select(s => s.RefNumber)
		.ToArray();

	if (schedulesToDelete.Length > 0)
	{
		throw new InvalidOperationException("Schedules cannot be deleted");
	}

	// create periods
	var periodsToCreate = policy.InsurancePeriods.GetAddedItems();
	var databasePeriodsToCreate = periodsToCreate
		.Where(period => !period.IsInputError)
		.Select(period =>
		{
			if (period.GetIsPropertyChanged(() => period.ProfitShareData.ProfitSharePaymentApplicationReference))
			{
				throw new InvalidOperationException("ProfitSharePaymentApplicationReference can be changed with finalizing Policy Performance Bonus Payment application");
			}

			var databasePeriod = new Crd_InsurancePeriod
			{
				DBC_REFNUM = period.RefNumber,
				DBC_KEYWORDS = (policy.PolicyName + period.StartDate.ToShortDateString() + " - " + period.EndDate.AddDays(-1).ToShortDateString()).Truncate(255, "..."),
				INP_Closed = period.IsClosed,
				INP_EndDate = period.EndDate,
				INP_PolicyReference = policy.RefNumber,
				INP_StartDate = period.StartDate,
				INP_IsLocked = period.IsLocked,
				INP_LockReason = period.LockReason,
				INP_IsInputError = period.IsInputError
			};

			return databasePeriod;
		})
		.ToArray();

	if (databasePeriodsToCreate.Length > 0)
	{
		database.Crd_InsurancePeriods.InsertAllOnSubmit(databasePeriodsToCreate);
		database.SubmitChanges();

		databasePeriodsToCreate.ForEach(dp => policy.InsurancePeriods.First(p => p.RefNumber == dp.DBC_REFNUM).UpdateUniqueNumber(dp.DBC_UNIQ_NUM));
	}

	// create/update Schedules
	var schedulesToSave = policy.InsurancePeriods.SelectMany(p => p.Schedules.GetChangedItems()).ToArray();
	if (schedulesToSave.Length > 0)
	{
		CreditPolicyScheduleManager.SaveCreditPolicySchedules(schedulesToSave, database, errors);
		database.SubmitChanges();
	}

	var schedulesToRegeenerateDocuments = new List<PolicySchedule>();

	// delete Deleted Periods
	var periodsToDelete = policy.InsurancePeriods.GetDeletedItems().Select(p => p.RefNumber).ToArray();
	if (periodsToDelete.Length > 0)
	{
		database.Crd_InsurancePeriods.DeleteAllOnSubmit(database.Crd_InsurancePeriods.Where(p => periodsToDelete.Contains(p.DBC_REFNUM)));
	}

	// update periods
	var periodsToSave = policy.InsurancePeriods.Where(p => p.HasNativeChanges).ToArray();
	if (periodsToSave.Length > 0)
	{
		foreach (var period in periodsToSave)
		{
			if (period.GetIsPropertyChanged(() => period.ProfitShareData.ProfitSharePaymentApplicationReference))
			{
				throw new InvalidOperationException("ProfitSharePaymentApplicationReference can be changed with finalizing Policy Performance Bonus Payment application");
			}

			var databasePeriod = database.Crd_InsurancePeriods.FirstOrDefault(p => p.DBC_REFNUM == period.RefNumber);
			if (databasePeriod == null)
			{
				throw new InvalidOperationException("Insurance Period " + period.RefNumber + " does not exist");
			}

			databasePeriod.DBC_KEYWORDS = (policy.PolicyName + period.StartDate.ToShortDateString() + " - " + period.EndDate.AddDays(-1).ToShortDateString()).Truncate(255, "...");

			if (period.IsConvertedPeriod
				&& period.GetIsPropertyChanged(() => period.IsProfitSharePaid))
			{
				databasePeriod.INP_ProfitSharePaid = period.IsProfitSharePaid;
			}

			databasePeriod.INP_EndDate = period.EndDate;
			databasePeriod.INP_StartDate = period.StartDate;
			databasePeriod.INP_Closed = period.IsClosed;

			if (period.GetIsPropertyChanged(() => period.StartDate)
				|| period.GetIsPropertyChanged(() => period.EndDate))
			{
				   ...
			}
		}
	}

	database.SubmitChanges();

	schedulesToRegeenerateDocuments.ForEach(s => database.BeforeTransactionSubmitted.Enqueue(() =>
		{
			// generate new schedule documents
			CreditPolicyScheduleManager.RegenerateScheduleDocument(s.RefNumber);
		}));

	return true;
}

```

So, tracking collections gives opportunity to save only changes back to database opposite to current widely used approach when all required data is reloaded from database, every property on every object (even not modified) is reassigned with values from provided object, version increased by 1 and data is saved back to database (kind of dummy update for every object in the graph of objects).