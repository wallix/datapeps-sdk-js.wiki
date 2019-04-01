## Description

__Channel is... TODO__

Channels are conceptually close to [resources](Resource). An identity -- the creator -- [creates channels](#creating-a-channel) to [exchange end-to-end encrypted messages](#exchanging-messages-using-a-channel) with other identities.

<a name="anchor-sharing-group">As [with resources](Resource#anchor-sharing-group) each channel has a sharing group associated with it. A sharing group is a list of identities -- sharers -- that can use the channel. The sharing group is defined during the channel creation; sharers can [extend](#extending-sharing-group-of-a-resource) it afterwards. Only sharers can use the channel for data encryption/decryption. The creator of a channel is not automatically included in the channel's sharing group.

When an identity [sends](#sending-a-message) a message via the channel, another identity can [receive](#receiving-a-message) it by listening to new messages in the channel.

## Creating a channel

An identity creates a channel like this:

```typescript
let aliceChannel = aliceSession.Channel.create([alice.login, bob.login])
```

The resource creator can determine the mode of messages encryption/decryption, see [this](encryption-modes) for details.

## Getting a channel

The channel creator or a [sharer](#anchor-sharing-group) can get the channel with the use of the channel's ID:

```typescript
let aliceChannel = await bobSession.Channel.get(aliceChannelId)
```

## Exchanging messages using a channel

Identities use channels to exchange end-to-end encrypted messages. The client does not need to manually encrypt messages before sending and decrypt them after receiving: the DataPeps' SDK does it transparently.

### Sending a message

An identity sends a message like this:

```typescript
let message = "??? TODO"
await aliceChannel.send(message)
```

### Receiving a message

To receive a message an identity [gets the channel](#getting-a-channel) from DataPeps first. Then the identity starts listening to the channel by specifying a function to process incoming messages. When a message enters a channel, the identity consumes the message with the use of the processing function:

```typescript
let messageProcessingFunction = (message => {
  ...
})
await aliceChannel.listen(messageProcessingFunction)
```
