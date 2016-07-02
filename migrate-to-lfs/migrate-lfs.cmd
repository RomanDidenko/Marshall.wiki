rem ---------------------- parameters ------------------------------
set sourceRepoUrl=https://romandidenko:dirovi00!@innosys.visualstudio.com/DefaultCollection/_git/Marshall_Surety
set destinationRepoUrl=https://romandidenko:dirovi00!@innosys.visualstudio.com/DefaultCollection/_git/Surety_Marshall_lfs
set sourceRepoName=Marshall_Surety
rem ---------------------- end of parameters ------------------------------

set bfgUrl=http://repo1.maven.org/maven2/com/madgag/bfg/1.12.12/bfg-1.12.12.jar

set currentDir=%CD:"=%

set bfg="%currentDir%\bfg.jar"

if not exist %bfg% (call powershell -Command "Invoke-WebRequest %bfgUrl% -OutFile bfg.jar" || goto :end)

if exist %sourceRepoName% (rd %sourceRepoName% /S || goto :end)

git clone %sourceRepoUrl% || goto :end

cd %sourceRepoName%
java -jar ..\bfg.jar --convert-to-git-lfs *.{dll,pdb,exe} --no-blob-protection || goto :end

git reflog expire --expire=now --all && git gc --prune=now || goto :end

git lfs install || goto :end
git lfs track "*.dll" || goto :end
git lfs track "*.exe" || goto :end
git lfs track "*.pdb" || goto :end
git add . || goto :end

git commit -m "Added support for LFS: dll, exe, pdb" || goto :end

git remote set-url origin %destinationRepoUrl% || goto :end

git fsck && git push -f || goto :end

:end
