#### nuget setup (if not done before)
 * shutdown Visual Studio instances
 * run LICMarshall\.nuget\register-feeds.ps1 powershell script

***

### switching to g11n branch

0. get latest code from any branch that is based on g11n branch
1. Configure Script Manager with custom environment parameters and specify where db backup files are located, current user name etc. [Example](script-manager/only-yours-custom-replacement-parameters-for-all-configurations-here.xml) of custom dev settings only-yours-custom-replacement-parameters-for-all-configurations-here.xml file (copy into .\DatabaseUpdateScripts\Deployment\DeploymentConfigurations branch folder). 

  Two options:

2. Restore db (or all of them) with Script Manager
3. Run all scripts with Script Manager

  or

4. If you have db snapshots done after master scripts (or g11n if you do not switch to master now), you can restore dbs from snapshorts with Script Manager
5. compile code
6. run 'Solution Items\Run-All-Local-Deployments.ps1'

If any error happens in any step, do not go to next one: fix the problem and go to next step.