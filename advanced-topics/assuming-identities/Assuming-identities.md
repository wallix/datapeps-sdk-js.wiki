## Description

An [identity](Identity) can work with [resources](Resource) of an [accessible identity](Identity#anchor-accessible-identity) by [specifying](#assuming-identities-for-resources-accessing) (we use the term "assuming") the login of the resource owner.

## Working with accessible identities

The following operations allow operating with accessible identities:

- <a name="keys-renewal">[keys renewal](identity#identitys-keys-renewal):

```typescript
await aliceSession.renewKeys(aliceChildIdentity.login, 'aliceChildP@ssw0rd');
```

## Assuming identities for resources accessing

To work with resources of an accessible identity the identity's login has to be specified:

- to <a name="get-a-resource">[get a resource](resource#getting-a-resource):

```typescript
let aliceChildIdentityResource = await new DataPeps.ResourceAPI(
  aliceSession
).get(aliceChildIdentityResourceId, { assume: aliceChildIdentity.login });
```

- to <a name="delete-a-resource">[delete a resource](resource#deleting-a-resource):

```typescript
await new DataPeps.ResourceAPI(aliceSession).delete(
  aliceChildIdentityResourceId,
  {
    assume: aliceChildIdentity.login
  }
);
```

- to <a name="extend-resources-sharing-group">[extend resource's sharing group](resource#sharing-a-resource):

```typescript
await new DataPeps.ResourceAPI(aliceSession).extendSharingGroup(
  aliceChildIdentityResourceId,
  [bob.login],
  { assume: aliceChildIdentity.login }
);
```
