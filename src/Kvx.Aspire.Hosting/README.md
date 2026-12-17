# Kvx.Aspire.Hosting

Runs an Aspire AppHost's Azure Key Vault on [kvx](https://www.nuget.org/packages/kvx), a local Key Vault encrypted at rest, in run mode. Publishing still provisions a real Key Vault, and the app keeps Aspire's Key Vault client integration unchanged. The local run needs no Azure subscription.

```sh
dotnet tool install --global kvx --prerelease
dotnet add package Kvx.Aspire.Hosting --prerelease
```

```csharp
var secrets = builder.AddAzureKeyVault("secrets").RunAsKvx();
builder.AddProject<Projects.MyApp>("myapp").WithReference(secrets);
```

The AppHost uses the kvx already serving, or starts one and stops it with the AppHost. Resources that reference the vault get kvx as their managed identity and trust its certificate.

By default kvx issues tokens only for Key Vault. To let resources reach other Azure services as you, add `--Kvx:Passthrough=AzureCli` to `Kvx:Settings` in the AppHost's configuration; a kvx that is already serving keeps its own setting.

Guide: [aspire](https://github.com/roobie/kvx/blob/main/docs/aspire.md). More: [kvx](https://github.com/roobie/kvx).
