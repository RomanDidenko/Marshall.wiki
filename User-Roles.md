Marshall System uses claims authorization.

User claims represented by roles that user has.

A single role (`usr.Roles`) can be linked to multiple access groups (`usr.AccessGroups`). A single user is linked to multiple access groups. Therefore, the roles available to a specific user are determined by the access groups they belong in. Client users are able to edit access roles, groups and the links between them in the *System Management* plugin, in the *Access Groups* view.

A role is linked to Role Context (`usr.RoleContexts`) that represents are the role is operate on. Role Context has not impact on access rights and use to group roles for convenient management.

A typical script to create a new access role looks like this:  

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

Created role should be added as a constant to the appropriate role context class in the `Lombard.Common` project, inside the `Constants\UserRoles` folder. Each role context has its own separate class.

User access can be restricted on either a `PlugIn`, `View` or `WorkItem` level. To prevent access by unauthorized users, add a `[SecurityContainerUserRight]` attribute to the appropriate item, as shown below:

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

To check whether the current user has a specific role, use the `User.IsInRole(role)` static method, as shown below:
```c#
if (User.IsInRole(BusinessEntititesRoles.ViewBusinessEntityGroups))
{
    ...
}
```