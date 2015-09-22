
The main requirement to data validation is to be able to execute validation on client and server side: validation logic should not be distributed across different, independent parts of system.

Because of this requirement it is recommended to implement validation on data class itself. In this case it does not metter where the object used, client or server side, it would be possible to validate data.

Very often validation processes involves data or functionality that is not part of data class. In such cases special validation service providers should be used. For example a service can provide collection of items that would be used to compare uniqueness of validatable object, or service itself can check if provided object, that is under validation, is unique. Services can be as very simple as well quite complex with synchronous calls to application services. At the moment Marshall System has no examples of asynchronous validation services but it is possible to have.

## Data Validation with _System.ComponentModel.DataAnnotations_ library

_System.ComponentModel.DataAnnotations_ library is common library that used in Asp.Net MVC, Silverlight and others to implement validation. Marshall System uses _ported_ to .Net 2 version of this library. So, it is possible that some latest functionality of this library that .Net 4.5 provides are not included. Marshall System would be migrated to .Net 4.5 after its release.

Along with Data Annotation attributes presented in .Net 4.5 Marshall System provides few more important ones implemented in Lombard.Common project:

*   _ValidateObjectAttribute_ - validates _complex_ property object. Provides multi-level validation result (_CompositeValidationResult_): result contains _child_ validation result that corresponds to validation results of every invalid item in collection. It is possible to specify item property name that would be used to resolve the name of item to show on validation messages. Allows perform validation of modified items only in case if items type implements _ITrackableObject_ interface:

            [ValidateObject(ErrorMessage = "Remote User Profile contains not valid data")]
            [CustomValidation(typeof(HumanEntityExt), "ValidateEmailAddressForRemoteUserProfile")]
            public RemoteUserProfile RemoteProfile { get; set; }

*   _AddressLinesValidatorAttribute_ - validates provided collection of string as address lines:

            [Required]
            [Display(Name = "Postal Address")]
            [AddressLinesValidator]
            public AddressInformation PostalAddress { get; set; }

*   _AmountRangeAttribute_ - validates value of _Amount_ type to be part of required range of values. Has some more advanced features compared to _RangeAttribute_ but applicable to _Amount_ only:

            [AmountRange(0, IncludeMinimumAmount = false)]
            [Display(Name = "Requested Amount")]
            public Amount Amount { get; set; }

*   _CollectionItemsRequiredAttribute_ - check if collection has at least one item:

            [CollectionItemsRequired(ErrorMessage = "At least one relation should be specified in the group or the group should be deleted")]
            public TrackingList<BusinessEntityGroupRelation> GroupRelations { get; private set; }

*   _CollectionValidatorAttribute_ - validates collection items. Provides _CompositeValidationResult_ with collection of complex validation result for every not valid item:

            [CollectionValidator(EmptyItemNameText = "Trade Reference {0}", ItemNameProperty = "CompanyName", ErrorMessage = "Trade References contain not valid information")]
            public TradeReference[] TradeReferences { get; set; }

            [CollectionValidator(ItemNameProperty = CollectionValidatorAttribute.ThisItemNameProperty, ErrorMessage = "Insurance Periods contain invalid data")]
            public TrackingList<InsurancePeriod> InsurancePeriods { get; set; }

*   _DateMinimumValueAttribute_ - validation date value against specified date in validation attribute. Attribute requires date to be specified in dd-mm-yyyy format:

            [DateMinimumValue("01-01-1960", ErrorMessage = "Policy Review Date is invalid")]
            public DateTime? PolicyReviewDate { get; set; }

*   _DatesRangeAttribute_ - validation date value against specified dates range in validation attribute. Attribute requires date to be specified in dd-mm-yyyy format:

               [DatesRange(MinimumDate = "02-01-1990", MaximumDate = "02-01-2030", ErrorMessage = "{0} should be later than {1:g} and early than {2:g}")]
            public DateTime EndDate

            [DatesRange(MinimumDate = "01-01-1990", RestrictMaximumDateToCurrentDate = true)]
            public DateTime? AccountOpenDate { get; set; }

*   _EmailAddressValidatorAttribute_ - validates email address according to official email address specification;
*   _PastDateAttribute_ - checks if date is in the past;
*   _PhoneNumberValidatorAttribute_ - validates telephone/fax number that can be used by _Communication Management Service_;
*   _ReferenceNumberAttribute_ - validates string property to be valid _Reference Number_ of provided _EntityType_. It does not require to have value specified, for this purpose _RequiredAttribute_ should be used:

            [ReferenceNumber(EntityType.Country)]
            [Required(AllowEmptyStrings = false, ErrorMessage = "Nationality is not specified")]
            public string Nationality { get; set; }

There are few more useful classes implemented in Marshall System:

*   _ValidationResults_ - collection of _ValidationResult_s.

    Class implements _GetBusinessErrors_ method to get _BusinessError_s that correspond to _ValidationResult_s.

    In case if validation results are _CompositeValidationResult_ objects it is possible to get _complex_ validation message that includes validation messages of child objects (class _GetValidationMessage_ method should be used):

> "Alexander Forbes" Legal Entity has not valid data:

> *   Broker Profile has not valid data:
> *   Account Number is not specified;
> *   Foreign Account Number is not specified;
> *   Postal Address is not valid;
> *   Surety Client Profiles has not valid data:
> *   Construction Division:
>     *   Account Number is not specified;
>     *   Invoice contact is not specified;
> *   Mining Division:
>     *   1231321 Account Number is in use by "U T I" G&C Surety Client Profile;

*   _CompositeValidationResult_ - validation result that has collection of _child_ validation results that correspond to validation information of nested objects. It is possible to specify _title_ for error message for the validation result (in example above is "Alexand Forbes" Legal Entity has not valid data"). If _title_ message is not specified behavior of the class the same as of _GroupingCompositeValidationResult_;

*   _GroupingCompositeValidationResult_ - inherits _CompositeValidationResult_.

    Does not provide opportunity to specify _title_ for child _ValidationResult_s. It is useful to use this class when validation method of a property has to return few validation messages. In this case every _VlidationResult_ should be added to _GroupingCompositeValidationResult.Results_.

    As an example last two messages are provided during validation of AccountNumber property with specified in _CustomValidationAttribute_ method. Validation method returns _GroupingCompositeValidationResult_. Major difference with _CompositeValidationResult_ is that child validation results do not form new level of messages:

> *   Broker Profile has not valid data: - Division is not specified;
>     *   **Account Number is not valid for Broker Profiles;**
>     *   **Account Number is in use by "U T I" G&C Surety Client Profile;**

*   _ObjectVaidationExtender_ - implements few useful method:

    _public static ValidationResults DefaultValidation(this System.Collections.IEnumerable collection, string itemNameProperty, string emptyNameText, string titleErrorMessageString)_ - performs validation of provided collection of items with some extra opportunities to format resulted validation messages. Method provides similar to _CollectionValidatorAttribute_ functionality;

    _ValidationResults DefaultValidation(this object value, ServicesProvider contextServicesProvider)_ - performs validation of provided _value_. _ServicesProvider_ - provider of validation services that can be used to perform complex data validation.

    Another overloaded method can be used to transferee extra validation data to validation context: _public static ValidationResults DefaultValidation(this object value, params object[] servicesProviderData)_.

    If validation method requires some extra business entities, for example _CurrencyEntities_ or _Divisions_, _BusinessContext_ class should be used. Such entities/collection of entities should not be provided as validation services.

    For example, Trade Credit Policy validation requires collections of available Policy States and Products. These data can be pass with methods above used on validation process (_CustomValidationAttribute_ can be used on class level as well as on property level in case if validation logic is not simple):

            public static ValidationResult ValidateIndustryDetails(IEnumerable<string> facilityIndustryDetails, ValidationContext validationContext)
            {
            ...
                var category = BusinessContext.GetBusinessEntities<Category>().FirstOrDefault(ctg => ctg.CategoryDivisions.Any(cd => cd.RefNumber == facility.categoryDivisionReference));
                if (category == null)
                {
                    throw new InvalidOperationException("category is missing");
                }

                foreach (var facililtyIndustryDetail in facility.IndustryDetails)
                {
                    var industryDetail = BusinessContext.TryGetBusinessEntity<IndustryDetail>(facililtyIndustryDetail);
                    if (industryDetail == null)
                    {
                        throw new InvalidOperationException("industry detail is missing");
                    }
            ...
                }

                if (result.Results.Count > 0)
                {
                    return result;
                }

                return ValidationResult.Success;
            }

*   _GetValidationMessage_ method - returns complex validation message that corresponds to provided _ValidationResult_(s). If provided validation result is _CompositeValidationResult_ returned message can have few levels of messages that correspond to structure of validation results.