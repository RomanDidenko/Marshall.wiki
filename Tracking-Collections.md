Two tracking collections where implemented to provide information about

*   Added items
*   Removed items
*   Modified items (only in case of mutable objects)

_TrackingList<T>_ provides mentioned information in case if element type _T_ implements _ITrackableObject_ interface.

_SimpleTrackingList<T>_ does not track changes made in item data and cannot give modified items. Should be used for not mutable objects. For example _structures_, simple types like _decimal_, _int_ etc., _string_, any objects that not expected to be changed or its changes are not important.

Both classes implement:

*   _IBindingList_ and _ICancelAddNew_ (as well as few other common interfaces) and can be used in scenarios with bindings to grids;
*   _ITrackableObject_ interface and provide information whether a collection has changes or not (_IsChanged_ property, _HasNativeChanges_ property always return false). _AcceptChanges_ interface method revert collection data to its original state: removed objects would be restored, added objects would be removed, and modified objects data would be reverted to original one.
*   _GetAddedItems_, _GetDeletedItems_, _GetChangedItems_ methods gives collection of added, deleted and changed items that can be used on data saving functionality.
*   _GetChanges_ method returns new trackable collection that contains only changes: all unchanged items excluded. Such data can be send for saving: any unmodified data would be excluded.
*   _Merge_ method adds items and all changes (_added_, _deleted_, _modified_ items) from one trackable collection to another.
*   _Remove_, _Add_ methods remove and add item to a collection and the collection become modified (_IsChanged_ == true). The methods should be used as result of user editing activity: user have deleted or added some items.
*   _Attach_, _AttachRange_, _Detach_, _DetachRange_ methods performs manipulations with collection and does not mark attached items as added and detached items as deleted. It is important to note if collection, for example, has one _changed_ item that would be detached, _modified_ (_changed_) collection become _not modified_. 
Another example: 
 ** an item is _added_ to collection: collection would have one added item. 
 ** item _detached_: collection would be _not modified_ again. 

The same behavior would be achieved if _Remove_ method would be used: _adding_ and then _removing_ an item has no effect on a collection. So _Attach_, _AttachRange_, _Detach_, _DetachRange_ methods should be used for _internal_ modification of data such as merge of two already saved collections into one.
*   _ReplaceItem(T item, T newItem)_ method performs _removing_ of specified item and _adding_ of new one as one atomic operation.
*   _UpdateFromList(TrackingList <t>list)</t>_ method replaces its items with items from provided collection and applies all the changes information tracked by provided collection.
*   _UpdateFromList(IList <t>list)</t>_ method replaces its items with items from provided collection and clean-up its change tracking information.
*   _AccpetChanges_ methods accept all the changes in trackable collection. In case of a collection with mutable items _AccpetChanges_ method would be called for every item. After the method execution the collection would have _IsChanged_ property equal to false.
*   _RejectChanges_ method rejects changes in a collection. In case of a collection with mutable objects, collection item has to implement _RejectChanges_ interface otherwise method throw an exception.
*   _Clone_ methods clones a collection with all its tracked changes into new collection. Items have to implement *IClonable<T> interface otherwise method throw an exception.

_SimpleTrackingList<T>_ implements _MarkAllItemsAsNew_ method to mark current collection items as new and removes any delete items track;

_TrackingList<T>_ implements _MarkAsNew_ method to mark current collection items as new and removes any delete items track. Method accepts function to be execute against every _new_ item in collection. To mark all items in a collection as new next code should be called:

        items.MarkAsNew(i => i.MarkAsNew());

_CollectionExtender_ class implements _MarkAsNew_ extension method to mark _TrackingList_ of _ReferenceEntityBaseClass_ as new items. Method does not accept any arguments.

## [Data saving with Tracking collections](http://innojhb01.bbdnet.bbd.co.za/MarshallGuidelines/#TOC)

_MarshallDatabase_ class implements two methods to save data provided in tracking collections: _SaveTrackingList_ and _SaveTrackingList2_. The only difference two methods have is the data type of record version row in destination table: if record version is _byte_ first method should be used, if record version type is _timestamp_, class should implement _IVersionedEntity_ interface and the method can be used. As an example _trade credit policy state logs_ saving can be used:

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

At the moment methods do not take into account data conflicts but it would be implemented for _SaveTrackingList2_ using records version saved in timestamp column.

The methods work very well to save data that has no dependent objects. They do not work so well in more complex scenarios. But tracking list provides enough information to have saving logic simple and clear. As an example we can use saving of _trade credit policy insurance periods_.

_Policy_ data structure is as next:

*   Policy has collection of Insurance Periods;
*   Insurance Periods has collection of Schedules. Schedules cannot be deleted;
*   Schedule has collection of Addendums and some other collections;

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

So, tracking collections gives opportunity to save only changes back to database opposite to current widely used approach when all required data is re-loaded from database, every property on every object (even not modified) is re-assigned with values from provided object, version increased by 1 and data is saved back to database (kind of dummy update for every object in the graph of objects).