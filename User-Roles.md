Marshall System uses claims authorization.

User claims represented by roles that user has.

A role (usr.Roles) can be linked to few access groups (usr.AccessGroups). A use is linked to access groups but not roles directly.

A role is linked to Role Context (usr.RoleContexts) that represents are the role is operate on. Role Context has not impact on access rights and use to group roles for convenient management.

Usual script that creates new access Role:  

```sql

INSERT INTO USR.ROLES (DBC_REFNUM,DBC_KEYWORDS,ROL_NAME,ROL_DESC,ROL_CONTEXT)
VALUES(
  'ROLw150703123733BINIA00000000', -- new generated Reference number
  'System Management: Claims Accpac Account Management', -- DBC_KEYWORDS
  'Claims Accpac Account Management', -- Role Name
  'Allows a user to view and maintain claims accpac accounts', -- Role description
  'UAC170113113627INNOS000000012' -- Role Context
);

```

Created role should be added as a constant to Lombard.Common, Constants\UserRoles\[dedicated role context class].


To restrict user access to some functionality next steps can be done:

* Add Attribute to UI Plugin, View or Workitem

``` c#
[SecurityContainerUserRight(UserRoles.ViewHumanEntities)]
public class HumanEntityPlugIn : PluginBase
{
...
}

[SecurityContainerUserRight(UserRoles.EditHumanEntity)]
public class RemoteUserProfileView : NavigationView
{
...
}

[SecurityContainerUserRight(UserRoles.ViewHumanEntities)]
public class SearchWorkItem : WorkItemBase
{
    ...
}
```

* Check in code if user has required role
```c#
if (User.IsInRole(BusinessEntititesRoles.ViewBusinessEntityGroups))
{
...
}
```

Client users able to edit access roles, groups and links between then in *System Management* plugin, *Access Groups* view.