# [Marshall Reference Numbers](#TOC)

As _unique id_ of business entitites Marshall System uses 29 symbols _reference numbers_ string:

*   3 first letters describes entity type
*   date and time information in _ddMMyyHHmmss_ format when reference number has been generated
*   host name first 5 letters where reference number has been generated
*   Marshall user id first 3 numbers
*   Current application instance 6 digits sequential number. If sequential number exceeds 999 999 it would be reset to zero

Different parts of Marshall System exposure functionlity to generate new _reference numbers_ as well as other useful methods to work with them:

*   Marshall database:
    *   _dbo.ReferenceNumber('EntityType, 3 letters')_ - creates new reference number for specified entity type
    *   _dbo.GetDateTimeFromReferenceNumber(ReferenceNumber)_ - gets the date and time when reference number was generated
    *   _dbo.GetDateFromReferenceNumber(ReferenceNumber)_ - gets the date and time when reference number was generated
    *   _dbo.SplitReferenceNumbers(ReferenceNumbers)_ - converts provided string of reference numbers to table variable of provided reference numbers
*   Marshall Common library (used on service and user sides) implements _ReferenceNumber_ static class that provide next functionality:
    *   _enum EntityType_ - declares avaliable entitt types in system. Every enum field is decorated with _ShortName_ attribute that contains entity 3 letters unique identifier
    *   _string GetNewRefNumber(EntityType entityType)_
    *   _string GetShortNameByType(EntityType entityType)_
    *   _bool IsReferenceNumOfType(EntityType givenEntityType, string referenceNumber)_
    *   _string JoinForStorProcs(IEnumerable <string>referenceNumbers)</string>_ - it is important to use this method to prepare string of references numbers that should be passed to SQL side where string would be converted to table of provided reference number with _dbo.SplitReferenceNumbers_ table function
    *   _EsureValidReferenceNumber_ and _EsureValidReferenceNumbers_ to valide reference number method arguments. Methods allow to ignore null reference number and to validate reference number against different acceptable _Entity Types_