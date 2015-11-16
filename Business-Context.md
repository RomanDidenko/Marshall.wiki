##Introduction

The ` BusinessContext` is an engineering marvel that facilitates easy access to frequently used server-side services, including, but not limited to, static data. Note that these services are different to WCF services.

`BusinessContext` acts as a gateway to *service providers*. Service providers are defined as any class that both implements and exports the `IServiceProvider` interface. Each service provider is expected to provide one or more *services*, which are defined as specific types of objects (such as entities) that the service provider can provide. During startup, `BusinessContext` will automatically scan and collect any service providers it can find (using the `AddUniqueServiceProviders()` method). In order to interact with these service providers, clients can request any  service provided by any service provider known to `BusinessContext`, regardless of where it is implemented. This service can then be called directly.

![](BusinessContext.png)

##Using BusinessContext Services

The `BusinessContext` class implements the following methods as its primary functionality:
*   `IServiceProvider GetServiceProvider<T>()` - Returns a service provider capable of providing a service of type `T`, if it is known to `BusinessContext`.
*   `T GetService<T>()` - Returns a service of type `T`, if a registered service provider is capable of providing the requested type. Otherwise returns null. 
*   `DictionaryCollection<T> Get<T>()` - Returns a `DictionaryCollection` of type `T`, provided that a service provider known to `BusinessContext` can provide such a collection. Otherwise an exception will be thrown. This method is equivalent to `GetService<DictionaryCollection<T>>`
*   `T Get<T>(string entityReference)` - Returns a single entity with the given reference number, by using the above `Get<T>()` method, and then searching the resulting collection for the specific entity. Throws an exception if no suitable service provider is known to `BusinessContext` or if the specific reference number was not found in the retrieved collection.
*   `T TryGet<T>(string entityReference)` - Similar to `Get<T>(string entityReference)`. This method will throw an exception if no suitable service provider is known to `BusinessContext`, but will return null if the specific reference number was not found found in the retrieved collection.

The following methods are **Deprecated** and will be removed in the near future:
*   `T GetBusinessEntity<T>(string entityReference)` - Use `Get<T>(entityReference)` instead.
*   `T TryGetBusinessEntity<T>(string entityReference)` - Use `TryGet<T>(entityReference)` instead.
*   `IEnumerable<T> GetBusinessEntities<T>()`

##Creating  BusinessContext Service Providers

The most common use of `BusinessContext` is to easily access static data, which is stored data that is frequently used, but rarely or never modified by users. See the [Static Data](Static-Data) page for more information. To add new static data to Marshall, see the [Add New Static Data](Tutorial---Adding-new-Static-Data-entities-to-Marshall) page.

However, `BusinessContext` can provide much more than static data. It can provide access to any data or functionality, provided this functionality is implemented as a service provider. To register a new service provider with `BusinessContext`, follow these steps:

* Implement a class that implements the `IServiceProvider` interface. This interface contains the `GetService(Type)` method used by `BusinessContext`. The method should return null unless this service provider can provide the service of the given type, in which case it should return something useful (such as itself, a collection of entities, etc).
* Add a `[Export(typeof(IServiceProvider))]` attribute to the class. This allows `BusinessContext` to find this class when scanning for service providers.

```C#
[Export(typeof(IServiceProvider))]
public class ProductServices : IServiceProvider, IProductValidator
{
	public bool ValidateProduct(Product product)
	{    
		// This method is specific to IProductValidator, and is probably what service clients want to use.
	}

	public object GetService(Type serviceType)
	{
		if (serviceType == typeof(IProductValidator))
		{
			return this;
		}

		// Additional Service Types that this service provider can provide go here.
		
		return null;
	}
}
```