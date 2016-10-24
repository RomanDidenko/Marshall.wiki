## Globalization

### Goal:

- User control's texts should be translated according to phrase dictionary for current UI culture


### Implementation

#### DictionaryLocalizer component

User Control resource manager is replaced with *DictionaryBasedComponentResourceManager* that provides translated resources.

Replacement is done by *DictionaryLocalizer* in auto-generated control InitializeComponent method.

*DictionaryLocalizer* component should be added to every user control.

![UI Control Dictionary Localizer](UI-Control-Dictionary-Localizer.png)

*DictionaryLocalizer* component (as well as any other one) can be copied-from-one-control and pasted-to-another-control.

#### Localizable Property

- User Control should be marked in Properties as Localizable:

![UI Control should be Localizable](UI-Control-Localizable-is-true.png)

