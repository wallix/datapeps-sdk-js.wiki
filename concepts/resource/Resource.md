## Description

__Resource is the basic unit for data encryption/decryption during E2EE communications.__

A resource allows to share (encrypt) and access shared (decrypt) data. To [encrypt data](#anchor-encrypting) an [identity](Identity) &mdash; the creator &mdash; [creates a new](#creating-a-resource) or [reuses an existing](#reusing-a-resource) resource. A resource is typically reused when multiple chunks of data of the same nature are encrypted, see [Example](#example) for details.

An identity [decrypts data](#anchor-resource-decrypting) with the same resource that was used for encryption.

<a name="anchor-sharing-group">As [with identities](Identity#sharing-group) each resource has a sharing group associated with it. A sharing group is a list of identities &mdash; sharers &mdash; that can use the resource to encrypt/decrypt data. The sharing group is defined during the resource creation; sharers can [add other identities to the sharing group](#sharing-a-resource) afterwards. Only sharers can use the resource. The creator of a resource is not automatically included in the resource's sharing group.

The creator can [delete](#deleting-a-resource) the resource.

## Creating a resource

An [identity](Identity) can create a resource:

```typescript
let resourceKind = "img/jpg"
let resourcePayload = { description: "My rabbit's photo" }
let aliceResource = await aliceSession.Resource.create(resourceType, resourcePayload, [alice.login, bob.login])
```

Here Alice and Bob are the resource's [sharing group](#anchor-sharing-group).

Alice uses _resourceKind_ to specify the type of data encrypted with the resource. _resourcePayload_ is used as a free format object that contains the resource's meta data, that Alice considers significant.

<a name="payload-serialization">By default the resource payload is stored as a JSON object. An identity can change the format of the resource's payload by passing a serialization function during resource creation:

```typescript
let payloadToStringFunction = (payload => {
  ...
})
let aliceResource = await aliceSession.Resource.create(resourceType, resourcePayload, ["alice", "bob"], options: { serialize: payloadToStringFunction })
```

The resource creator can determine the mode of data encryption/decryption, see [this](encryption-modes) for details.

## Getting a resource

The resource creator or a [sharer](#anchor-sharing-group) can get the resource with the use of the resource's ID:

```typescript
let aliceResource = await bobSession.Resource.get(aliceResourceId)
```

By default, the resource payload is assumed to be in JSON. If [it is not the case](#payload-serialization), a sharer should specify a function for extracting the payload when getting a resource:

```typescript
let payloadFromStringFunction = (payload => {
  ...
})
let bobResource = await bobSession.Resource.get(aliceResourceId, options: { parse: payloadFromStringFunction })
```

## Using a resource

Resources are used for data encryption/decryption. Resources are managed by DataPeps; processed data, on the contrary, does not make part of the DataPeps infrastructure, thus it is managed (stored, exchanged, etc.) by identities.

<a name="anchor-encrypting">An identity encrypts the data like this:

```typescript
let photo = readFile("rabbit.jpg")
let encryptedPhoto = aliceResource.encrypt(photo)
```

Now, to share the photo with Bob, Alice relays to Bob the encrypted photo and the ID of the resource used:

```typescript
let resourceId = aliceResource.id
await sendToBob([resourceId, encryptedPhoto])
```

<a name="anchor-resource-decrypting"/>When Bob wants to access the photo, he gets the resource from DataPeps with the use of the resource's ID and decrypts the photo:

```typescript
let aliceResource = await bobSession.Resource.get(resourceId)
let photo = aliceResource.decrypt(encryptedPhoto)
```

To get the resource Bob must be the resource's creator or a resource's sharer.

## Reusing a resource

An identity can reuse an existing resource to encrypt/decrypt multiple files. To do this an identity gets the resource from DataPeps with the use of the resource's ID:

```typescript
let anotherPhoto = readFile("dormouse.jpg")
let aliceResource = await aliceSession.Resource.get(resourceId)
let encryptedPhoto = aliceResource.encrypt(anotherPhoto)
...
let bobResource = await bobSession.Resource.get(resourceId)
let decryptedPhoto = bobResource.decrypt(encryptedPhoto)
```

## Sharing a resource

Any [sharer](#anchor-sharing-group) can grant the access to the resource to another [identity](Identity) by adding the identity to the [resource's sharing group](#anchor-sharing-group):

```typescript
await bobSession.Resource.extendSharingGroup(resourceId, ["charlie"])
```

## Deleting a resource

A resource can be hard- or soft-deleted.

After a hard delete the resource is destroyed and cannot be reused. Only the creator can hard-delete a resource:

```typescript
// after executing the following line, the resource is wiped from DataPeps
await aliceSession.Resource.delete(resourceId)
```

Any [sharer](#anchor-sharing-group) can soft-delete a resource. When a sharer soft-deletes the resource, the sharer is removed from the resource's sharing group; the rest of the sharers can access the resource as before.

A resource is soft-deleted like this:

```typescript
// after executing the following line, the Alice is removed from the resource's sharing group
await aliceSession.Resource.delete(resourceId, { soft: true })
```

### Examples

[Sending a message](Sending-a-message-example) &mdash; [creating](#creating-a-resource), [getting](#getting-a-resource) and [using](#using-a-resource) a resource.

[Deleting a resource](Deleting-a-resource-example) &mdash; [deleting a resource](#deleting-a-resource).
