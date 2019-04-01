## Description

An [identity](Identity) can work with [resources](Resource) of an [accessible identity](Identity#anchor-accessible-identity) by [specifying](#assuming-identities-for-resources-accessing) (we use the term "assuming") the login of the resource owner.

## Working with accessible identities

The following operations allow operating with accessible identities:

- <a name="keys-renewal">[keys renewal](identity#identitys-keys-renewal):

```typescript
await aliceSession.Identity.renewKeys(aliceChildIdentity.login, "aliceChildP@ssw0rd")
```

## Assuming identities for resources accessing

To work with resources of an accessible identity the identity's login has to be specified:

- to [get a resource](resource#resource-getting):

```typescript
let aliceChildIdentityResource = await aliceSession.Resource.get(aliceChildIdentityResourceId, { assume: aliceChildIdentity.login })
```

- to [delete a resource](resource#resource-deleting):

```typescript
await aliceSession.Resource.delete(aliceChildIdentityResourceId, { assume: aliceChildIdentity.login })
```

- to [extend resource's sharing group](resource#extending-sharing-group-of-a-resource):

```typescript
await aliceSession.Resource.extendSharingGroup(aliceChildIdentityResourceId, [bob.login], { assume: aliceChildIdentity.login })
```
