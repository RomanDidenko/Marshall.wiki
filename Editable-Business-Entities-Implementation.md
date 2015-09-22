There are few common requirements to data container classes:

*   Class should implement _IPropertyChanged_ interface. In this case it would be possible to use class in scenarios with bindings. Implementation of this interface gives standard mechanism of class properties changes notifications;
*   Class should implement _IEditableObject_ interface to provide correct editing behavior on grids. If object does implement the interface cancellation of object changes during edit does not work (with Esc button or after Validation Error dialogs);
*   Class should implement _ITrackableObject_ interface to provided information about class instance data changes as its own (_Native_) properties as well properties of child objects that implement interface and forms single graph of changes with its parent class. For example _Policy_ class has collection of _Insurance Periods_. A _SavePolicy_ method saves policy changes as well as any changes on _InsurancePeriods_. So, when any _InsurancePeriod_ has modified data _Policy_ _IsChanged_ property should return true until _Accept_ method would not be called on _Policy_ or modified _Schedule_. _HasNativeChanges_ property provides information if object has any _Native_ changes that is not part of changes of child objects that implement _ITrackableObject_ interface;
*   Class should implement _IDXDataErrorInfo_ interface that is commonly used by Devexpress controls to display class validation information. Some base classes implement _IValidatable_ that is obsolete and would be removed from system;
*   To implement _BeginEdit_ method of _IEditableObject_ interface it is necessary to save state of current object to be able to revert changes to initial values (values that where just before _BeginMethod_ call). For this purpose it is useful to implement _ICloneable<T>_ interface that should provide cloned instance of object in most effective way;
*   To have information about object instance data version class has to implement _IVersionedEntity_ interface that provides single property with data version. On database level entity has to have _timestamp_ column that automatically track data changes on database level. It is highly advisable to implement this interface for every data classes to have opportunity to track data conflicts on saving.
*   To be able to reject object changes to its original values class has to implement _IRejectChanges_ interface. The interface should be implemented only in case if it required by functionality opposite to all previous interfaces that should be implemented for almost all data classes.

There is _EditableRefrenceEntityBaseClass_ class that implements common functionality of previous interfaces. Let us take closer look how to implement class properties with changes tracking.

        public class CreditPolicyExt : EditableRefrenceEntityBaseClass, IEditableObject, ICloneable<CreditPolicyExt>
        {
            [DataMember]
            private string policyAdminReference;

            public string PolicyAdminReference
            {
                get
                {
                    return this.policyAdminReference;
                }

                set
                {
                    value = value.GetNullIfEmpty();

                    if (this.policyAdminReference != value)
                    {
                        this.UpdateOrigianlValues(this.policyAdminReference, value);

                        this.policyAdminReference = value;

                        this.UpdateIsChanged();

                        this.OnPropertyChanged();
                    }
                }
            }
        }

It is important to stress that _PolicyAdminReference_ property does not have _DataMember_ attribute to prevent fake changes caused by serialization. The attribute specified on property field (_policyAdminReference_);

_UpdateOrigianlValues_ method responsible to track property value changes: property marked as changed until property value would be not be reverted to its original value or _AcceptChanges_ method would be called. This method and other similar class methods are core methods of tracking functionality and they should be called for proper class functioning in all properties that are part of object data that should be saved to storage;

_UpdateIsChanged_ method should be called to update _IsChanged_ flag and raise notification in case of property change. Method calls virtual _GetIsChanged_ method that check if class is new or has native changes (changes tracked by _UpdateOrigianlValues_ methods). Method should be overridden to take into account changes in other class data:

        protected override bool GetIsChanged()
        {
            return base.GetIsChanged()
                || this.PolicyContacts.IsChanged
                || this.PolicyParticipants.IsChanged
                || this.InsurancePeriods.IsChanged
                || this.StateLogs.IsChanged
                || this.QueuedStates.IsChanged;
        }

In current implementation if user changes for example text property of not changed object, object will be marked as changed (_IsChanged_ == true). If user changes text property to its initial value class become marked as not changed again (_IsChanged_ == false). Such behavior gives nice opportunity to allow saving changed data only. Described functionality very lite from performance perspective irrespective of the size of data class.

To mark object as not modified object (that necessary after object instantiation and data saving) _AcceptChanges_ method should be overridden to take into account all non-native properties data:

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

In the above example not native properties are: _PolicyContacts_, _PolicyParticipants_, _InsurancePeriods_ etc.;

Last line in previous code has a call to base method that will accept any native changes. At this point it is important to have specified valid entity _UniqueNumber_ to have 'not new' entity (IsNew property should return false). Because of this it is necessary to update new entities _UniqueNumbers_ after data saving.

Implementation of _IEditableObject_ quite simple and straight forward:

        private CreditPolicyExt objectBeforeEdit;

        public void BeginEdit()
        {
            if (this.objectBeforeEdit == null)
            {
                this.objectBeforeEdit = this.Clone();
            }
        }

        public void CancelEdit()
        {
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
        }

        public void EndEdit()
        {
            this.objectBeforeEdit = null;
        }

This pattern work correct and should be followed exactly to prevent 'strange' behavior on data grid editing. The interface designed for short-time editing of objects like edit in a grid row: after edit finished and user focus another row EndEdit would be called and object has to clear any information about changes. This behavior is opposite to long-terms changes tracking that class also implements.

_EditableRefrenceEntityBaseClass_ class defines virtual _void OnDataDeserialized()_ method that is called after object serialization. The class calls _UpdateIsChanged_ method to refresh _IsChanged_ property based on tracked class changes (_IsChanged_ property excluded from data serialization). Overrides have always call base class method. The method can be used for post serialization class initialization:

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

_EditableRefrenceEntityBaseClass_ class implements _IRejectChanges_ interface but is not ingerited from it to prevent setuations when class has complex (not native) properties like change tracking collections or another change tracking objects and it has to reject changes on these data. So, if class has no complex properties it is enough to inherit class from _IRejectChanges_ interface. In another case, class has to override _RejectComplexChanges_ protected method and reject complex properties changes there:

            protected override void RejectComplexChanges()
            {
                this.CategoryDivisions.RejectChanges();
            }

_EditableRefrenceEntityBaseClass_ class implements _bool IsRejectingChanges_ property that indicates that reported changes happen because of _RejectChanges_ method call.

Recommendations about method implementation for collections initialization would be discussed later.

If class implements _IClonable<T>_ interface it is important that correct data would be cloned. For example _Schedule_ class has _Broker_ property. This property object cannot be edited as part of _Schedule_ edit functionality. The only change that can happen for _Schedule_ is change of the _Broker_ to another broker as atomic changes. Any changes of _Broker_ instance properties should not have effect on _Schedule_. It seems like it is enough to track just reference numbers changes on _Broker_ change. But to supports data changes rejection we need to have original _Broker_ value that would be re-assign to property after changes rejection (effectively whole _Broker_ object saved internally and serialized with a class in case of _Broker_ change):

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

After first change of _Broker_ (not new instance of the same broker would be assigned but broker with another reference number) original _Broker_ value would be stored in base class to be able to revert property to original _Broker_.

Example of _IClonable<T>_ interface implementation:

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

It is important to call _CloneOrigianlValues_ method to 'clone' current object native changes to cloned object and after this to update cloned object _IsClonned_ property calling _UpdateIsChanged_ method. On the example _Broker_ is not cloned because it is not part of _Schedule_ data that can be changed as it was discussed above. _Schedule_ has few collections that user can modify and these collections data should be cloned too. The mechanism of collections cloning would be described later.