DataPeps supports different encryption modes for the data exchanged between [identities](Identity) with the use of [resources](Resource) or [channels](Channel).

## Anonymous mode

In Anonymous mode data is encrypted but not signed. This mode allows communicating with [identities](Identity) without verifying their signatures. This mode is used, for example, when an identity cannot [fetch public keys](Identity#public-keys-fetching) from DataPeps.

Anonymous mode is the default encryption mode for [channels](Channel).

### Choosing Anonymous mode for a resource

When [creating a resource](Resource#creating-a-resource) Anonymous mode can be chosen like this:

```typescript
let aliceResource = await aliceSession.Resource.create(resourceKind, resourcePayload, [alice.login], options: { type: types.ResourceType.ANONYMOUS })
```

### Choosing Anonymous mode for a channel

Anonymous mode is the default encryption mode for [channels](Channel). When [creating a channel](Channel#creating-a-channel) it can be explicitly chosen like this:

```typescript
let aliceChannel = aliceSession.Channel.create([alice.login, bob.login], options: { type: types.ResourceType.ANONYMOUS })
```

## SES mode

"SES" stands for "sign-encrypt-sign". In this mode the encrypted data is signed with the key of the sender, encrypted with the key of the receiver and signed again with the key of the sender. This mode provides a high level of security and it should be used whenever possible.

SES mode is the default encryption mode for [resources](Resource).

### Choosing SES mode for a resource

SES mode is the default encryption mode for [resources](Resource). When [creating a resource](Resource#creating-a-resource) it can be explicitly chosen like this:

```typescript
let aliceResource = await aliceSession.Resource.create(resourceKind, resourcePayload, [alice.login], options: { type: types.ResourceType.SES })
```

### Choosing SES mode for a channel

When [creating a channel](Channel#creating-a-channel) SES mode can be explicitly chosen like this:

```typescript
let aliceChannel = aliceSession.Channel.create([alice.login, bob.login], options: { type: types.ResourceType.SES })
```
