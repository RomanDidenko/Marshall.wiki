**This article is a work in progress. The article submitter may also have been rushed for time. You can help the wiki by editing the hell out of it.**

##Introduction

Marshall solution implements business context to access information about business entities as well as useful services (not WCF services). 

##Using BusinessContext Services

Class implements the following <strike>self-descriptive</strike> methods:
*   `T GetService<T>()`
*   `T Get<T>()`
*   `T TryGet<T>(string entityReference)`

The following methods are **Deprecated** and will be removed in the near future:
*   `T GetBusinessEntity<T>(string entityReference)`
*   `T TryGetBusinessEntity<T>(string entityReference)`
*   `IEnumerable<T> GetBusinessEntities<T>()`

##Creating  BusinessContext Services
See [Static Data topic] (https://github.com/Roman-Didenko/Marshall/wiki/Static-Data) how to 'register' business entities with Business Context.


To register a service(s) within *Business Context`:
* inherit a class that implement services from `IServiceProvider` interface
* attribute the class with _[Export(typeof(IServiceProvider))]_:

```C#
        [Export(typeof(IServiceProvider))]
        public class ProductServices : IServiceProvider, IProductValidator
        {
            public bool ValidateProduct(Product product)
            {
               ...
            }

            public object GetService(Type serviceType)
            {
                if (serviceType == typeof(IProductValidator))
                {
                    return this;
                }

                return null;
            }
        }
```