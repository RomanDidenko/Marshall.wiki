## Phrase Dictionary

* To perform translation Marshall uses phrase dictionaries.
* Files with prepared translations located in Innosys.DocumentManagement.Service\Deployment\Files\Dictionaries folder.
* Files are deployed to Document Management Service with Deploy.ps1 script from the project.
* Files are tracked by document index 37 and culture name as value. File name is not important. Same dictionary can be registered for few cultures.
* Dictionaries are tracked by source control system.
* Translators has to push changes in dictionary files to source control.
* Developers has to update files to contain all phrases that are available in system and can be show to uses in some way (we expect to have tools to maintain dictionaries based on information for Resource Files (resx), Reports (rdl) and database lookup tables.
* At the moment the deployment process overrides all dictionary files with files from the project.
* Dictionary files are cached in Marshal client side with [Static Documents](Static-Documents)