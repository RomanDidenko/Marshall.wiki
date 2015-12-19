## Surety

### To initialize git repository linked to tfs:

- install [git-tfs](https://github.com/git-tfs/git-tfs) sing [Chocolatey](http://chocolatey.org/). If Chocolatey is already installed on your computer, run choco install gittfs to install the [Chocolatey package](http://chocolatey.org/packages/gittfs); 

- execute next commands:

```
    git clone https://user-name:password@innosys.visualstudio.com/defaultcollection/_git/Marshall_Surety repo
    git config --local git-tfs.ignore-branches True
    git config --local core.autocrlf false
    cd repo
    git tfs bootstrap 02b9b5a59417d2ccb1470af16b369a5426b79a76
```

### To synchronize git and tfs repository execute next batch file:

```
cd repo 2>&1 || goto :end

git tfs pull 2>&1 || goto :error
git -c diff.mnemonicprefix=false -c core.quotepath=false fetch origin 2>&1 || goto :error
git -c diff.mnemonicprefix=false -c core.quotepath=false pull origin master 2>&1 || goto :error
git tfs rcheckin 2>&1
git tfs checkin 2>&1
git tfs pull 2>&1 || goto :error
git -c diff.mnemonicprefix=false -c core.quotepath=false push -v --tags origin master:master 2>&1 || goto :error

:error
cd..

:end
```

Any conflicts in git repository should be resolved to finish synchronisation