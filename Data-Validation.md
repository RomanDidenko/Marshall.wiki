
The main requirement to data validation is to be able to execute validation on client and server side: validation logic should not be distributed across different parts of system. 
If validation requires access to data that is not part of Entity then:
* if data has limited number of records, dictionary data, it can be access from Business Context that is available on service and client sides. Example of such data are Bond Type, Currencies, Invoice Calculation Types, Reinsurance Schedule (RIS) (every year few Reinsurance Schedules are created but their number is quite limited) etc;
* if data has unlimited number of records (now or in future) such data should be accessed on service side during data saving.

### _System.ComponentModel.DataAnnotations_

_System.ComponentModel.DataAnnotations_ library is .Net library that helps to implement declarative validation. 

Along with standard [Data Annotation](https://msdn.microsoft.com/en-us/library/system.componentmodel.dataannotations(v=vs.110).aspx) attributes presented in .Net Marshall System provides few more important classes that are implemented in Lombard.Common project:

*   _ValidateObjectAttribute_ - executes validation of an object provided by property marked with the attribute.
The attribute provides multi-level validation result (_CompositeValidationResult_) with validation errors of validated object. It is possible to specify property name of an validated object to be used in validation message: for example validation message can be 'Super Technologies contains invalid data' instead of 'Legal Entity contains invalid data':

``` C#
[ValidateObject(ErrorMessage = "Remote User Profile contains not valid data")]
public RemoteUserProfile RemoteProfile { get; set; }
```

*   _AddressLinesValidatorAttribute_ - validates provided collection of string as address lines:

``` C#
[Required]
[Display(Name = "Postal Address")]
[AddressLinesValidator]
public AddressInformation PostalAddress { get; set; }
``` 

*   _AmountRangeAttribute_ - validates value of _Amount_ object to fall into provided range. Has some more advanced features compared to _RangeAttribute_ but applicable to _Amount_ only:

``` C#
[AmountRange(0, IncludeMinimumAmount = false)]
[Display(Name = "Requested Amount")]
public Amount Amount { get; set; }
```

*   `CollectionItemsRequiredAttribute` - check if collection has at least one item:

``` C#
[CollectionItemsRequired(ErrorMessage = "At least one relation should be specified in the group or the group should be deleted")]
public TrackingList<BusinessEntityGroupRelation> GroupRelations { get; private set; }
```

*   `CollectionValidatorAttribute` - validates collection items. Provides _CompositeValidationResult_ with collection of complex validation results for every not valid item. Can validate modified items only if item class implement _ITrackableObject_ interface:

``` C#
[CollectionValidator(EmptyItemNameText = "Trade Reference {0}", ItemNameProperty = "CompanyName", ErrorMessage = "Trade References contain not valid information", ValidateChangedObjectOnly = true)]
public TradeReference[] TradeReferences { get; set; }

[CollectionValidator(ItemNameProperty = CollectionValidatorAttribute.ThisItemNameProperty, ErrorMessage = "Insurance Periods contain invalid data")]
public TrackingList<InsurancePeriod> InsurancePeriods { get; set; }
```

* `UniqueueCollectionValidatorAttribute` - validates collection to contain unique values only. With ItemKeyProperty parameter it is possible to specify property name that should be used to get a value:

``` C#
[UniqueueCollectionValidator(ItemNameProperty = "StartDate", ErrorMessage = "There are few Insurance Periods with same start date")]
public TrackingList<InsurancePeriod> InsurancePeriods { get; set; }
```

*   `DateMinimumValueAttribute` - validates a date value against specified date. Attribute requires date to be specified in dd-mm-yyyy format:

``` C#
[DateMinimumValue("01-01-1960", ErrorMessage = "Policy Review Date is invalid")]
public DateTime? PolicyReviewDate { get; set; }
```

*   `DatesRangeAttribute` - validates a date value against specified dates range. Attribute requires dates to be specified in dd-mm-yyyy format:

``` C#
[DatesRange(MinimumDate = "02-01-1990", MaximumDate = "02-01-2030", ErrorMessage = "{0} should be later than {1:g} and early than {2:g}")]
public DateTime EndDate

[DatesRange(MinimumDate = "01-01-1990", RestrictMaximumDateToCurrentDate = true)]
public DateTime? AccountOpenDate { get; set; }
```

*   `NumberMinimumValueAttribute` - validates number for minimum value;
*   `EmailAddressValidatorAttribute` - validates email address according to email address specification;
*   `PastDateAttribute` - checks if date is in the past;
*   `PhoneNumberValidatorAttribute` - validates telephone/fax number that can be used by _Communication Management Service_;
*   _ReferenceNumberAttribute_ - validates string property to be valid _Reference Number_ of provided _EntityType_. It does not require to have value specified, for this purpose _RequiredAttribute_ should be used:

``` C#
[ReferenceNumber(EntityType.Country)]
[Required(AllowEmptyStrings = false, ErrorMessage = "Nationality is not specified")]
public string Nationality { get; set; }
```

New validation attributes that aren't applicable to specific data (like `FSPNumberAttribute`) should located in `Lombard.Common` project in the `TypeValidators` folder.

There are a few more useful classes implemented in Marshall System:

*   `ValidationResults` - collection of `ValidationResult` objects.

    Class implements `GetBusinessErrors` method to get `BusinessError`s that correspond to `ValidationResult` objects.

    In case if validation results are `CompositeValidationResult` objects it is possible to get _complex_ validation message that includes validation messages of child objects (class `GetValidationMessage` method should be used):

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

*   `CompositeValidationResult` - validation result has collection of _child_ validation results that correspond to validation information of nested objects. It is possible to specify a _title_ for an error message for the validation result (in example above the title is "Alexand Forbes" Legal Entity has not valid data"). If _title_ message is not specified the behavior of the class is same as of next `GroupingCompositeValidationResult` class;

*   `GroupingCompositeValidationResult` - inherits `CompositeValidationResult`.

    Does not provide opportunity to specify a _title_ for the child `ValidationResult`s. It is useful to use this class when validation method of a property has to return few validation messages but without grouping them with a title. In this case every `ValidationResult` should be added to `GroupingCompositeValidationResult.Results`.

    As an example in next example last two validation messages related to Account Number property validation, returned from a validation method as part of `GroupingCompositeValidationResult` (validation method can be specified in `CustomValidationAttribute`). The major difference to `CompositeValidationResult` is that the child validation results do not form anew level of messages:

> *   Broker Profile has not valid data: 
>     *   Division is not specified;
>     *   **Account Number is not valid for Broker Profiles;**
>     *   **Account Number is in use by "U T I" G&C Surety Client Profile;**

*   `ObjectVaidationExtender` - implements several useful methods:

    `public static ValidationResults DefaultValidation(this System.Collections.IEnumerable collection, string itemNameProperty, string emptyNameText, string titleErrorMessageString)` - performs validation of a provided collection of items with some extra opportunities to format resulted validation messages. Method provides similar to `CollectionValidatorAttribute` functionality;

    `ValidationResults DefaultValidation(this object value, ServicesProvider contextServicesProvider)` - performs validation of provided _value_. _ServicesProvider_ - provider of validation services that can be used to perform complex data validation.

    `ValidationResults DefaultCollectionValidation(this System.Collections.IEnumerable collection, string itemNameProperty, string emptyNameText, string titleErrorMessageString = null, bool validateModifiedItemsOnly = false)` - validates collection of items. It is possible to specify validation message title, if only modified items should be validated, the property name of an item that should be used to name an item in validation messages, text if item name provided by its name property is empty.

*   `GetValidationMessage` method - returns complex validation message that corresponds to provided `ValidationResult`(s). If provided validation result is `CompositeValidationResult` returned message can have few levels of messages that correspond to structure of validation results.

* `GetBusinessErrors` method returns collection of business errors that corresponds to provided validation results.