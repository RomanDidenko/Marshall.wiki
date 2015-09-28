There are few common requirements to data container classes:

*   Class should implement _IPropertyChanged_ interface. Implementation of this interface provides standard mechanism to notify about class data changes;
*   Class should implement _IEditableObject_ interface to provide correct editing behavior on WinForms grids. If object does not implement the interface, cancellation of an object editing (changes) does not work (pressing Esc button or cancellation with Validation Error dialog);
*   Class should implement _ITrackableObject_ interface to provided information about object data changes as about own (_Native_) properties as well as properties of child objects that implement the interface and creates single graph of changes with its parent class. For example _Policy_ class has collection of _Insurance Periods_. A _SavePolicy_ method saves policy changes as well as any changes on _InsurancePeriods_. So, when any _InsurancePeriod_ has changes _Policy_ _IsChanged_ property should return true until _Accept_ method would be called on _Policy_ or modified _InsurancePeriod_. _HasNativeChanges_ property indicates whether object has any _Native_ changes that is not part of changes of its child objects;
*   Class should implement _IDXDataErrorInfo_ interface that is commonly used by Devexpress controls to display class validation information. Some base classes implement _IValidatable_ that is obsolete and would be removed from system;
*   To implement _BeginEdit_ method of _IEditableObject_ interface it is necessary to save state of current object to be able to revert changes to initial state (state that was just before _BeginMethod_ call). For this purpose it is useful to implement _ICloneable<T>_ interface that should provide cloned instance of an object in most effective way;
*   To have information about object instance data version class has to implement _IVersionedEntity_ interface that provides single property with *Record Version*. On database level entity has to have _timestamp_ column that automatically track data changes on database level. It is highly advisable to implement this interface for every data classes to have opportunity to track data conflicts on saving.
*   To be able to reject object data changes to has to implement _IRejectChanges_ interface.

_EditableRefrenceEntityBaseClass_ class implements mentioned requirements. Lets take a closer look how to implement class properties with change tracking.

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

It is important to stress that _PolicyAdminRef_ property does not have _DataMember_ attribute to prevent fake changes caused by serialization. The attribute specified on property field (_policyAdminRef_);

_UpdateOrigianlValues_ method is responsible to track property value changes: property marked as changed until property value would be not be reverted to its original value or _AcceptChanges_ method would be called. This method is core method of tracking functionality and should be called for proper class functioning. It should be called for all class properties that modify object state that should be saved to storage;

Class provides _IsChanged_ flag and raise notification in case of property change. To determine if object has changes virtual _GetIsChanged_ method is called. If class has some complex editable data and changes are not tracked with _UpdateOrigianlValues_ method, class has to override _GetIsChanged_ method:

        protected override bool GetIsChanged()
        {
            return base.GetIsChanged()
                || this.PolicyContacts.IsChanged
                || this.PolicyParticipants.IsChanged
                || this.InsurancePeriods.IsChanged
                || this.StateLogs.IsChanged
                || this.QueuedStates.IsChanged;
        }

As class tracks original state, it is possible to determine of subsequent change leads to original not modified object state, object will be marked as not changed. Such functionality allows to save only really modified data.

To properly mark object as not modified object (that necessary after object instantiation and data saving) _AcceptChanges_ method should be overridden to take into account all non-native properties data:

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

In the above example _PolicyContacts_, _PolicyParticipants_, _InsurancePeriods_ etc. are not native (simple) properties and changes on them would not be accepted automatically;

Last line in previous code has a call to base method that will accept any native changes. At this point it is important to have specified valid entity _UniqueNumber_ to have 'not new' entity (IsNew property should return false) - it is necessary to update new entities _UniqueNumbers_ after data saving.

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

            this.UpdateIsChanged();

            this.objectBeforeEdit = null;
        }

        public void EndEdit()
        {
            this.objectBeforeEdit = null;
        }

This pattern should be followed exactly to prevent 'strange' behavior on data grid editing. The interface designed for short-time editing of objects like edit in a grid row: after editing is finished and user focus another row EndEdit would be called and object has to clear any information about changes. This behavior is opposite to long-terms changes tracking that class also implements.

_EditableRefrenceEntityBaseClass_ class defines virtual _void OnDataDeserialized()_ method that is called after object serialization. The class calls _UpdateIsChanged_ method to refresh _IsChanged_ property based on tracked class changes (_IsChanged_ property excluded from data serialization). Overriders have always call base class method. The method can be used for post serialization class initialization:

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

If a class has complex (not native) properties like change tracking collections or another change tracking objects, class has to override _RejectComplexChanges_ method and reject child objects changes there:

            protected override void RejectComplexChanges()
            {
                this.CategoryDivisions.RejectChanges();
            }

_EditableRefrenceEntityBaseClass_ class implements _bool IsRejectingChanges_ property to track when object state change happens due to _RejectChanges_ method call.

Recommendations about method implementation for collections initialization would be discussed later.

If class implements _IClonable<T>_ interface it is important to clone correct data. For example _Schedule_ class has _Broker_ property and we know we do not save _Broker_ data together with _Schedule_, we have to save only the link to the _Broker_ - its reference number. But on UI we have to display complete information about a _Broker_ linked to _Schedule_ and not just reference number. Broker information is displayed on _Schedule_ screen but it is not possible to edit _Broker_ data there. So, the only change that can happen for _Schedule_ is a change of the _Broker_ instance to another broker as atomic changes. From perspective of a _Schedule_ the only significant change that happened is change of linked Broker reference number. Any changes of a _Broker_ state does not effect _Schedule_ state. It is enough to track reference number of the _Broker_ linked _Schedule_. To be able to reject _Schedule_ changes we need to have original _Broker_ instance that _Schedule_ would be re-assign with on changes rejection (effectively whole _Broker_ object saved internally and serialized with a class in case of _Broker_ change):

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

After another _Broker_ would be assigned to the property (not different instance of the same broker but different broker with another reference number) original _Broker_ instance would be stored in within base class to be able to revert property to original _Broker_ if needed.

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

It is important to call _CloneOrigianlValues_ method to 'clone' current object native changes to cloned object. After this to update cloned object _IsClonned_ property, _UpdateIsChanged_ method is called. On the example the _Broker_ property is not cloned because it is not part of _Schedule_ data that can be changed. _Schedule_ has few collections that user can modify and these collections data should be cloned too. The mechanism of collections cloning would be described later.


### Class generation with T4 template

It is possible to generate initial Business Entity class based on database table schema.

1. Open '**DevelopmentTools\T4\T4Templates.sln**' solution.
1. Build the project (be sure **Nuget packages** are restored) 
2. Open **EditableEntity.tt** template
3. Set **sourceTableName** and **sourceTableSchema** for a table that new entity class should be created for
4. Save template
5. Find **Entities folder** in project folder (not part of the project), find Entity generated file
6. Edit class: remove or add properties, implement validation and business logic