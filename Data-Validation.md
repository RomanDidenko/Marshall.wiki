Data validation is a common and essential practice in the Marshall System. Wherever possible, invalid data should not be accepted and saved by the system, and whenever an attempt is made to save such data, a validation message should be displayed to the user explaining what data needs to be changed. 

The main requirement of data validation is that it must be possible to perform this validation on both the client and server side. Validation logic should not be distributed across different parts of the system unless absolutely necessary. 

If an entity's validation process requires no external data, then it is sufficient to use _validation attributes_ to validate the entity. These attributes are added to each property in the entity that have any type of restriction. For example, if a property should never be empty or null, then it should be decorated with a `RequiredAttribute`. The attributes that are available for validation are discussed below.

If the validation process requires access to data that is not part of the entity, then one of two processes should be followed, in addition to the use of validation attributes:
* If the required external data has a limited number of records, then it can be accessed from `BusinessContext`, which is available on both service and client sides. See the [BusinessContext page](BusinessContext) for more information. This approach is used when the necessary data is [Static Data](Static-Data). 
* If the data potentially has an unlimited number of records (either now or some time in the future), then such data should be accessed on the service side when the entity is saved.

### System.ComponentModel.DataAnnotations

The `System.ComponentModel.DataAnnotations` library is a .NET library that is used to implement declarative validation. It provides a variety of attributes useful for common validation cases. The full list can be found here (https://msdn.microsoft.com/en-us/library/system.componentmodel.dataannotations(v=vs.110).aspx) 

## Marshall Validation Attributes

Along with the standard attributes available in the above library, the Marshall System provides additional important validation attributes. These are implemented in `Lombard.Common` project, and are discussed below:

*   `ValidateObjectAttribute` - executes validation of the property marked with this attribute. The attribute will return a `CompositeValidationResult`, which can contain multiple validation errors in a tree structure. `ComplexValidationResult` is discussed in more detail below. If the argument is provided with an `ErrorMessage` argument, it will be used as the error message of the returned `ComplexValidationResult`. 

``` C#
[ValidateObject(ErrorMessage = "Remote User Profile contains not valid data")]
public RemoteUserProfile RemoteProfile { get; set; }
```

*   `AddressLinesValidatorAttribute` - Validates whether the provided collection of strings are valid address lines. Specifically, this checks that no strings are empty or too long. It is currently only used in the Trade Credit Marshall System, but is available in Surety as well.

``` C#
[Required]
[Display(Name = "Postal Address")]
[AddressLinesValidator]
public AddressInformation PostalAddress { get; set; }
``` 

*   `AmountRangeAttribute` - validates the value of an `Amount` object to fall into the provided range. By default, the range is **inclusive** of the minimum and maximum amounts, but this can be changed by setting the `IncludeMinimumAmount` and `IncludeMaximumAmount` arguments. 

``` C#
[AmountRange(0, IncludeMinimumAmount = false)]
[Display(Name = "Requested Amount")]
public Amount Amount { get; set; }
```

*   `CollectionItemsRequiredAttribute` - validates whether a collection contains at least one item:

``` C#
[CollectionItemsRequired(ErrorMessage = "At least one relation should be specified in the group or the group should be deleted")]
public TrackingList<BusinessEntityGroupRelation> GroupRelations { get; private set; }
```

*   `CollectionValidatorAttribute` - validates every item in a collection. This validation will return a `CompositeValidationResult` collection, containing complex validation results for every invalid item. The attribute can also be set to validate only modified items, provided the objects inside the collection implement the `ITrackableObject` interface:

``` C#
[CollectionValidator(EmptyItemNameText = "Trade Reference {0}", ItemNameProperty = "CompanyName", ErrorMessage = "Trade References contain not valid information", ValidateChangedObjectOnly = true)]
public TradeReference[] TradeReferences { get; set; }

[CollectionValidator(ItemNameProperty = CollectionValidatorAttribute.ThisItemNameProperty, ErrorMessage = "Insurance Periods contain invalid data")]
public TrackingList<InsurancePeriod> InsurancePeriods { get; set; }
```

* `UniqueueCollectionValidatorAttribute` - **Note the incorrect spelling.** Validates whether a collection contains unique values only. If the collection contains items that are not simple (such as entities), then the `ItemKeyProperty` parameter should be specified to determine the uniqueness of each entity. This parameter will be read from each item in the collection, and if multiple items return the same value, they are considered duplicates: **NEEDS CHECKING**

``` C#
[UniqueueCollectionValidator(ItemNameProperty = "StartDate", ErrorMessage = "There are few Insurance Periods with same start date")]
public TrackingList<InsurancePeriod> InsurancePeriods { get; set; }
```

*   `DateMinimumValueAttribute` - validates whether a date is equal to or later than the specified date. The attribute requires the date to be specified in `dd-mm-yyyy` format:

``` C#
[DateMinimumValue("01-01-1960", ErrorMessage = "Policy Review Date is invalid")]
public DateTime? PolicyReviewDate { get; set; }
```

*   `DatesRangeAttribute` - validates whether a date falls inside the specified range. To use the current date as the maximum value, use the `RestrictMaximumDateToCurrentDate` parameter. The attribute requires dates to be specified in `dd-mm-yyyy` format:

``` C#
[DatesRange(MinimumDate = "02-01-1990", MaximumDate = "02-01-2030", ErrorMessage = "{0} should be later than {1:g} and early than {2:g}")]
public DateTime EndDate

[DatesRange(MinimumDate = "01-01-1990", RestrictMaximumDateToCurrentDate = true)]
public DateTime? AccountOpenDate { get; set; }
```

*   `NumberMinimumValueAttribute` - validates whether a number is equal to or greater than the specified minimum value.
*   `EmailAddressValidatorAttribute` - validates whether the given string is a valid email address.
*   `PastDateAttribute` - validates whether the given date is in the past.
*   `PhoneNumberValidatorAttribute` - validates whether a given string is a valid telephone/fax number that can be used by the Communication Management Service.
*   `ReferenceNumberAttribute` - validates whether the given string is a valid _Reference Number_ of the provided `EntityType`. For more information on reference numbers, see the [Reference Number page](Reference-Number). Note that this attribute permits null values. If the reference number property is required, then it should also have a `RequiredAttribute`:

``` C#
[ReferenceNumber(EntityType.Country)]
[Required(AllowEmptyStrings = false, ErrorMessage = "Nationality is not specified")]
public string Nationality { get; set; }
```

New validation attributes that aren't applicable to specific data (like `FSPNumberAttribute`) should located in the `Lombard.Common` project in the `TypeValidators` folder.

## Understanding Validation Results

When validation is performed on an entity or collection of entities, the results are returned as a `ValidationResult` object, which is part of the `System.ComponentModel.DataAnnotations` library. Each `ValidationResult` has room for one error message.

In the Marshall System, the `ValidationResult` class has been extended in several ways. These are detailed below:

*   `ValidationResults` - This class is a collection of `ValidationResult` objects. It provides a `GetBusinessErrors()` method that combines error messages from each contained `ValidationResult` into a collection of `BusinessErrors`.

*   `CompositeValidationResult` - This class inherits from `ValidationResult`, and represents a validation result that has a collection of _child_ validation results that correspond to validation information of nested objects. These child `ValidationResults` are stored in the `Results` property. Since `CompositeValidationResult` both inherits from and contains child `ValidationResult`s, it can contain child `CompositeValidationResult` objects. 

    It is possible to specify any error message for the `CompositeValidationResult`, which can be considered to be a _title_ for the validation message, as can be seen in the example below. If the `title` message is not specified, the behavior of the class is the same as the `GroupingCompositeValidationResult` class, which will be discussed next.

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
	
*   `GroupingCompositeValidationResult` - This class inherits `CompositeValidationResult`. Unlike `CompositeValidationResult`, it does not provide the opportunity to specify a _title_ error message for the child `ValidationResult`s. However, it is useful to use this class when the validation method of a property has to return multiple validation messages without grouping them with a title. In this case, every `ValidationResult` should be added to the `Results` property.

    Consider the example below. In this case, the last two validation messages are both related to Account Number property validation. They are returned from a validation method as part of a `GroupingCompositeValidationResult` object. The major difference to `CompositeValidationResult` is that the child validation results do not form a new level of messages:

> *   Broker Profile has not valid data: 
>     *   Division is not specified;
>     *   **Account Number is not valid for Broker Profiles;**
>     *   **Account Number is in use by "U T I" G&C Surety Client Profile;**

## Executing Validation
In order to execute validation, and determine whether a given entity or collection of entities are valid, the `ObjectVaidationExtender` class provides several useful extension methods:

 *  `ValidationResults DefaultValidation(this object value)` - performs validation of a specific object, using whatever validation attributes have been specified for each property of the object.
 
 *   `ValidationResults DefaultValidation(this System.Collections.IEnumerable collection, string itemNameProperty, string emptyNameText, string titleErrorMessageString)` - performs validation of the provided collection of items, using whatever validation attributes have been specified for each property of the objects. It also provides some extra opportunities to format the resulting validation messages, such as a custom title. The method provides functionality similar to `CollectionValidatorAttribute`. Note that this method is available to any `IEnumerable` collection. 

 *  `ValidationResults DefaultCollectionValidation(this System.Collections.IEnumerable collection, string itemNameProperty, string emptyNameText, string titleErrorMessageString = null, bool validateModifiedItemsOnly = false)` - validates a collection of items. It is possible to specify validation message title, if only modified items should be validated, the property name of an item that should be used to name an item in validation messages, text if item name provided by its name property is empty. **NEEDS CHECKING**

*   `GetValidationMessage(this ValidationResult validationResult)` - returns a string that contains the error message of the given `ValidationResult`. If the `ValidationResult` is more complex, such as a `CompositeValidationResult`, then this method will return a formatted string that contains all the error messages of the `ValidationResult` and all of its children. These messages will be displayed in a list, and any child error messages will have indentation. 

![](ValidationMessage.png)

An example of a complex validation message.

In order to display validation messages to the user on the Marshall UI, it is necessary to convert `ValidationResult` objects to `BusinessError` objects. To facilitate this, the `ValidationResults` class provides a `GetBusinessErrors()` method, which returns a collection of business errors that corresponds its validation results.