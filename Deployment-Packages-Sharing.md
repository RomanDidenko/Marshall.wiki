### **Dropbox is not used anymore**

Deployment packages compiled by TFS builds and copied to **\\marshallbuild\c$\ReadyBuilds\Lombard\Dropbox** folder.

On marshallbuild and brivsuat07 servers sync agent https://syncthing.net/ is running as windows service (via AlwaysUp utility) to keep copy of deployment packages on **\\brivsuat07\c$\InnosysWorkspace\MarshallDeployPacks** folder.

Sync dashboard can be accessed with **https://localhost:8384/** url on both servers.

Destination shares should have *.stignore* file with next content to ignore files and folders that should not be synced back:

```
(?d)*_Citrix
(?d)DeploymentLog.txt
(?d)MarshallUI
(?d)SqlScripts
(?d)Reports
```


