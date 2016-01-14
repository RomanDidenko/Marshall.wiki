The Marshall solution supports both `x86` (32-bit) and `x64` (64-bit) platforms, through the use of Solution Platforms. Although most of the solution is able to compile for either platform without any additional configuration, certain third-party assemblies used by Marshall have separate binaries for the above platforms. For this reason, it is necessary to have separate platform configurations. The current target platform can be changed from the Configuration Manager. 

When adding a new project to the solution, it is important to check that no new solution platforms are added. In the following image, the 'Any CPU' and 'Mixed Platforms' platforms are shown in the platforms list. Any platforms other than `x64` and `x86` must be removed. 

!()[MarshallSolutionPlatforms.png]

To remove solution platforms, follow these steps:

1. Open the Configuration Manager (BUILD -> Configuration Manager)
1. In the "Active solution platforms" ComboBox, select Edit.
1. In the dialog that opens, delete every platform except for `x64` and `x86`. 
1. Do the above for both the `Debug` and `Release` configuration.
1. Check that all the projects in the Marshall Solution are selected for Build. Ensure that this is the case for all 4 combinations of configurations and platforms. (x86 Debug, x86 Release, x64 Debug and x64 Release). Most projects will use the `Any CPU` platform.

