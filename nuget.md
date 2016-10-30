### Nuget Feeds

Marshall uses two new get feeds: InnoSource and DevExpress

- [InnoSource](https://innosys.visualstudio.com/Marshall_Surety/_apps/hub/ms.feed.feed-hub?feedName=InnoSource) contains nuget packages from InnoSource project
- [DevExpress](https://innosys.visualstudio.com/Marshall_Surety/_apps/hub/ms.feed.feed-hub?feedName=DevExpress) contains nuget packages that are not compiled from code but just a nuget wrapper of 3rd party libraries that have no own nuget packages.

To register these feeds for use on a dev machine or server run [register-feeds.ps1 powershell script](https://innosys.visualstudio.com/_git/Marshall_Surety?path=%2FLICMarshall%2F.nuget%2Fregister-feeds.ps1):

![register-feeds.ps1](register-scripts.ps1.png)

**Restart Visual Studio** instances (if any were started) to pickup new registered feeds.

On registration process the feeds would be deleted. If any one does not exist, script shows an error that should be ignored. 

Second message should state that feed registered successfully:

![register-feeds.ps1 execution](register-scripts.ps1-execution-output.png)