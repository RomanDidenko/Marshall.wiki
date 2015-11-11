The Marshall project frequently requires updates to its database structure. These updates are always implemented as SQL scripts. These scripts have to be run by all developers on their local development environments in order to keep their local databases in sync with the Marshall source code.  To facilitate this, the Marshall project uses a custom Database Script Deployment Manager to run such scripts (referred to as _migration scripts_) to databases.

![The Database Script Manager](DatabaseScriptManager.PNG)

## Migration Script Naming Convention

Every migration script must have a proper name and be placed in the correct folder. The following rules apply:

* Scripts should be added to the "DatabaseUpdateScripts\Surety_**X**" folder where **X** corresponds to the release version of Marshall that the script is developed for, such as "2.6".

* Scripts should be named in the following format: `145 - RD - v2.6 drop TC schema.sql` 
  * `145` is the script sequence number. Although a good idea, this number does not strictly have to be unique. It is used to control the order in which scripts are executed. This is essential in cases where two scripts must be executed one after another.
  * `RD` is the developer initials (first name and surname).
  * `v2.6` is the Marshall release version the script is developed for.
  * The rest of the name is a script title and can be anything descriptive.
  * **Please ensure correct use of spaces and dashes for the first part of the name!** 

Once deployed, existing scripts can be modified and rerun as many times as needed, as long as the script can be safely re-executed. The Script Manager tracks which scripts have already been executed by using hashes, and will automatically 'notice' when changes are made to existing scripts. 

## Using the Script Deployment Manager

Source code for the manager is located in specific branch "Production Tools\ScriptsManager" folder.
Compiled manager application is located in "DatabaseUpdateScripts\Deployment\DeploymentManager" folder (branch independent):
* `DatabaseScriptsDeploymentManager.exe` - UI Script Manager
* `ScriptsDeploymentManager.exe` - console Script Manger (used by deployment server)

Manager configurations for different environments are located in "DatabaseUpdateScripts\Deployment\DeploymentConfigurations" folder. Developers are welcome to store their own configurations there. For first time users, it is recommended to use the `Roman_ScriptsManagerConfig.xml` configuration, provided that the SQL server is configured as follows:
   * Username: devSQL (should have full permissions to all Marshall databases)
   * Password: p@ssword
   * Database instance name: Default instance  
 This configuration is also preconfigured to roll back all changes should any migration script fail. Since database snapshots are used to accomplish this, your installed version of SQL Server must include support for this feature, such as Microsoft SQL Server Developer Edition.
It is possible to import/export the current Script Manager configuration using the `Import` and `Export` buttons.
It is important to configure Script Manager to load scripts from required folders. The order of configured folders is important, as it will determine the order of scripts execution. Folders should be in ascending order, according to Marshall release version.

The following workflow is recommended when developing scripts:
* First, fetch the latest Marshall source code, including any new scripts.
* Next, start the Script Manager. It will automatically scan for any new scripts in folders specified. Execute all new scripts.
* Next, develop your new script using the program of your choice. When finished, add your new script to the correct folder, making sure that it has a proper name. 
* Finally, start the Script Manager again. If you have already run your new script, right click on it in the script list, and select 'Mark As Executed' to prevent the Script Manager from running it again. Otherwise, use the Script Manager to run your new script.
