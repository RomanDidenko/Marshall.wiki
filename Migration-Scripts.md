Marshall project uses custom *Database Script Deployment Manager* to deploy migration scripts to databases.

**Migration scripts** should be

* added to *DatabaseUpdateScripts\Surety_2.6* folder where Surety_2.6 is a folder that corresponds to release version the script is developed for;
* named in next format: "_145 - RD - v2.6 drop TC schema.sql_", where 
  * 145 is script sequential number. It is not required that number is unique. It is used to order scripts execution. If two script must be executed one after another, the number should determine scripts order;
  * RD is developer First Name and Surname first letters;
  * v2.6 is number of Marshall release the script is developed for;
  * a script title
  * it is important to keep format of the first part of the scrip name together with spaces and dashes.

Executed migration scripts are tracked in database by its hash. It is allowed to modify and recommit script if it can be safely re-executed.

**Database Script Deployment Manager**

Source code for the manager is located in specific branch "Production Tools\ScriptsManager" folder.
Compiled manager application is located in "DatabaseUpdateScripts\Deployment\DeploymentManager" folder (branch independent):
* DatabaseScriptsDeploymentManager.exe - UI Script Manager
* ScriptsDeploymentManager.exe - console Script Manger (used by deployment server)

Manager configurations for different environments are located in "DatabaseUpdateScripts\Deployment\DeploymentConfigurations" folder. Developers are allowed to store own configurations there. It is recommended to use Roman_ScriptsManagerConfig.xml configuration if sql server has devsql admin user with p@ssword password. With this configuration Script Manager rollbacks full set of changes if any of migration script fail. Database snapshots are used to rollback to database initial state, install SQL Server version has to support snapshots that is a case for Development SQL Server Edition.
It is possible to import/export current Script Manager configuration with Import/Export buttons.
It is important to configure Script Manager to load scripts from required folders. Order of configured folders is important and determine order of scripts execution.

Next workflow is recommended to develop scripts:
* a developers gets latest code with new scripts
* starts Script Manager and executes all new scripts
* a developer adds new script to the folder with script of specific version and name it properly
* a developer develops script in SQL Management Studio, Visual Studio etc, saves it, execute it
* when script is in final shape, a developer start Script Manager, find new scrip add marks it as executed with script context menu.
