## Globalization

### Goal:

- User control's texts should be translated according to phrase dictionary for current UI culture


### Implementation

User Control resource manager is replaced with *DictionaryBasedComponentResourceManager* that provides translated resources.

Replacement is done by *DictionaryLocalizer* in auto-generated control InitializeComponent method.

*DictionaryLocalizer* component should be added to every user control.

![UI Control Dictionary Localizer](UI-Control-Dictionary-Localizer.png)

