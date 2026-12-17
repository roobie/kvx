# kvx

A local stand-in for Azure Key Vault secrets, encrypted at rest with a key the OS protects for you (DPAPI on Windows, the login keychain on macOS, `systemd-creds --user` on Linux). It speaks the Key Vault protocol and serves the managed-identity endpoint, so an app using `SecretClient` and `DefaultAzureCredential` runs against it unchanged; only the vault URI differs.

```sh
dotnet tool install --global kvx --prerelease
dotnet dev-certs https --trust          # once per machine
kvx                                     # serves https://<vault>.dev.localhost:5381
kvx run -- dotnet run --project MyApp   # the app gets its tokens from kvx
kvx import --help                       # move existing user-secrets in
```

By default kvx issues tokens only for Key Vault. An app that needs other Azure services opts in through `Kvx:Passthrough` (your own login or a service principal), or names its identity with `AZURE_CLIENT_ID`.

If something does not work, run `kvx doctor`. `kvx help <topic>` prints the guides:

- [get-started](https://github.com/roobie/kvx/blob/main/docs/get-started.md)
- [passthrough](https://github.com/roobie/kvx/blob/main/docs/passthrough.md)
- [aspire](https://github.com/roobie/kvx/blob/main/docs/aspire.md)
- [import](https://github.com/roobie/kvx/blob/main/docs/import.md)
- [troubleshoot](https://github.com/roobie/kvx/blob/main/docs/troubleshoot.md)
